import '../models/command.dart';

final List<LinuxCommand> diskCommands = [
  LinuxCommand(
    name: 'blkid',
    category: CategoryId.disk,
    function: '查询块设备的文件系统类型 UUID 和卷标等属性',
    basicUsage: '''```bash
blkid [选项]... [设备...]
blkid --label 卷标 | --uuid UUID
```

blkid 用来查询块设备的属性。给它一个设备名（如 /dev/sda1），它会从设备的元数据里读出一串 NAME=value 形式的属性标签并打印出来，其中最常用的是 UUID、LABEL、TYPE 和 PARTUUID。不带任何参数时，blkid 会扫描 /proc/partitions 中所有能识别的分区和设备，逐个输出它们的属性。

这些属性各有用途。UUID 是文件系统创建时生成的全局唯一标识，写在超级块里，重启或设备名变化（比如插拔导致 sda 变成 sdb）都不会改变，因此在 /etc/fstab 和引导配置里用它来挂载设备最稳妥。LABEL 是管理员给卷起的可读名字，比一长串 UUID 好记，但要注意重名时会造成歧义。TYPE 标明设备承载的内容类型，如 ext4、xfs、swap。PARTUUID 是分区表给分区分配的唯一标识，用来区分分区本身，和文件系统层面的 UUID 并不是一回事。

blkid 有两种典型用法。一种是查询：给出设备，看它有哪些属性；另一种是搜索：用 -t 指定 NAME=value 条件，让 blkid 反查符合条件的设备，例如 -t UUID=xxx 找出对应哪个设备。按卷标或 UUID 查找设备还有更直接的 -L 与 -U，它们只返回匹配的设备名，常写在脚本里使用。

输出默认是 full 格式，列出全部标签；用 -o 可以改成 value（只取值）、device（只显示设备名）、list、udev、export、json 等格式，便于脚本解析。-s 可以只挑选感兴趣的标签显示。默认情况下 blkid 优先读取缓存以提升速度，加上 -p 则绕过缓存做底层探测，能拿到更详细的信息（如分区表相关标签），但通常需要相应权限。''',
    options: '''- `-c 文件`，`--cache-file 文件`：从指定缓存文件读取而不是读取默认缓存。若想从空缓存开始（不报告以前扫描过、现在未必存在的设备），可指定 /dev/null。

- `-d`，`--no-encoding`：不对不可打印字符做 ^ 和 M- 形式的编码，默认会编码；udev 输出格式使用自己的编码方式，不受该选项影响。

- `-D`，`--no-part-details`：在低层探测模式（-p）下不打印来自分区表的 PART_ENTRY_* 标签。

- `-g`，`--garbage-collect`：对 blkid 缓存做一次垃圾回收，清除其中已经不存在的设备条目。该选项通常不产生输出，只更新缓存。

- `-H 设置`，`--hint 设置`：设置探测提示，目前支持 session_offset=number，用于指定多会话 UDF 的会话偏移。

- `-i`，`--info`：显示 I/O 限制（即 I/O 拓扑）信息，会自动启用 export 输出格式，可与 -p 合用。

- `-k`，`--list-filesystems`：列出所有已知的文件系统和 RAID 类型后退出。

- `-l`，`--list-one`：只返回一个匹配 -t 搜索条件的设备。存在多个匹配时按设备类型优先级取最高的一个（顺序为 Device Mapper、EVMS、LVM、MD，最后是普通块设备）；用于 LABEL 或 UUID 查询时会强制使用 udev 以保持与其他工具一致。

- `-L 卷标`，`--label 卷标`：查找使用该卷标的设备，等价于 -l -o device -t LABEL=卷标。注意较老的 e2fsprogs 版本把 -L 当作 -o list 的同义词，脚本中为可移植起见建议改写为 -l -o device -t LABEL=卷标。

- `-n 列表`，`--match-types 列表`：低层探测时限定只探测列表中的超级块类型，列表项可用 no 前缀表示排除，如 nominix 表示探测除 minix 外的所有格式；仅与 -p 合用。

- `-o 格式`，`--output 格式`：指定输出格式，可选 full（默认，输出全部标签）、value（只输出标签的值）、list（友好的列表格式）、device（只输出设备名）、udev（输出带 ID_FS_ 或 ID_PART_ 前缀的 key="value"）、export（输出可导入环境的 key=value）、json（JSON 对象）。注意变量和设备的输出顺序不固定。

- `-O 偏移`，`--offset 偏移`：在指定的偏移处进行探测，仅与 -p 合用，也可与 -i 合用。

- `-p`，`--probe`：切换到低层超级块探测模式，绕过缓存直接读取设备，会返回 PTTYPE、PART_ENTRY_* 等更多信息；输出中的标签名可能与普通模式不同（如 PART_ENTRY_UUID 对应普通模式的 PARTUUID）。

- `-s 标签`，`--match-tag 标签`：对每个设备只显示匹配该标签的属性，可多次使用 -s 指定多个标签；不指定则显示全部。使用 --match-tag none 且不配合其他选项时，可以只刷新缓存而不显示任何内容。

- `-S 大小`，`--size 大小`：覆盖设备或文件的大小，仅与 -p 合用。

- `-t NAME=value`，`--match-token NAME=value`：搜索具有指定属性标签的设备并显示，NAME 常见的有 TYPE、LABEL、UUID。不带设备参数时搜索所有块设备，否则只在指定设备中搜索。

- `-u 列表`，`--usages 列表`：限定探测的用途类型，支持 filesystem、raid、crypto、other，可用 no 前缀排除，如 noraid 表示探测除 RAID 外的所有格式；仅与 -p 合用。

- `-U UUID`，`--uuid UUID`：查找使用该 UUID 的设备，具体行为与 -L 相同。

- `-h`，`--help`：显示帮助信息并退出。

- `-V`，`--version`：输出版本信息并退出。

- `-w 文件`，`--write-cache 文件`：把扫描得到的设备缓存写到指定文件，而不是默认缓存文件；指定 /dev/null 表示不保存缓存，不指定时与 -c 使用同一文件。这是较老版本中的选项，部分新版 util-linux 已移除，使用前请确认当前系统是否支持。''',
    examples: '''**查看所有可识别块设备的属性**

不带任何参数时，blkid 列出所有能识别的设备及其属性标签。

```bash
blkid
```

输出：

```
/dev/sda1: LABEL="System" UUID="3f8c2b1a-7d4e-4f9a-9c2e-1b6d5a0e8f3c" TYPE="ext4" PARTUUID="a1b2c3d4-01"
/dev/sda2: UUID="b6d60dfd-5aec-4e8a-b0ce-cf8226488c9a" TYPE="swap" PARTUUID="a1b2c3d4-02"
/dev/sdb1: LABEL="Data" UUID="9e1f7c33-2a5b-4d6e-8f10-77c2d9e4a1b5" TYPE="xfs" PARTUUID="5f6e7d8c-01"
```

每行开头是设备名，后面是若干 NAME=value 标签。LABEL 是管理员设置的卷标，方便人类识别，如 System、Data，没有设置时不出现。UUID 是文件系统创建时生成的全局唯一标识，重启或设备名变化都不变，常用于 /etc/fstab 中稳定挂载。TYPE 是设备内容类型，如 ext4、xfs、swap。PARTUUID 是分区表层面给分区的标识，形如 a1b2c3d4-01，和文件系统自己的 UUID 不是一回事。

**查看指定设备的属性**

在命令后给出设备名，blkid 只显示这个设备的标签。

```bash
blkid /dev/sda1
```

输出：

```
/dev/sda1: LABEL="System" UUID="3f8c2b1a-7d4e-4f9a-9c2e-1b6d5a0e8f3c" TYPE="ext4" PARTUUID="a1b2c3d4-01"
```

输出格式与不带参数时一致，只是范围限定在 /dev/sda1。可以同时给出多个设备名，它们的结果会依次列出。

**只提取某个标签的值**

-s 指定只显示 UUID 标签，-o value 让输出只保留值本身，非常适合脚本取值。

```bash
blkid -s UUID -o value /dev/sda1
```

输出：

```
3f8c2b1a-7d4e-4f9a-9c2e-1b6d5a0e8f3c
```

结果只有一行纯 UUID，没有设备名和引号。若换成 -s TYPE，则得到 ext4；-s 可重复多次以提取多个标签。

**按 UUID 查找对应设备**

-U 根据 UUID 反查设备名，返回的是唯一匹配的设备路径。

```bash
blkid -U 9e1f7c33-2a5b-4d6e-8f10-77c2d9e4a1b5
```

输出：

```
/dev/sdb1
```

-U 等价于 -l -o device -t UUID=值。由于 UUID 不随设备名变化而改变，这种方式比直接用 /dev/sdb1 更可靠，常用于编写挂载脚本。

**按卷标查找对应设备**

-L 根据卷标反查设备名，用法与 -U 类似，但依据的是可读的 LABEL。

```bash
blkid -L Data
```

输出：

```
/dev/sdb1
```

它等价于 -l -o device -t LABEL=Data。如果系统里有多个设备用了同一个卷标，-l 会按优先级只返回其中一个，因此重要场合更推荐用 UUID 定位。

**按类型搜索所有匹配的设备**

-t 按 NAME=value 搜索设备，这里找出所有 ext4 文件系统。

```bash
blkid -t TYPE=ext4
```

输出：

```
/dev/sda1: LABEL="System" UUID="3f8c2b1a-7d4e-4f9a-9c2e-1b6d5a0e8f3c" TYPE="ext4" PARTUUID="a1b2c3d4-01"
/dev/sdc1: UUID="c0ffee11-4a2b-4c3d-9e8f-1a2b3c4d5e6f" TYPE="ext4" PARTUUID="c0ffee11-01"
```

所有 TYPE 为 ext4 的设备都被列出。NAME 还可以换成 LABEL、UUID 等，例如 -t LABEL=Data。若不给设备参数，-t 会搜索所有块设备；给定设备参数则只在其中搜索。

**只返回一个匹配结果**

-l 让 blkid 在多个匹配项中只返回优先级最高的一个，避免结果过多。

```bash
blkid -l -t TYPE=ext4
```

输出：

```
/dev/sda1: LABEL="System" UUID="3f8c2b1a-7d4e-4f9a-9c2e-1b6d5a0e8f3c" TYPE="ext4" PARTUUID="a1b2c3d4-01"
```

对比上一条命令，这里只输出了一个设备。当确定目标唯一时，-l 能减少不必要的扫描，在磁盘数量多的系统上更高效。

**只输出设备名**

-o device 让结果只保留设备路径，便于直接交给 mount 等命令使用。

```bash
blkid -o device -t TYPE=swap
```

输出：

```
/dev/sda2
```

结果只有一行设备名。这种格式常配合命令替换使用，例如把 swap 分区路径取出来后再做挂载或检查。

**以 export 格式输出便于脚本导入**

-o export 输出 key=value 形式，可被 shell 直接 source 进环境。

```bash
blkid -o export /dev/sda1
```

输出：

```
DEVNAME=/dev/sda1
LABEL=System
UUID=3f8c2b1a-7d4e-4f9a-9c2e-1b6d5a0e8f3c
TYPE=ext4
PARTUUID=a1b2c3d4-01
```

每行一个键值对，首行 DEVNAME 是设备名。这种格式去掉了引号和多余空格，适合在脚本中解析成变量。

**以 udev 格式输出**

-o udev 输出带 ID_FS_、ID_PART_ 前缀的键值对，便于导入 udev 环境。

```bash
blkid -o udev /dev/sda1
```

输出：

```
ID_FS_LABEL=System
ID_FS_LABEL_ENC=System
ID_FS_UUID=3f8c2b1a-7d4e-4f9a-9c2e-1b6d5a0e8f3c
ID_FS_UUID_ENC=3f8c2b1a-7d4e-4f9a-9c2e-1b6d5a0e8f3c
ID_FS_TYPE=ext4
ID_PART_ENTRY_UUID=a1b2c3d4-01
```

键名统一加了 ID_FS_ 或 ID_PART_ 前缀，带 _ENC 后缀的键使用十六进制转义保证内容安全。该格式会让空格等不安全字符变成下划线，主要用于 udev 规则场景。

**以 json 格式输出**

-o json 把每个设备输出成一个 JSON 对象，方便程序化处理。

```bash
blkid -o json /dev/sda1
```

输出：

```
{
   "/dev/sda1": {
      "LABEL": "System",
      "UUID": "3f8c2b1a-7d4e-4f9a-9c2e-1b6d5a0e8f3c",
      "TYPE": "ext4",
      "PARTUUID": "a1b2c3d4-01"
   }
}
```

设备名作为顶层键，其属性以键值对形式嵌套。JSON 格式结构清晰，适合在高级语言或配置管理工具中解析。

**以友好列表格式查看**

-o list 以对齐的表格形式展示设备、类型、卷标和挂载点，便于人工阅读。

```bash
blkid -o list
```

输出：

```
Device     File system  Label   Mount point
/dev/sda1  ext4         System  /
/dev/sda2  swap                 [SWAP]
/dev/sdb1  xfs          Data    /data
```

四列依次是设备名、文件系统类型、卷标和挂载点，swap 分区的挂载点显示为 [SWAP]。注意较老的 blkid 用 -L 表示这种格式，而新版 -L 已改为按卷标查找，因此脚本中应使用 -o list 避免歧义。

**底层探测设备绕过缓存**

-p 直接对设备做超级块探测，绕过缓存，能获得分区表相关的更多标签。

```bash
blkid -p /dev/sda1
```

输出：

```
/dev/sda1: UUID="3f8c2b1a-7d4e-4f9a-9c2e-1b6d5a0e8f3c" VERSION="1.0" TYPE="ext4" USAGE="filesystem" PTTYPE="dos" PART_ENTRY_SCHEME="dos" PART_ENTRY_TYPE="0x83" PART_ENTRY_UUID="a1b2c3d4-01"
```

相比普通模式，多出了 VERSION、USAGE、PTTYPE 和 PART_ENTRY_* 等标签：PTTYPE 是分区表类型（dos 即 MBR），PART_ENTRY_SCHEME、PART_ENTRY_TYPE、PART_ENTRY_UUID 描述分区本身。底层探测读取真实设备，通常需要 root 权限，且标签名与普通模式略有差异。

**对缓存做垃圾回收**

-g 清理缓存中已不存在的设备条目，让缓存保持最新。

```bash
blkid -g
```

该命令通常没有任何输出，执行后缓存里那些已经拔掉或不存在的设备记录被移除。当发现 blkid 仍能列出早已不存在的设备时，可以用它刷新缓存。

**使用空缓存并写入指定缓存文件**

-c /dev/null 让 blkid 从空缓存开始扫描，-w 把结果写入指定文件而不是默认缓存。

```bash
blkid -c /dev/null -w /tmp/blkid.cache /dev/sda1
```

输出：

```
/dev/sda1: LABEL="System" UUID="3f8c2b1a-7d4e-4f9a-9c2e-1b6d5a0e8f3c" TYPE="ext4" PARTUUID="a1b2c3d4-01"
```

这里扫描结果既打印到屏幕，也被写入 /tmp/blkid.cache。若不希望保存到默认缓存可指定 /dev/null；-w 是较老版本中的选项，部分新版 util-linux 已移除，使用前请确认系统是否支持。

**列出所有已知的文件系统与 RAID 类型**

-k 打印 blkid 能识别的所有文件系统和 RAID 类型清单后退出。

```bash
blkid -k
```

输出（节选）：

```
adfs
btrfs
ext2
ext3
ext4
fat
hfs
iso9660
jfs
linux_raid_member
ntfs
swap
vfat
xfs
```

每一行是一种可被识别的类型名，这些名字正是 -t TYPE=类型 和 -p -n 列表 中可以使用的值。清单的具体内容会随 libblkid 版本不同而略有差异。''',
  ),
  LinuxCommand(
    name: 'df',
    category: CategoryId.disk,
    function: '报告各文件系统的磁盘空间与 inode 使用情况',
    basicUsage: '''```bash
df [选项]... [文件...]
```

df 用来查看磁盘空间还有多少可用。直接输入 df 回车，它会把当前系统上所有已挂载的文件系统逐个列出来，告诉你每个文件系统总容量、已用多少、还剩多少、使用率以及挂载点。不带任何参数时默认以 1KB 块为单位显示数字，文件系统信息来自系统的挂载表，因此 df 反映的是已挂载设备的情况，对于尚未挂载的分区它无能为力。

你可以在 df 后面跟上文件或目录路径，此时它只报告这个路径所在的文件系统。比如 df /home 告诉你 /home 挂在哪个文件系统上、空间还剩多少，这在定位"某个目录到底吃满了哪块盘"时很方便。如果参数恰好是一个挂载了文件系统的设备节点，df 会显示那个文件系统的空间，而不是设备节点本身所在的根文件系统。

df 的输出默认按块计数，数字不太直观，日常最常用的是加 -h，它会把容量换算成 K、M、G 这样带单位的易读形式。这里有个细节值得留意：磁盘厂商和 -H 用的是 1000 进制（1K=1000 字节），而 -h 用的是 1024 进制（1K=1024 字节），所以同一块硬盘在 -h 下看到的数字会比 -H 下略小，这是换算基准不同造成的，并不是磁盘缩水。

除了空间，df 还能查 inode 的使用情况，加上 -i 即可。inode 是文件系统用来记录文件元信息（权限、属主、时间戳、数据块位置等）的结构，每个文件都要占一个。有时磁盘空间明明还有富余，却报"设备上没有空间"，原因往往是 inode 耗尽了，这时用 df -i 就能一眼看出来。

输出里还会出现 tmpfs、devtmpfs 这类文件系统，它们是用内存虚拟出来的伪文件系统，并不对应真实的磁盘分区，比如 /dev/shm 是共享内存、/run 存放运行时数据。它们同样会占用和显示空间，但断电即失，理解这一点就不会把它们当成真实磁盘。用 -T 可以额外显示每个文件系统的类型（如 ext4、xfs、nfs），配合 -t 只看某类、-x 排除某类，可以按类型筛选输出。''',
    options: '''- `-a`，`--all`：把虚拟的、重复的或无法访问的文件系统也包含进来。默认情况下 df 会省略 dummy 文件系统（如 /proc 这类没有实际存储的伪文件系统）、重复挂载（bind mount）的条目以及被覆盖而无法访问的条目，加上 -a 后它们都会出现在列表里。

- `-B 大小`，`--block-size=大小`：按指定的块大小换算后再打印数字。大小写成整数加单位，例如 -BM 表示以 1048576 字节（1MiB）为一块，-BG 表示以 1GiB 为一块；K、M、G、T 按 1024 进制，KB、MB 等按 1000 进制。

- `-h`，`--human-readable`：以易读方式显示，自动附加 K、M、G 等单位，采用 1024 进制（M 代表 1048576 字节）。这是日常最常用的选项。

- `-H`，`--si`：与 -h 类似，但采用 1000 进制（M 代表 1000000 字节，写作 MB 这样的 SI 单位）。磁盘厂商标称容量用的就是这个基准，所以 -H 显示的数字往往更接近硬盘包装上的标称值。

- `-i`，`--inodes`：改为显示 inode 的使用信息而不是数据块的使用信息。输出列变成 Inodes、IUsed、IFree、IUse%，用于排查"空间还有但 inode 已满"的问题。

- `-k`：等价于 --block-size=1K，以 1024 字节为一块显示，这也是多数系统下的默认块大小。

- `-m`，`--megabytes`：等价于 --block-size=1M（每块 1048576 字节）。这个选项在较新的 coreutils 中已被标记为弃用，但主流发行版仍然兼容；需要指定单位时更推荐直接写 -BM。

- `-l`，`--local`：只列出本地文件系统，默认情况下网络文件系统（如 NFS）也会被列出。

- `--no-sync`：获取使用数据前不调用 sync 同步。这是默认行为，在挂载点很多的系统上能明显加快速度，但结果可能略有延迟。

- `--output[=字段列表]`（可简写为 `--o`）：按指定字段和顺序输出，省略字段列表则打印全部字段。可用字段有 source、fstype、itotal、iused、iavail、ipcent、size、used、avail、pcent、file、target；该选项不能与 -i、-P、-T 同时使用。

- `-P`，`--portability`：使用 POSIX 标准输出格式，每个文件系统固定占一行（设备名过长时列可能不对齐），表头也改成 POSIX 规定的写法，便于脚本跨系统解析。

- `--sync`：获取数据前先调用 sync 把缓冲区写回磁盘，结果更新但会明显变慢，尤其在文件系统多或非常繁忙时。

- `--total`：在所有条目之后追加一行合计（source 列显示 total、target 列显示 -），用来看所有列出设备的总容量、总用量和总可用量。

- `-t 类型`，`--type=类型`：只显示指定类型的文件系统，可多次使用 -t 来包含多种类型，如 -t ext4 -t xfs。

- `-T`，`--print-type`：额外打印一列文件系统类型（Type），显示的值与 -t、-x 使用的类型名一致，常见的有 ext4、xfs、btrfs、nfs、tmpfs 等。

- `-x 类型`，`--exclude-type=类型`：排除指定类型的文件系统，可多次使用来排除多种类型，作用与 -t 正好相反。

- `-v`：被忽略，仅为兼容 System V 版本的 df 而保留。

- `--help`：显示帮助信息并退出。

- `--version`：输出版本信息并退出。''',
    examples: '''**查看所有文件系统的磁盘空间使用情况**

df -h 是最常用的组合，-h 把字节数换算成带 K、M、G 单位的易读形式。

```bash
df -h
```

输出：

```
Filesystem      Size  Used Avail Use% Mounted on
udev            3.9G     0  3.9G   0% /dev
tmpfs           798M  1.2M  797M   1% /run
/dev/sda1        98G   42G   52G  45% /
tmpfs           3.9G     0  3.9G   0% /dev/shm
tmpfs           3.9G     0  3.9G   0% /run/lock
tmpfs           798M     0  798M   0% /run/user/1000
```

各列含义如下。Filesystem 是文件系统对应的设备或来源，如 /dev/sda1 是真实磁盘分区，而 udev、tmpfs 是内存中的伪文件系统，后者断电即失、不是真实磁盘。Size 是总容量，Used 是已用空间，Avail 是普通用户还可使用的剩余空间（通常会保留一部分给 root，所以 Used 与 Avail 之和往往小于 Size）。Use% 是已用空间占总容量的百分比，Mounted on 是挂载点，也就是这个文件系统在目录树中的位置。这里 -h 采用 1024 进制，M 代表 1048576 字节。

**查看 inode 的使用情况**

df -i 报告 inode 而不是块的使用量，用来排查空间尚有剩余却无法创建文件的问题。

```bash
df -i
```

输出：

```
Filesystem      Inodes IUsed   IFree IUse% Mounted on
udev            1016460   491 1015969    1% /dev
tmpfs           1021913   745 1021168    1% /run
/dev/sda1       6108000 455321 5652679    8% /
tmpfs           1021913     1 1021912    1% /dev/shm
tmpfs           1021913     1 1021912    1% /run/lock
tmpfs           1021913     1 1021912    1% /run/user/1000
```

各列含义如下。Inodes 是该文件系统 inode 的总数，也就是最多能容纳的文件和目录数量。IUsed 是已使用的 inode 数，IFree 是剩余的 inode 数，IUse% 是已用百分比，Mounted on 是挂载点。当 IUse% 达到 100% 时，即使磁盘空间充足也无法再新建文件，往往是海量小文件造成的。

**显示每个文件系统的类型**

-T 增加一列 Type，显示文件系统类型，便于了解各挂载点用的是 ext4、xfs 还是内存文件系统。

```bash
df -hT
```

输出：

```
Filesystem     Type      Size  Used Avail Use% Mounted on
udev           devtmpfs  3.9G     0  3.9G   0% /dev
tmpfs          tmpfs     798M  1.2M  797M   1% /run
/dev/sda1      ext4       98G   42G   52G  45% /
tmpfs          tmpfs     3.9G     0  3.9G   0% /dev/shm
```

Type 列中 ext4、xfs 是磁盘上的日志文件系统，devtmpfs、tmpfs 是基于内存的伪文件系统，nfs 是网络文件系统。这里显示的类型名正是 -t 和 -x 可以用来筛选的值。

**对比 -h 与 -H 的换算差异**

-h 用 1024 进制，-H 用 1000 进制，同一设备的数字会有差别，后者更接近厂商标称容量。

```bash
df -h /dev/sda1
df -H /dev/sda1
```

输出：

```
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        98G   42G   52G  45% /

Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1       105G   45G   56G  45% /
```

同一块分区，-h 显示 98G 而 -H 显示 105G，因为 98GiB 按 1000 进制换算约为 105GB。两者代表的实际字节数完全相同，只是单位基准不同；Use% 是比值，因此不受影响。

**只列出本地文件系统**

加上 -l 后，网络挂载的文件系统不会出现在结果中。

```bash
df -hl
```

输出：

```
Filesystem      Size  Used Avail Use% Mounted on
udev            3.9G     0  3.9G   0% /dev
tmpfs           798M  1.2M  797M   1% /run
/dev/sda1        98G   42G   52G  45% /
```

对比不带 -l 时的输出，原本可能存在的 nfs、cifs 等远程挂载项被过滤掉了，排查本机磁盘时结果更清爽。

**只显示指定类型的文件系统**

-t 按类型筛选，只保留指定类型的文件系统，可重复多次指定多种类型。

```bash
df -h -t ext4
```

输出：

```
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        98G   42G   52G  45% /
/dev/sdb1       458G  120G  315G  28% /data
```

只有 ext4 类型的分区被列出，tmpfs、devtmpfs 等都被过滤。若还想同时看 xfs，可追加 -t xfs。

**排除指定类型的文件系统**

-x 与 -t 相反，用来剔除指定类型的文件系统，常用于隐藏内存伪文件系统。

```bash
df -h -x tmpfs -x devtmpfs
```

输出：

```
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        98G   42G   52G  45% /
/dev/sdb1       458G  120G  315G  28% /data
```

这里用两个 -x 分别排除了 tmpfs 和 devtmpfs，剩下的都是真实磁盘分区。

**查看某个目录所在文件系统的空间**

在 df 后跟路径，可以看到该路径所属文件系统的整体使用情况，而不是该目录自身占用的空间。

```bash
df -h /home /var
```

输出：

```
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        98G   42G   52G  45% /
/dev/sdb1       458G  120G  315G  28% /var
```

/home 位于根分区 /dev/sda1，/var 单独挂在 /dev/sdb1。注意 df 查看的是整个文件系统的余量，若要统计某个目录自身占了多大空间应使用 du。

**按指定的块大小显示**

-B 指定换算单位，这里以兆字节为一块显示，适合想要固定单位而非自动挑选的场景。

```bash
df -BM /dev/sda1
```

输出：

```
Filesystem     1M-blocks  Used Available Use% Mounted on
/dev/sda1          99999 43008     53248  45% /
```

表头变成 1M-blocks，所有数字都以 1MiB（1048576 字节）为单位。写 -BG 则以 GiB 为单位，-B1K 等价于 -k。

**显示所有文件系统包括虚拟与重复项**

-a 会把默认隐藏的伪文件系统、重复挂载和无法访问的条目也显示出来。

```bash
df -ah | head -n 12
```

输出（节选）：

```
Filesystem      Size  Used Avail Use% Mounted on
sysfs              0     0     0   -  /sys
proc               0     0     0   -  /proc
udev            3.9G     0  3.9G   0% /dev
tmpfs           798M  1.2M  797M   1% /run
/dev/sda1        98G   42G   52G  45% /
```

像 sysfs、proc 这类文件系统没有实际存储，Size 显示为 0，Use% 显示为 -，它们只在加 -a 后才出现。

**在末尾追加一行总计**

--total 会在最后给出所有列出文件系统的合计，方便估算整体容量。

```bash
df -h --total
```

输出（节选）：

```
Filesystem      Size  Used Avail Use% Mounted on
udev            3.9G     0  3.9G   0% /dev
tmpfs           798M  1.2M  797M   1% /run
/dev/sda1        98G   42G   52G  45% /
total           103G   42G   56G  43% -
```

合计行的 source 列是 total、Mounted on 列是 -，Size、Used、Avail 分别是各项之和。不带参数时 df 会尽量剔除对总量影响很小的重复项，让合计更准确。

**用 POSIX 格式便于脚本解析**

-P 使用 POSIX 规定的输出格式，每个文件系统保证占一行，适合脚本处理。

```bash
df -P
```

输出：

```
Filesystem         1024-blocks      Used Available Capacity Mounted on
/dev/sda1             102399744  44040192  54525952      45% /
```

表头采用 1024-blocks 和 Capacity 这样的 POSIX 写法，且每个文件系统严格单行输出。注意设备名很长时 POSIX 格式可能出现列错位。

**自定义输出字段与顺序**

--output 可以精确挑选需要的列并指定顺序，适合生成定制报表。

```bash
df --output=source,fstype,size,used,pcent,target /dev/sda1
```

输出：

```
Source     Fstype  Size       Used       Pcent Target
/dev/sda1  ext4    102399744  44040192   45%   /
```

这里只输出了来源、类型、总块数、已用块数、使用百分比和挂载点六列。可用字段还包括 itotal、iused、iavail、ipcent、file 等，该选项不能与 -i、-P、-T 同用。

**以千字节为单位查看**

-k 等价于 --block-size=1K，以 1024 字节为一块显示，是很多系统的默认模式。

```bash
df -k /dev/sda1
```

输出：

```
Filesystem     1K-blocks     Used Available Use% Mounted on
/dev/sda1      102399744 44040192  54525952  45% /
```

表头显示 1K-blocks，数值以 1024 字节为单位。它适合需要精确块数、或在不带 -h 时明确单位的场合。

**以兆字节为单位查看**

-m 等价于 --block-size=1M，以 1048576 字节为一块显示。

```bash
df -m /dev/sda1
```

输出：

```
Filesystem     1M-blocks  Used Available Use% Mounted on
/dev/sda1          99999 43008     53248  45% /
```

表头显示 1M-blocks。该选项在较新的 coreutils 中已被标记为弃用，功能上等同于 -BM，新脚本建议优先使用 -BM 写法。''',
  ),
  LinuxCommand(
    name: 'du',
    category: CategoryId.disk,
    function: '统计文件或目录实际占用的磁盘空间',
    basicUsage: '''```bash
du [选项]... [文件...]
```

du 用来统计目录或文件到底占了多少磁盘空间。直接在某个目录里输入 du，它会递归地把该目录下每一级子目录的大小都列出来，最后给出整个目录的合计。和 ls 显示的"文件逻辑大小"不同，du 统计的是文件实际占用的磁盘块，所以两者常常对不上：稀疏文件里的空洞、文件系统按块分配造成的内部碎片、间接块等，都会让 du 的结果和 ls 显示的大小不一致。

默认输出以 1KB 块为单位，数字不够直观，加上 -h 就会换成 K、M、G 这样的易读形式。每行输出分成两列，第一列是大小，第二列是对应的文件或目录路径。由于递归列出所有层级，输出往往很多，只想看每个参数的总结可以用 -s，它只给一行合计。

排查磁盘被什么东西占满时，du 的常用套路是和 sort 配合：先用 du 列出各项大小，再按数字排序，就能快速找出最大的目录或文件。当目录层级太深、输出太杂时，用 -d 限制只显示到指定深度，例如 -d 1 只看当前目录下一层；--exclude 可以按模式排除某些文件或目录，比如排除日志目录，让结果更聚焦。

还有几个容易踩坑的点。符号链接默认不被跟随，只统计链接本身占用的空间；要跟随链接指向的真实内容需加 -L，而 -D 只跟随命令行上明确给出的链接。硬链接默认只算一次，如果希望同一份数据被多个硬链接引用时重复计数，加 -l。-a 让 du 把普通文件也列出来（默认只列目录），-c 在末尾追加总计，--time 则显示目录内文件最近一次修改的时间。''',
    options: '''- `-a`，`--all`：把普通文件也计入并列出，默认只统计和显示目录。

- `-A`，`--apparent-size`：显示表观大小而不是磁盘实际占用。表观大小通常更小，但由于稀疏文件空洞、内部碎片、间接块等原因，也可能反而更大。

- `-B 大小`，`--block-size=大小`：按指定的块大小换算后再打印数字，例如 -BM 表示以 1MiB 为一块、-BG 表示以 1GiB 为一块。

- `-b`，`--bytes`：等价于 --apparent-size --block-size=1，即按字节显示表观大小。

- `-c`，`--total`：在所有结果之后追加一行总计，便于把多项大小加起来。

- `-D`，`--dereference-args`：只跟随命令行参数中明确给出的符号链接（等价于 -H），递归中遇到的其他链接仍不跟随。

- `-d 层数`，`--max-depth=层数`：只显示距命令行参数 N 层以内的目录（配合 -a 时也包括文件）的合计，-d 0 等价于 -s。

- `--files0-from=文件`：从指定文件读取以 NUL 字符结尾的文件名进行统计，文件名为 - 时从标准输入读取，适合文件名含特殊字符的场景。

- `-H`：等价于 -D，只跟随命令行上明确给出的符号链接。

- `-h`，`--human-readable`：以易读格式显示大小，自动附加 K、M、G 等单位，采用 1024 进制。

- `--inodes`：改为统计 inode 的使用情况而不是块的使用情况。

- `-k`：等价于 --block-size=1K，以 1024 字节为一块显示。

- `-L`，`--dereference`：跟随所有符号链接，统计其指向的真实文件或目录，而不是链接本身。

- `-l`，`--count-links`：对硬链接重复计数，同一份数据被多个硬链接引用时多次累加。

- `-m`：等价于 --block-size=1M，以 1048576 字节为一块显示。

- `-P`，`--no-dereference`：不跟随任何符号链接，这是 du 的默认行为。

- `-S`，`--separate-dirs`：统计目录时不把子目录的大小算进去，只显示目录自身文件占用的空间。

- `--si`：与 -h 类似，但采用 1000 进制（K 代表 1000 字节）。

- `-s`，`--summarize`：对每个参数只显示一行总计，不逐层展开。

- `-t 大小`，`--threshold=大小`：排除小于指定大小的条目（正数）或大于指定大小的条目（负数），例如 -t 10M 只显示不小于 10M 的项。

- `--time`：显示目录或其子目录中文件最后一次被修改的时间；--time=WORD 可改显 atime、access、use、ctime 或 status，--time-style=STYLE 可指定时间格式。

- `-X 文件`，`--exclude-from=文件`：排除匹配给定文件中任一模式的文件，模式写法与 --exclude 相同。

- `--exclude=模式`：排除匹配指定模式的文件，模式是 shell 通配符而不是正则表达式，例如 --exclude=\u0027*.log\u0027 会跳过所有以 .log 结尾的文件和目录。

- `-x`，`--one-file-system`：跳过位于不同文件系统上的目录，避免统计跨越挂载点的内容。

- `--help`：显示帮助信息并退出。

- `--version`：输出版本信息并退出。''',
    examples: '''**递归统计当前目录下各项及总体占用**

直接运行 du -h，会逐层列出子目录大小，最后给出当前目录的合计。

```bash
du -h
```

输出：

```
4.0K    ./logs
12M     ./cache
36K     ./src
1.2M    ./docs
15M     .
```

每行第一列是大小（-h 已换算为易读单位），第二列是对应的目录或文件路径。最后一行 . 是当前目录的总计，它等于各子目录与直接文件之和。注意 du 统计的是实际占用的磁盘块，和 ls 显示的文件逻辑大小可能不同。

**只查看某个目录的总大小**

-s 只输出一行汇总，适合快速知道某个目录占了多少空间。

```bash
du -sh /var/log
```

输出：

```
268M    /var/log
```

第一列是总大小，第二列是目标路径。这里 -s 与 -h 组合，得到 /var/log 整体占用 268M 的简洁结果。

**按大小排序找出最大的目录**

把 du 的结果交给 sort -hr 按数字倒序排列，再用 head 取前几名，是定位空间占用的经典套路。

```bash
du -h --max-depth=1 /var | sort -hr | head -n 5
```

输出：

```
2.1G    /var/lib
268M    /var/log
96M     /var/cache
12M     /var/www
4.0K    /var/tmp
```

结果从大到小排列，第一列是大小，第二列是路径，一眼就能看出 /var/lib 是占用大户。sort 的 -h 能识别 K、M、G 这样的单位，配合 -r 实现倒序。

**只查看目录下一层的大小**

-d 1 把统计深度限制在命令行参数之下一层，避免输出被更深的层级淹没。

```bash
du -h -d 1 /home
```

输出：

```
1.4G    /home/alice
826M    /home/bob
2.2G    /home
```

前两行是 /home 下一级各用户目录的大小，最后一行是 /home 自身的合计。深度参数为 0 时等价于 -s，只输出最后那一行总计。

**列出目录下每个文件的大小**

-a 让 du 连普通文件也列出，配合排序可以快速找到最大的单个文件。

```bash
du -ah /etc | sort -hr | head -n 5
```

输出：

```
8.4M    /etc/services
4.2M    /etc/ld.so.cache
2.1M    /etc/ssl/certs/ca-certificates.crt
1.1M    /etc/apt/sources.list.d
760K    /etc/alternatives
```

第一列是大小，第二列是文件完整路径。默认不加 -a 时 du 只列目录，加上后普通文件也参与统计和显示。

**按模式排除指定的文件或目录**

--exclude 使用 shell 通配符模式，这里排除所有 .log 结尾的文件，让结果聚焦于其他内容。

```bash
du -h --exclude=\u0027*.log\u0027 /var/log
```

输出：

```
52M     /var/log/journal
8.0K    /var/log/apt
60M     /var/log
```

所有 .log 文件被跳过，合计也相应变小。模式要加引号，避免被 shell 提前展开；-X 可以从文件里一次读取多个排除模式。

**从文件中读取多个排除模式**

-X 指定一个模式清单文件，适合排除规则较多、需要复用的场景。

```bash
cat exclude.txt
du -h -X exclude.txt /data
```

输出：

```
*.log
*.tmp
cache/

1.2G    /data/mysql
680M    /data/www
1.9G    /data
```

exclude.txt 中每行是一个模式，分别排除了日志、临时文件和 cache 目录。du 读取这些模式后统一过滤，输出中不再包含匹配项。

**在末尾追加一行总计**

-c 会在结果最后加一行总和，便于把多个目录的占用累加起来。

```bash
du -ch /var/log /var/cache | tail -n 1
```

输出：

```
364M    total
```

这里用 tail 只取最后一行，得到两个参数目录的合计，路径列显示为 total。不加 -c 时 du 只对单个参数给出各自的汇总，不会相加。

**按字节显示表观大小**

-b 等价于 --apparent-size --block-size=1，输出的是文件逻辑字节数，而非实际占用的磁盘块。

```bash
du -b report.txt
```

输出：

```
1048576 report.txt
```

第一列是以字节为单位的表观大小，第二列是文件名。这个数值通常与 ls -l 显示的文件大小一致，而不同于按磁盘块统计的结果。

**查看稀疏文件的表观大小与实际占用**

--apparent-size 让 du 显示表观大小，和默认结果对比可以看出稀疏文件空洞带来的差异。

```bash
du -h sparse.img
du -h --apparent-size sparse.img
```

输出：

```
4.0K    sparse.img
1.0G    sparse.img
```

默认情况下 du 报告实际占用的磁盘块只有 4.0K，而加上 --apparent-size 后显示逻辑大小 1.0G。稀疏文件并未真正写满 1G 数据，空洞不占磁盘块，这正是两种统计口径的典型差异。

**跟随符号链接统计真实内容**

-L 让 du 跟随所有符号链接，统计链接指向的实际文件或目录，而非链接本身。

```bash
du -hL /home/alice/linkdir
```

输出：

```
320M    /home/alice/linkdir
```

如果 linkdir 是指向另一处大目录的符号链接，-L 会深入目标目录统计出 320M。不加 -L 时 du 只统计这个链接条目本身，通常只有几字节。

**只跟随命令行上给出的符号链接**

-H 与 -D 等价，只跟随命令行参数中明确写出的符号链接，递归过程中遇到的其他链接仍然跳过。

```bash
du -hH /home/alice/linkdir
du -hD /home/alice/linkdir
```

输出：

```
320M    /home/alice/linkdir
320M    /home/alice/linkdir
```

两条命令输出相同，印证了 -H 与 -D 的等价关系。这种"只跟一层"的行为比 -L 更保守，可避免误将目录里大量指向外部的链接纳入统计。

**让硬链接重复计数**

-l 对硬链接重复计数，同一份数据被多个硬链接引用时会多次累加，而不加时默认只算一次。

```bash
du -hl /backup
```

输出：

```
600M    /backup
```

假设 /backup 里有两个硬链接指向同一份 300M 的数据，加 -l 后统计为 600M；默认不加 -l 则只算一次，显示 300M。是否需要重复计数取决于你更关心物理占用还是逻辑文件总量。

**显示目录内最近一次修改时间**

--time 在输出中追加一列时间，显示目录或其子目录里文件最后一次被修改的时刻，便于结合新旧判断内容。

```bash
du -h --time /var/log
```

输出：

```
268M    2026-11-22 09:41  /var/log
```

第一列是大小，中间是新加入的时间列，最后一列是路径。时间默认取目录树中最近一次修改时间，配合 --time=atime 可改为访问时间。

**只统计目录自身大小不含子目录**

-S 让每个目录的统计不包含其子目录，只反映目录直属文件的占用。

```bash
du -hS /var
```

输出：

```
8.0K    /var/www
4.0K    /var/tmp
2.1M    /var
```

加上 -S 后，/var 自身的大小只有 2.1M，不再把 /var/lib 等子目录的开销算进去。想知道"目录本身"而非"整棵子树"占用时用它。

**限制只在同一文件系统内统计**

-x 跳过位于不同文件系统上的目录，避免跨挂载点把别的磁盘也算进来。

```bash
du -hx / 2>/dev/null | sort -hr | head -n 5
```

输出：

```
2.1G    /usr
1.3G    /var
826M    /home
420M    /opt
5.2G    /
```

这里统计根文件系统时，挂载在 /mnt、/data 等其他设备上的目录被跳过，结果只反映根分区自身的占用。末尾把错误输出丢弃，可避免扫描无权限目录时刷屏。''',
  ),
  LinuxCommand(
    name: 'e2fsck',
    category: CategoryId.disk,
    function: '检查并修复 ext2/ext3/ext4 文件系统',
    basicUsage: '''```bash
e2fsck [选项] 设备
```

e2fsck 专门用于检查和修复 ext2、ext3、ext4 文件系统，也是 fsck 在处理这些类型时实际调用的程序。它依次核对超级块、inode、数据块和目录之间的一致性，发现问题时会逐项询问是否修复，这就是它的默认交互模式，管理员可以对每个问题单独决策。检查通常分为五个阶段：Pass 1 检查 inode、块和大小，Pass 2 检查目录结构，Pass 3 检查目录连接，Pass 4 检查引用计数，Pass 5 检查块组概要信息。结尾会给出已用文件数、inode 总数、非连续文件比例以及已用块数等统计。

检查必须在文件系统未挂载的状态下进行，对根文件系统一般要在单用户模式或救援环境中操作。如果文件系统看起来是干净的，e2fsck 默认会跳过完整检查，怀疑存在隐藏问题时需要加 -f 强制检查。默认交互模式之外的几种非交互方式各有用途：-p 只自动修复那些可以安全处理的问题，遇到需要人工决策的情况就打印说明并以特定退出码结束；-y 对所有问题一律回答“是”，省事但风险很高，可能在关键问题上做出错误选择；-a 与 -p 等价，仅为兼容旧用法；-n 以只读方式打开并对所有问题回答“否”，适合先评估损坏情况而不改动数据。

另外几个常用能力包括：用 -c 调用 badblocks 扫描坏块，把发现的坏块加入坏块列表以供日后避开；用 -b 在主超级块损坏时改用一个备份超级块；用 -v 输出更多细节；用 -t 显示各阶段耗时。修改文件系统前应尽量先备份重要数据，尤其是面对严重损坏时。''',
    options: '''- `-a`：与 -p 作用相同，仅为向后兼容而保留，建议优先使用 -p。

- `-b 备份超级块号`：不使用主超级块，而改用指定位置的备份超级块，通常在主超级块损坏时使用。备份超级块的位置取决于块大小、每块组块数以及是否启用 sparse_super 等特性，可用 mke2fs -n 配合相同布局参数查看。若文件系统不是以只读方式打开，检查完成后 e2fsck 会同步更新主超级块。

- `-B 块大小`：强制 e2fsck 只在指定的块大小下寻找超级块。默认它会尝试多种块大小来定位，某些情况下这种搜索会被误导，此时用 -B 明确指定；若找不到超级块则以致命错误退出。

- `-c`：调用 badblocks 对设备做只读扫描以查找坏块，找到的坏块会被加入坏块 inode，避免日后被分配给文件或目录。指定两次则改用非破坏性的读写测试，更严格但更慢。

- `-C fd`：把完成进度写到指定文件描述符，供上层程序监控。若描述符为 0，则在终端或控制台上显示进度条；描述为负时其绝对值作为描述符，且进度初始被抑制，可向进程发送 SIGUSR1 信号重新开启。

- `-d`：打印调试输出，仅在调试 e2fsck 本身时有用。

- `-D`：优化文件系统中的所有目录。支持目录索引的会重新建立索引，传统的则排序压缩。即使不加该选项，e2fsck 有时也会顺带优化少数目录；加上它会强制优化全部目录，还能检测出同名目录项等异常。实际收益通常有限，日常很少需要。

- `-E 扩展选项`：设置扩展选项，用逗号分隔。`journal_only` 表示只按需重放日志而不做进一步检查修复；`fragcheck` 在第一阶段输出文件不连续块的详细报告；`discard` 在完整检查后丢弃空闲块（对固态盘有益，默认关闭）；`nodiscard` 为默认行为；`fixes_only` 只修复损坏的元数据而不做优化；`bmap2extent` 把块映射文件转为 extent 映射文件。

- `-f`：即使文件系统看起来是干净的也强制检查。

- `-F`：开始前刷新设备的缓冲区缓存，主要用于 e2fsck 计时测试。

- `-j 外部日志路径`：指定该文件系统所用外部日志设备的位置。

- `-k`：与 -c 配合使用时保留现有的坏块列表，并把新发现的坏块追加进去。

- `-l 文件名`：从文件读取坏块列表并加入坏块列表，文件格式须与 badblocks 生成的一致，且块号基于本文件系统的块大小。通常直接用 -c 更稳妥。

- `-L 文件名`：与 -l 类似，但会先清空坏块列表再加入文件中的块号。

- `-n`：以只读方式打开文件系统，对所有问题回答“否”，可非交互使用。不能与 -p 或 -y 同时指定。

- `-p`：自动修复（预检）文件系统，自动处理所有无需人工干预即可安全修复的问题。若遇到可能需要管理员进一步处理的问题，会打印说明并以退出码 4 与原始结果按位或后的值退出。常用于系统启动脚本，不能与 -n 或 -y 同时指定。

- `-r`：不做任何事，仅为向后兼容而保留。

- `-t`：打印计时统计；指定两次则按阶段打印更详细的统计。

- `-v`：详细模式，输出更多检查信息。

- `-V`：打印版本信息并退出。

- `-y`：对所有问题一律回答“是”，使 e2fsck 可以非交互运行。不能与 -n 或 -p 同时指定。风险提示：自动回答“是”可能在关键问题上造成数据丢失，使用前务必备份。

- `-z 撤销文件`：覆盖文件系统块之前把旧内容写入撤销文件，出错时可用 e2undo 恢复。注意该文件不能用于从断电或系统崩溃中恢复。''',
    examples: '''**交互式检查文件系统**

默认就是交互模式，发现问题时逐项询问，适合管理员现场判断。执行前请卸载分区。

```bash
umount /dev/sdb1
e2fsck /dev/sdb1
```

输出（无错误时的典型结果）：

```
e2fsck 1.46.5 (30-Dec-2021)
Pass 1: Checking inodes, blocks, and sizes
Pass 2: Checking directory structure
Pass 3: Checking directory connectivity
Pass 4: Checking reference counts
Pass 5: Checking group summary information
/dev/sdb1: 12/655360 files (0.0% non-contiguous), 83456/2621440 blocks
```

逐阶段说明：Pass 1 检查每个 inode、其占用的块和文件大小是否合理；Pass 2 检查目录项的结构是否合法；Pass 3 检查目录树是否连通、有无孤立目录；Pass 4 检查 inode 的引用计数是否与实际相符；Pass 5 检查块组和 inode 的概要统计是否一致。最后一行中，12/655360 表示已用文件数与 inode 总数，0.0% non-contiguous 是非连续文件的比例，83456/2621440 是已用块数与总块数。

**发现错误时的交互提示**

当检查发现需要决策的问题时，e2fsck 会打印描述并等待输入 y（是）或 n（否）。

```bash
e2fsck /dev/sdb1
```

输出片段：

```
/dev/sdb1 contains a file system with errors, check forced.
Pass 1: Checking inodes, blocks, and sizes
Inode 45678, i_size is 123456, should be 65432.  Fix<y>? yes
Pass 2: Checking directory structure
```

逐行说明：第一行说明文件系统带有错误标记，因此强制检查；Pass 1 阶段发现 inode 45678 的记录大小异常（i_size 为 123456，应为 65432），提示 `Fix<y>?` 等待确认，这里输入了 yes 表示同意修正；随后进入 Pass 2。提示中的路径、inode 号和数值因实际情况而异，应结合数据重要性谨慎回答。

**自动修复可安全处理的问题**

-p 适合开机脚本等无人值守场景，只修复明确安全的问题，遇到复杂情况会退出并报告。

```bash
e2fsck -p /dev/sdb1
```

输出会显示各检查阶段；若有需要人工处理的问题，会打印描述并以非零退出码结束，可用 `echo \$?` 查看。

**对所有问题自动回答是**

-y 让检查全程无需人工干预，但会无条件同意所有修复建议。

```bash
e2fsck -y /dev/sdb1
```

输出中问题提示会由工具自动填 yes，检查结束后给出统计。

风险提示：这种方式可能在无法判断的问题上直接删除或改动数据，可能造成不可逆损失，务必先做好备份。

**兼容写法 -a**

-a 与 -p 等价，是旧版本遗留的写法。

```bash
e2fsck -a /dev/sdb1
```

输出与 -p 基本一致，各阶段完成后给出统计。

**以只读方式只报告问题**

-n 不修改文件系统，只报告发现的问题，适合先评估损坏程度。

```bash
e2fsck -n /dev/sdb1
```

输出会列出发现的问题与统计，但不会写入任何修复。

注意：-n 不能与 -p 或 -y 同时使用。

**强制完整检查**

文件系统若被标记为干净，默认会跳过完整检查，加 -f 才会强制执行。

```bash
e2fsck -f /dev/sdb1
```

输出会完整显示 Pass 1 到 Pass 5 各阶段，即使文件系统看起来没有问题。

**扫描坏块**

-c 调用 badblocks 做只读扫描，把坏块加入列表，避免后续使用到这些区域。

```bash
e2fsck -c /dev/sdb1
```

输出会先显示坏块扫描进度，随后是常规检查的各阶段。指定两次 -cc 则改用更严格的非破坏性读写测试，耗时更长。

**使用备份超级块**

主超级块损坏时，用 -b 指定备份超级块的位置，这里使用块号 32768 的备份。

```bash
e2fsck -b 32768 /dev/sdb1
```

输出与正常检查类似；若文件系统可写，检查完成后主超级块会被同步更新。

提示：备份超级块位置可用 `mke2fs -n /dev/sdb1` 查看，不同块大小下位置不同。

**详细输出**

-v 打印更多检查细节，便于诊断问题。

```bash
e2fsck -f -v /dev/sdb1
```

输出除常规阶段外，还会显示每个阶段处理的文件数、inode 使用明细等更细信息。

**仅重放日志**

用 -E journal_only 只按需重放日志，不做其他检查修复，适合特定恢复场景。

```bash
e2fsck -E journal_only /dev/sdb1
```

输出通常只显示日志重放相关信息，不会有完整的 Pass 1 到 Pass 5 过程。

**优化目录**

-D 强制优化所有目录并检测同名目录项异常，通常配合 -f 使用。

```bash
e2fsck -f -D /dev/sdb1
```

输出包含各检查阶段，目录优化结果一般体现在最后的统计信息中，日常使用较少。

**查看各阶段耗时**

-t 打印计时统计，重复两次则按阶段细分。

```bash
e2fsck -f -tt /dev/sdb1
```

输出在常规检查之后会附加类似 `Pass 1: ... 0.3 seconds` 的耗时信息，便于定位耗时较多的阶段。

**显示进度条**

用 -C 0 让 e2fsck 在当前终端显示进度条，适合直观观察长时间检查。

```bash
e2fsck -C 0 /dev/sdb1
```

输出中会出现随检查推进的进度条，检查结束后再显示各阶段结果与统计。''',
  ),
  LinuxCommand(
    name: 'fdisk',
    category: CategoryId.disk,
    function: '查看和编辑磁盘分区表',
    basicUsage: '''```bash
fdisk [选项] 设备
fdisk -l [设备...]
```

fdisk 是一个在终端里以对话方式工作的分区表管理工具，用来查看磁盘上已有的分区，以及新建、删除、调整分区并改变分区类型。给它一个块设备名，例如 fdisk /dev/sdb，就进入一个带提示符的交互界面；在 `Command (m for help):` 后面输入单字母命令即可操作。它支持 MBR 和 GPT 两种主流分区表，也能处理 Sun、SGI、BSD 等较少见的格式。直接加 -l 则是非交互的列出模式，把一台机器上所有磁盘的分区表打印出来后退出。

进入交互界面后，所有修改先保存在内存里，并不立即写到磁盘上，只有输入 w 才会真正写入分区表并退出；如果改错了，输入 q 直接退出就不会留下任何痕迹。典型的流程是这样展开的：先用 p 打印当前分区表了解现状，需要改布局时用 o 或 g 建立新的 MBR 或 GPT 分区表，用 n 划分分区，用 t 设置分区类型，必要时用 a 标记启动分区，最后用 p 复核一遍再输入 w 保存。这种"先预览、后提交"的机制给操作者留了反悔的余地，但 w 一旦执行就会改变磁盘的分区结构，错误的操作可能造成分区丢失，因此动手前务必确认设备名正确并备份重要数据。

MBR 与 GPT 的区别是理解 fdisk 输出和提示的关键。MBR 分区表放在磁盘第一个扇区，只能描述四个主分区；想要更多分区，得把其中一个做成扩展分区，再在里面划分逻辑分区，逻辑分区从编号 5 开始。MBR 用 32 位记录扇区号，配合 512 字节扇区最大只支持约 2TB 的磁盘。GPT 则使用 64 位逻辑块地址，配有 UUID 和校验和，分区可以带名称，工具通常允许创建多达 128 个分区，突破 2TB 限制，是现代尤其是 UEFI 系统的推荐选择；GPT 磁盘开头还保留一段保护性 MBR，防止只认 MBR 的旧工具误把整盘覆盖。交互时用 g 新建 GPT 表，用 o 新建 MBR 表。

分区的起止位置按扇区计算，fdisk 会提示 First sector 和 Last sector，默认让第一个分区从 2048 号扇区开始，也就是 1MiB 边界。这样安排是为了对齐：不少固态盘和采用 4096 字节物理扇区的"高级格式化"硬盘按 4K 页读写，分区起点若没对齐到 4K 边界，一次逻辑写入会牵动两个物理页，性能明显下降。现代的 fdisk 默认就按设备的最优 I/O 边界对齐，配合 `+大小` 的写法（如 +20G、+512M）也会按设备限制对齐，通常不必手工计算扇区号。只有当处理磁盘镜像或在非常老的内核上使用时，才需要用 -b 指定扇区大小。''',
    options: '''- `-b 扇区大小`（`--sector-size`）：指定磁盘的扇区大小，有效值为 512、1024、2048、4096 字节。主要用于操作磁盘镜像、非常旧的内核，或需要覆盖内核报告的扇区大小；自 util-linux 2.17 起它会同时改变逻辑和物理扇区大小。日常对真实磁盘操作用默认值即可。

- `-B`（`--protect-boot`）：创建新的磁盘标签时，不清空第一个扇区开头的部分，从而保留那里可能存在的引导代码。支持 GPT 和 MBR。

- `-c[=模式]`（`--compatibility[=模式]`）：设置 DOS 兼容模式，可取 dos 或 nondos，默认 nondos。注意写法必须是 `-c=dos`，不能用空格分开。创建 DOS 兼容分区时通常要配合 `-u=cylinders`，但 CHS 几何参数在现代系统上已基本废弃，一般无需关心。

- `-L[=时机]`（`--color[=时机]`）：控制输出着色，时机可为 auto、never、always，默认是 auto。

- `-l`（`--list`）：列出指定设备的分区表后退出；不指定设备时，列出 /proc/partitions 中登记的所有设备。这是最常用、也最安全的查看方式，不会修改任何东西。

- `-x`（`--list-details`）：与 -l 类似，但显示更多细节，如分区的 UUID、标签类型等信息。

- `--lock[=模式]`：对操作的设备使用独占的 BSD 锁，模式可取 yes、no、nonblock，默认 yes。默认并不加锁，但加锁可避免与 systemd-udevd 之类的工具同时访问设备产生冲突。

- `-n`（`--noauto-pt`）：遇到没有可识别分区表的空设备时，不自动创建默认分区表，而必须由用户用 o、g 等命令显式创建。

- `-o 列列表`（`--output`）：指定列出时要显示的列，可用 `--help` 查到支持的列名；写成 `+列列表` 表示在默认列的基础上追加，例如 `-o +UUID`。

- `--bytes`：以字节而不是便于阅读的单位打印 SIZE 列，便于脚本精确解析。

- `-s`（`--getsz`）：以 512 字节扇区为单位打印每个块设备的大小。此选项已废弃，官方建议改用 blockdev。

- `-t 类型`（`--type`）：只启用指定类型的磁盘标签，禁用其他类型；在空设备上自动创建标签时也以它为准。

- `-u[=单位]`（`--units[=单位]`）：列出分区表时用 sectors（扇区，默认）或 cylinders（柱面）显示大小。写法必须是 `-u=cylinders`，不能写成 `-u cylinders`。

- `-C 柱面数`（`--cylinders`）：指定磁盘的柱面数，属于传统的 CHS 几何参数，现代磁盘分区已不依赖它。

- `-H 磁头数`（`--heads`）：指定分区表使用的磁头数，合理值为 255 或 16。

- `-S 每磁道扇区数`（`--sectors`）：指定每磁道的扇区数，合理值为 63。不要对固态盘或 4K 扇区设备套用旧的 -H、-S 建议。

- `-w[=时机]`（`--wipe`）：从设备中擦除文件系统、RAID 或分区表签名以避免冲突，时机可为 auto、never、always，默认 auto，且只在交互模式下擦除；检测到签名时会先给出警告。也可用 wipefs 专门处理。

- `-W[=时机]`（`--wipe-partitions`）：擦除新建分区中的文件系统、RAID、分区表签名，时机同样为 auto、never、always，默认 auto，且只在交互模式并经确认后执行。

- `-h`（`--help`）：显示帮助信息并退出。

- `-V`（`--version`）：显示版本信息并退出。

进入交互模式后，在 `Command (m for help):` 提示符下可输入下列命令：

- `m`：打印帮助菜单，列出所有可用的交互命令，忘了字母含义时首先敲它。

- `n`：新建一个分区，即 add a new partition。随后会依次询问分区类型、分区号、起始扇区和结束扇区。

- `p`：打印当前内存中的分区表，只读、安全，写入前用它复核是最稳妥的习惯。

- `d`：删除一个分区，会要求给出分区号。注意只有执行 w 后删除才真正生效。

- `t`：改变分区的类型标识（system id），随后输入分区号和十六进制类型码。MBR 下常见码有 83（Linux）、82（swap）、8e（Linux LVM）、7（NTFS）、5（扩展分区）等。

- `l`：列出所有已知的分区类型及其代码，便于为 t 挑选正确的类型码。

- `w`：把内存中的分区表写入磁盘并退出。这是真正提交修改的一步，具有破坏性，执行前必须确认分区布局和设备名无误。

- `q`：不保存修改直接退出，用于放弃本次所有改动，是安全退出的方式。

- `a`：切换分区的活动（bootable/启动）标志，在 MBR 磁盘上标记哪个主分区可被引导。再执行一次即可取消。

- `L`：在 t 询问 "Hex code or alias (type L to list all)" 时，输入大写 L 会列出全部已知分区类型代码及对应的类型名称，也就是一张类型标签对照表；配合 t 使用可避免记错代码。

- `g`：创建一张新的空 GPT 分区表，会提示 "Created a new GPT disklabel"，适合大容量磁盘和 UEFI 系统。注意它会取代原有分区表。

- `o`：创建一张新的空 DOS/MBR 分区表，给出新的磁盘标识符，适合 legacy BIOS 或小容量磁盘。会取代原有分区表。

- `s`：在主菜单中创建一个新的空 Sun 磁盘标签（Sun disklabel）。需要说明：如果目的是"整理/排序"分区表条目，那不是 s 而是专家菜单中的 f（fix partitions order）。

- `x`：进入专家菜单，提供查看原始数据、修正分区顺序、修改磁盘 GUID 等高级功能，用 r 可返回主菜单。普通用户一般不轻易使用。

其他在主菜单中还会出现的命令有：`b`（编辑嵌套的 BSD 磁盘标签）、`c`（切换 DOS 兼容标志）、`F`（列出空闲未分区空间）、`G`（创建 SGI/IRIX 分区表）、`i`（打印指定分区信息）、`u`（切换显示/输入单位）、`v`（校验分区表）、`I`（从 sfdisk 脚本文件读入磁盘布局）、`O`（把当前磁盘布局导出为 sfdisk 脚本）。

进入 x 专家菜单后，可用命令包括：`m`/`M`（打印专家菜单帮助）、`d`（打印设备第一个扇区的原始数据）、`D`（打印磁盘标签的原始数据）、`e`（列出扩展分区）、`f`（修正分区顺序，也就是对分区表条目排序）、`i`（修改磁盘 GUID，GPT 下即 PARTUUID）、`l`（列出已知分区类型）、`r`（返回主菜单）、`w`（写入并退出）、`q`（不保存退出），以及 `b`（移动分区内数据起点）、`c`（改柱面数）、`h`（改磁头数）、`s`（改每磁道扇区数）、`g`（创建 IRIX 分区表）、`v`（校验分区表）。''',
    examples: '''**列出系统中所有磁盘的分区表**

fdisk -l 不指定设备时，会打印 /proc/partitions 中所有磁盘的分区表，这是了解机器磁盘布局的起点。

```bash
fdisk -l
```

输出（以一块 MBR 分区的 500G 磁盘为例）：

```
Disk /dev/sda: 465.8 GiB, 500107862016 bytes, 976773168 sectors
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 4096 bytes
I/O size (minimum/optimal): 4096 bytes / 4096 bytes
Disklabel type: dos
Disk identifier: 0x1a2b3c4d

Device     Boot   Start       End   Sectors   Size  Id Type
/dev/sda1  *       2048   1026047   1024000   500M   7 HPFS/NTFS/exFAT
/dev/sda2        1026048 976771071 975745024 465.4G  8e Linux LVM
```

逐字段说明：开头一行 Disk /dev/sda 给出设备名，以及总容量（465.8 GiB）、字节数（500107862016 bytes）和总扇区数（976773168）；Units 说明 1 个扇区等于 512 字节；Sector size 分别是逻辑扇区大小和物理扇区大小，这里物理扇区为 4096 字节，说明是 4K 高级格式化硬盘；I/O size 给出设备建议的最小和最优 I/O 大小；Disklabel type 为 dos 表示这是 MBR 分区表，若为 gpt 则是 GUID 分区表；Disk identifier 是 MBR 的 4 字节磁盘签名（十六进制）。

表格各列含义如下：Device 是分区设备节点；Boot 列中的星号表示该分区被标记为活动（可引导）分区，只有 MBR 才有这一列；Start 是分区起始扇区号；End 是结束扇区号；Sectors 是分区占用的扇区总数，等于 End - Start + 1；Size 是换算后便于阅读的容量（Sectors × 512 字节）；Id 是两位十六进制的 MBR 分区类型码，如 7 表示 NTFS、8e 表示 Linux LVM、83 表示 Linux、82 表示 swap、5 表示扩展分区；Type 是类型码对应的可读名称。

**列出指定磁盘的分区表**

在 -l 后接设备名，只看这一块盘，输出更聚焦，便于在操作前确认目标设备。

```bash
fdisk -l /dev/sdb
```

输出只包含 /dev/sdb 那一段，格式与上一例相同；若该盘没有可识别的分区表，会提示警告信息，此时进入交互模式后可自行用 g 或 o 建立分区表。

**以柱面为单位显示分区表**

-u 决定列出时使用的单位，配上 cylinders 可按传统的柱面显示，主要供兼容老脚本或老文档使用。注意必须用等号连接，不能写成 `-u cylinders`。

```bash
fdisk -l -u=cylinders /dev/sda
```

输出中分区表会按 Cyl-Start、Cyl-End、Cylinders 显示；现代磁盘已不按柱面边界分区，普通场景保持默认的 sectors 即可。

**查看磁盘的扇区总数**

-s 直接打印设备大小，单位是 512 字节扇区，适合脚本里快速取数值。

```bash
fdisk -s /dev/sda
```

输出：

```
976773168
```

含义是 /dev/sda 共有 976773168 个 512 字节扇区，乘以 512 即为总字节数。此选项已废弃，新脚本建议改用 blockdev --getsz。

**为 4K 扇区磁盘指定扇区大小**

操作磁盘镜像或需要覆盖内核默认值时，用 -b 指定扇区大小；下面以 4096 字节为例，强调创建分区时要保证 4K 对齐。

```bash
fdisk -b 4096 /dev/sdb
```

输出会提示 "Warning: specified sector size is different from the one reported by the kernel"，随后进入交互界面。此时新建分区应接受默认的起始扇区（一般会落在 4K 边界上）并用 `+大小` 指定容量，避免手工输入未对齐的扇区号，否则会损害 4K 高级格式化硬盘和固态盘的性能。数据无价，实际操作前请备份并确认设备名。

**使用 DOS 兼容模式和手工几何参数**

-c=dos 打开 DOS 兼容模式，-C 手工指定柱面数，二者都只服务于陈旧的 CHS 场景，现代系统几乎用不到。

```bash
fdisk -c=dos -C 1024 /dev/sdb
```

输出进入交互界面，配合 `-u=cylinders` 才会按柱面对齐分区。注意 CHS 寻址已经废弃，也不要对固态盘或 4K 扇区设备套用这类老办法，否则容易导致分区未对齐。分区操作有数据丢失风险，请确认设备名后再写入。

**在写入时擦除设备上的旧签名**

-w 让 fdisk 在创建新标签时检测并擦除文件系统、RAID 或旧分区表签名，避免这些残留信息干扰识别；always 表示无条件擦除。

```bash
fdisk -w always /dev/sdb
```

若检测到签名，会先列出并警告；确认无误后再进入交互操作。擦除签名本身不会删除分区内的数据，但会让依赖这些签名的自动挂载或阵列组装失效，操作前仍需备份并确认目标设备。

**进入交互模式**

直接跟设备名即可进入 fdisk 的对话界面，这里以一块新盘 /dev/sdb 为例。

```bash
fdisk /dev/sdb
```

输出：

```
Welcome to fdisk (util-linux 2.37.2).
Changes will remain in memory only, until you decide to write them.
Be careful before using the write command.

Device does not contain a recognized partition table.
Created a new DOS disklabel with disk identifier 0x7d4e8a2f.

Command (m for help):
```

这段欢迎信息点明了 fdisk 的核心机制：修改只留在内存里，直到用 w 写入才算数，因此写错时用 q 退出即可放弃。Device does not contain a recognized partition table 说明这是一块空盘，fdisk 自动建立了默认标签（这里是 DOS/MBR）。

**查看交互帮助菜单**

在提示符下输入 m，会列出所有交互命令及其含义，是熟悉界面的第一站。

```bash
# 在 Command (m for help): 提示符下输入
m
```

输出（util-linux 版本的典型帮助）：

```
Help:
  DOS (MBR)
   a   toggle a bootable flag
   b   edit nested BSD disklabel
   c   toggle the dos compatibility flag
  Generic
   d   delete a partition
   F   list free unpartitioned space
   l   list known partition types
   n   add a new partition
   p   print the partition table
   t   change a partition type
   v   verify the partition table
  Misc
   m   print this menu
   u   change display/entry units
   x   extra functionality (experts only)
  Script
   I   load disk layout from sfdisk script file
   O   dump disk layout to sfdisk script file
  Save & Exit
   w   write table to disk and exit
   q   quit without saving changes
  Create a new label
   g   create a new empty GPT partition table
   G   create a new empty SGI (IRIX) partition table
   o   create a new empty DOS partition table
   s   create a new empty Sun partition table
```

菜单按 DOS (MBR)、Generic（通用）、Misc（杂项）、Script（脚本）、Save & Exit（保存退出）、Create a new label（创建新标签）分组，从分类就能看出各命令的归属：d、n、p、t 是日常主力，g、o 决定分区表类型，w、q 决定去留。

**打印当前分区表**

p 把内存中的分区表显示出来，只读且安全，每次改动后都应调用它复核。

```bash
# 在 Command (m for help): 提示符下输入
p
```

输出：

```
Disk /dev/sdb: 21.5 GB, 21474836480 bytes, 41943040 sectors
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: dos
Disk identifier: 0x7d4e8a2f

Device     Boot Start      End  Sectors Size Id Type
/dev/sdb1        2048 41943039 41940992  20G 83 Linux
```

各列含义与 -l 的输出一致：Device 为分区节点，Boot 有星号表示活动分区，Start/End 为起止扇区，Sectors 为扇区数，Size 为容量，Id 为类型码，Type 为类型名。这里 /dev/sdb1 从 2048 号扇区起，类型是 83（Linux）。

**新建一张 MBR 分区表并创建主分区**

o 建立空的 DOS/MBR 表，紧接着用 n 新建分区。下面完整展示各提示的含义与应答过程，这是 fdisk 交互的核心。

```bash
# 依次在提示符下输入
o
n
p
1

+20G
p
```

交互过程与输出：

```
Command (m for help): o
Created a new DOS disklabel with disk identifier 0x9f1c2b3a.

Command (m for help): n
Partition type:
   p   primary (0 primary, 0 extended, 4 free)
   e   extended (container for logical partitions)
Select (default p): p
Partition number (1-4, default 1): 1
First sector (2048-41943039, default 2048): 
Last sector, +/-sectors or +/-size{K,M,G,T,P} (2048-41943039, default 41943039): +20G

Created a new partition 1 of type \u0027Linux\u0027 and of size 20 GiB.
```

各提示的含义：Partition type 询问是主分区（p）还是扩展分区（e），MBR 最多 4 个主分区，扩展分区是容纳逻辑分区的容器，这里选 p；Partition number 要求给出分区号，范围是 1 到 4，回车取默认值 1；First sector 是分区的起始扇区，默认 2048 已在 1MiB 边界上、满足 4K 对齐，直接回车；Last sector 是结束扇区，可填扇区号，也可用 `+大小` 指定容量，这里 +20G 表示从起始处往后划 20GiB，fdisk 会按设备 I/O 限制对齐。最后一行确认创建了类型 Linux、容量 20GiB 的分区 1。此时改动仍在内存，确认布局无误后再用 w 写入。

风险提示：一旦 w 写入，原有分区结构会被替换；本例的 o 会清空原分区表定义，操作前必须备份数据并确认设备是 /dev/sdb 而非系统盘。

**新建一张 GPT 分区表**

g 建立空的 GPT 表，适合大容量磁盘和 UEFI 启动的机器。与 MBR 不同，GPT 下用 n 新建分区时不再询问主分区/扩展分区，分区号范围扩大到 1-128。

```bash
# 在 Command (m for help): 提示符下输入
g
n
1

+512M
```

交互过程与输出：

```
Command (m for help): g
Created a new GPT disklabel (GUID: 9A8B7C6D-5E4F-3210-ABCD-1234567890AB).

Command (m for help): n
Partition number (1-128, default 1): 1
First sector (2048-41943006, default 2048): 
Last sector, +/-sectors or +/-size{K,M,G,T,P} (2048-41943006, default 41943006): +512M

Created a new partition 1 of type \u0027Linux filesystem\u0027 and of size 512 MiB.
```

注意 GPT 的 n 提示里没有 Partition type 一项，因为 GPT 没有主分区/扩展分区之分；默认类型是 Linux filesystem。整盘超过 2TB 或需要 UEFI 引导时，应优先选 GPT 而非 MBR。更换分区表类型会破坏原有分区结构，务必先备份。

**改变分区类型**

t 用来修改分区的类型标识，紧接着输入分区号；记住类型码有困难时，输入 L 可列出全部类型代码与名称。

```bash
# 在 Command (m for help): 提示符下输入
t
1
L
82
```

交互过程与输出：

```
Command (m for help): t
Selected partition 1
Hex code or alias (type L to list all): L

00 Empty            24 NEC DOS          81 Minix / old Lin  bf Solaris
01 FAT12            27 Hidden NTFS Win  82 Linux swap / So  c1 DRDOS/sec
...
83 Linux            8e Linux LVM       ef EFI (FAT-12/16/  fd Linux raid autodetect

Hex code or alias (type L to list all): 82
Changed type of partition \u0027Linux\u0027 to \u0027Linux swap / Solaris\u0027.
```

输入 L 后打印的是类型码对照表（左侧两位十六进制码，右侧类型名称），从表中查到 swap 对应 82，再输入 82 即完成修改。常见类型码：83 Linux、82 Linux swap、8e Linux LVM、7 HPFS/NTFS/exFAT、ef EFI System、fd Linux raid autodetect。改动仍需 w 才会写入。

**列出所有已知的分区类型**

l 单独使用会打印完整的类型代码表，适合在规划分区布局时查阅。

```bash
# 在 Command (m for help): 提示符下输入
l
```

输出是从 00 Empty 到 ff BBT 的代码清单，每行左侧为十六进制代码、右侧为类型名称；它与修改类型时输入 L 列出的内容相同。

**删除一个分区**

d 删除指定分区，输入分区号即可。删除只作用于内存中的布局，w 之前不会真正写盘。

```bash
# 在 Command (m for help): 提示符下输入
d
2
p
```

交互过程与输出：

```
Command (m for help): d
Partition number (1,2, default 2): 2

Partition 2 has been deleted.

Command (m for help): p
Device     Boot Start      End  Sectors Size Id Type
/dev/sdb1        2048 41943039 41940992  20G 83 Linux
```

原分区 2 已从表中消失。风险提示：删除分区定义会让其中的数据无法访问，w 写入后极难恢复；请确认分区号没有被误填。

**设置分区的启动标志**

a 切换分区的活动（bootable）标志，在 MBR 磁盘上标明由哪个主分区引导系统。

```bash
# 在 Command (m for help): 提示符下输入
a
1
p
```

交互过程与输出：

```
Command (m for help): a
Selected partition 1
The bootable flag on partition 1 is enabled now.

Command (m for help): p
Device     Boot Start      End  Sectors Size Id Type
/dev/sdb1  *    2048 41943039 41940992  20G 83 Linux
```

再次对同一分区执行 a 即可取消标志。只有 MBR 磁盘需要这一设置；UEFI 系统靠 GPT 上的 EFI System 分区引导，不依赖活动标志。

**写入分区表并退出**

w 把内存中的全部分区改动写入磁盘并退出 fdisk，是唯一让修改真正生效的命令。

```bash
# 在 Command (m for help): 提示符下输入
w
```

输出：

```
The partition table has been altered.
Calling ioctl() to re-read partition table.
Syncing disks.
```

表示分区表已写入，内核被通知重新读取分区表，并同步磁盘缓存。风险提示：这是不可逆的关键一步，执行前务必已用 p 复核布局、核对设备名并备份数据；误写系统盘可能导致系统无法启动。

**放弃修改并退出**

q 直接退出且不保存任何改动，是发现错误后安全收场的手段。

```bash
# 在 Command (m for help): 提示符下输入
q
```

没有任何写入提示，fdisk 静默退出，磁盘分区表保持进入时的原样。只要还没执行 w，前面的 n、d、t 等操作都可以用 q 一次性撤销。

**进入专家菜单查看与整理分区顺序**

x 进入专家菜单，其中 f 可修正分区表条目的顺序（即排序），r 返回主菜单，v 校验分区表。这些功能面向高级场景，普通操作用不到。

```bash
# 在 Command (m for help): 提示符下输入
x
m
f
r
v
q
```

交互过程与输出：

```
Command (m for help): x

Expert command (m for help): m
Help (expert commands):
   d   print the raw data of the first sector
   e   list extended partitions
   f   fix partitions order
   i   change disk guid
   l   list known partition types
   r   return to main menu
   v   verify the partition table
   w   write table to disk and exit
   q   quit without saving changes

Expert command (m for help): f
Nothing to do. Ordering is correct already.

Expert command (m for help): r

Command (m for help): v
Remaining 2047 sectors unused.
```

f 的输出 "Nothing to do. Ordering is correct already." 表示分区表条目本来就是有序的，无需修正；v 校验后报告尚有 2047 个扇区未被使用，这是 1MiB 对齐留下的正常空隙。专家菜单里的 w、q 同样分别代表写入退出和不保存退出，误用风险极高，操作前请充分备份并确认设备。''',
  ),
  LinuxCommand(
    name: 'fsck',
    category: CategoryId.disk,
    function: '检查并修复 Linux 文件系统',
    basicUsage: '''```bash
fsck [选项] [-t 类型] [文件系统...] [--] [文件系统专有选项]
```

fsck 是检查和修复文件系统的统一入口，它根据文件系统的类型去调用对应的专用检查程序，例如对 ext2、ext3、ext4 分区实际调用的是 e2fsck。参数可以是设备名（如 /dev/sdb1）、挂载点（如 /home），也可以是 UUID= 或 LABEL= 形式指定的文件系统。它默认会尽量并行检查位于不同物理磁盘上的文件系统以缩短总耗时；如果命令行没有给出任何文件系统也没有加 -A，它会自动读取 /etc/fstab 并按配置逐个检查。

检查最重要的前提是文件系统处于未挂载状态。在已挂载的文件系统上运行检查，尤其是在读写挂载的情况下，可能让检查器误判结构并造成数据损坏，因此通常需要先卸载目标分区；根文件系统比较特殊，一般在单用户模式、救援环境或只读挂载下检查。检查器发现问题时会逐项询问是否修复，管理员可据此做出判断；对 ext 系列而言这就是默认行为。

fsck 的返回码采用按位相加的形式：0 表示没有错误，1 表示错误已修复，2 表示应重启系统，4 表示错误未修复，8 是操作错误，16 是用法或语法错误，32 表示用户取消检查，128 是共享库错误；检查多个文件系统时返回码是按位或的结果。脚本中应检查这些位来判断结果，而不是简单判断是否为零。

有几个风险点需要牢记。加 -a 会让检查器自动修复而不询问，虽然方便，但可能在关键问题上做出错误决定，甚至删除本可挽回的数据，应谨慎使用；-t 用来明确指定文件系统类型，在类型无法从 /etc/fstab 推断时尤其有用；-A 会遍历 /etc/fstab 检查所有配置的文件系统，常用于系统启动阶段。fsck 还会把自己不认识的选项原样传给具体检查器，因此像 -f、-D、-y 这些其实是 e2fsck 的选项，使用时需确认目标类型支持。''',
    options: '''- `-A`：遍历 /etc/fstab，尝试在一次运行里检查其中配置的所有文件系统。通常用在系统初始化脚本中。根文件系统默认最先检查，之后按 fstab 第六个字段 fs_passno 的顺序进行，值为 0 的会被跳过，相同编号的会尽量并行检查。

- `-a`：自动修复文件系统且不提出任何问题。该选项使用时要非常谨慎，因为不同检查器对它的实现并不一致，某些情况下会自动执行破坏性操作。对 ext 系列，它已被映射为较安全的 -p（仅自动修复可安全处理的问题），但仍建议优先显式使用 -p。风险提示：自动修复可能删除或改动数据，重要数据应先备份。

- `-r [fd]`：交互式修复，对发现的问题逐项询问确认。这其实是 e2fsck 的默认行为，保留该选项只是为了兼容旧用法；并行运行多个 fsck 时不建议使用。若指定文件描述符 fd，统计信息会以机器可解析的格式写到该描述符。

- `-t fslist`：指定要检查的文件系统类型，多个类型用逗号分隔，可用 no 或 ! 前缀表示排除。配合 -A 时只检查类型匹配的文件系统；也可用 opts=选项 只检查在 fstab 中带指定挂载选项的文件系统。类型通常能从 fstab 推断，无法推断且这里只给一种类型时，fsck 会采用该类型，否则回退到默认的 ext2。

- `-T`：启动时不显示标题信息，让输出更简洁。

- `-N`：只显示将要执行的操作，并不真正检查，便于确认命令是否正确。

- `-V`：详细输出，打印实际执行的每一条文件系统专用命令。

- `-s`：串行执行检查操作。当需要检查多个文件系统且检查器处于交互模式时，串行可以避免多个提示混杂在一起。注意 e2fsck 默认是交互的，想让它非交互需配合 -p、-a 或 -n。

- `-C [fd]`：为支持进度条的文件系统检查器（目前主要是 ext 系列）显示完成进度条。fsck 会保证同一时刻只有一个检查器显示进度条；图形前端可指定文件描述符 fd 来接收进度信息。

- `-R`：配合 -A 使用时跳过根文件系统，适用于根文件系统已经被以读写方式挂载的情况。

- `-M`：不检查已经挂载的文件系统，并为其返回退出码 0。

- `-l`：为整块磁盘设备创建一个独占锁文件（位于 /run/fsck/ 下），避免多个 fsck 实例同时操作同一磁盘。该选项只能用于单个设备，因此与 -A 互斥；对多设备或非旋转磁盘会被忽略。

- `-P`：配合 -A 时并行检查根文件系统与其他文件系统。这并不安全，因为若根文件系统损坏，e2fsck 等可执行文件本身可能已不可用，主要提供给不愿单独划分小根分区的管理员。

- `-n`：部分检查器支持该选项，只报告发现的问题而不尝试修复。并非所有检查器都支持，行为也不完全一致。

- `-y`：部分检查器支持该选项，对所有问题自动回答“是”，即总是尝试修复检测到的问题。专家手动判断有时能做出更好决策，且并非所有检查器都实现它。

- `-?`（`--help`）：显示帮助信息并退出。

- `--version`：显示版本信息并退出。

fsck 会把不认识的选项作为文件系统专有选项传给具体检查器，下面这些是 ext 系列（e2fsck）中最常用的，是否被支持取决于所选类型：

- `-f`：强制检查，即使文件系统看起来是干净的。ext 系列默认对“干净”的文件系统会跳过完整检查，加 -f 才会强制执行。

- `-D`：优化文件系统中的所有目录，对支持目录索引的重新建立索引，对传统目录则排序压缩。通常无需使用，但也能检测出同名目录项等异常。''',
    examples: '''**交互式检查单个分区**

不带修复选项时，检查器发现问题会逐项询问，由管理员决定如何处理。执行前应确保分区已卸载。

```bash
umount /dev/sdb1
fsck /dev/sdb1
```

输出（e2fsck 的典型结果，无错误时）：

```
fsck from util-linux 2.38.1
e2fsck 1.46.5 (30-Dec-2021)
Pass 1: Checking inodes, blocks, and sizes
Pass 2: Checking directory structure
Pass 3: Checking directory connectivity
Pass 4: Checking reference counts
Pass 5: Checking group summary information
/dev/sdb1: 12/655360 files (0.0% non-contiguous), 83456/2621440 blocks
```

逐行说明：第一行是 fsck 前端的版本；随后是实际检查器 e2fsck 的版本；Pass 1 到 Pass 5 依次检查 inode/块/大小、目录结构、目录连接、引用计数、块组概要信息；最后一行给出已用文件数与 inode 总数、非连续文件比例、已用块数与总块数。

**用 -t 指定文件系统类型**

当类型无法从 /etc/fstab 推断时，用 -t 明确指出，避免检查器选错。

```bash
fsck -t ext4 /dev/sdb1
```

输出与检查单个分区类似，只是 fsck 会直接调用 ext4 对应的检查器。

**检查 /etc/fstab 中的所有文件系统**

-A 会遍历 fstab 按配置检查所有文件系统，常用于系统维护。

```bash
fsck -A
```

输出会依次显示每个被检查文件系统的检查结果，fs_passno 为 0 的文件系统会跳过。

注意：运行前最好确认各分区处于可安全检查的状态，根文件系统通常在救援环境中处理。

**检查所有文件系统但跳过根目录**

-A 配合 -R 跳过根文件系统，适合根分区已以读写方式挂载的场景。

```bash
fsck -A -R
```

输出只包含非根文件系统的检查过程。

**预演检查过程**

-N 只显示将要执行的命令，不真正检查，用于核对参数。

```bash
fsck -N /dev/sdb1
```

输出只列出将要调用的命令及参数，不出现 Pass 1 等检查阶段。

**详细输出**

-V 打印实际执行的每一条专用检查命令。

```bash
fsck -V /dev/sdb1
```

输出会在检查结果前后显示类似 `[/sbin/fsck.ext4 (1) -- /dev/sdb1] fsck.ext4 /dev/sdb1` 的命令行。

**显示检查进度条**

-C 为支持进度的检查器显示进度条，便于观察长耗时检查。

```bash
fsck -C /dev/sdb1
```

输出中会出现随检查推进的进度条；多个文件系统同时检查时同一时刻只显示一个。

**自动修复（高风险）**

-a 让检查器不再询问、自动修复所有问题。仅在确认数据可丢或已备份时使用。

```bash
fsck -a /dev/sdb1
```

输出中不会出现问题提示，检查器直接修复并在结尾汇总结果。

风险提示：自动修复可能删除或破坏本可恢复的数据，对重要数据务必先备份，并优先考虑对 ext 系列使用更温和的 -p。

**强制完整检查**

-f 让 ext 系列检查器即使认为文件系统干净也执行完整检查，常用于怀疑有隐藏问题时。

```bash
fsck -f /dev/sdb1
```

输出会完整显示 Pass 1 到 Pass 5 的所有阶段，即使文件系统标记为干净。

**优化目录结构**

-D 传给 e2fsck，强制优化所有目录并检测同名目录项异常。

```bash
fsck -D -f /dev/sdb1
```

输出会显示各检查阶段，目录优化的结果通常不单独打印，只体现在最后的文件与块统计中。

**只报告不修复**

-n 让支持的检查器以只读方式打开并只报告问题，适合先评估损坏情况。

```bash
fsck -n /dev/sdb1
```

输出会列出发现的问题但不做任何修复，结尾的统计与正常检查类似。

注意：并非所有检查器都支持 -n，且支持时行为也可能不同。

**串行检查多个文件系统**

-s 让检查按顺序进行，避免多个交互提示混杂。

```bash
fsck -s /dev/sdb1 /dev/sdc1
```

输出会先完整显示第一个设备的检查过程，再显示第二个。

**启动时风格：不显示标题**

-T 去掉开头的信息标题，让输出更干净。

```bash
fsck -T /dev/sdb1
```

输出直接从检查阶段开始，不再出现标题行。

**跳过已挂载文件系统**

-M 让 fsck 不检查已挂载的文件系统，避免误操作。

```bash
fsck -M /dev/sdb1
```

若 /dev/sdb1 已挂载，检查会被跳过并返回成功状态；若未挂载则正常检查。

提示：真正需要修复时仍应先卸载分区再检查，不要依赖该选项来处理已挂载的重要分区。''',
  ),
  LinuxCommand(
    name: 'mkfs.ext4',
    category: CategoryId.disk,
    function: '在设备上创建 ext4 文件系统',
    basicUsage: '''```bash
mkfs.ext4 [选项] 设备 [块数]
```

mkfs.ext4 专门用来在一个分区、整块磁盘或普通文件上建立 ext4 文件系统。它会写入 ext4 所需的超级块、块组描述符、inode 表、分配位图和日志等全部结构，创建完成后设备就可以挂载使用了。最简单的时候只需给出设备名，其余参数由工具根据设备容量自动推算，对绝大多数场景这样已经足够，例如 mkfs.ext4 /dev/sdb1 就把该分区做成 ext4。

它提供了非常丰富的选项来定制文件系统的布局。用 -b 可以指定块大小，-L 设置卷标，-m 调整保留给超级用户的空间比例，-O 打开或关闭具体特性，-J 配置日志的大小和位置，-i 和 -N 控制 inode 的数量。其中保留块比例默认约为 5%，目的是留出一部分空间防止碎片化，并让系统服务在普通用户把磁盘写满后仍能继续写入；特性开关用逗号分隔的特性名控制，前面加 ^ 表示关闭；块大小和 inode 比例一旦创建通常无法更改，因此需要在创建前想清楚。创建过程会打印块数、inode 数、UUID、备份超级块位置以及各写入阶段的完成情况，便于了解结果。

mkfs.ext4 是 mkfs 在选择 ext4 类型时实际调用的工具，两条途径效果相同。格式化是彻底的破坏性操作，会不可逆地清空设备上的所有数据，执行前必须确认设备名正确，尤其是不要误写系统盘。创建大文件系统时加 -v 可以看到更多细节，加 -q 则静默执行适合脚本使用。''',
    options: '''- `-b 块大小`：指定块大小，单位为字节，可取 1024 到 65536 之间 2 的幂，常见为 1024、2048、4096。省略时工具会根据文件系统容量和预期用途自动选择，通常默认是 4096。块大小影响空间利用率和性能，创建后无法更改，需谨慎选择。

- `-c`：创建前先用 badblocks 对设备做只读扫描检查坏块，发现的坏块会被记录，避免日后被分配给文件。指定两次则改用较慢但更严格的非破坏性读写测试。

- `-C 簇大小`：为启用 bigalloc 特性的文件系统指定簇大小，单位是字节，必须是块大小的 2 到 32768 倍且为 2 的幂，默认约为块大小的 16 倍。仅在启用 bigalloc 时可用。

- `-d 目录|tarball|-`：把指定目录或 tar 包的内容复制到新文件系统的根目录，特殊值 - 表示从标准输入读取 tar 包。可用来预先填充文件系统内容。

- `-D`：写入磁盘时使用直接 I/O，避免弄脏大量缓冲区缓存而影响繁忙服务器上的其他程序，代价是创建过程会明显变慢。

- `-e 错误行为`：设置内核检测到错误时的行为，可选 continue（继续执行）、remount-ro（重新挂载为只读）、panic（触发内核崩溃）。无论哪种，出错后下次启动都会触发 e2fsck 检查。

- `-E 扩展选项`：设置扩展选项，多个选项用逗号分隔，可用等号给出参数。常见的有 discard（创建时丢弃块，对固态盘和精简配置存储有益，默认开启）、nodiscard（关闭该行为）、lazy_itable_init（延迟初始化 inode 表以加快创建，默认开启）、stride 与 stripe_width（针对 RAID 布局优化元数据位置）、resize（为将来在线扩容预留描述符表空间）、offset（从设备或文件的指定偏移处开始创建）等。旧的 -R 现已被它取代。

- `-F`：强制创建文件系统，即使指定设备看起来不是块设备分区或参数看起来不合理。指定两次则表示即使文件系统看似正在使用或已挂载也照样强制创建，这是极其危险的操作，会造成严重数据损坏。

- `-g 每块组块数`：指定每个块组包含多少个块。默认值已是最优，普通用户通常无需设置， RAID 场景建议改用 -E stride，这个选项主要供开发人员使用。

- `-G 块组数量`：指定把多少个块组打包成一个更大的虚拟块组（flex_bg），必须是 2 的幂，仅在启用 flex_bg 特性时可用，可改善元数据集中度和性能。

- `-i 每inode字节数`：指定每多少字节分配一个 inode，比值越大 inode 越少。该值不应小于块大小，且创建后无法更改，扩容时会按此比例调整 inode 数量，需提前规划。

- `-I inode大小`：指定每个 inode 的字节数，必须是大于等于 128 的 2 的幂。较大的 inode 占用更多空间、减少可用容量，但支持更晚的时间戳和更多内嵌属性，创建后无法更改，默认通常为 256。

- `-j`：创建带 ext3 日志的文件系统。若未同时用 -J 指定日志参数，会根据文件系统大小自动创建合适大小的日志。ext4 默认已带日志，一般无需单独指定。

- `-J 日志选项`：定制日志，参数用逗号分隔。常用 size=大小（创建内部日志，单位为 MB，至少 1024 个块）、device=外部日志设备（使用事先建好的外部日志，需用 LABEL= 或 UUID= 指定，且须与文件系统块大小一致）、location=位置（指定日志所在块或偏移）、fast_commit_size=大小（启用 fast_commit 时的额外区域）。size 与 device 只能选其一。

- `-l 文件名`：从文件读取坏块列表，块号必须与本文件系统的块大小一致。通常直接用 -c 更简单可靠，因为它会自动把正确参数传给 badblocks。

- `-L 卷标`：设置文件系统卷标，最长 16 字节。设置后挂载时可用 LABEL=卷标 代替设备名。

- `-m 保留块百分比`：指定为超级用户保留的块比例，默认是 5%。保留空间可减少碎片，并让 root 拥有的系统服务在普通进程无法写入时仍能运行。

- `-M 最后挂载目录`：设置文件系统的最后挂载目录，供某些依据该信息判断挂载位置的工具使用。

- `-n`：不真正创建文件系统，只显示将会做什么。可用于查看备份超级块的位置，前提是传入与当初创建时一致的参数。

- `-N inode数量`：直接指定要预留的 inode 数量，覆盖根据块数和每 inode 字节数计算的默认值。适合文件数量可预见的特殊场景。

- `-o 创建者系统`：覆盖文件系统“创建操作系统”字段的默认值，通常无需修改。

- `-O [^]特性[,...]`：用给定的特性集创建文件系统，覆盖默认设置。多个特性用逗号分隔，特性名前加 ^ 表示关闭，伪特性 none 表示清空所有特性。可开启的特性如 metadata_csum、64bit、has_journal 等，取决于内核和发行版支持情况。关闭关键特性可能降低兼容性或功能，修改前需了解影响。

- `-q`：静默执行，只输出必要信息，适合在脚本中调用。

- `-S`：只重写超级块和块组描述符，不触碰 inode 表和位图。这是所有超级块及备份超级块都损坏时的最后挽救手段，风险极高，执行后应立即运行 e2fsck，且不保证能恢复任何数据，必须由有经验者在完整副本上操作。

- `-t 文件系统类型`：指定要创建的类型（ext2、ext3、ext4 等）。以 mkfs.ext4 名字运行时已隐含 ext4，通常无需再写；若用 -O 显式增删特性，最终文件系统可能不再被所选类型完全支持。

- `-T 用途类型[,...]`：指定文件系统的预期用途，以便选择最优参数，例如 floppy、small、big、huge 等，由配置定义。未指定时工具按容量自动选择。

- `-U UUID`：设置文件系统的 UUID，格式为用连字符分隔的十六进制串；也可取 clear（清空）、random（随机生成）、time（基于时间生成）。

- `-v`：详细输出模式，打印更多创建过程信息。

- `-V`：打印版本信息并退出。

- `-z 撤销文件`：在覆盖文件系统块之前，把旧内容写入撤销文件，出错时可用 e2undo 恢复。注意该文件不能用于从断电或系统崩溃中恢复。''',
    examples: '''**以默认参数格式化分区**

只给出设备名，工具自动计算块数、inode 等参数。

```bash
mkfs.ext4 /dev/sdb1
```

输出（mke2fs 的典型结果，具体数字随分区大小变化）：

```
mke2fs 1.46.5 (30-Dec-2021)
Creating filesystem with 2621440 4k blocks and 655360 inodes
Filesystem UUID: 8a3f2c1e-5b7d-4a9e-9c1a-2d3e4f5a6b7c
Superblock backups stored on blocks: 
	32768, 98304, 163840, 229376, 294912, 819200, 884736, 1605632

Allocating group tables: done                            
Writing inode tables: done                            
Creating journal (16384 blocks): done
Writing superblocks and filesystem accounting information: done 
```

逐项说明：Creating filesystem 一行给出总块数（2621440 个 4K 块约 10GB）和 inode 数（655360）；Filesystem UUID 是自动生成的唯一标识，每次都不同；Superblock backups 列出备份超级块的块号，主超级块损坏时可用来恢复；随后四行是写入各结构的进度，done 表示完成。

风险提示：此操作会清空 /dev/sdb1 上全部数据且不可恢复，务必确认设备名。

**设置卷标**

用 -L 给文件系统命名，挂载时可用 LABEL=data 代替设备名。

```bash
mkfs.ext4 -L data /dev/sdb1
```

创建过程输出与默认格式化类似，卷标可用 `blkid /dev/sdb1` 查看，结果中会出现 `LABEL="data"`。

**指定块大小**

用 -b 指定 2048 字节的块。块大小创建后不可更改，需根据文件大小分布慎重决定。

```bash
mkfs.ext4 -b 2048 /dev/sdb1
```

输出中 Creating filesystem 一行会以 2k 块显示，例如 `Creating filesystem with 5242880 2k blocks and 655360 inodes`。

**调整保留块比例**

用 -m 1 把保留给超级用户的比例从默认 5% 降到 1%，常用于容量很大的数据盘，以释放更多可用空间。

```bash
mkfs.ext4 -m 1 /dev/sdb1
```

创建过程输出不变，保留比例可用 `tune2fs -l /dev/sdb1 | grep "Reserved block count"` 查看确认。

说明：保留空间用于减少碎片并让系统服务在磁盘写满时仍可运行，比例过低可能让根用户失去应急写入余量，需权衡。

**开启或关闭文件系统特性**

-O 后面接逗号分隔的特性列表，加 ^ 表示关闭。这里关闭日志特性；也可用 -O metadata_csum,64bit 之类开启指定特性。

```bash
mkfs.ext4 -O ^has_journal /dev/sdb1
```

输出基本不变，但不会创建日志，可用 `tune2fs -l /dev/sdb1 | grep Features` 查看特性变化。

注意：关闭 has_journal 会失去日志功能，特性兼容性取决于内核版本，修改前请确认需求。

**指定 inode 数量**

用 -N 直接设定 inode 总数，适合可预见会存放大量小文件的场景。

```bash
mkfs.ext4 -N 2000000 /dev/sdb1
```

输出中 Creating filesystem 一行的 inode 数会变为接近 2000000 的值，同时每 inode 字节数随之调整。

**指定每 inode 字节数**

用 -i 让每 8192 字节分配一个 inode，inode 数量约为容量除以该值，适合以大文件为主的存储。

```bash
mkfs.ext4 -i 8192 /dev/sdb1
```

输出中 inode 数会相应减少，块数不变。

注意：该值创建后无法更改，设置过大会导致日后小文件过多时 inode 耗尽。

**定制日志大小**

用 -J size=512 创建一个 512MB 的内部日志，适合写入密集的场景。

```bash
mkfs.ext4 -J size=512 /dev/sdb1
```

输出中的 Creating journal 一行块数会明显增大，例如 `Creating journal (131072 blocks): done`。

说明：日志至少需 1024 个块，最大不超过文件系统容量的一半，且 size 与 device 只能指定其一。

**为 RAID 阵列优化布局**

用 -E 指定 stride 和 stripe_width，让元数据避开单块磁盘，提升 RAID 上的性能。这里每 stripe 4 个数据盘、块大小 4K，故 stride=8、stripe_width=32。

```bash
mkfs.ext4 -E stride=8,stripe_width=32 /dev/sdb1
```

输出与默认类似，优化信息不会直接打印，但元数据分布已按 RAID 布局调整。

**创建前检查坏块**

用 -c 在格式化前只读扫描设备，把发现的坏块加入坏块列表，避免日后使用。

```bash
mkfs.ext4 -c /dev/sdb1
```

输出会先显示扫描进度（按设备容量不同耗时差异很大），随后才是常规的文件系统创建信息。

**静默创建**

用 -q 抑制大部分输出，适合在自动化脚本中调用，只在出错时提示。

```bash
mkfs.ext4 -q /dev/sdb1
```

正常情况下几乎不输出内容，可用 `echo \$?` 确认返回码为 0 表示成功。

**预演创建过程**

用 -n 不真正写入，只显示将会创建的布局，常用来查看备份超级块位置以便日后恢复。

```bash
mkfs.ext4 -n /dev/sdb1
```

输出会列出块数、inode 数和 Superblock backups 的块号，但不会修改设备，也不会出现写入阶段的进度。

**在普通文件上创建文件系统并挂载**

先用 dd 生成一个镜像文件，再用 -F 强制在其中创建 ext4，最后挂载使用。

```bash
dd if=/dev/zero of=disk.img bs=1M count=512
mkfs.ext4 -F disk.img
mkdir -p /mnt/img && mount -o loop disk.img /mnt/img
```

创建过程输出与真实分区类似；挂载后可用 `df -h /mnt/img` 查看容量。

风险提示：-F 会无视“目标不是块设备”的提醒直接写入，请确认操作的是自己创建的镜像文件而非重要数据。

**详细输出模式**

用 -v 打印更多创建细节，便于了解布局和排查问题。

```bash
mkfs.ext4 -v /dev/sdb1
```

输出除常规信息外，还会显示块组数量、每组块数与 inode 数等更细的布局参数。''',
  ),
  LinuxCommand(
    name: 'mkfs',
    category: CategoryId.disk,
    function: '在存储设备上建立文件系统',
    basicUsage: '''```bash
mkfs [选项] [-t 类型] [文件系统选项] 设备 [大小]
```

mkfs 是建立文件系统的统一入口，它自己并不直接往磁盘上写数据，而是根据你指定的类型去调用对应的专用格式化工具来完成实际工作。你给它一个设备名，比如 /dev/sdb1，也可以是一个用来存放文件系统的普通文件，它就会把该设备格式化成可用的文件系统，之后这个设备就能被挂载并存放文件了。命令最后的可选参数 size 用来指定使用多少个块，多数情况下可以省略，让工具自动探测设备容量。

最常用的方式是配合 -t 指定文件系统类型，例如 -t ext4 表示要建立 ext4 文件系统，-t xfs 表示建立 XFS 文件系统；不指定类型时默认使用 ext2。mkfs 会把 -t 之后、设备名之前那些自己不认识的选项原样转发给真正的格式化工具，因此像设置卷标的 -L、指定块大小的 -b、强制执行的 -f 这类选项其实是具体工具支持的，能否使用以及含义如何取决于你选的文件系统类型。用 -V 可以打印出它实际调用了哪条命令，这在排查问题时很有用。

需要特别注意的是，格式化会清除设备上原有的全部数据，而且这个过程通常不可撤销，所以执行前一定要反复确认设备名没有写错，尤其不要误写到系统盘上。命令执行成功返回 0，失败返回 1。另外通用选项必须写在文件系统选项之前，这两个区域的选项不要混着放，否则可能被错误地传递或解析。''',
    options: '''- `-t 类型`（`--type 类型`）：指定要创建的文件系统类型，常见取值有 ext2、ext3、ext4、vfat、xfs、btrfs 等。不指定时默认使用 ext2。这个选项决定了 mkfs 会去调用哪个具体的格式化工具。

- `-V`：这个选项的行为取决于它出现的位置。当它是唯一参数时，表示显示版本信息并退出；当它和其他参数一起出现时，表示详细输出，会把实际执行的每一条文件系统专用命令都打印出来。重复指定两次则会抑制所有实际执行，只打印将要执行的命令，通常只用于测试。

- `-h`（`--help`）：显示帮助信息并退出。

- `--version`：显示版本信息并退出。

除了上面这些通用选项，mkfs 还会把不认识的选项作为文件系统专有选项转交给具体的格式化工具。下面这些是各种工具中最常见、最常被通过 mkfs 转发的选项，使用前请确认所选文件系统确实支持：

- `-v`：详细输出模式，让具体的格式化工具打印更多过程信息。例如 ext 系列工具会显示块数、inode 数、备份超级块位置等，便于了解创建细节。想看 mkfs 本身调用了什么则用 -V，两者不要混淆。

- `-L 卷标`：给文件系统设置卷标（标签）。卷标是一个便于识别的名字，挂载时可以用 LABEL=名字 来代替设备名，避免设备名因插拔顺序变化而错位。ext 系列卷标最长 16 字节，XFS、FAT 等文件系统对长度和字符集有各自限制。

- `-b 块大小`：指定文件系统的块大小，单位为字节，通常是 1024、2048、4096 等 2 的幂。块大小影响空间利用率和性能，创建后一般不能再改，需根据典型文件大小和存储介质慎重选择。并非所有文件系统都接受该选项。

- `-f`：强制格式化。某些工具（如 XFS 的 mkfs.xfs）在目标设备上看起来已有文件系统时会拒绝执行，加 -f 才会覆盖。这是一个破坏性开关，会无视原有数据直接写入，务必确认目标设备正确。

- 其他常见的可转发选项还包括检查坏块的 -c、静默执行的 -q、指定 inode 数量的 -N 等，具体是否支持以及写法请查阅对应文件系统的专用工具手册。''',
    examples: '''**查看 mkfs 的版本**

不带其他参数单独使用 -V（或用 --version）时，只显示版本信息并退出，不会碰任何设备。

```bash
mkfs -V
```

输出（因系统版本而异）：

```
mkfs from util-linux 2.38.1
```

**查看帮助信息**

用 -h 快速列出 mkfs 支持的通用选项。

```bash
mkfs -h
```

输出会列出 `Usage: mkfs [options] [-t type] [fs-options] device [size]`，以及 `-V, --verbose`、`-t, --type`、`-V, --version`、`-h, --help` 等选项说明。

**把分区格式化为 ext4**

这是最常见的用法，-t ext4 指定类型，后面跟目标设备。执行前请确认 /dev/sdb1 确实是准备清空的分区。

```bash
mkfs -t ext4 /dev/sdb1
```

输出（mke2fs 的典型结果，数字随分区大小变化）：

```
mke2fs 1.46.5 (30-Dec-2021)
Creating filesystem with 2621440 4k blocks and 655360 inodes
Filesystem UUID: 8a3f2c1e-5b7d-4a9e-9c1a-2d3e4f5a6b7c
Superblock backups stored on blocks: 
	32768, 98304, 163840, 229376, 294912, 819200, 884736, 1605632

Allocating group tables: done                            
Writing inode tables: done                            
Creating journal (16384 blocks): done
Writing superblocks and filesystem accounting information: done 
```

逐项说明：Creating filesystem 一行给出自动计算出的总块数（2621440 个 4K 块约 10GB）和 inode 数量；Filesystem UUID 是系统生成的唯一标识，每次格式化都不同；Superblock backups 列出备份超级块所在的块号，主超级块损坏时可凭此恢复；随后四行是写入各结构的进度，done 表示完成。

风险提示：格式化会清空 /dev/sdb1 上的全部数据且不可恢复，务必先确认设备名。

**格式化时查看实际调用的命令**

加一个 -V 会在执行前打印出 mkfs 真正调用的专用工具命令，方便确认参数是否被正确转发。

```bash
mkfs -V -t ext4 /dev/sdb1
```

输出会先打印类似 `mkfs -t ext4 /dev/sdb1` 的命令行，随后才是格式化工具的创建过程输出。

**只预演不真正执行**

连续指定两次 -V 会抑制所有实际执行，只把将要执行的命令打印出来，可用来安全检查命令写法。

```bash
mkfs -V -V -t ext4 -L data /dev/sdb1
```

输出只包含将要执行的命令行，不会真的清空设备，也不会出现创建文件系统的进度信息。

**格式化时指定卷标**

用 -L 给文件系统起一个名字，之后挂载时可以用 LABEL=data 代替设备名，避免设备名变化带来的困扰。

```bash
mkfs -t ext4 -L data /dev/sdb1
```

输出与基本格式化类似，只是创建过程信息中不会直接显示卷标，可用后面介绍的方法确认。

**指定块大小**

用 -b 把块大小设为 2048 字节。块大小创建后无法更改，需结合典型文件大小谨慎选择。

```bash
mkfs -t ext4 -b 2048 /dev/sdb1
```

输出中 Creating filesystem 一行会以 2k 块显示，例如 `Creating filesystem with 5242880 2k blocks and 655360 inodes`。

**强制格式化已有文件系统**

XFS 等工具发现设备上已有文件系统时会拒绝执行，加 -f 才会强制覆盖。

```bash
mkfs -t xfs -f /dev/sdb1
```

输出形如：

```
meta-data=/dev/sdb1              isize=512    agcount=4, agsize=655360 blks
         =                       sectsz=512   attr=2, projid32bit=1
         =                       crc=1        finobt=1, sparse=1, rmapbt=0
data     =                       bsize=4096   blocks=2621440, imaxpct=25
         =                       sunit=0      swidth=0 blks
naming   =version 2              bsize=4096   ascii-ci=0, ftype=1
log      =internal log           bsize=4096   blocks=2560, version=2
         =                       sectsz=512   sunit=0 blks, lazy-count=1
realtime =none                   extsz=4096   blocks=0, rtextents=0
```

风险提示：-f 会无条件覆盖原有数据，是最容易误删数据的选项之一，务必再次核对设备名。

**格式化为 FAT32 分区**

用 -t vfat 创建 FAT32 文件系统，-F 32 是传给 mkfs.vfat 的参数，用来明确指定 FAT 位数，常用于 U 盘和兼容性场景。

```bash
mkfs -t vfat -F 32 /dev/sdb1
```

输出会显示每扇区字节数、每簇扇区数、总扇区数、FAT 表数量等参数，最后给出文件系统类型 FAT32。

**对磁盘镜像文件创建文件系统**

mkfs 的参数也可以是一个普通文件，这常被用来制作虚拟机或容器用的磁盘镜像。

```bash
dd if=/dev/zero of=disk.img bs=1M count=1024
mkfs -t ext4 disk.img
```

第一条命令先创建一个 1GB 的空镜像文件，第二条命令在其中建立 ext4 文件系统，输出与格式化真实分区类似。

**格式化为 btrfs**

指定 -t btrfs 即可创建 btrfs 文件系统，它同样会调用对应的专用工具。

```bash
mkfs -t btrfs -L data /dev/sdb1
```

输出会以 `btrfs-progs` 开头，打印设备大小、块组、 raid 配置等信息，最后一行提示文件系统创建完成。

**格式化后用 blkid 确认结果**

格式化完成后，可以用 blkid 查看卷标、UUID 和文件系统类型，确认创建成功。

```bash
mkfs -t ext4 -L data /dev/sdb1
blkid /dev/sdb1
```

输出：

```
/dev/sdb1: LABEL="data" UUID="8a3f2c1e-5b7d-4a9e-9c1a-2d3e4f5a6b7c" TYPE="ext4"
```

其中 LABEL 是 -L 设置的卷标，UUID 是自动生成的世界唯一标识，TYPE 显示文件系统类型，三者可用来确认格式化结果符合预期。''',
  ),
  LinuxCommand(
    name: 'mount',
    category: CategoryId.disk,
    function: '把文件系统挂载到目录树中的指定挂载点',
    basicUsage: '''```bash
mount [-t 类型] [-o 选项...] 设备 挂载点
mount [-a] [-t 类型] [-o 选项...]
mount [选项] 设备 挂载点
```

mount 的作用是把一个文件系统接到当前目录树的某个目录上，这个目录称为挂载点。文件系统通常来自一块磁盘分区、一个回环文件、一个网络共享或者内存文件系统，挂载之后你从挂载点往下访问到的就是这个文件系统里的内容，而挂载点目录原有的内容在挂载期间会被暂时遮蔽。比如把第二块硬盘的分区挂到 /mnt/data，之后所有读写 /mnt/data 的操作实际上都发生在这块硬盘上。最典型的调用形式就是给出"设备"和"挂载点"两个参数，设备可以是 /dev/sdb1 这样的设备文件，也可以是 UUID 或标签，挂载点必须是一个已经存在的目录。

mount 不带任何参数运行时不会执行挂载，而是列出当前系统所有已经挂载的文件系统，这是查看挂载状态最常用的方式。系统里有一份 /etc/fstab 配置表，记录了哪些设备应该在开机时自动挂到哪里、用什么类型和选项；mount -a 会读取这份表并把其中符合条件（没有 noauto 标记）的条目全部挂载上，这通常用于开机启动脚本或修改了 fstab 之后验证配置是否正确。当前实际挂载的情况则记录在 /etc/mtab 中，在多数现代发行版里它已经是指向 /proc/mounts 的符号链接，由内核实时维护，mount 命令在挂载时也会尝试同步更新它。

mount 一般只有 root 用户（或通过 sudo）才能执行，因为往内核注册挂载属于特权操作。不过如果 fstab 里给某个条目加了 user 或 users 选项，普通用户也能挂载对应的设备。文件系统类型可以用 -t 明确指定，例如 ext4、xfs、nfs、tmpfs、iso9660；不指定时 mount 会尝试通过读取设备上的签名自动探测，多数情况下能正确识别。需要特别注意的是，卸载之后挂载点目录原本的内容才会重新出现，所以挂载点最好用一个专用空目录；另外把设备挂载到正在被使用的目录上可能造成混乱，操作前应当心里有数。''',
    options: '''- `-t 类型` / `--types 类型`：指定要挂载的文件系统类型，常见值有 ext4、xfs、btrfs、vfat、ntfs、iso9660、nfs、cifs、tmpfs 等。类型可以是逗号分隔的列表，也可以前面加 no 表示排除某类，例如 `-t no nfs` 之类写法用于 -a 时过滤。不指定或写成 auto 时由 mount 自动探测。

- `-o 选项列表` / `--options 选项列表`：指定逗号分隔的挂载选项，是 mount 最能体现灵活性的选项，具体的常用参数在下面单独列出。命令行上通过 -o 给出的选项会和 fstab 中的选项合并，出现冲突时以后出现的为准。

- `-a` / `--all`：挂载 /etc/fstab 中所有符合条件的文件系统，自动跳过带 noauto 的条目，swap 条目也会被忽略。常配合 -t 或 -O 做过滤，是开机脚本和验证 fstab 配置的标准做法。

- `-f` / `--fake`：做完除真正调用 mount 系统调用之外的所有步骤。如今主要保留用于兼容旧脚本，例如清理之前用 -n 挂载而残留在 mtab 里的记录。

- `-v` / `--verbose`：显示详细过程，把 mount 正在做什么打印出来，配合 -a 可以看到每条 fstab 记录的处理情况，排查挂载问题时很有帮助。

- `-n` / `--no-mtab`：挂载但不写入 /etc/mtab。当 /etc 位于只读文件系统上、无法更新 mtab 时需要用它；代价是 mount 输出里看不到这次挂载，卸载时可能也要用对应的 umount -n。

- `-r` / `--ro` / `--read-only`：以只读方式挂载，等价于 `-o ro`。即使底层文件系统本来可写，挂载后也无法在上面创建或修改文件，适合查看和分析数据、挂载恢复环境中的磁盘。要注意某些文件系统在日志重放等情况下仍可能写设备。

- `-w` / `--rw` / `--read-write`：以读写方式挂载，等价于 `-o rw`。显式指定它会强制禁止内核在失败时退回到只读挂载。

- `-L 标签` / `--label 标签`：挂载具有指定卷标的分区，例如 `-L DATA`。相比设备名，卷标在设备插入顺序变化时更稳定，但重名时会出错。

- `-U UUID` / `--uuid UUID`：挂载具有指定 UUID 的分区，例如 `-U 1234-abcd`。UUID 全局唯一且不受设备名变化影响，是 fstab 和脚本里最推荐的标识方式。

- `-B` / `--bind`：绑定挂载，把已有的一个目录（连同其内容）挂到另一个位置，使同一份内容在两个路径下都能访问。它不复制数据，只是多了一个访问入口。

- `-R` / `--rbind`：递归绑定挂载，在绑定目录的同时把它下面已有的所有子挂载也一起绑定过去；简单的 --bind 不会带上子挂载。

- `--bind`：与 -B 完全等价的长选项形式，功能同上，可写成 `--bind 源目录 目标目录`。

- `-M` / `--move`：把一个已经挂载的子树移动到另一个挂载点，原位置不再可见，底层文件位置不变，相当于先卸载再挂载但不会中断对文件系统的访问。

- `-m` / `--mkdir[=模式]`：当目标挂载点目录不存在时自动创建它，默认权限为 0755，等价于 `-o X-mount.mkdir`。

- `-h` / `--help`：显示帮助文本并退出。

- `-V` / `--version`：显示版本信息并退出。

-o 后面常用的挂载参数（逗号分隔）包括：

- `rw` / `ro`：读写或只读挂载。`ro` 是保护数据、防止误写的常用手段。

- `defaults`：使用一组默认值，通常等价于 `rw,suid,dev,exec,auto,nouser,async`，实际默认值依内核和文件系统而异。fstab 里常见这一项作为占位。

- `atime` / `noatime` / `relatime` / `strictatime`：控制访问时间（atime）如何更新。`noatime` 完全不更新文件的访问时间，能减少磁盘写入、提升性能，并隐含 `nodiratime`；`atime` 按内核默认更新；`relatime` 只在访问时间早于或等于修改时间/状态变更时间时才更新，兼顾性能与部分程序需求，是现代内核的常见默认；`strictatime` 则强制每次访问都更新。

- `exec` / `noexec`：是否允许执行该文件系统上的二进制程序。`noexec` 常用于挂载用户上传目录或可移动介质，阻止直接运行上面的可执行文件，是一种安全加固手段。

- `suid` / `nosuid`：执行程序时是否尊重 set-user-ID、set-group-ID 位和文件 capabilities。`nosuid` 可以阻止通过提权位获取额外权限，常和 `noexec,nodev` 一起用于不可信介质。

- `dev` / `nodev`：是否解释文件系统上的字符设备和块设备文件。`nodev` 可防止在挂载的文件系统上通过设备节点访问硬件。

- `user` / `users` / `nouser`：`user` 允许普通用户挂载该文件系统，且只有挂载者本人能卸载，隐含 `noexec,nosuid,nodev`；`users` 允许任何用户挂载和卸载，包括别的普通用户挂载的；`nouser` 是默认行为，禁止普通用户挂载。

- `_netdev`：标记该文件系统依赖网络（如 NFS、CIFS），让系统在启动顺序上等网络就绪后再挂载，避免开机时因网络未起而挂载失败。

- `auto` / `noauto`：`auto` 允许被 `mount -a` 自动挂载；`noauto` 表示只能手动显式挂载，`mount -a` 会跳过它。

- `async` / `sync`：I/O 是异步还是同步完成。`async` 是默认，写入先放内存缓存再异步落盘，性能好；`sync` 让每次 I/O 同步执行，数据更安全但可能明显变慢，并可能缩短闪存介质寿命。

- `remount`：重新挂载一个已经挂载的文件系统，用来改变挂载标志而不更换设备和挂载点，例如把读写改成只读、给 bind 挂载追加 noexec。它经常和其他选项组合，如 `-o remount,ro`。

- `bind`：等价于命令行 --bind，作为 -o 参数使用；`rbind` 对应递归绑定。

- `nofail`：当设备不存在时不报错，常用于可热插拔或可能缺失的设备，避免开机时因找不到设备而中断启动。''',
    examples: '''**挂载一个分区到指定目录**

最常见的用法，把设备 /dev/sdb1 挂到已经存在的 /mnt/data 目录，之后访问该目录就是访问分区内容。

```bash
sudo mkdir -p /mnt/data
sudo mount /dev/sdb1 /mnt/data
```

挂载成功时通常没有任何输出。可以用 df 验证是否挂载成功。

```bash
df -h /mnt/data
```

输出：

```
Filesystem      Size  Used Avail Use% Mounted on
/dev/sdb1       100G   20G   80G  20% /mnt/data
```

**指定文件系统类型挂载**

当自动探测不可靠或你明确知道类型时，用 -t 指定，这里挂载一个 FAT32 格式的 U 盘分区。

```bash
sudo mount -t vfat /dev/sdb1 /mnt/usb
```

**以只读方式挂载**

挂载一块需要保全证据或只是查看数据的磁盘，用 -r 防止任何写入。

```bash
sudo mount -r /dev/sdb1 /mnt/read-only
```

随后可以用 mount 查看该挂载点，确认 ro 标志已经生效。

```bash
mount | grep /mnt/read-only
```

输出：

```
/dev/sdb1 on /mnt/read-only type ext4 (ro,relatime)
```

**把一个已挂载的文件系统重新挂载为只读**

系统运行中想临时禁止某个挂载点写入，不必卸载，直接用 remount 改成只读。

```bash
sudo mount -o remount,ro /mnt/data
```

注意 remount 不会更换设备和挂载点，只改变挂载标志；如果上面有进程正在写入，可能失败，需要先停掉相关进程。

**重新挂载为读写**

把之前改成只读的挂载点恢复成可写，同样用 remount。

```bash
sudo mount -o remount,rw /mnt/data
```

**按卷标（LABEL）挂载**

用 -L 通过卷标指定设备，避免设备名因插拔顺序变化而改变，这里挂载卷标为 DATA 的分区。

```bash
sudo mount -L DATA /mnt/data
```

**按 UUID 挂载**

用 -U 通过全局唯一的 UUID 指定分区，是 fstab 和脚本里最稳妥的写法。

```bash
sudo mount -U 0c3a1b5e-7d2f-4a6b-9c11-8f0e2d3a4b56 /mnt/data
```

**禁用访问时间更新以提升性能**

对存放大量小文件、频繁读取的目录加 noatime，减少不必要的元数据写入。

```bash
sudo mount -o noatime /dev/sdb1 /mnt/data
```

**使用默认选项挂载**

-o defaults 采用内核默认的一组选项，是 fstab 条目里最常见的写法。

```bash
sudo mount -o defaults /dev/sdb1 /mnt/data
```

**挂载一个 ISO 镜像文件**

用 -o loop 把 ISO 文件当作回环设备挂到目录，从而像访问光盘一样读取里面的内容，同时加 ro 保持只读。

```bash
sudo mkdir -p /mnt/iso
sudo mount -o loop,ro image.iso /mnt/iso
```

**挂载一个内存文件系统 tmpfs**

tmpfs 把目录放在内存（和交换空间）中，速度极快但断电即失，常用于临时目录；用 size 限制最大占用。

```bash
sudo mount -t tmpfs -o size=512m tmpfs /mnt/ramdisk
```

**绑定挂载把一个目录映射到另一处**

绑定挂载让同一份内容在两个路径都能访问，这里把 /var/www 挂到 /srv/site，两边看到的是同一批文件。

```bash
sudo mkdir -p /srv/site
sudo mount --bind /var/www /srv/site
```

注意绑定挂载不是复制，在一处修改文件另一处立即同步变化；两个挂载点也可以分别卸载。

**递归绑定挂载整个目录树**

如果源目录下面还有别的挂载点，用 -R（rbind）会连同子挂载一起复制过去，普通 bind 不会。

```bash
sudo mount -R /mnt/data /mnt/backup-view
```

**挂载远程 NFS 共享**

挂载网络文件系统时用 -t nfs 指定类型，并给出服务器地址和导出路径。

```bash
sudo mkdir -p /mnt/nfs
sudo mount -t nfs 192.168.1.10:/export/share /mnt/nfs
```

这类依赖网络的挂载通常在 fstab 里配合 _netdev 选项使用，确保网络就绪后再挂载。

**按 /etc/fstab 挂载全部文件系统**

修改完 fstab 后，用 mount -a 验证配置是否能正确挂载所有标记为 auto 的条目，加 -v 可以看到详细过程。

```bash
sudo mount -a -v
```

**只挂载 fstab 中某一类型的文件系统**

给 -a 配合 -t 可以限定类型，例如只处理 fstab 中的 nfs 条目，便于分批排查挂载问题。

```bash
sudo mount -a -t nfs
```

**查看所有已挂载的文件系统**

直接输入 mount 不带参数，会列出当前系统的全部挂载。下面是某台机器的典型输出。

```bash
mount
```

输出：

```
/dev/sda1 on / type ext4 (rw,relatime)
proc on /proc type proc (rw,nosuid,nodev,noexec,relatime)
tmpfs on /run type tmpfs (rw,nosuid,nodev,size=805316k)
/dev/sda2 on /home type ext4 (rw,relatime)
/dev/sdb1 on /mnt/data type ext4 (rw,noatime)
```

每一行对应一个挂载，字段含义逐项说明如下。以第一行 `/dev/sda1 on / type ext4 (rw,relatime)` 为例：第一段 `/dev/sda1` 是挂载源，即提供该文件系统的设备（也可能是 UUID、标签、远程地址或 tmpfs 之类的名称）；关键字 `on` 之后的 `/` 是挂载点，也就是这个文件系统接入目录树的位置；关键字 `type` 之后的 `ext4` 是文件系统类型；最后括号里的 `rw,relatime` 是本次挂载生效的选项，这里表示可读写、按 relatime 策略更新访问时间。再如 `/dev/sdb1 on /mnt/data type ext4 (rw,noatime)` 表示 sdb1 挂到了 /mnt/data，类型 ext4，选项里带 noatime，说明禁用了访问时间更新。像 `proc on /proc type proc (...)` 这类是内核提供的虚拟文件系统，并不对应真实磁盘。''',
  ),
  LinuxCommand(
    name: 'parted',
    category: CategoryId.disk,
    function: '创建和管理磁盘的分区表与分区',
    basicUsage: '''```bash
parted [选项] [设备 [命令 [参数...]]]
```

parted 是一个功能强大的磁盘分区程序，既能查看磁盘布局，也能新建、删除、移动和调整分区，还能创建多种分区表类型。它有两种用法：一种是在命令行上一次把命令和参数写全，执行完立即返回，适合脚本和批量操作；另一种是运行时只给出设备名，例如 parted /dev/sdb，进入 `(parted)` 提示符的交互界面，逐条输入命令。命令行参数以减号开头，交互命令则不以减号开头，两者不要混淆。交互命令通常可以用不产生歧义的缩写，例如用 p 代替 print、用 u 代替 unit。

parted 和 fdisk 在"什么时候生效"这一点上有根本区别：fdisk 把改动留在内存里，直到 w 才写盘；parted 的命令在提示符下输入后会立即作用于磁盘，没有单独的保存步骤。手册明确说明这些命令会当场修改磁盘，操作系统要等 parted 退出后才完全感知到变更，而缓存又可能进一步延迟实际写入。这意味着操作 parted 时没有"反悔退出"的余地，风险比 fdisk 高得多：误删分区、错误的起止位置都可能立刻造成数据丢失。因此使用前务必备份重要数据，反复核对设备名，并尽量先用 print 看清现状再动手。

一次典型的从零分区流程是：用 parted 打开目标磁盘，先用 print 查看当前标签和分区情况，用 mklabel 选定分区表类型（如 gpt），再用 mkpart 划分分区，必要时用 name 命名、用 set 设置启动等标志，最后用 print 复核、用 quit 退出。parted 支持 gpt、msdos（即 MBR 分区表）、mac、bsd、sun 等多种标签，其中 gpt 适合大容量磁盘和 UEFI 系统，msdos 则是传统的 MBR 格式。

分区位置可以用多种单位表达，unit 命令决定默认单位。s 表示扇区，通常每扇区 512 字节，用于精确定位；B 是字节；kB 是千字节（1000 字节），KiB 是 1024 字节；MB 为 1000000 字节，MiB 为 1048576 字节；GB 为 10 的 9 次方字节，GiB 为 2 的 30 次方字节。部分单位如 kB、MB、GB 是十进制的，parted 会对这类输入做"合理范围"的调整；创建分区时推荐用 B、s 或 MiB、GiB 这类精确单位，避免边界被悄悄挪动。百分比 % 表示相对整盘的 0 到 100，cyl 是柱面，chs 是柱面/磁头/扇区寻址，这两种与老式 BIOS 几何有关，现代磁盘已很少使用。负数从磁盘末尾倒数，例如 -1s 表示最后一个扇区。''',
    options: '''- `-h`（`--help`）：显示帮助信息并退出，可快速查阅支持的命令与选项。

- `-i`（`--interactive`）：在需要时提示用户介入、逐项确认危险操作，是与 -s 相反的早期选项。它属于旧版本 parted 的参数，新版本已移除，多数场合默认就会对危险操作给出警告；阅读老教程时遇到它不必强求，但仍应把每一次分区改动都当成高风险操作对待。

- `-l`（`--list`）：列出所有块设备上的分区布局，相当于对每个设备执行 print，是查看机器磁盘全貌的常用方式。

- `-m`（`--machine`）：以便于机器解析的格式输出，适合脚本读取，字段之间用冒号分隔。

- `-j`（`--json`）：以 JSON 格式输出分区信息，同样面向程序化解析，结构比机器格式更规整。

- `-s`（`--script`）：脚本模式，parted 绝不向用户提问，所有需要确认的地方都按默认方式处理。它适合无人值守的自动化，但因为不再提示风险、也不等待确认，配上删除或重建分区的命令时极其危险，务必确认参数完全正确。

- `-f`（`--fix`）：在脚本模式下自动用 "fix" 回答异常，例如 GPT 头未覆盖整盘、备份 GPT 表需要移到磁盘末尾、分区映射缺少条目等情况。主要用于修复有问题的磁盘标签，不能替代数据备份。

- `-a 对齐方式`（`--align`）：设置新建分区的对齐方式，有效值为 none、cylinder、minimal、optimal。默认通常是 minimal；对固态盘和 4K 高级格式化硬盘，建议用 optimal，让分区起点与设备的物理擦除块、I/O 边界对齐，避免性能下降。

- `-v`（`--version`）：显示版本信息并退出。

在 `(parted)` 提示符下可输入下列交互命令：

- `print [类型]`：显示当前设备的分区表，或某个分区的详细信息。可选类型有 devices（列出块设备）、free（含空闲空间）、list、all（所有设备）。不带参数时打印当前磁盘的分区表，是最常用、最安全的查看命令。

- `mklabel 标签类型`：创建新的磁盘标签，新标签不含任何分区。支持的类型有 aix、amiga、bsd、dvh、gpt、loop、mac、msdos、pc98、sun。手册警告：这通常在技术上不直接删除数据，但会让原有分区基本不可用，需要用 rescue 尝试恢复。因此它是高风险命令，执行前必须确认设备并备份。

- `mkpart [分区类型 名称 文件系统类型] 起点 终点`：创建新分区，起点和终点是相对磁盘开头的偏移。注意它不会在新分区上创建文件系统，格式化要另外用 mkfs 等工具。文件系统类型只是用来设置分区代码、标识用途，常见有 ext2/ext3/ext4、fat16/fat32、linux-swap、ntfs、xfs、btrfs 等。配合 optimal 对齐和 MiB/GiB 这类精确单位，可得到规范的分区边界。

- `rm 编号`：删除指定编号的分区。误删后可尝试用 rescue 恢复。对 msdos 标签而言，删除逻辑分区会导致后续逻辑分区重新编号，可能要同步修改 /etc/fstab 中的设备名。此命令立即生效，风险很高。

- `resize 编号 起点 终点`：老版本 parted 中用于调整分区大小的命令，注意 2.4 版之后已被移除，新版本请用 resizepart。它只调整分区边界，不会自动调整分区内的文件系统；扩容后要另行扩展文件系统（如 resize2fs），缩小前必须先缩小文件系统，否则会损坏数据。

- `name 编号 名称`：给分区命名，仅适用于 gpt、mac、mips、pc98 等标签，例如 name 2 \u0027Data\u0027。GPT 下给分区起有意义的名字，便于识别挂载用途。

- `set 编号 标志 状态`：修改分区的标志，状态为 on 或 off。可用标志取决于标签类型，常见的有 boot、esp、msftdata、swap、raid、LVM 等；效果会显示在 print 输出的 Flags 列。例如 set 1 boot on 把 1 号分区设为可引导。

- `unit 单位`：设置 parted 显示位置与容量、以及解释不带后缀数字时使用的默认单位；可用单位见前文说明（s、B、kB、KiB、MB、MiB、GB、GiB、TB、TiB、%、cyl、chs、compact）。

- `select 设备`：选择要编辑的设备，设备可以是整块磁盘、某个分区、软件 RAID 设备、LVM 逻辑卷或磁盘镜像文件。用于在一个 parted 会话里切换操作对象。

- `quit`：退出 parted。需要注意，命令造成的变更通常输入后已立即写盘，quit 只是在此之后让内核完整感知变更，它并不提供放弃修改的机会。

- `rescue 起点 终点`：尝试恢复大致位于起点到终点之间的丢失分区，典型场景是误用 rm 删掉分区后补救。恢复的成功率不保证，越早操作、给出的范围越精确越好。

- `move 编号 起点 终点`：老版本 parted 中用于移动分区位置的命令，2.4 版之后已被移除。移动分区会改变数据所在的扇区，一旦中断或参数错误极易造成数据损坏，不要依赖旧教程里的这一命令。

- `check 编号`：老版本 parted 中用于检查分区的命令，2.4 版之后已被移除。新版本没有直接替代命令，检查文件系统应改用 fsck 系列工具。

其他新版本支持的命令还有：`resizepart 编号 终点`（调整分区结束位置，不调整文件系统）、`align-check 类型 编号`（检查分区起始位置是否满足 minimal 或 optimal 对齐）、`help [命令]`（查看帮助）、`disk_set`/`disk_toggle`（修改磁盘级标志）、`toggle`（切换分区标志）、`type 编号 id或uuid`（设置分区类型）、`version`（显示版本）。''',
    examples: '''**列出所有磁盘的分区布局**

parted -l 相当于对所有磁盘执行 print，一次性看到整台机器的分区情况。

```bash
parted -l
```

输出（以一块 GPT 磁盘为例）：

```
Model: ATA Samsung SSD 860 (scsi)
Disk /dev/sda: 500GB
Sector size (logical/physical): 512B/4096B
Partition Table: gpt
Disk Flags:

Number  Start   End     Size    File system  Name     Flags
 1      1049kB  538MB   537MB   fat32        EFI      boot, esp
 2      538MB   499GB   499GB   ext4         rootfs
```

逐字段说明：Model 是磁盘厂商和型号；Disk /dev/sda 是设备名，后面的 500GB 是磁盘总容量；Sector size 给出逻辑/物理扇区大小，这里物理扇区 4096B 表明是 4K 硬盘；Partition Table 为 gpt 表示这是 GUID 分区表；Disk Flags 显示磁盘级标志，为空时表示没有。

表格各列含义：Number 是分区编号；Start 是分区起始位置，相对磁盘开头计算，单位由当前单位决定；End 是分区结束位置；Size 是分区大小，等于 End 减 Start；Type 是分区类型（primary、extended、logical 等，本例 GPT 表中省略）；File system 是探测到的文件系统，如 fat32、ext4、linux-swap(v1)，为空表示未显示；Name 是 GPT 分区的名称；Flags 是该分区已启用的标志，如 boot、esp，可用 set 修改。

**打印指定磁盘的分区表**

把设备名和 print 一起写在命令行上，parted 打印完就退出，无需进入交互界面，适合快速查看。

```bash
parted /dev/sdb print
```

输出：

```
Model: ATA WDC WD20EZRX (scsi)
Disk /dev/sdb: 2000GB
Sector size (logical/physical): 512B/4096B
Partition Table: gpt
Disk Flags:

Number  Start   End     Size    File system  Name  Flags
```

本例表格为空，说明这是一块还没有任何分区的 GPT 磁盘。注意打印是只读操作，不会改变磁盘内容。

**以脚本模式打印**

加 -s 后 parted 不会提出任何问题，适合在脚本里调用；用于只读的 print 是安全的。

```bash
parted -s /dev/sdb print
```

输出与交互模式下的 print 相同；若换成 rm、mklabel 这类写命令，-s 会让危险操作在没有确认提示的情况下直接执行，务必确认参数无误并做好备份。

**查看空闲空间**

print free 会把尚未分区的空隙也列出来，便于决定新分区的起止位置。

```bash
parted /dev/sdb print free
```

输出：

```
Number  Start     End        Size       Type     File system  Flags
        32.3kB    1049kB     1016kB              Free Space
 1      1049kB    1074MB     1073MB     primary  ext4
        1074MB    2000GB     1999GB              Free Space
```

没有编号、Type 为 Free Space 的行表示空闲区间；规划新分区时应避开这些已被占用的范围。

**用扇区作为显示单位**

unit 改变 parted 的默认单位，下面把单位设为扇区，便于和底层扇区号精确对应。

```bash
parted /dev/sdb unit s print
```

输出中的 Start、End、Size 会以扇区为单位显示并带 s 后缀，例如 `2048s`；修改单位不会影响磁盘上的任何数据，只是改变数字的呈现方式。

**创建 GPT 分区表的完整交互过程**

下面从零开始，在空盘 /dev/sdb 上建立 GPT 分区表并创建两个分区，逐步展示每个输入与输出。

```bash
parted /dev/sdb
```

进入交互界面后依次输入：

```text
(parted) print
(parted) mklabel gpt
(parted) print
(parted) mkpart primary ext4 1MiB 20GiB
(parted) mkpart primary linux-swap 20GiB 24GiB
(parted) set 1 boot on
(parted) name 2 swap
(parted) print
(parted) quit
```

逐步说明：

第一步 print 查看现状，确认磁盘为空、没有需要保留的分区。第二步 mklabel gpt 建立 GPT 分区表，它会使原有分区基本不可用，是本流程风险最高的一步，务必已确认设备并备份。第三步 print 复核新标签已生效，此时表中还没有分区。第四步 mkpart primary ext4 1MiB 20GiB 创建第一个分区，起点 1MiB 保证 4K 对齐，终点 20GiB，文件系统类型写 ext4 只用于设置分区标识，并不会真的格式化。第五步 mkpart primary linux-swap 20GiB 24GiB 创建 4GiB 的交换分区，紧接前一个分区。第六步 set 1 boot on 给 1 号分区加上启动标志。第七步 name 2 swap 给 2 号分区命名为 swap。第八步 print 复核最终结果，第九步 quit 退出。

关键输出（最后一次 print）：

```
Model: ATA WDC WD20EZRX (scsi)
Disk /dev/sdb: 2000GB
Sector size (logical/physical): 512B/4096B
Partition Table: gpt
Disk Flags:

Number  Start   End     Size    File system     Name  Flags
 1      1049kB  21.5GB  21.5GB  ext4                  boot
 2      21.5GB  25.8GB  4295MB  linux-swap(v1)  swap
```

各字段与前例一致：Number 为分区号，Start/End/Size 为起止与容量，File system 显示探测到的类型（swap 分区显示 linux-swap(v1)），Name 为 GPT 分区名，Flags 为已设标志（1 号分区的 boot）。

风险提示：parted 的改动实时生效，没有类似 fdisk 的"保存前可放弃"机制，mklabel 与 mkpart 都会立刻写盘，操作错误将直接导致数据丢失；请确认目标设备、备份数据，并在执行前用 print 核对。

**创建 MBR（msdos）分区表**

需要传统 BIOS 引导或兼容旧系统时，用 mklabel msdos 建立 MBR 分区表。

```bash
parted /dev/sdb mklabel msdos
```

执行后没有任何输出即为成功，可用 `parted /dev/sdb print` 查看，输出中 Partition Table 会变为 msdos。风险提示：更换标签类型会破坏原有分区结构，操作前必须备份。

**创建一个主分区**

mkpart 后依次给出分区类型、文件系统类型和起止位置，下面创建一个从 1MiB 到 100GiB 的 ext4 分区。

```bash
parted /dev/sdb mkpart primary ext4 1MiB 100GiB
```

无输出即成功。用 MiB、GiB 这类二进制单位可得到精确的边界，配合 -a optimal 还能让起点对齐到设备最优边界。注意 mkpart 只建立分区，不会创建文件系统，之后还要用 mkfs.ext4 格式化。分区操作有数据丢失风险，请确认设备与范围。

**用百分比和末尾扇区指定位置**

起点和终点可用百分比表示，负数则从磁盘末尾倒数，-1s 指最后一个扇区，下面把剩余空间全部分给一个分区。

```bash
parted /dev/sdb mkpart primary ext4 100GiB -1s
```

这条命令从 100GiB 处一直分到磁盘最后一个扇区。用 -1s 能自然吃到盘尾，避免手工算终值出错。改动实时生效，操作前请备份并确认边界没有覆盖已有分区。

**删除分区**

rm 后跟分区编号，即刻删除对应分区。

```bash
parted /dev/sdb rm 2
```

无输出即成功，可用 print 确认分区已消失。风险提示：rm 立即生效且不可轻易撤销，误删后可尝试 rescue 恢复但不保证成功；对 msdos 磁盘，删除逻辑分区还会让后续分区重新编号，需检查 /etc/fstab。

**给分区命名**

name 仅对 gpt、mac 等标签有效，给分区起一个可读的名字便于识别。

```bash
parted /dev/sdb name 1 rootfs
```

无输出即成功，print 输出的 Name 列会显示 rootfs。注意 msdos 标签不支持分区名称。

**设置分区的启动标志**

set 把编号 1 的分区的 boot 标志打开，常用于引导分区。

```bash
parted /dev/sdb set 1 boot on
```

无输出即成功，print 的 Flags 列会出现 boot。对 UEFI 系统，EFI 系统分区更常用 esp 标志；把状态改为 off 即可关闭该标志。

**切换显示单位**

unit 后接单位名，改变后续显示的默认单位，下面切换成 GiB 再看一次分区表。

```bash
parted /dev/sdb unit GiB print
```

输出中的 Start、End、Size 会以 GiB 显示，例如 21.5GiB；这只影响显示与无后缀数字的解释方式，不会改动磁盘上的分区位置。

**在同一个会话中切换设备**

select 可在 parted 会话里换到另一块盘继续操作，省去反复退出的麻烦。

```bash
# 在 (parted) 提示符下输入
select /dev/sdc
print
```

输出：

```
Model: ATA ST1000DM003 (scsi)
Disk /dev/sdc: 1000GB
Sector size (logical/physical): 512B/4096B
Partition Table: msdos
Disk Flags:
```

切换后，后续命令都作用于新设备。风险提示：select 之后容易忘记当前对象是哪个盘，执行写命令前务必用 print 确认 Model 和 Disk 行。

**恢复误删的分区**

rm 删除分区后，可尝试用 rescue 给出大致范围，让 parted 找回丢失的分区。

```bash
parted /dev/sdb rescue 1MiB 100GiB
```

若找到分区，会提示类似 "Partition #1 contains a ext4 signature" 并询问是否恢复； rescued 后建议立即用 print 复核并备份。风险提示：rescue 不保证成功，且给出的范围应尽量精准，越早尝试成功率越高。

**调整分区大小**

新版本用 resizepart 调整分区的结束位置；老版本的 resize 已在 2.4 之后移除。

```bash
parted /dev/sdb resizepart 2 40GiB
```

无输出即成功，表示把 2 号分区的终点移到 40GiB。关键注意：resizepart 只改分区边界，不会动里面的文件系统；扩容后必须用 resize2fs 等工具扩展文件系统才能用上新增空间，缩小分区前必须先缩小文件系统，否则会损坏数据。风险提示：调整分区边界有数据丢失风险，操作前务必备份并确认数值。

**以最优对齐创建分区**

-a optimal 让新分区按设备的最优 I/O 边界对齐，对固态盘和 4K 硬盘尤其重要。

```bash
parted -a optimal /dev/sdb mkpart primary ext4 1MiB 50GiB
```

无输出即成功。起点用 1MiB 这类整数边界再配合 optimal 对齐，可保证分区起点落在物理块边界上。对齐不当会让一次逻辑写入牵动多个物理块，显著降低性能。分区操作有数据丢失风险，请确认设备并备份数据。

**退出 parted**

quit 让 parted 正常退出。

```bash
# 在 (parted) 提示符下输入
quit
```

无输出，直接返回 shell。务必记住：parted 的命令在输入时已写盘，quit 并不提供"放弃修改"的机会，它只是结束会话；想避免错误，只能在下命令之前谨慎核对。''',
  ),
  LinuxCommand(
    name: 'resize2fs',
    category: CategoryId.disk,
    function: '调整 ext2/ext3/ext4 文件系统的大小',
    basicUsage: '''```bash
resize2fs [选项] 设备 [大小]
```

resize2fs 用来扩大或缩小 ext2、ext3、ext4 文件系统的容量。它只负责调整文件系统本身，不会改动底层分区的大小，因此两者要配合操作：扩容时先用 fdisk 或 lvextend 把分区或逻辑卷做大，再运行 resize2fs 让文件系统占满新空间；缩小时顺序相反，要先用 resize2fs 把文件系统缩小，再用 fdisk 缩小分区，而且分区绝不能小于文件系统，否则会损坏数据。size 参数省略时表示使用整个分区的可用空间。

如果文件系统已经挂载，只要内核和文件系统支持在线扩容，resize2fs 可以直接对挂载中的 ext4 扩容，这是在不中断服务的情况下增加空间的常用做法；但缩小文件系统必须先卸载，并且存在数据丢失风险，操作前应备份重要数据并检查文件系统。size 参数不带单位时以文件系统的块大小为单位，也可带 K、M、G、T 后缀表示千字节、兆字节等，或用 s 表示 512 字节扇区。

扩容前通常建议先卸载并做一次 e2fsck 检查，确认文件系统一致后再调整，尤其是在离线场景中。想知道文件系统最多能缩到多小，可用 -P 查看估算的最小块数；-M 则会把文件系统收缩到尽可能小，只保留已存数据所需空间。调整过程会打印新块数和完成后的块数，便于确认结果。''',
    options: '''- `-f`：强制 resize2fs 继续调整操作，覆盖它通常会执行的一些安全检查。只有在确认操作安全且了解风险时才使用。

- `-F`：开始前刷新文件系统设备的缓冲区缓存。主要用于对 resize2fs 做计时测试，日常使用很少。

- `-p`：在离线且耗时较长的调整过程中，打印每个阶段的百分比进度条，方便了解执行进度；非常快的调整可能看不到进度条。

- `-M`：根据文件系统中已存放的文件，把它收缩到尽可能小。收缩前仍须卸载文件系统，并建议先做检查与备份。

- `-P`：估算若用 -M 收缩后文件系统所需的最小块数，然后退出，并不真正调整。估算值可能不完全准确，尤其是 1K 和 2K 块大小的文件系统。

- `-d 调试标志`：开启编译进程序的调试功能，调试标志为下列数值之和：2（调试块重定位）、4（调试 inode 重定位）、8（调试移动 inode 表）、16（打印计时信息）、32（调试最小尺寸计算）。

- `-b`：打开 64 位特性，按需调整块组描述符并移动相关元数据。注意 resize2fs 不能在同一操作中既调整大小又切换 64 位状态。

- `-s`：关闭 64 位特性并释放不再使用的块。与 -b 相反，同样不能与改变大小同时进行。

- `-S RAID跨距`：显式指定 RAID 跨距值。默认 resize2fs 会推断创建文件系统时设定的跨距，该选项用于覆盖推断结果。

- `-z 撤销文件`：覆盖文件系统块之前把旧内容写入撤销文件，出错时可用 e2undo 恢复。注意该文件不能用于从断电或系统崩溃中恢复。''',
    examples: '''**扩容到占满整个分区**

不指定 size 时，文件系统会扩展到所在分区的全部可用空间。这是分区已先扩容后的常见收尾步骤。

```bash
resize2fs /dev/sdb1
```

输出：

```
resize2fs 1.46.5 (30-Dec-2021)
Resizing the filesystem on /dev/sdb1 to 5242880 (4k) blocks.
The filesystem on /dev/sdb1 is now 5242880 (4k) blocks long.
```

说明：第一行是工具版本；第二行表示正在把文件系统调整为 5242880 个 4K 块，约 20GB；第三行确认调整完成，最终的块数与总容量。

**扩容到指定大小**

用 size 参数并带单位，把文件系统调整到指定容量，但不能超过分区大小。

```bash
resize2fs /dev/sdb1 20G
```

输出中会显示 `Resizing the filesystem on /dev/sdb1 to 5242880 (4k) blocks.`，随后一行确认完成。

**在线扩容已挂载的文件系统**

ext4 支持在线扩容，可先扩大底层逻辑卷，再直接对挂载点执行 resize2fs，无需卸载。

```bash
lvextend -L +10G /dev/vg0/data
resize2fs /dev/vg0/data
```

第一条命令把逻辑卷扩大 10GB，第二条让文件系统占满新增空间。输出会显示调整前后的块数。

注意：在线扩容仅支持扩大，不支持缩小，且需要内核与文件系统支持。

**卸载后离线扩容并先做检查**

离线扩容前建议先卸载并检查文件系统，确认一致后再调整。

```bash
umount /dev/sdb1
e2fsck -f /dev/sdb1
resize2fs /dev/sdb1
```

e2fsck 输出五个检查阶段，resize2fs 随后输出调整过程。先检查能提前发现并修复问题，降低调整时出错的风险。

**缩小文件系统（高风险）**

缩小必须先卸载，且建议先备份并检查数据。务必让缩后的容量大于实际数据量。

```bash
umount /dev/sdb1
e2fsck -f /dev/sdb1
resize2fs /dev/sdb1 10G
```

输出会显示新的块数，完成后再用 fdisk 缩小分区，且分区不能小于这里的文件系统。

风险提示：缩小可能造成数据丢失，操作前请备份重要文件，并确认目标容量足够容纳现有数据。

**查看最小可能尺寸**

-P 只估算用 -M 收缩后的最小块数，不修改文件系统。

```bash
resize2fs -P /dev/sdb1
```

输出：

```
resize2fs 1.46.5 (30-Dec-2021)
Minimum size of filesystem: 524288 (4k) blocks
```

说明：估算的最小尺寸约为 524288 个 4K 块，即约 2GB。该值仅为估算，对 1K、2K 块大小的文件系统可能不准。

**收缩到最小尺寸**

-M 把文件系统收缩到刚好容纳现有数据的程度，同样必须先卸载。

```bash
umount /dev/sdb1
resize2fs -M /dev/sdb1
```

输出会显示收缩后的块数，通常接近之前 -P 给出的最小值。

**显示调整进度**

-p 在离线调整时打印各阶段进度条，便于观察较耗时的操作。

```bash
resize2fs -p /dev/sdb1
```

输出中会出现随处理推进的百分比进度条，结束后显示最终块数。

**强制调整**

-f 覆盖 resize2fs 的部分安全检查，仅在确认风险可控时使用。

```bash
resize2fs -f /dev/sdb1 20G
```

输出与正常调整类似，但会跳过某些安全确认步骤。

风险提示：绕过安全检查可能在文件系统状态异常时导致损坏，使用前应确保已卸载并检查过文件系统。

**打开 64 位特性**

-b 打开 64 位支持并按需调整元数据布局，此操作不改变文件系统总大小。

```bash
resize2fs -b /dev/sdb1
```

输出会显示元数据调整的相关信息。注意不能在同一命令里既指定 size 又切换 64 位状态。

**开启调试输出**

-d 后接调试标志之和，这里 16 表示打印计时信息，便于分析调整耗时。

```bash
resize2fs -d 16 /dev/sdb1
```

输出除常规信息外，还会附带各阶段的计时数据。

**为 RAID 指定跨距**

用 -S 显式给出 RAID 跨距值，覆盖工具的自动推断，使元数据布局与阵列匹配。

```bash
resize2fs -S 8 /dev/sdb1
```

输出与常规调整类似，跨距设置不会单独打印，但会影响块分配布局。

**刷新缓冲区缓存后调整**

-F 在开始前刷新设备缓冲，主要用于计时测试场景。

```bash
resize2fs -F /dev/sdb1 20G
```

输出与正常扩容一致，适合在基准测试中减少缓存对结果的影响。

**通过撤销文件提供恢复手段**

-z 让工具在覆盖块前写入撤销文件，出现问题时可尝试用 e2undo 恢复。

```bash
resize2fs -z /root/sdb1.e2undo /dev/sdb1 20G
```

输出与正常调整一致，同时会在指定路径生成撤销文件。注意它无法应对断电或系统崩溃，重要数据仍应另行备份。''',
  ),
  LinuxCommand(
    name: 'swapoff',
    category: CategoryId.disk,
    function: '关闭已启用的交换分区或交换文件',
    basicUsage: '''```bash
swapoff [选项] 交换设备...
swapoff -a
```

swapoff 的作用和 swapon 相反：它停止使用指定的交换空间，把还放在上面的交换页换回到物理内存中，然后让这块设备或文件不再参与交换。关闭交换空间通常发生在你想移除这块设备、删除交换文件、调整分区大小，或者不再需要它的时候。最常见的形式是直接给出设备或文件路径，例如 `swapoff /dev/sdb2` 或 `swapoff /swapfile`；也可以用 -L 标签或 -U UUID 指定设备。

有一个重要的前提：swapoff 必须把交换空间里的数据搬回内存，所以系统的可用物理内存要足够容纳这些数据。如果内存已经很紧张、又恰好有大量内容被换出，关闭就可能因为内存不足而失败，这时需要先释放一些内存、增加别的交换空间，或者稍后重试。关闭成功之后，这块交换空间就可以安全地进行后续操作，比如从 /etc/fstab 中移除对应条目、删除交换文件，或者对分区重新格式化。如果希望所有交换空间一次性全部关闭，用 -a；它会从 /proc/swaps 和 /etc/fstab 中找出所有已知的交换设备并逐一关闭。

要注意的是，如果 /etc/fstab 里还保留着某个交换条目，下次重启时它又会被 swapon -a 自动启用，所以想永久移除交换空间，除了执行 swapoff，还应当同步修改 fstab 删除相应行。另外关闭全部交换空间会让系统暂时完全没有后备内存，内存较小的机器在运行大量程序时这样做有一定风险，操作前最好心里有数。''',
    options: '''- `-a` / `--all`：关闭所有已知的交换设备和文件，信息来源是 /proc/swaps 或 /etc/fstab。执行后系统的交换空间被全部停用，可通过 swapon -s 或 /proc/swaps 验证。其退出状态有 0（全部成功）、32（全部失败）、64（部分成功）等。

- `-v` / `--verbose`：详细模式，打印 swapoff 正在执行的操作，便于确认关闭了哪些设备以及是否遇到错误。

- `-e` / `--ifexists`：静默跳过不存在的交换设备，避免因为某个设备已经消失而报错，适合在脚本里做幂等的清理。

- `-h` / `--help`：显示帮助文本并退出。

- `-V` / `--version`：显示版本信息并退出。''',
    examples: '''**关闭一个交换分区**

把 /dev/sdb2 这块交换分区停用，上面的数据会被换回内存，之后该分区不再参与交换。

```bash
sudo swapoff /dev/sdb2
```

关闭成功通常没有输出，可以用 swapon -s 确认它已从列表中消失。

**关闭一个交换文件**

停用 /swapfile 这个交换文件，用法和关闭分区完全一样。

```bash
sudo swapoff /swapfile
```

**关闭所有交换空间**

-a 会关闭系统里所有已知的交换设备和文件，执行前确认内存容量足够承接换回的数据。

```bash
sudo swapoff -a
```

关闭后可以用 free -h 查看，Swap 一栏应当显示为 0。

```bash
free -h
```

输出示例：

```
              total        used        free      shared  buff/cache   available
Mem:           7.7G        2.1G        3.2G        200M        2.4G        5.0G
Swap:            0B          0B          0B
```

其中 Swap 行的 total 为 0 表示当前没有任何交换空间在生效。

**详细模式关闭交换空间**

加 -v 查看 swapoff 的具体操作，便于确认关闭过程是否正常。

```bash
sudo swapoff -v /dev/sdb2
```

输出示例：

```
swapoff /dev/sdb2
```

**按标签关闭交换分区**

用 -L 通过卷标指定要关闭的交换分区，和 swapon -L 对应。

```bash
sudo swapoff -L SWAP
```

**按 UUID 关闭交换分区**

用 -U 通过 UUID 指定交换分区，标识稳定、不受设备名变化影响。

```bash
sudo swapoff -U 3f4c2a90-1b7e-4d8a-9f21-0c6b5a4d3e2f
```

**忽略不存在的设备**

批量清理时用 -e 静默跳过已经不存在的设备，避免个别设备缺失导致整条命令报错。

```bash
sudo swapoff -e -a
```

**关闭后从 fstab 中移除条目以永久停用**

仅仅执行 swapoff 只在本次运行有效，重启后 fstab 里的条目又会被启用。要永久移除交换空间，需编辑 /etc/fstab 删掉对应行，例如下面这行。

```bash
sudo nano /etc/fstab
```

要删除的条目示例：

```
/dev/sdb2  none  swap  sw  0  0
```

删除并保存后，本次运行的 swapoff 与下次重启后的行为就一致了。

**关闭后删除交换文件**

停用交换文件后，如果确认不再需要，就可以安全地把它删除以释放磁盘空间。

```bash
sudo swapoff /swapfile
sudo rm /swapfile
```

务必先 swapoff 再删除，直接删除正在使用的交换文件会造成不可预期的错误。

**确认交换空间已关闭**

关闭后用 swapon -s 查看，输出里只应剩下表头或仍在使用的其他交换区。

```bash
sudo swapoff /dev/sdb2
swapon -s
```

输出示例：

```
Filename                Type        Size    Used    Priority
/swapfile               file        1048572 0       100
```

可以看到 /dev/sdb2 已经不在列表里，而 /swapfile 仍在正常使用。

**临时关闭再重新启用全部交换空间**

有时为了调整配置，会先全部关闭再全部启用，相当于让交换空间重新按 fstab 初始化一遍。

```bash
sudo swapoff -a
sudo swapon -a
```

注意这两步之间系统暂时没有交换空间，内存紧张的机器不宜长时间停留在这个状态。

**内存不足导致关闭失败时先补充交换空间**

swapoff 需要把数据换回内存，如果可用内存不足会失败并提示没有足够空间。此时可以先临时启用一块新的交换空间，再关闭原来那块。

```bash
sudo swapon /dev/sdc2
sudo swapoff /dev/sdb2
```

这样数据中转到新交换区，避免因为内存耗尽而关闭失败。

**关闭指定交换区前先查看当前状态**

操作前先用 swapon --show 看清有哪些交换区在用，避免误关仍需要的那块。

```bash
swapon --show
```

输出示例：

```
NAME      TYPE      SIZE  USED PRIO
/dev/sdb2 partition 2.0G  512M -2
/swapfile file      1.0G  0B   100
```

这里能看出 /dev/sdb2 已使用 512M，关闭它需要内存能容纳这部分数据，而 /swapfile 尚未使用。

**KiB 交换单位下估算内存是否够用**

关闭前用 free 观察 available 一列，粗略判断可用内存是否大于待关闭交换区的 USED 值，降低失败风险。

```bash
free -m
```

输出示例：

```
              total        used        free      shared  buff/cache   available
Mem:           7980        2100        3200         200        2400        5100
Swap:          3072         512        2560
```

若待关闭交换区已用约 512M 而 available 有数 GB，通常可以安全关闭。

**关闭交换空间后检查内核视图**

/proc/swaps 是内核维护的交换空间实时视图，关闭后查看它可得到最直接的确认。

```bash
sudo swapoff /swapfile
cat /proc/swaps
```

输出示例：

```
Filename                Type        Size    Used    Priority
```

只剩表头说明当前已没有任何交换空间在生效，与该文件的信任来源一致。''',
  ),
  LinuxCommand(
    name: 'swapon',
    category: CategoryId.disk,
    function: '启用交换分区或交换文件供内核进行分页和交换',
    basicUsage: '''```bash
swapon [选项] 交换设备...
swapon -a
swapon -s
```

swapon 的作用是告诉内核从现在开始可以使用指定的交换空间，交换空间一般是一块专门划分的交换分区，也可以是一个普通文件。当物理内存不够用时，内核会把暂时不用的内存页换出到交换空间，腾出内存给当前更需要的任务，所以启用交换空间相当于给系统增加了一块速度较慢的"后备内存"。要被 swapon 启用的交换区必须事先用 mkswap 初始化好，写有合法的交换签名。最常见的调用形式是直接给出设备或文件路径，例如 `swapon /dev/sdb2` 或 `swapon /swapfile`；也可以用 -L 标签或 -U UUID 来指定设备，避免设备名变化带来的问题。

在正常的系统启动流程里，swapon 通常由启动脚本自动调用，把配置好的所有交换空间一次性启用，这样多个交换设备可以同时工作，内核在它们之间交错分配交换请求，提升整体吞吐。这个"全部启用"的动作就是 `swapon -a`，它读取 /etc/fstab 里所有类型为 swap 的条目（带 noauto 的除外），已经在用的会被静默跳过，所以重复执行是安全的。想查看当前哪些交换空间正在工作以及各自的使用情况，用 `swapon -s`（等价于查看 /proc/swaps）或功能更强的 `--show`。

交换空间有优先级的概念，可以用 -p 设定一个 0 到 32767 的数值，数值越大越优先被内核使用。在不指定优先级时，内核会分配负数优先级，并且每多一个未指定的交换区就减一（从 -2 开始），因此显式设置正优先级能让像 SSD 这样更快的交换设备优先被使用。创建交换文件时要避免使用带空洞的文件（例如 cp、truncate 生成的），内核的交换实现要求能直接写文件，最稳妥的做法是用 dd 从 /dev/zero 生成；在 Btrfs 上还需文件带 nocow 属性，且 XFS 从 Linux 4.18 起才支持预分配的交换文件。''',
    options: '''- `-a` / `--all`：启用 /etc/fstab 中所有标记为 swap 的设备，跳过带 noauto 的条目；已经作为交换使用的设备会被静默跳过。这是启动脚本里自动启用全部交换空间的标准做法。

- `-s` / `--summary`：按设备显示交换使用摘要，效果等同于 `cat /proc/swaps`。这个输出格式已被标记为弃用，更推荐使用可定制列的 --show。

- `-p 优先级` / `--priority 优先级`：指定交换设备的优先级，取值 0 到 32767，数值越大优先级越高，内核会优先使用高优先级交换区。要配合 swapon -a 使用，应在 /etc/fstab 的选项栏写 `pri=数值`。不指定时内核默认使用负数优先级。

- `-f` / `--fixpgsz`：当交换空间使用的页面大小和当前运行内核不一致时，重新执行 mkswap 初始化它。mkswap 会初始化整个设备且不检查坏块，用之前要确认设备上的数据可以丢弃。

- `-d [策略]` / `--discard[=策略]`：在交换设备支持 discard/TRIM 时启用丢弃操作，可能提升固态硬盘性能但未必总是有效。可选策略 `once` 表示在 swapon 时对整块交换区做一次性丢弃，`pages` 表示异步丢弃已释放的交换页；不带参数则两种都启用。fstab 里也可用 discard、discard=once、discard=pages。

- `-e` / `--ifexists`：静默跳过不存在的设备，避免因为某个设备暂时缺失导致整批启用失败。fstab 里的 nofail 选项能起到类似作用。

- `-L 标签` / `--label 标签`：通过卷标指定要启用的交换分区，例如 `-L SWAP`；需要能访问 /proc/partitions。

- `-U UUID` / `--uuid UUID`：通过 UUID 指定要启用的交换分区，标识稳定、不受设备名变化影响。

- `-o 选项` / `--options 选项`：用 fstab 兼容的逗号分隔字符串指定交换选项，例如 `-o pri=1,discard=pages,nofail`。这个字符串最后被解析，会覆盖命令行上其他选项。

- `-v` / `--verbose`：详细模式，打印 swapon 正在执行的操作。

- `-T 路径` / `--fstab 路径`：指定替代的 fstab 文件，主要为兼容 mount 命令，常用于 initramfs 或 chroot 环境；路径若为目录，会按 strverscmp 排序读取其中的 .fstab 文件。

- `--show[=列...]`：以可自定义列的表格显示交换区信息，可用列参见 --help 输出，功能比 -s 更强且是推荐用法。

- `--output-all`：输出所有可用的列，配合 --show 使用。

- `--noheadings`：使用 --show 时不打印表头。

- `--raw`：使用 --show 时不对齐列、以原始形式输出，便于脚本处理。

- `--bytes`：在 --show 输出中以字节为单位显示交换空间大小，而不是易读单位。

- `--annotate[=时机]`：给每列表头加注释（支持提示框的终端可显示为工具提示），时机可取 always、never、auto，省略时默认 auto（仅在输出到终端时显示）。

- `-h` / `--help`：显示帮助文本并退出。

- `-V` / `--version`：显示版本信息并退出。''',
    examples: '''**启用一个交换分区**

先用 mkswap 初始化分区，再用 swapon 启用它，之后内核就可以使用这块交换空间。

```bash
sudo mkswap /dev/sdb2
sudo swapon /dev/sdb2
```

mkswap 会输出交换空间的 UUID，swapon 启用成功通常没有输出。

**启用一个交换文件**

对一个已经用 dd 和 mkswap 准备好的交换文件执行 swapon，用法和分区完全一样。

```bash
sudo swapon /swapfile
```

**启用 /etc/fstab 中配置的全部交换空间**

-a 会读取 fstab 里所有类型为 swap 的条目并逐一启用，已在用的会被跳过，重复执行无副作用。下面是 fstab 中典型的交换条目写法。

```bash
sudo swapon -a
```

对应的 /etc/fstab 条目示例：

```
UUID=xxxx  none  swap  sw  0  0
/dev/sdb2  none  swap  pri=100,discard  0  0
```

其中第一列是交换源（设备路径、UUID 或标签），第二列按惯例写 none，第三列必须是 swap，第四列是选项（sw 或 defaults，也可带 pri、discard、nofail、noauto），第五、六列交换空间不用，按惯例保留 0 0。

**查看交换空间使用摘要**

-s（等价于 cat /proc/swaps）列出当前所有启用的交换区及其使用情况，下面是某台机器的典型输出。

```bash
swapon -s
```

输出：

```
Filename                Type        Size    Used    Priority
/dev/sdb2               partition   2097148 0       -2
/swapfile               file        1048572 131072  100
```

各列含义逐项说明：Filename 是交换空间的来源，可以是设备路径（如 /dev/sdb2）或文件路径（如 /swapfile）；Type 是类型，partition 表示这是一块交换分区，file 表示这是一个交换文件；Size 是该交换区的总大小，单位为 KB；Used 是当前已使用的大小，同样以 KB 计；Priority 是优先级，数值越大越优先被内核使用，这里 /dev/sdb2 为 -2（系统自动分配的负数默认值），而 /swapfile 被显式设为 100，因此内核会优先把交换页放到 /swapfile 上。第一行是表头，swapon -s 输出的就是 /proc/swaps 的内容。

**用 --show 显示可定制的交换区表格**

--show 是新一代的输出方式，可以指定想要的列，比 -s 更灵活，也是官方推荐的用法。

```bash
swapon --show=NAME,TYPE,SIZE,USED,PRIO
```

输出：

```
NAME      TYPE      SIZE  USED PRIO
/dev/sdb2 partition 2.0G  0B   -2
/swapfile file      1.0G  128M 100
```

**以字节为单位且无表头输出**

组合 --bytes 与 --noheadings，得到便于脚本解析的原始数据。

```bash
swapon --show=NAME,SIZE,USED --bytes --noheadings
```

**指定交换优先级**

用 -p 给更快的 SSD 交换设备设置较高优先级，让内核优先使用它；数值范围 0 到 32767。

```bash
sudo swapon -p 100 /dev/nvme0n1p3
```

若希望通过 swapon -a 生效，应改在 /etc/fstab 对应行写 `pri=100`。

**按标签启用交换分区**

用 -L 通过卷标指定交换分区，这里启用标签为 SWAP 的设备。

```bash
sudo swapon -L SWAP
```

**按 UUID 启用交换分区**

用 -U 通过 UUID 指定，避免设备名随插拔顺序变化，标识最稳定。

```bash
sudo swapon -U 3f4c2a90-1b7e-4d8a-9f21-0c6b5a4d3e2f
```

**忽略不存在的设备**

批量启用时用 -e 静默跳过不存在的设备，避免个别设备缺失导致整条命令报错中断。

```bash
sudo swapon -e -a
```

**启用 discard/TRIM 支持**

对固态硬盘上的交换分区启用 discard=pages，让释放的交换页被异步丢弃，可能改善性能与磨损表现。

```bash
sudo swapon -d pages /dev/nvme0n1p3
```

**用 fstab 兼容字符串指定多个选项**

-o 可以用一个逗号分隔字符串同时指定优先级、discard 和 nofail，它最后解析并覆盖其他命令行选项。

```bash
sudo swapon -o pri=50,discard=pages,nofail /dev/sdb2
```

**页面大小不匹配时重新初始化**

当交换区是用不同页面大小的内核创建的，加上 -f 让 swapon 自动重跑 mkswap 重新初始化；注意这会清空该设备内容。

```bash
sudo swapon -f /dev/sdb2
```

**从头创建并启用一个交换文件**

这是一套完整流程：用 dd 从 /dev/zero 生成一个 1G 的文件（避免空洞），限制权限，mkswap 初始化，最后 swapon 启用。

```bash
sudo dd if=/dev/zero of=/swapfile bs=1M count=1024 status=progress
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
```

权限设为 600 很重要，否则其他用户可读到换出的内存内容，造成信息泄露。

**详细模式启用交换空间**

加 -v 查看 swapon 的具体操作，便于确认启用了哪些设备、应用了哪些选项。

```bash
sudo swapon -v -a
```''',
  ),
  LinuxCommand(
    name: 'sync',
    category: CategoryId.disk,
    function: '把内存中缓存的数据强制写回持久存储设备',
    basicUsage: '''```bash
sync [选项] [文件...]
```

sync 做的事情是把内存里还没写到磁盘上的数据强制刷下去。为了提升性能，内核在读写文件时并不会每次都直接操作磁盘，而是把数据暂存在内存的页缓存和缓冲区里：写操作先改内存中的副本，标记为"脏页"，再由内核的回写线程在合适的时候异步写回磁盘。这样速度快，但代价是数据在一段时间内只存在于内存中，一旦系统突然断电、内核崩溃或机器被强制重启，这些还没落盘的脏页就会丢失，严重时甚至导致文件系统损坏。sync 正是用来消除这个风险的，它请求内核把所有脏数据和相关的元数据（如修改过的超级块、inode、延迟的读写）写入存储设备，并等待写操作完成。

不带任何参数直接运行 sync 时，它调用内核的 sync() 系统调用，作用是刷新系统上所有文件系统的缓存，这也是它最经典、最常用的形态。在关机或重启前执行一次 sync，可以确保之前的所有写入都已落盘，这也是 Unix 传统里关机前"sync 三次"说法的由来。在拷贝大文件到 U 盘、移动硬盘之后，卸载设备或拔出之前先执行 sync，能保证数据真正写进设备而不是还留在内存缓存里。数据库、日志系统等对数据落盘有严格要求的程序，也会在关键节点主动发起同步，确保断电后数据不丢。

当命令行上给出一个或多个文件时，sync 的行为会变得更精细：它不再同步整个系统，而是默认对这些文件逐个调用 fsync() 系统调用，只把指定文件的数据和元数据刷到磁盘。这时可以用 -d 改用 fdatasync()，只同步文件数据以及维持文件系统一致性所必需的元数据，跳过那些不影响一致性的元数据更新；也可以用 -f 改用 syncfs()，同步包含这些文件的整个文件系统。理解这几者的区别很重要：无参数的 sync 覆盖面最大（整个系统），带文件名时默认只同步那些文件（fsync），而 -f 同步的是文件所在的整个文件系统。

需要清醒认识 sync 的能力边界。现代内核中后台回写线程本来就会定期把脏页写回，sync 的作用是"督促并等待"这一过程尽快完成；sync 返回后，数据通常已经提交到存储设备。但磁盘、固态硬盘或 RAID 卡自身往往还有一层硬件缓存，数据真正稳定地落在盘片上可能还差最后一步，只有硬件支持并正确执行了缓存刷新（_flush_cache）才能保证绝对安全。因此对于极其重要的数据，除了 sync 之外还应依赖文件系统的正确挂载选项、硬件的掉电保护，或在必要时使用 hdparm -F 刷新硬盘缓存，不能把 sync 当成万能的保险。''',
    options: '''- `-d` / `--data`：只同步文件的数据，不同步那些非必需的元数据。它对应 fdatasync() 系统调用，在指定了文件参数时才可用。相比默认的 fsync()，它能减少一些不必要的元数据写回，适合只关心数据本身、希望减少写入量的场景。

- `-f` / `--file-system`：同步包含指定文件的整个文件系统，对应 syncfs() 系统调用，在指定了文件参数时才可用。注意简单记住"-f 就是更细粒度地同步单个文件"是不准确的——带文件参数时默认调用的 fsync() 才是同步单个文件，-f 实际上把范围扩大到了文件所在的整个文件系统。如果传入的是设备节点如 /dev/sda，它会同步该设备所包含的文件系统而不是设备本身。

- `--help`：显示帮助文本并退出。

- `--version`：显示版本信息并退出。''',
    examples: '''**同步整个系统的所有文件系统**

最经典的用法，不带任何参数直接运行 sync，把所有内存中的脏页刷到磁盘。

```bash
sync
```

该命令通常没有任何输出，成功时静默返回。

**关机或重启前同步数据**

在执行关机或重启命令前先 sync，确保之前的写入全部落盘，这是使用 sync 最传统的场景。

```bash
sync
sudo shutdown -h now
```

现代发行版的关机流程本身已经会做同步，但手动先执行一次仍是老练的习惯，尤其在操作可移动介质或特殊设备后。

**拷贝大文件到 U 盘后立即同步**

把大文件复制到 U 盘后，介质的写入往往还留在内存缓存里，先 sync 再卸载或拔出可避免数据丢失。

```bash
cp bigfile.iso /media/usb/
sync
sudo umount /media/usb
```

sync 会等待数据真正写入 U 盘，之后 umount 才安全。

**同步指定的单个文件**

当给出文件名时，sync 默认只对该文件调用 fsync()，把它的变化刷到磁盘而不影响整个系统。

```bash
sync important.txt
```

**一次同步多个文件**

可以给出多个文件路径，sync 会逐个对它们执行同步，适合只需要落盘少数关键文件的场景。

```bash
sync /var/log/app.log /etc/config.conf
```

**只同步文件数据不同步多余元数据**

用 -d 通过 fdatasync() 只刷数据及维持一致性必需的元数据，减少额外写入开销。

```bash
sync -d database.dat
```

**同步文件所在的整个文件系统**

用 -f 通过 syncfs() 把包含该文件的文件系统上所有待写数据一起刷盘，而不是只同步单个文件。

```bash
sync -f /data/report.txt
```

注意这里的同步范围是整个 /data 所在的文件系统，不只是 report.txt 这一个文件。

**卸载文件系统前主动同步**

虽然 umount 本身会回写数据，但在卸载重要存储前先显式 sync，可以让过程更可控，尤其在不确定的设备上操作时。

```bash
sync
sudo umount /mnt/backup
```

**查看同步前后的脏页变化**

/proc/meminfo 中的 Dirty 一行表示当前内存中等待写回的脏页大小，可以观察 sync 前后的变化。

```bash
grep -E \u0027Dirty|Writeback\u0027 /proc/meminfo
sync
grep -E \u0027Dirty|Writeback\u0027 /proc/meminfo
```

同步前输出示例：

```
Dirty:               24576 kB
Writeback:               0 kB
```

同步后输出示例：

```
Dirty:                   0 kB
Writeback:               0 kB
```

Dirty 是还在内存里等待写回的脏数据量，Writeback 是正在写回中的数据量；sync 之后 Dirty 降为 0，说明脏页已经提交给存储设备。

**在脚本中确保关键数据落盘后再继续**

写脚本时，如果后续步骤依赖前面写入的数据已经真正保存，可以在两步之间插入 sync 作为屏障。

```bash
echo "checkpoint" > /data/status.txt
sync
echo "状态已落盘，继续执行后续步骤"
```

**写入磁盘镜像后同步**

用 dd 生成镜像或写入设备后加一次 sync，确保缓冲区里的内容全部写出，再去做校验或拔出设备。

```bash
sudo dd if=firmware.img of=/dev/sdb bs=4M status=progress
sync
```

**观察同步操作的耗时**

对性能敏感的场景可以用 time 测量 sync 的等待时间，了解当前有多少脏数据需要写回。

```bash
time sync
```

输出示例：

```
real    0m0.312s
user    0m0.000s
sys     0m0.004s
```

real 是实际经过的墙上时间，user 是用户态耗时，sys 是内核态耗时；这里约 0.3 秒说明有一定量数据在等待落盘，若耗时很长往往意味着有大量脏页或存储设备较慢。

**查看 sync 的帮助信息**

用 --help 查看该版本支持的所有选项和用法概要。

```bash
sync --help
```

输出示例（因版本而异）：

```
Usage: sync [OPTION] [FILE]...
Synchronize cached writes to persistent storage

  -d, --data          sync only file data, no unneeded metadata
  -f, --file-system   sync the file systems that contain the files
      --help          display this help and exit
      --version       output version information and exit
```

**查看 sync 的版本信息**

用 --version 确认所属的核心工具集版本，便于在需要精确选项支持时核对。

```bash
sync --version
```

输出示例：

```
sync (GNU coreutils) 9.1
Copyright (C) 2022 Free Software Foundation, Inc.
```

**拔掉外置硬盘前的完整同步流程**

在移除移动存储前，先 sync 再卸载，等 umount 返回后再断电或拔线，这是对数据最稳妥的处理方式。

```bash
sync
sudo umount /media/backup
sudo udisksctl power-off -b /dev/sdb
```

sync 保证数据落盘，umount 完成文件系统卸载，最后一条命令让设备安全断电，三步结合覆盖从缓存到硬件的完整链路。''',
  ),
  LinuxCommand(
    name: 'umount',
    category: CategoryId.disk,
    function: '把文件系统从目录树的挂载点卸载下来',
    basicUsage: '''```bash
umount [选项] 挂载点|设备
umount -a [选项]
umount [-R] 挂载点
```

umount 的作用与 mount 相反：它把一个已经挂载的文件系统从目录树中断开，卸载之后该挂载点目录原本被遮蔽的内容会重新显现，而文件系统本身不再能通过那个路径访问。通常建议用挂载点路径来指定要卸载的对象，例如 `umount /mnt/data`；也可以用设备名如 `umount /dev/sdb1`，但设备名只在它被挂到一个地方时才可靠，同一个设备挂到多个目录时按设备卸载会有歧义，所以现代用法更推荐挂载点。卸载的实质是通知内核解除挂载关系并回写脏数据，完成后设备就可以安全拔出或重新挂到别处。

umount 只有 root 用户（或 sudo）才能对普通挂载执行，但如果 /etc/fstab 中给条目加了 user 选项，对应的普通用户也能卸载它，而且非 root 用户只能用挂载点路径指定，不能用设备名或 LABEL、UUID。最常见的问题就是"设备忙"：只要还有进程在这个文件系统上打开了文件、把工作目录设在其中，或者上面有正在使用的交换文件，内核就不允许卸载，以免破坏正在进行的读写。遇到这种情况可以先用 fuser 或 lsof 找出占用它的进程，处理掉之后再卸载；如果一时无法结束进程，可以用 -l 做延迟卸载，让文件系统先从目录树消失、等所有引用释放后再真正清理，但要明白在引用释放前底层设备其实仍在使用，因此不适合马上拔盘。对于服务器不可达导致普通卸载卡死的 NFS 共享，则常用 -f 强制卸载。

-a 选项让 umount 一次性卸载 /proc/self/mountinfo（通常是 /proc/mounts）里记录的所有文件系统，不过内核虚拟文件系统如 proc、sysfs、devpts 等会被保留。若一个挂载点下面还有嵌套的子挂载（例如绑定或子分区），普通 umount 只卸最外层，需要用 -R 递归地把整棵挂载子树依次卸载。卸载和挂载一样属于敏感操作，执行前确认自己卸的是正确的挂载点，尤其别误卸了根文件系统或正在使用的 /home。''',
    options: '''- `-a` / `--all`：卸载所有已挂载的文件系统，数据来自 /proc/self/mountinfo（或已废弃的 /etc/mtab），但会跳过 proc、devfs、devpts、sysfs、rpc_pipefs、nfsd 等内核虚拟文件系统。常配合 -t 或 -O 过滤。

- `-f` / `--force`：强制卸载，主要用于服务器不可达的 NFS 等网络文件系统，普通卸载会一直等待时用它。注意它并不保证一定不卡住，建议配合绝对且不含符号链接的路径，避免在不可达 NFS 上触发额外的 readlink、stat 调用而挂起。

- `-l` / `--lazy`：延迟卸载，先把文件系统从目录树脱离，等它不再忙时才清理所有引用。典型用途是防止关机时因失去服务器的网络共享导致正常 umount 卡死；但对网络共享或带子挂载的本地文件系统使用后，应预期系统很快重启，因为该挂载无法再被重新挂载。

- `-R` / `--recursive`：递归卸载指定目录及其下所有嵌套的挂载点，卸载顺序由内核挂载信息决定，链路中任何一步失败都会停止递归。必须用挂载点路径指定，不支持用设备名或 UUID；从 2.37 版起还会一并卸载叠加在同一挂载点上的文件系统。

- `-d` / `--detach-loop`：当被卸载的设备是回环设备时，顺带释放该回环设备。对由 mount 初始化的设备这一步通常自动完成（带 autoclear 标志），只有手工用 losetup 建立的情况才需要它。

- `-t 类型` / `--types 类型`：只卸载指定类型的文件系统，类型可以是逗号列表，前面加 no 表示排除这些类型。注意内核看到的名字可能和 fstab 里写的不一样，例如 nfs4 与 nfs。

- `-O 选项...` / `--test-opts 选项...`：只卸载在 /etc/fstab 中带有指定选项的文件系统，多个选项用逗号分隔，每个选项可以加 no 前缀表示反向筛选。它读取的是 fstab 配置而不是当前挂载状态。

- `-v` / `--verbose`：详细模式，打印 umount 正在执行的操作，配合 -a 排查哪些挂载被处理、哪些被跳过时很有用。

- `-h` / `--help`：显示帮助文本并退出。

- `-V` / `--version`：显示版本信息并退出。

- `-A` / `--all-targets`：卸载指定文件系统在当前挂载命名空间中的所有挂载点，可以用任一挂载点或设备名来指定；和 --recursive 一起用时还会递归卸载其中所有嵌套挂载。要求 /etc/mtab 是指向 /proc/mounts 的符号链接。

- `-n` / `--no-mtab`：卸载时不写入 /etc/mtab，适用于 /etc 只读等无法更新 mtab 的场景；与挂载时的 mount -n 对应。

- `-q` / `--quiet`：抑制"未挂载"这类错误消息，让脚本输出更干净。

- `-r` / `--read-only`：当卸载失败时，尝试把文件系统重新挂载为只读，作为退而求其次的保全措施。

- `-i` / `--internal-only`：即使存在 /sbin/umount.类型 外部辅助程序也不调用它。

- `-c` / `--no-canonicalize`：不对路径做规范化（不调用 stat、readlink 解析符号链接），用于那些解析路径可能挂起的场景如 NFS 服务器不可达，必须给出已经规范的挂载点路径；对普通用户会被忽略。''',
    examples: '''**按挂载点卸载文件系统**

最标准的用法，卸载挂在 /mnt/data 上的文件系统，之后该目录恢复为普通空目录。

```bash
sudo umount /mnt/data
```

卸载成功通常没有输出；可以用 mount 或 df 确认该挂载点已不在列表中。

**按设备名卸载文件系统**

用设备文件指定要卸载的文件系统，注意同一设备挂到多个目录时可能有歧义，优先用挂载点。

```bash
sudo umount /dev/sdb1
```

**卸载并显示详细过程**

加 -v 可以看到 umount 的判断与操作步骤，便于确认卸载对象是否正确。

```bash
sudo umount -v /mnt/data
```

输出示例：

```
umount: /mnt/data unmounted
```

**卸载 /etc/fstab 中的所有文件系统**

-a 一次性卸掉所有已挂载项，内核虚拟文件系统会被跳过，执行前应确认不会误卸仍在使用的目录。

```bash
sudo umount -a
```

umount -a 的退出状态有特殊含义：0 表示全部成功，32 表示全部失败，64 表示部分成功部分失败。

**只卸载某一类型的文件系统**

用 -t 限定类型，这里卸载所有 nfs 类型的挂载，保留本地磁盘挂载不受影响。

```bash
sudo umount -a -t nfs
```

**排除某些类型不卸载**

在类型列表前加 no 表示反向选择，下面卸载除 tmpfs 以外的所有文件系统。

```bash
sudo umount -a -t notmpfs
```

**按 fstab 选项筛选卸载**

-O 根据 /etc/fstab 中的选项来筛选，下面只卸载 fstab 中带 _netdev 标记的条目，适合集中断开网络存储。

```bash
sudo umount -a -O _netdev
```

**递归卸载整个挂载子树**

当 /mnt/data 下面还挂着别的子文件系统时，-R 会把它们连同父挂载一起依次卸掉，单纯 umount 做不到这一点。

```bash
sudo umount -R /mnt/data
```

注意递归时只要链条中某一步卸载失败，后续更深的挂载就不会继续处理。

**用 fuser 查出是谁占用了挂载点**

设备忙时先用 fuser 加上 -m 查看哪些进程在使用该挂载点，输出的数字是进程号。

```bash
sudo fuser -m /mnt/data
```

输出示例：

```
/mnt/data:            1234  2187
```

表示进程 1234 和 2187 正在使用该挂载点，可据此决定是否结束它们。

**用 lsof 查看被占用的具体文件**

lsof 能列出占用挂载点的进程及被打开的文件，比 fuser 信息更详细。

```bash
sudo lsof /mnt/data
```

输出示例：

```
COMMAND  PID USER   FD   TYPE DEVICE SIZE/OFF NODE NAME
bash     1234 root  cwd    DIR   8,17     4096    2 /mnt/data
cp       2187 root    3r   REG   8,17  1048576   11 /mnt/data/bigfile
```

各行字段依次为：COMMAND 是进程名，PID 是进程号，USER 是运行用户，FD 是文件描述符（cwd 表示工作目录，3r 表示以只读方式打开的文件描述符），TYPE 是文件类型，DEVICE 是设备号，SIZE/OFF 是大小或偏移，NODE 是 inode 号，NAME 是被打开的具体路径。这里能看到一个 bash 把工作目录设在了挂载点里，一个 cp 正在读 bigfile，这就是卸载失败的原因。

**延迟卸载解决设备忙**

当一时无法结束占用进程时，用 -l 让文件系统立刻从目录树消失，等引用释放后再清理。

```bash
sudo umount -l /mnt/data
```

要特别小心：延迟卸载后底层设备可能仍在使用，用于网络共享或带子挂载的场景时应预期系统很快重启，且该共享在引用释放前无法重新挂载。

**强制卸载卡死的 NFS 共享**

当 NFS 服务器宕机导致普通 umount 一直挂起时，用 -f 强制脱离，建议用绝对路径且避免符号链接。

```bash
sudo umount -f /mnt/nfs
```

**卸载并释放回环设备**

卸载 ISO 等通过 loop 挂载的镜像时，用 -d 顺带释放对应的回环设备。

```bash
sudo umount -d /mnt/iso
```

对由 mount 创建的回环设备通常会自动释放，这一步主要用于手工 losetup 建立的情形。

**卸载失败时尝试改为只读**

加了 -r 后，如果因为某些原因卸载失败，umount 会退一步尝试把该文件系统重新挂载成只读，避免继续被写入。

```bash
sudo umount -r /mnt/data
```

**静默卸载并避免写 mtab**

脚本中希望不输出"未挂载"报错、且 /etc 只读无法更新 mtab 时，可以组合 -q 与 -n。

```bash
sudo umount -q -n /mnt/data
```''',
  ),
];
