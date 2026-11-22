# swapon

## 功能

启用交换分区或交换文件供内核进行分页和交换

## 基本用法

```bash
swapon [选项] 交换设备...
swapon -a
swapon -s
```

swapon 的作用是告诉内核从现在开始可以使用指定的交换空间，交换空间一般是一块专门划分的交换分区，也可以是一个普通文件。当物理内存不够用时，内核会把暂时不用的内存页换出到交换空间，腾出内存给当前更需要的任务，所以启用交换空间相当于给系统增加了一块速度较慢的"后备内存"。要被 swapon 启用的交换区必须事先用 mkswap 初始化好，写有合法的交换签名。最常见的调用形式是直接给出设备或文件路径，例如 `swapon /dev/sdb2` 或 `swapon /swapfile`；也可以用 -L 标签或 -U UUID 来指定设备，避免设备名变化带来的问题。

在正常的系统启动流程里，swapon 通常由启动脚本自动调用，把配置好的所有交换空间一次性启用，这样多个交换设备可以同时工作，内核在它们之间交错分配交换请求，提升整体吞吐。这个"全部启用"的动作就是 `swapon -a`，它读取 /etc/fstab 里所有类型为 swap 的条目（带 noauto 的除外），已经在用的会被静默跳过，所以重复执行是安全的。想查看当前哪些交换空间正在工作以及各自的使用情况，用 `swapon -s`（等价于查看 /proc/swaps）或功能更强的 `--show`。

交换空间有优先级的概念，可以用 -p 设定一个 0 到 32767 的数值，数值越大越优先被内核使用。在不指定优先级时，内核会分配负数优先级，并且每多一个未指定的交换区就减一（从 -2 开始），因此显式设置正优先级能让像 SSD 这样更快的交换设备优先被使用。创建交换文件时要避免使用带空洞的文件（例如 cp、truncate 生成的），内核的交换实现要求能直接写文件，最稳妥的做法是用 dd 从 /dev/zero 生成；在 Btrfs 上还需文件带 nocow 属性，且 XFS 从 Linux 4.18 起才支持预分配的交换文件。

## 常用选项

- `-a` / `--all`：启用 /etc/fstab 中所有标记为 swap 的设备，跳过带 noauto 的条目；已经作为交换使用的设备会被静默跳过。这是启动脚本里自动启用全部交换空间的标准做法。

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

- `-V` / `--version`：显示版本信息并退出。

## 常用用法示例

**启用一个交换分区**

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
```
