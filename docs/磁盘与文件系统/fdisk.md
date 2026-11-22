# fdisk

## 功能

查看和编辑磁盘分区表

## 基本用法

```bash
fdisk [选项] 设备
fdisk -l [设备...]
```

fdisk 是一个在终端里以对话方式工作的分区表管理工具，用来查看磁盘上已有的分区，以及新建、删除、调整分区并改变分区类型。给它一个块设备名，例如 fdisk /dev/sdb，就进入一个带提示符的交互界面；在 `Command (m for help):` 后面输入单字母命令即可操作。它支持 MBR 和 GPT 两种主流分区表，也能处理 Sun、SGI、BSD 等较少见的格式。直接加 -l 则是非交互的列出模式，把一台机器上所有磁盘的分区表打印出来后退出。

进入交互界面后，所有修改先保存在内存里，并不立即写到磁盘上，只有输入 w 才会真正写入分区表并退出；如果改错了，输入 q 直接退出就不会留下任何痕迹。典型的流程是这样展开的：先用 p 打印当前分区表了解现状，需要改布局时用 o 或 g 建立新的 MBR 或 GPT 分区表，用 n 划分分区，用 t 设置分区类型，必要时用 a 标记启动分区，最后用 p 复核一遍再输入 w 保存。这种"先预览、后提交"的机制给操作者留了反悔的余地，但 w 一旦执行就会改变磁盘的分区结构，错误的操作可能造成分区丢失，因此动手前务必确认设备名正确并备份重要数据。

MBR 与 GPT 的区别是理解 fdisk 输出和提示的关键。MBR 分区表放在磁盘第一个扇区，只能描述四个主分区；想要更多分区，得把其中一个做成扩展分区，再在里面划分逻辑分区，逻辑分区从编号 5 开始。MBR 用 32 位记录扇区号，配合 512 字节扇区最大只支持约 2TB 的磁盘。GPT 则使用 64 位逻辑块地址，配有 UUID 和校验和，分区可以带名称，工具通常允许创建多达 128 个分区，突破 2TB 限制，是现代尤其是 UEFI 系统的推荐选择；GPT 磁盘开头还保留一段保护性 MBR，防止只认 MBR 的旧工具误把整盘覆盖。交互时用 g 新建 GPT 表，用 o 新建 MBR 表。

分区的起止位置按扇区计算，fdisk 会提示 First sector 和 Last sector，默认让第一个分区从 2048 号扇区开始，也就是 1MiB 边界。这样安排是为了对齐：不少固态盘和采用 4096 字节物理扇区的"高级格式化"硬盘按 4K 页读写，分区起点若没对齐到 4K 边界，一次逻辑写入会牵动两个物理页，性能明显下降。现代的 fdisk 默认就按设备的最优 I/O 边界对齐，配合 `+大小` 的写法（如 +20G、+512M）也会按设备限制对齐，通常不必手工计算扇区号。只有当处理磁盘镜像或在非常老的内核上使用时，才需要用 -b 指定扇区大小。

## 常用选项

- `-b 扇区大小`（`--sector-size`）：指定磁盘的扇区大小，有效值为 512、1024、2048、4096 字节。主要用于操作磁盘镜像、非常旧的内核，或需要覆盖内核报告的扇区大小；自 util-linux 2.17 起它会同时改变逻辑和物理扇区大小。日常对真实磁盘操作用默认值即可。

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

进入 x 专家菜单后，可用命令包括：`m`/`M`（打印专家菜单帮助）、`d`（打印设备第一个扇区的原始数据）、`D`（打印磁盘标签的原始数据）、`e`（列出扩展分区）、`f`（修正分区顺序，也就是对分区表条目排序）、`i`（修改磁盘 GUID，GPT 下即 PARTUUID）、`l`（列出已知分区类型）、`r`（返回主菜单）、`w`（写入并退出）、`q`（不保存退出），以及 `b`（移动分区内数据起点）、`c`（改柱面数）、`h`（改磁头数）、`s`（改每磁道扇区数）、`g`（创建 IRIX 分区表）、`v`（校验分区表）。

## 常用用法示例

**列出系统中所有磁盘的分区表**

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

Created a new partition 1 of type 'Linux' and of size 20 GiB.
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

Created a new partition 1 of type 'Linux filesystem' and of size 512 MiB.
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
Changed type of partition 'Linux' to 'Linux swap / Solaris'.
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

f 的输出 "Nothing to do. Ordering is correct already." 表示分区表条目本来就是有序的，无需修正；v 校验后报告尚有 2047 个扇区未被使用，这是 1MiB 对齐留下的正常空隙。专家菜单里的 w、q 同样分别代表写入退出和不保存退出，误用风险极高，操作前请充分备份并确认设备。
