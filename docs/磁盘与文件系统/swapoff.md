# swapoff

## 功能

关闭已启用的交换分区或交换文件

## 基本用法

```bash
swapoff [选项] 交换设备...
swapoff -a
```

swapoff 的作用和 swapon 相反：它停止使用指定的交换空间，把还放在上面的交换页换回到物理内存中，然后让这块设备或文件不再参与交换。关闭交换空间通常发生在你想移除这块设备、删除交换文件、调整分区大小，或者不再需要它的时候。最常见的形式是直接给出设备或文件路径，例如 `swapoff /dev/sdb2` 或 `swapoff /swapfile`；也可以用 -L 标签或 -U UUID 指定设备。

有一个重要的前提：swapoff 必须把交换空间里的数据搬回内存，所以系统的可用物理内存要足够容纳这些数据。如果内存已经很紧张、又恰好有大量内容被换出，关闭就可能因为内存不足而失败，这时需要先释放一些内存、增加别的交换空间，或者稍后重试。关闭成功之后，这块交换空间就可以安全地进行后续操作，比如从 /etc/fstab 中移除对应条目、删除交换文件，或者对分区重新格式化。如果希望所有交换空间一次性全部关闭，用 -a；它会从 /proc/swaps 和 /etc/fstab 中找出所有已知的交换设备并逐一关闭。

要注意的是，如果 /etc/fstab 里还保留着某个交换条目，下次重启时它又会被 swapon -a 自动启用，所以想永久移除交换空间，除了执行 swapoff，还应当同步修改 fstab 删除相应行。另外关闭全部交换空间会让系统暂时完全没有后备内存，内存较小的机器在运行大量程序时这样做有一定风险，操作前最好心里有数。

## 常用选项

- `-a` / `--all`：关闭所有已知的交换设备和文件，信息来源是 /proc/swaps 或 /etc/fstab。执行后系统的交换空间被全部停用，可通过 swapon -s 或 /proc/swaps 验证。其退出状态有 0（全部成功）、32（全部失败）、64（部分成功）等。

- `-v` / `--verbose`：详细模式，打印 swapoff 正在执行的操作，便于确认关闭了哪些设备以及是否遇到错误。

- `-e` / `--ifexists`：静默跳过不存在的交换设备，避免因为某个设备已经消失而报错，适合在脚本里做幂等的清理。

- `-h` / `--help`：显示帮助文本并退出。

- `-V` / `--version`：显示版本信息并退出。

## 常用用法示例

**关闭一个交换分区**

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

只剩表头说明当前已没有任何交换空间在生效，与该文件的信任来源一致。
