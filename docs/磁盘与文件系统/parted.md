# parted

## 功能

创建和管理磁盘的分区表与分区

## 基本用法

```bash
parted [选项] [设备 [命令 [参数...]]]
```

parted 是一个功能强大的磁盘分区程序，既能查看磁盘布局，也能新建、删除、移动和调整分区，还能创建多种分区表类型。它有两种用法：一种是在命令行上一次把命令和参数写全，执行完立即返回，适合脚本和批量操作；另一种是运行时只给出设备名，例如 parted /dev/sdb，进入 `(parted)` 提示符的交互界面，逐条输入命令。命令行参数以减号开头，交互命令则不以减号开头，两者不要混淆。交互命令通常可以用不产生歧义的缩写，例如用 p 代替 print、用 u 代替 unit。

parted 和 fdisk 在"什么时候生效"这一点上有根本区别：fdisk 把改动留在内存里，直到 w 才写盘；parted 的命令在提示符下输入后会立即作用于磁盘，没有单独的保存步骤。手册明确说明这些命令会当场修改磁盘，操作系统要等 parted 退出后才完全感知到变更，而缓存又可能进一步延迟实际写入。这意味着操作 parted 时没有"反悔退出"的余地，风险比 fdisk 高得多：误删分区、错误的起止位置都可能立刻造成数据丢失。因此使用前务必备份重要数据，反复核对设备名，并尽量先用 print 看清现状再动手。

一次典型的从零分区流程是：用 parted 打开目标磁盘，先用 print 查看当前标签和分区情况，用 mklabel 选定分区表类型（如 gpt），再用 mkpart 划分分区，必要时用 name 命名、用 set 设置启动等标志，最后用 print 复核、用 quit 退出。parted 支持 gpt、msdos（即 MBR 分区表）、mac、bsd、sun 等多种标签，其中 gpt 适合大容量磁盘和 UEFI 系统，msdos 则是传统的 MBR 格式。

分区位置可以用多种单位表达，unit 命令决定默认单位。s 表示扇区，通常每扇区 512 字节，用于精确定位；B 是字节；kB 是千字节（1000 字节），KiB 是 1024 字节；MB 为 1000000 字节，MiB 为 1048576 字节；GB 为 10 的 9 次方字节，GiB 为 2 的 30 次方字节。部分单位如 kB、MB、GB 是十进制的，parted 会对这类输入做"合理范围"的调整；创建分区时推荐用 B、s 或 MiB、GiB 这类精确单位，避免边界被悄悄挪动。百分比 % 表示相对整盘的 0 到 100，cyl 是柱面，chs 是柱面/磁头/扇区寻址，这两种与老式 BIOS 几何有关，现代磁盘已很少使用。负数从磁盘末尾倒数，例如 -1s 表示最后一个扇区。

## 常用选项

- `-h`（`--help`）：显示帮助信息并退出，可快速查阅支持的命令与选项。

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

- `name 编号 名称`：给分区命名，仅适用于 gpt、mac、mips、pc98 等标签，例如 name 2 'Data'。GPT 下给分区起有意义的名字，便于识别挂载用途。

- `set 编号 标志 状态`：修改分区的标志，状态为 on 或 off。可用标志取决于标签类型，常见的有 boot、esp、msftdata、swap、raid、LVM 等；效果会显示在 print 输出的 Flags 列。例如 set 1 boot on 把 1 号分区设为可引导。

- `unit 单位`：设置 parted 显示位置与容量、以及解释不带后缀数字时使用的默认单位；可用单位见前文说明（s、B、kB、KiB、MB、MiB、GB、GiB、TB、TiB、%、cyl、chs、compact）。

- `select 设备`：选择要编辑的设备，设备可以是整块磁盘、某个分区、软件 RAID 设备、LVM 逻辑卷或磁盘镜像文件。用于在一个 parted 会话里切换操作对象。

- `quit`：退出 parted。需要注意，命令造成的变更通常输入后已立即写盘，quit 只是在此之后让内核完整感知变更，它并不提供放弃修改的机会。

- `rescue 起点 终点`：尝试恢复大致位于起点到终点之间的丢失分区，典型场景是误用 rm 删掉分区后补救。恢复的成功率不保证，越早操作、给出的范围越精确越好。

- `move 编号 起点 终点`：老版本 parted 中用于移动分区位置的命令，2.4 版之后已被移除。移动分区会改变数据所在的扇区，一旦中断或参数错误极易造成数据损坏，不要依赖旧教程里的这一命令。

- `check 编号`：老版本 parted 中用于检查分区的命令，2.4 版之后已被移除。新版本没有直接替代命令，检查文件系统应改用 fsck 系列工具。

其他新版本支持的命令还有：`resizepart 编号 终点`（调整分区结束位置，不调整文件系统）、`align-check 类型 编号`（检查分区起始位置是否满足 minimal 或 optimal 对齐）、`help [命令]`（查看帮助）、`disk_set`/`disk_toggle`（修改磁盘级标志）、`toggle`（切换分区标志）、`type 编号 id或uuid`（设置分区类型）、`version`（显示版本）。

## 常用用法示例

**列出所有磁盘的分区布局**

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

无输出，直接返回 shell。务必记住：parted 的命令在输入时已写盘，quit 并不提供"放弃修改"的机会，它只是结束会话；想避免错误，只能在下命令之前谨慎核对。
