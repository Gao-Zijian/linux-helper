# dmesg

## 功能

读取并显示内核环形缓冲区中记录的启动和运行期消息

## 基本用法

```bash
dmesg [选项]
```

dmesg 用来查看内核写进环形缓冲区的消息。环形缓冲区是内核在内存里预留的一块固定区域，内核在启动过程中以及之后运行时，把各种事件记录到这里，包括硬件探测结果、驱动加载情况、设备插入拔出的提示、文件系统挂载信息以及错误和警告。因为这块区域容量有限，写满之后新的消息会覆盖最旧的内容，所以它保存的是最近一段时间的记录，而不是永久日志。直接运行 dmesg 会把当前缓冲区里的所有消息打印出来，最早的记录排在最前面。

每行开头的方括号里是一个数字，表示从系统启动到这条消息产生时经过的时间，单位是秒，小数点后面是微秒部分。例如 [0.000000] 是内核刚开始运行的时刻，[1.234567] 是启动后约 1.23 秒。这个时间戳来自内核的单调时钟，不受系统时间被调整的影响，但系统经历休眠再唤醒后，单调时钟不再前进，因此换算成日历时间会出现偏差。时间戳后面是消息正文，正文常常带有一个前缀，指出产生消息的子系统，例如 usb 1-1: 表示某条 USB 总线上编号 1 的设备，EXT4-fs 表示文件系统，systemd[1] 表示进程号为 1 的初始化进程。

选项围绕三个方向展开。改变时间显示方式的选项有 -T 和 -t，前者把秒数换算成人类可读的日期时间，后者干脆去掉时间戳；-H 打开更适合人阅读的综合模式，包含彩色输出和分页。-l 按消息级别过滤，例如只看错误和警告，-f 按设施过滤，-x 把优先级编号翻译成文字前缀。-w 让命令保持运行并持续打印新产生的消息，适合一边操作设备一边观察内核反应。-c 在读取之后清空缓冲区，-s 调整读取时使用的缓冲区大小，以免默认尺寸不够而漏掉较早的记录。

使用中有几个要点。查看启动阶段的信息要趁早，系统运行越久，早期消息越容易被新内容覆盖掉。某些系统上普通用户可能无法读取缓冲区，这是内核的安全限制在起作用，需要相应权限才能查看。按级别过滤时，级别名称后面可以加一个加号，表示包含这个级别以及比它更严重的级别。另外，-T 显示的日期时间在休眠唤醒之后可能不准确，做精确的时间关联时应当保留原始秒数，或者结合其他日志交叉验证。

## 常用选项

- `-T` / `--ctime`：把默认的启动后秒数换算成人类可读的日历时间。换算依据当前系统时间与启动时间的差值，系统经历过休眠唤醒后结果可能不准。

- `-t` / `--notime`：完全不打印方括号里的时间戳，只输出消息正文。把输出交给其他工具处理、而时间戳会造成干扰时用它。

- `-l` / `--level`：只显示指定级别的消息，级别之间用逗号分隔。在级别名后面加加号，可以一并包含更严重的级别；把加号放在前面则包含更轻的级别。

- `-f` / `--facility`：只显示指定设施的消息，设施之间用逗号分隔，例如 daemon 表示系统守护进程。可用设施名称见命令帮助。

- `-x` / `--decode`：把消息开头的优先级编号解码成人类可读的前缀，同时把设施编号也翻译出来，便于理解每条消息的来源和严重程度。

- `-L` / `--color[=when]`：给输出着色，不同级别的消息使用不同颜色。可选参数是 auto、never 或 always，不写参数时等价于 auto，也就是仅在输出到终端时着色。

- `-H` / `--human`：启用适合人阅读的综合输出模式，自动带上彩色、相对时间和分页等功能，交互式查看时体验更好。

- `-w` / `--follow`：先输出已有消息，然后保持运行，持续打印之后新产生的消息。需要实时观察内核对某个操作的反应时非常有用，用中断键结束。

- `-W` / `--follow-new`：只等待并打印新的消息，不输出缓冲区里已有的旧内容。

- `-c` / `--read-clear`：先打印缓冲区的全部内容，然后把它清空。清空后这些消息将无法再通过 dmesg 读取，执行前要确认已经保存了需要的内容。

- `-C` / `--clear`：直接清空环形缓冲区，不打印任何内容。

