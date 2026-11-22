# blkid

## 功能

查询块设备的文件系统类型 UUID 和卷标等属性

## 基本用法

```bash
blkid [选项]... [设备...]
blkid --label 卷标 | --uuid UUID
```

blkid 用来查询块设备的属性。给它一个设备名（如 /dev/sda1），它会从设备的元数据里读出一串 NAME=value 形式的属性标签并打印出来，其中最常用的是 UUID、LABEL、TYPE 和 PARTUUID。不带任何参数时，blkid 会扫描 /proc/partitions 中所有能识别的分区和设备，逐个输出它们的属性。

这些属性各有用途。UUID 是文件系统创建时生成的全局唯一标识，写在超级块里，重启或设备名变化（比如插拔导致 sda 变成 sdb）都不会改变，因此在 /etc/fstab 和引导配置里用它来挂载设备最稳妥。LABEL 是管理员给卷起的可读名字，比一长串 UUID 好记，但要注意重名时会造成歧义。TYPE 标明设备承载的内容类型，如 ext4、xfs、swap。PARTUUID 是分区表给分区分配的唯一标识，用来区分分区本身，和文件系统层面的 UUID 并不是一回事。

blkid 有两种典型用法。一种是查询：给出设备，看它有哪些属性；另一种是搜索：用 -t 指定 NAME=value 条件，让 blkid 反查符合条件的设备，例如 -t UUID=xxx 找出对应哪个设备。按卷标或 UUID 查找设备还有更直接的 -L 与 -U，它们只返回匹配的设备名，常写在脚本里使用。

输出默认是 full 格式，列出全部标签；用 -o 可以改成 value（只取值）、device（只显示设备名）、list、udev、export、json 等格式，便于脚本解析。-s 可以只挑选感兴趣的标签显示。默认情况下 blkid 优先读取缓存以提升速度，加上 -p 则绕过缓存做底层探测，能拿到更详细的信息（如分区表相关标签），但通常需要相应权限。

## 常用选项

- `-c 文件`，`--cache-file 文件`：从指定缓存文件读取而不是读取默认缓存。若想从空缓存开始（不报告以前扫描过、现在未必存在的设备），可指定 /dev/null。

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

- `-w 文件`，`--write-cache 文件`：把扫描得到的设备缓存写到指定文件，而不是默认缓存文件；指定 /dev/null 表示不保存缓存，不指定时与 -c 使用同一文件。这是较老版本中的选项，部分新版 util-linux 已移除，使用前请确认当前系统是否支持。

## 常用用法示例

**查看所有可识别块设备的属性**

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

每一行是一种可被识别的类型名，这些名字正是 -t TYPE=类型 和 -p -n 列表 中可以使用的值。清单的具体内容会随 libblkid 版本不同而略有差异。
