# mkfs

## 功能

在存储设备上建立文件系统

## 基本用法

```bash
mkfs [选项] [-t 类型] [文件系统选项] 设备 [大小]
```

mkfs 是建立文件系统的统一入口，它自己并不直接往磁盘上写数据，而是根据你指定的类型去调用对应的专用格式化工具来完成实际工作。你给它一个设备名，比如 /dev/sdb1，也可以是一个用来存放文件系统的普通文件，它就会把该设备格式化成可用的文件系统，之后这个设备就能被挂载并存放文件了。命令最后的可选参数 size 用来指定使用多少个块，多数情况下可以省略，让工具自动探测设备容量。

最常用的方式是配合 -t 指定文件系统类型，例如 -t ext4 表示要建立 ext4 文件系统，-t xfs 表示建立 XFS 文件系统；不指定类型时默认使用 ext2。mkfs 会把 -t 之后、设备名之前那些自己不认识的选项原样转发给真正的格式化工具，因此像设置卷标的 -L、指定块大小的 -b、强制执行的 -f 这类选项其实是具体工具支持的，能否使用以及含义如何取决于你选的文件系统类型。用 -V 可以打印出它实际调用了哪条命令，这在排查问题时很有用。

需要特别注意的是，格式化会清除设备上原有的全部数据，而且这个过程通常不可撤销，所以执行前一定要反复确认设备名没有写错，尤其不要误写到系统盘上。命令执行成功返回 0，失败返回 1。另外通用选项必须写在文件系统选项之前，这两个区域的选项不要混着放，否则可能被错误地传递或解析。

## 常用选项

- `-t 类型`（`--type 类型`）：指定要创建的文件系统类型，常见取值有 ext2、ext3、ext4、vfat、xfs、btrfs 等。不指定时默认使用 ext2。这个选项决定了 mkfs 会去调用哪个具体的格式化工具。

- `-V`：这个选项的行为取决于它出现的位置。当它是唯一参数时，表示显示版本信息并退出；当它和其他参数一起出现时，表示详细输出，会把实际执行的每一条文件系统专用命令都打印出来。重复指定两次则会抑制所有实际执行，只打印将要执行的命令，通常只用于测试。

- `-h`（`--help`）：显示帮助信息并退出。

- `--version`：显示版本信息并退出。

除了上面这些通用选项，mkfs 还会把不认识的选项作为文件系统专有选项转交给具体的格式化工具。下面这些是各种工具中最常见、最常被通过 mkfs 转发的选项，使用前请确认所选文件系统确实支持：

- `-v`：详细输出模式，让具体的格式化工具打印更多过程信息。例如 ext 系列工具会显示块数、inode 数、备份超级块位置等，便于了解创建细节。想看 mkfs 本身调用了什么则用 -V，两者不要混淆。

- `-L 卷标`：给文件系统设置卷标（标签）。卷标是一个便于识别的名字，挂载时可以用 LABEL=名字 来代替设备名，避免设备名因插拔顺序变化而错位。ext 系列卷标最长 16 字节，XFS、FAT 等文件系统对长度和字符集有各自限制。

- `-b 块大小`：指定文件系统的块大小，单位为字节，通常是 1024、2048、4096 等 2 的幂。块大小影响空间利用率和性能，创建后一般不能再改，需根据典型文件大小和存储介质慎重选择。并非所有文件系统都接受该选项。

- `-f`：强制格式化。某些工具（如 XFS 的 mkfs.xfs）在目标设备上看起来已有文件系统时会拒绝执行，加 -f 才会覆盖。这是一个破坏性开关，会无视原有数据直接写入，务必确认目标设备正确。

- 其他常见的可转发选项还包括检查坏块的 -c、静默执行的 -q、指定 inode 数量的 -N 等，具体是否支持以及写法请查阅对应文件系统的专用工具手册。

## 常用用法示例

**查看 mkfs 的版本**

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

其中 LABEL 是 -L 设置的卷标，UUID 是自动生成的世界唯一标识，TYPE 显示文件系统类型，三者可用来确认格式化结果符合预期。