- `-s` / `--buffer-size`：指定读取缓冲区时使用的内存大小，默认是一万六千多字节。内核缓冲区被设置得比默认大时，加大这个值才能读到完整的记录。

- `-n` / `--console-level`：设置消息输出到控制台的级别阈值。例如设为 1 表示只有紧急级别的消息才显示在控制台上。这个选项只改变控制台输出，不影响消息写入缓冲区，使用它时 dmesg 不会打印或清空缓冲区。

- `-d` / `--show-delta`：在时间戳之外再显示相邻两条消息之间的时间差，便于看出事件发生得有多密集。

- `-e` / `--reltime`：用本地时间加相对时间差的格式显示时间戳，可读性更好，但本地时间换算同样受休眠唤醒影响。

- `--since` / `--until`：只显示指定时间之后或之前的记录，时间可以写成绝对时间，也可以写成像一小时前这样的相对说法。

- `-r` / `--raw`：输出原始消息内容，不去掉开头的优先级前缀。安全起见，不可打印字符仍会被转义。

- `-k` / `--kernel`：只显示来自内核的消息。

- `-u` / `--userspace`：只显示来自用户空间程序的消息。

- `-J` / `--json`：以 JSON 格式输出，便于程序解析，时间戳统一采用秒加微秒的形式。

- `-S` / `--syslog`：强制使用 syslog 内核接口读取消息。较新的内核默认从设备节点读取，这个选项用于兼容旧接口。

- `-F` / `--file`：从指定的日志文件读取消息，而不是读取内核缓冲区。

- `-h` / `--help`：显示帮助信息并退出，帮助里会列出所有可用的级别和设施名称。

- `-V` / `--version`：显示 dmesg 工具自身的版本信息并退出。

dmesg 支持的消息级别按严重程度从高到低依次是 emerg 紧急、alert 警报、crit 严重、err 错误、warn 警告、notice 注意、info 信息和 debug 调试。紧急表示系统已经无法使用，警报表示需要立即处理，严重表示关键组件失效，错误表示功能出错，警告表示可能出现问题，注意表示值得留意但不算错误，信息是正常运行时的提示，调试则是最详细的开发调试信息。使用 -l err+ 就能把错误以及比它更严重的三个级别一起筛选出来。

## 常用用法示例

**查看内核缓冲区的全部消息**

不带选项直接运行，得到从启动到现在的内核消息。下面是一台虚拟机上的输出节选。

```bash
dmesg
```

输出：

```
[    0.000000] Linux version 5.15.0-88-generic (buildd@lcy02-amd64-113) (gcc (Ubuntu 11.4.0-1ubuntu1~22.04) 11.4.0, GNU ld (GNU Binutils for Ubuntu) 2.38) #98-Ubuntu SMP Mon Oct 9 15:18:56 UTC 2023 (Ubuntu 5.15.0-88.98-generic 5.15.116)
[    0.000000] Command line: BOOT_IMAGE=/vmlinuz-5.15.0-88-generic root=UUID=3f9b6c2a-8d41-4e77-9c10-5a2e6f1b3d90 ro quiet splash
[    0.000000] KERNEL supported cpus:
[    0.000000]   Intel GenuineIntel
[    0.000000] NX (Execute Disable) protection: active
[    0.041604] DMI: QEMU Standard PC (i440FX + PIIX, 1996), BIOS 1.15.0-1ubuntu2 04/01/2014
[    0.041604] Hypervisor detected: KVM
[    0.151223] ACPI: Core revision 20210604
[    0.312004] pci 0000:00:00.0: [8086:1237] type 00 class 0x060000
[    0.456789] usb 1-1: new high-speed USB device number 2 using xhci_hcd
[    0.512345] usb 1-1: New USB device found, idVendor=0781, idProduct=5581, bcdDevice= 1.00
[    0.678901] usb 1-1: Product: Ultra
[    0.812345] usb 1-1: Manufacturer: SanDisk
[    1.234567] EXT4-fs (sda2): mounted filesystem with ordered data mode.
[    1.456789] systemd[1]: systemd 249 running in system mode.
[    2.345678] igb 0000:03:00.0 eth0: NIC Link is Up 1000 Mbps Full Duplex
```

