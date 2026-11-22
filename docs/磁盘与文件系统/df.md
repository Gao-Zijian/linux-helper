# df

## 功能

报告各文件系统的磁盘空间与 inode 使用情况

## 基本用法

```bash
df [选项]... [文件...]
```

df 用来查看磁盘空间还有多少可用。直接输入 df 回车，它会把当前系统上所有已挂载的文件系统逐个列出来，告诉你每个文件系统总容量、已用多少、还剩多少、使用率以及挂载点。不带任何参数时默认以 1KB 块为单位显示数字，文件系统信息来自系统的挂载表，因此 df 反映的是已挂载设备的情况，对于尚未挂载的分区它无能为力。

你可以在 df 后面跟上文件或目录路径，此时它只报告这个路径所在的文件系统。比如 df /home 告诉你 /home 挂在哪个文件系统上、空间还剩多少，这在定位"某个目录到底吃满了哪块盘"时很方便。如果参数恰好是一个挂载了文件系统的设备节点，df 会显示那个文件系统的空间，而不是设备节点本身所在的根文件系统。

df 的输出默认按块计数，数字不太直观，日常最常用的是加 -h，它会把容量换算成 K、M、G 这样带单位的易读形式。这里有个细节值得留意：磁盘厂商和 -H 用的是 1000 进制（1K=1000 字节），而 -h 用的是 1024 进制（1K=1024 字节），所以同一块硬盘在 -h 下看到的数字会比 -H 下略小，这是换算基准不同造成的，并不是磁盘缩水。

除了空间，df 还能查 inode 的使用情况，加上 -i 即可。inode 是文件系统用来记录文件元信息（权限、属主、时间戳、数据块位置等）的结构，每个文件都要占一个。有时磁盘空间明明还有富余，却报"设备上没有空间"，原因往往是 inode 耗尽了，这时用 df -i 就能一眼看出来。

输出里还会出现 tmpfs、devtmpfs 这类文件系统，它们是用内存虚拟出来的伪文件系统，并不对应真实的磁盘分区，比如 /dev/shm 是共享内存、/run 存放运行时数据。它们同样会占用和显示空间，但断电即失，理解这一点就不会把它们当成真实磁盘。用 -T 可以额外显示每个文件系统的类型（如 ext4、xfs、nfs），配合 -t 只看某类、-x 排除某类，可以按类型筛选输出。

## 常用选项

- `-a`，`--all`：把虚拟的、重复的或无法访问的文件系统也包含进来。默认情况下 df 会省略 dummy 文件系统（如 /proc 这类没有实际存储的伪文件系统）、重复挂载（bind mount）的条目以及被覆盖而无法访问的条目，加上 -a 后它们都会出现在列表里。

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

- `--version`：输出版本信息并退出。

## 常用用法示例

**查看所有文件系统的磁盘空间使用情况**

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

表头显示 1M-blocks。该选项在较新的 coreutils 中已被标记为弃用，功能上等同于 -BM，新脚本建议优先使用 -BM 写法。
