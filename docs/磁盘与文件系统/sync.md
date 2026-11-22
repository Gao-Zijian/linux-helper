# sync

## 功能

把内存中缓存的数据强制写回持久存储设备

## 基本用法

```bash
sync [选项] [文件...]
```

sync 做的事情是把内存里还没写到磁盘上的数据强制刷下去。为了提升性能，内核在读写文件时并不会每次都直接操作磁盘，而是把数据暂存在内存的页缓存和缓冲区里：写操作先改内存中的副本，标记为"脏页"，再由内核的回写线程在合适的时候异步写回磁盘。这样速度快，但代价是数据在一段时间内只存在于内存中，一旦系统突然断电、内核崩溃或机器被强制重启，这些还没落盘的脏页就会丢失，严重时甚至导致文件系统损坏。sync 正是用来消除这个风险的，它请求内核把所有脏数据和相关的元数据（如修改过的超级块、inode、延迟的读写）写入存储设备，并等待写操作完成。

不带任何参数直接运行 sync 时，它调用内核的 sync() 系统调用，作用是刷新系统上所有文件系统的缓存，这也是它最经典、最常用的形态。在关机或重启前执行一次 sync，可以确保之前的所有写入都已落盘，这也是 Unix 传统里关机前"sync 三次"说法的由来。在拷贝大文件到 U 盘、移动硬盘之后，卸载设备或拔出之前先执行 sync，能保证数据真正写进设备而不是还留在内存缓存里。数据库、日志系统等对数据落盘有严格要求的程序，也会在关键节点主动发起同步，确保断电后数据不丢。

当命令行上给出一个或多个文件时，sync 的行为会变得更精细：它不再同步整个系统，而是默认对这些文件逐个调用 fsync() 系统调用，只把指定文件的数据和元数据刷到磁盘。这时可以用 -d 改用 fdatasync()，只同步文件数据以及维持文件系统一致性所必需的元数据，跳过那些不影响一致性的元数据更新；也可以用 -f 改用 syncfs()，同步包含这些文件的整个文件系统。理解这几者的区别很重要：无参数的 sync 覆盖面最大（整个系统），带文件名时默认只同步那些文件（fsync），而 -f 同步的是文件所在的整个文件系统。

需要清醒认识 sync 的能力边界。现代内核中后台回写线程本来就会定期把脏页写回，sync 的作用是"督促并等待"这一过程尽快完成；sync 返回后，数据通常已经提交到存储设备。但磁盘、固态硬盘或 RAID 卡自身往往还有一层硬件缓存，数据真正稳定地落在盘片上可能还差最后一步，只有硬件支持并正确执行了缓存刷新（_flush_cache）才能保证绝对安全。因此对于极其重要的数据，除了 sync 之外还应依赖文件系统的正确挂载选项、硬件的掉电保护，或在必要时使用 hdparm -F 刷新硬盘缓存，不能把 sync 当成万能的保险。

## 常用选项

- `-d` / `--data`：只同步文件的数据，不同步那些非必需的元数据。它对应 fdatasync() 系统调用，在指定了文件参数时才可用。相比默认的 fsync()，它能减少一些不必要的元数据写回，适合只关心数据本身、希望减少写入量的场景。

- `-f` / `--file-system`：同步包含指定文件的整个文件系统，对应 syncfs() 系统调用，在指定了文件参数时才可用。注意简单记住"-f 就是更细粒度地同步单个文件"是不准确的——带文件参数时默认调用的 fsync() 才是同步单个文件，-f 实际上把范围扩大到了文件所在的整个文件系统。如果传入的是设备节点如 /dev/sda，它会同步该设备所包含的文件系统而不是设备本身。

- `--help`：显示帮助文本并退出。

- `--version`：显示版本信息并退出。

## 常用用法示例

**同步整个系统的所有文件系统**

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
grep -E 'Dirty|Writeback' /proc/meminfo
sync
grep -E 'Dirty|Writeback' /proc/meminfo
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

sync 保证数据落盘，umount 完成文件系统卸载，最后一条命令让设备安全断电，三步结合覆盖从缓存到硬件的完整链路。