每行开头的方括号内容是时间戳，例如 [0.000000] 表示内核启动的瞬间，[0.456789] 表示启动后约 0.46 秒，数字精确到微秒。时间戳后面是消息正文。第一行是内核版本与编译信息，包含编译器版本和构建时间。Command line 一行是启动内核时传入的命令行参数，其中 root 指定了根文件系统的标识。NX 一行说明处理器的禁止执行保护已经生效。DMI 一行记录主板或虚拟机的型号信息，这里表明系统运行在 QEMU 虚拟机里，随后的 Hypervisor detected 一行进一步确认是 KVM。pci 开头的一行记录探测到的 PCI 设备编号。usb 开头的几行描述一个高速 USB 设备被识别的过程，包括它的厂商编号、产品编号、产品名称和制造商。EXT4-fs 一行说明根文件系统挂载成功。systemd[1] 是初始化进程报告自身进入运行模式。最后一行是网卡报告链路已建立，速率为千兆全双工。

**把时间戳换算成日历时间**

用 -T 把启动后的秒数换成具体的日期和时间，便于和其他日志对照。

```bash
dmesg -T | tail -5
```

输出：

```
[Mon Nov 23 09:12:35 2026] usb 1-1: Product: Ultra
[Mon Nov 23 09:12:35 2026] usb 1-1: Manufacturer: SanDisk
[Mon Nov 23 09:12:36 2026] EXT4-fs (sda2): mounted filesystem with ordered data mode.
[Mon Nov 23 09:12:36 2026] systemd[1]: systemd 249 running in system mode.
[Mon Nov 23 09:12:37 2026] igb 0000:03:00.0 eth0: NIC Link is Up 1000 Mbps Full Duplex
```

时间戳变成了星期、月份、日期、时分秒和年份的完整形式。要注意它是用当前时间减去启动时长反推出来的，系统如果经历过休眠唤醒，单调时钟停止前进，这段时间的换算结果就会偏早，因此它只适合快速定位，不适合做精确的时间推断。

**去掉时间戳只看消息正文**

用 -t 去掉方括号里的时间信息，输出更清爽。

```bash
dmesg -t | head -5
```

输出：

```
Linux version 5.15.0-88-generic (buildd@lcy02-amd64-113) (gcc (Ubuntu 11.4.0-1ubuntu1~22.04) 11.4.0, GNU ld (GNU Binutils for Ubuntu) 2.38) #98-Ubuntu SMP Mon Oct 9 15:18:56 UTC 2023 (Ubuntu 5.15.0-88.98-generic 5.15.116)
Command line: BOOT_IMAGE=/vmlinuz-5.15.0-88-generic root=UUID=3f9b6c2a-8d41-4e77-9c10-5a2e6f1b3d90 ro quiet splash
KERNEL supported cpus:
  Intel GenuineIntel
NX (Execute Disable) protection: active
```

所有行都不再带时间戳，只剩下消息本身。这种格式在把输出贴进报告、或者用其他工具按关键字提取正文时更方便。

**只看错误和警告消息**

用 --level 加级别名过滤，逗号分隔可以指定多个级别。

```bash
dmesg --level=err,warn
```

输出：

```
[    0.912345] ACPI Warning: SystemIO range 0x0000000000000820-0x000000000000082F conflicts with OpRegion
[    1.234567] usb 1-2: device descriptor read/64, error -71
[    2.345678] systemd[1]: Failed to mount /mnt/backup.
[   45.678901] EXT4-fs error (device sda2): ext4_find_entry: reading directory #1234567
```

输出里只保留了警告和错误级别的消息。第一条是 ACPI 报告输入输出地址范围冲突，第二条是 USB 设备读取描述符出错，第三条是挂载失败，第四条是文件系统在读取目录时报错。这个命令是排查硬件和驱动异常时最常用的入口，因为它把海量正常信息过滤掉，只留下值得关注的内容。

**查看某个级别及其更严重的消息**

在级别名后面加加号，把更严重的级别一并包含进来。

```bash
dmesg --level=err+ | head -5
```

输出：

```
[    0.000000] Kernel command line: BOOT_IMAGE=/vmlinuz-5.15.0-88-generic ro
[    1.234567] usb 1-2: device descriptor read/64, error -71
[    2.345678] systemd[1]: Failed to mount /mnt/backup.
[   45.678901] EXT4-fs error (device sda2): ext4_find_entry: reading directory #1234567
```

err+ 表示错误以及比它更严重的 crit、alert 和 emerg 三个级别，比逐个写出四个名字要省事。把加号放在级别前面，例如 +warn，则表示警告以及比它更轻的 notice、info 和 debug。

**解码消息开头的优先级前缀**

用 -x 让原本隐藏在正文里的优先级编号显示成可读前缀。

```bash
dmesg -x | head -5
```

输出：

```
kern  :info  : [    0.000000] Linux version 5.15.0-88-generic (buildd@lcy02-amd64-113)
kern  :info  : [    0.000000] Command line: BOOT_IMAGE=/vmlinuz-5.15.0-88-generic ro
kern  :info  : [    0.000000] KERNEL supported cpus:
kern  :warn  : [    0.912345] ACPI Warning: SystemIO range conflict
kern  :err   : [    1.234567] usb 1-2: device descriptor read/64, error -71
```

每行开头多了设施名和级别名，例如 kern 表示消息来自内核，info、warn 和 err 分别是信息、警告和错误级别。默认输出其实也带着这些优先级，只是被命令解析掉没有显示，-x 把它们还原出来，便于直接看出每条消息的来源和严重程度。

**用彩色区分不同级别**

用 -L 让终端按消息级别着色。

```bash
dmesg -L
```

输出在支持彩色的终端上会按级别显示不同颜色：错误和严重消息通常为红色，警告为黄色，普通信息为默认颜色。把输出重定向到文件或管道给其他命令时，颜色通常会自动关闭，所以这里看不到纯文本形式的颜色差异。如果希望无论输出到哪里都保留颜色，可以写成 -L always；想强制关闭则用 -L never。

**实时跟踪新产生的内核消息**

用 -w 一边显示已有消息，一边保持运行等待新消息。

```bash
dmesg -w
```

输出（节选，随后命令保持运行）：

```
[    0.000000] Linux version 5.15.0-88-generic (buildd@lcy02-amd64-113)
[    0.456789] usb 1-1: new high-speed USB device number 2 using xhci_hcd
[    2.345678] igb 0000:03:00.0 eth0: NIC Link is Up 1000 Mbps Full Duplex
```

命令先把缓冲区里现有的消息打印出来，然后停在那里不返回。此时如果插入一个 U 盘，内核产生的新消息会立刻追加到屏幕上，这样就不用反复手动执行 dmesg 去看有没有新内容。观察结束后按中断键退出。这个功能依赖可读的内核消息设备节点，较新的系统都支持。

**读取之后清空缓冲区**

用 -c 在打印完毕后把环形缓冲区清空。

```bash
dmesg -c | tail -3
```

输出：

```
[    1.456789] systemd[1]: systemd 249 running in system mode.
[    2.345678] igb 0000:03:00.0 eth0: NIC Link is Up 1000 Mbps Full Duplex
[    2.678901] systemd[1]: Reached target Network.
```

这些消息先被正常打印出来，随后缓冲区被清空。再次执行不带选项的 dmesg 时，这些旧消息就不会再出现，只能看到清空之后新产生的记录。这个操作不可撤销，想保留内容应当在清空前把输出重定向到文件。如果只想清空而不查看，用 -C 更直接。

**扩大读取缓冲区以读取完整记录**

用 -s 指定更大的读取缓冲区，单位是字节。

```bash
dmesg -s 131072 | head -3
```

输出：

```
[    0.000000] Linux version 5.15.0-88-generic (buildd@lcy02-amd64-113)
[    0.000000] Command line: BOOT_IMAGE=/vmlinuz-5.15.0-88-generic ro quiet splash
[    0.000000] KERNEL supported cpus:
```

这里把读取缓冲区设为 131072 字节，也就是 128K。当内核的日志缓冲区被配置得比默认的 16392 字节更大时，默认值只能读到最近的一部分消息，加大它才能把早期的启动记录一并取出来。设置得比内核实际缓冲区大并没有坏处，只是多分配一些内存。

**设置控制台消息级别阈值**

用 -n 限制哪些消息会显示到控制台上。

```bash
dmesg -n 1
```

输出：

```
（无输出）

这个选项只设置控制台的消息级别阈值，不会打印缓冲区内容，也不会清空它。级别 1 对应 alert，意味着只有警报和比它更严重的紧急消息才会出现在控制台上，错误、警告和普通提示都只写进缓冲区供日后查看。这个设置是临时的，重启后会恢复默认值。
