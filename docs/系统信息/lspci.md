# lspci

## 功能

列出系统PCI总线上所有设备以及桥接器的详细信息

## 基本用法

```bash
lspci [选项]
```

lspci 扫描系统里的 PCI 总线，把挂在总线上的每一个设备逐一列出来。它读取的是每个设备配置空间里的寄存器，再把其中的厂商编号和设备编号拿去本地的标识数据库里查询，换成人类可读的名称。因此输出里既能看到显卡、网卡、声卡、硬盘控制器这样的终端设备，也能看到主桥、PCI 桥和 USB 控制器这类起连接作用的设备。不带选项时，每个设备占一行，内容依次是设备的总线地址、设备类别、厂商名称、产品型号以及修订版本。

开头的总线地址是定位设备的关键，格式为"总线号:设备号.功能号"，三部分都用十六进制表示。总线号是设备所在总线的编号，设备号是设备在这条总线上的槽位序号，功能号则用于区分一个多功能芯片里的不同功能。例如 00:1f.2 表示 0 号总线上的 31 号设备的第 2 个功能。冒号后面的类别说明设备属于哪一类，常见的有 Host bridge 主桥、PCI bridge 桥接器、Ethernet controller 以太网控制器、VGA compatible controller 显示控制器、USB controller 以及 SATA controller 等。再往后是厂商和产品名称，末尾括号里的 rev 是设备硬件的修订版本号。

选项主要围绕三个方向展开。想让信息更详细，可以用 -v 或 -vv，它们会追加子系统信息、控制与状态寄存器、能力结构以及中断和内存映射等细节；想改变显示形式，可以用 -t 画出总线与桥接器的树形拓扑，或者用 -m、-mm、-vmm 生成便于脚本解析的机器可读格式；想缩小范围，可以用 -s 按总线地址筛选、用 -d 按厂商和设备编号筛选。-nn 会在名称后面同时附上十六进制的数字编号，在标识数据库不完整或设备较新时特别有用，-k 能看出每个设备由哪个内核驱动接管，-D 则强制把通常省略的 PCI 域编号显示出来。

使用时要注意，配置空间的某些部分需要较高权限才能读取，普通用户运行时个别字段可能显示成 access denied，这并不影响设备清单本身。高度详细的 -vvv 输出包含大量只有驱动开发者才关心的寄存器信息，日常排查用 -v 通常就足够了。机器可读格式有几种，其中 -mm 输出按字段加引号的紧凑行， -vmm 输出以制表符分隔的标签和值，新脚本应优先选用这两种之一，因为普通输出的排版可能随版本变化。

## 常用选项

- `-n`：把厂商编号和设备编号以十六进制数字显示，而不是去数据库里查名字。数据库缺失或想拿到精确编号时用这个选项。

- `-nn`：同时显示名称和数字编号，名字在前、编号用方括号括起在后。这是排查新设备或核对驱动匹配信息时最常用的形式。

- `-v`：显示详细信息，追加子系统厂商与设备、控制与状态寄存器、能力结构、中断线路和内存映射范围等内容。

- `-vv`：比 -v 更详细，把认为有用的信息尽量都列出来，包括更完整的能力结构和错误报告设置。

- `-vvv`：最高详细级别，把能解析出的所有内容都打印出来，即使某些字段看起来无关紧要，通常用于驱动开发调试。

- `-t`：以树形图展示所有总线、桥接器、设备以及它们之间的连接关系，能直观看出设备挂在哪个桥后面。

- `-s` `[[域:]总线:]设备[.功能]`：只显示指定地址的设备。地址的每一段都可以省略或写成星号表示任意值，数字用十六进制。例如 -s 03: 表示 3 号总线上的所有设备，-s 00:1f.2 精确到第 2 个功能。

- `-d` `[厂商]:[设备][:类别[:编程接口]]`：只显示符合指定编号的设备，编号用十六进制，可以省略或写星号表示任意值。例如 -d 8086: 表示英特尔的所有设备。

- `-k`：显示当前接管每个设备的内核驱动名称，以及能够处理该设备的内核模块列表。在 -v 模式下默认开启。

- `-D`：强制显示 PCI 域编号。只有单个域的机器上默认省略域号，加上后地址会从 00:00.0 变成 0000:00:00.0。

- `-b`：以设备从 PCI 总线上看到的视角显示中断号和地址，而不是内核看到的视角，主要用于排查地址转换问题。

- `-m`：输出向后兼容的机器可读格式，每个设备一行，字段之间用空格分隔并按需加引号，适合 shell 脚本读取。

- `-mm`：输出结构化的机器可读格式，每个字段都加引号并按固定顺序列出，便于脚本稳定解析。

- `-vm`：旧版兼容的详细机器可读格式，设备名和槽位都使用 Device 标签，新代码应避免使用。

- `-vmm`：详细的机器可读格式，每个设备由若干行"标签 值"组成，标签与值之间用制表符分隔，设备之间用空行隔开。常见标签有 Slot、Class、Vendor、Device、SVendor、SDevice、Rev、ProgIf、Driver 和 Module 等。

- `-x`：以十六进制转储配置空间的前 64 个字节，用于查看寄存器原始数值。

- `-xxx`：以十六进制转储整个配置空间，只有特权用户才能完整读取，因为读取某些设备的特定区域可能导致异常。

- `-i` `文件`：用指定的文件代替系统默认的标识数据库，适合使用自定义的编号名称对照表。

- `-M`：启动总线映射模式，对包括配置错误的桥在内的所有设备做彻底扫描，通常需要特权才能得到有效结果。

- `--version`：显示 lspci 工具自身的版本信息并退出。

## 常用用法示例

**列出所有 PCI 设备**

不带选项直接运行，得到设备清单。下面是一台基于英特尔 X58 芯片组的工作站的输出。

```bash
lspci
```

输出：

```
00:00.0 Host bridge: Intel Corporation Xeon E7-8800/4800/2800/1400/1200/1100/5100/5200/7300/5400/5500/5600/6500/7500/3400/3600 Family Processor DMI2 (rev 11)
00:01.0 PCI bridge: Intel Corporation 7500/5520/5500/X58 I/O Hub PCI Express Root Port 1 (rev 13)
00:02.0 PCI bridge: Intel Corporation 7500/5520/5500/X58 I/O Hub PCI Express Root Port 2 (rev 13)
00:03.0 PCI bridge: Intel Corporation 7500/5520/5500/X58 I/O Hub PCI Express Root Port 3 (rev 13)
00:1a.0 USB controller: Intel Corporation 82801JI (ICH10 Family) USB2 EHCI Controller #2
00:1b.0 Audio device: Intel Corporation 82801JI (ICH10 Family) HD Audio Controller
00:1d.0 USB controller: Intel Corporation 82801JI (ICH10 Family) USB UHCI Controller #1
00:1d.7 USB controller: Intel Corporation 82801JI (ICH10 Family) USB2 EHCI Controller #1
00:1e.0 PCI bridge: Intel Corporation 82801 PCI Bridge (rev 90)
00:1f.0 ISA bridge: Intel Corporation 82801JIR (ICH10R) LPC Interface Controller
00:1f.2 SATA controller: Intel Corporation 82801JI (ICH10 Family) SATA AHCI Controller
00:1f.3 SMBus: Intel Corporation 82801JI (ICH10 Family) SMBus Controller
03:00.0 Ethernet controller: Intel Corporation 82576 Gigabit Network Connection (rev 01)
04:00.0 VGA compatible controller: NVIDIA Corporation GK104 [GeForce GTX 770] (rev a1)
```

每一行的结构都相同。以 00:1f.2 这一行为例，开头的 00:1f.2 是地址，表示 0 号总线、16 进制的 1f 号设备、第 2 个功能。冒号后的 SATA controller 是设备类别。再往后的 Intel Corporation 82801JI 是厂商和产品名称，括号中的 ICH10 Family 是产品系列，SATA AHCI Controller 说明这是遵循高级主机控制器接口规范的磁盘控制器。最后一行地址是 04:00.0，说明显卡挂在第 4 号总线上，设备型号为 GeForce GTX 770，修订号 a1 中的字母是十六进制表示。桥接器行如 00:01.0 表示 PCIe 根端口，它们把下游总线接驳到系统上。

**同时显示名称与数字编号**

用 -nn 在设备名称后面附上厂商和设备的十六进制编号，便于核对驱动和标识数据库。

```bash
lspci -nn | grep -E "Ethernet|VGA|SATA"
```

输出：

```
00:1f.2 SATA controller [0106]: Intel Corporation 82801JI (ICH10 Family) SATA AHCI Controller [8086:3a22]
03:00.0 Ethernet controller [0200]: Intel Corporation 82576 Gigabit Network Connection [8086:10c9]
04:00.0 VGA compatible controller [0300]: NVIDIA Corporation GK104 [GeForce GTX 770] [10de:1184]
```

方括号里的第一组数字是类别码，例如 0106 表示 SATA 控制器、0200 表示以太网控制器、0300 表示显示控制器。第二组数字是厂商编号和设备编号，8086 是英特尔的厂商编号，10de 是英伟达的厂商编号，3a22、10c9 和 1184 分别是具体产品的编号。设备较新、本地标识数据库还没收录时，名称位置会直接显示这些编号，-nn 的输出因此更可靠。

**查看单个设备的详细信息**

用 -v 加上 -s 限定地址，展开某个设备的详细寄存器与能力信息。

```bash
lspci -v -s 00:00.0
```

输出：

```
00:00.0 Host bridge: Intel Corporation Xeon E7-8800/4800/2800/1400/1200/1100/5100/5200/7300/5400/5500/5600/6500/7500/3400/3600 Family Processor DMI2 (rev 11)
	Subsystem: Intel Corporation Xeon E7-8800/4800/2800/1400/1200/1100/5100/5200/7300/5400/5500/5600/6500/7500/3400/3600 Family Processor DMI2
	Flags: bus master, fast devsel, latency 0
	Capabilities: [90] Express Root Port (Slot+), MSI 00
	Capabilities: [e0] Vendor Specific Information: Len=14 <?>
	Kernel modules: intel_idle
```

Subsystem 一行给出子系统厂商和设备，通常就是主板厂商对该设备的再标识。Flags 列出设备支持的总线主控、设备选择延迟等特性。Capabilities 部分按配置空间中的偏移地址列出各项能力结构，例如 Express Root Port 表明这是一个 PCIe 根端口，Vendor Specific Information 是厂商自定义信息。Kernel modules 一行列出可能处理该设备的内核模块。

**查看更完整的详细信息**

用 -vv 得到更丰富的输出，这里以网卡为例。

```bash
lspci -vv -s 03:00.0
```

输出（节选）：

```
03:00.0 Ethernet controller: Intel Corporation 82576 Gigabit Network Connection (rev 01)
	Subsystem: Intel Corporation Gigabit ET Dual Port Server Adapter
	Control: I/O+ Mem+ BusMaster+ SpecCycle- MemWINV- VGASnoop- ParErr- Stepping- SERR+ FastB2B- DisINTx+
	Status: Cap+ 66MHz+ UDF- FastB2B- ParErr- DEVSEL=fast >TAbort- <TAbort- <MAbort- >SERR- <PERR- INTx-
	Latency: 0, Cache Line Size: 64 bytes
	Interrupt: pin A routed to IRQ 30
	Region 0: Memory at f7c00000 (64-bit, non-prefetchable) [size=128K]
	Region 2: I/O ports at d000 [size=32]
	Region 3: Memory at f7c20000 (64-bit, non-prefetchable) [size=16K]
	Capabilities: [40] Power Management version 3
	Capabilities: [50] MSI: Enable+ Count=1/1 Maskable- 64bit+
	Capabilities: [70] Express Endpoint, MSI 00
	Capabilities: [100] Advanced Error Reporting
	Kernel driver in use: igb
	Kernel modules: igb
```

Control 和 Status 两行逐项展示控制寄存器与状态寄存器中的特性开关，加号表示开启、减号表示关闭。Region 开头的几行是设备的内存和输入输出映射范围，说明网卡把寄存器映射到了哪些物理地址。Interrupt 一行说明中断引脚被路由到哪个中断号。Capabilities 列出了电源管理、消息信号中断、Express 端点和高级错误报告等能力。最后的 Kernel driver in use 是正在使用的驱动，这里是 igb。

**以树形拓扑展示总线结构**

用 -t 画出总线与桥接器的树，直观呈现设备的挂载层次。

```bash
lspci -t
```

输出：

```
-+-[0000:00]-+-00.0  Intel Corporation Xeon E7-8800/4800/2800/1400/1200/1100/5100/5200/7300/5400/5500/5600/6500/7500/3400/3600 Family Processor DMI2
           +-01.0-[01]--
           +-02.0-[02]--
           +-03.0-[03]----00.0  Intel Corporation 82576 Gigabit Network Connection
           +-1a.0  Intel Corporation 82801JI (ICH10 Family) USB2 EHCI Controller #2
           +-1b.0  Intel Corporation 82801JI (ICH10 Family) HD Audio Controller
           +-1d.0  Intel Corporation 82801JI (ICH10 Family) USB UHCI Controller #1
           +-1f.0  Intel Corporation 82801JIR (ICH10R) LPC Interface Controller
           +-1f.2  Intel Corporation 82801JI (ICH10 Family) SATA AHCI Controller
           \-1f.3  Intel Corporation 82801JI (ICH10 Family) SMBus Controller
```

最左边的 `-+-` 表示根节点，中括号里的 0000:00 是域号和总线号。每一行末尾的短横线加数字是设备号和功能号，例如 03.0 后面跟着的 `[03]----00.0` 表示这个桥后面挂着 3 号总线，总线上有 00.0 这个设备，也就是那块网卡。带连线的层级清楚地说明了网卡和声卡等设备分别经过哪个桥接入系统，这在排查设备为什么没有被识别时很有帮助。

**只看指定地址的设备**

用 -s 加上地址前缀，把范围缩小到某个总线或某个设备。

```bash
lspci -s 00:1f
```

输出：

```
00:1f.0 ISA bridge: Intel Corporation 82801JIR (ICH10R) LPC Interface Controller
00:1f.2 SATA controller: Intel Corporation 82801JI (ICH10 Family) SATA AHCI Controller
00:1f.3 SMBus: Intel Corporation 82801JI (ICH10 Family) SMBus Controller
```

地址中省略了功能号，因此 1f 号设备上的三个功能全部列了出来。如果写成 -s 00:1f.2，就只剩 SATA 控制器那一行。地址的各段都可以用星号通配，例如 -s 3: 表示 3 号总线上的所有设备。

**按厂商和设备编号筛选**

用 -d 加十六进制编号查找特定厂商的设备。

```bash
lspci -d 8086:
```

输出：

```
00:00.0 Host bridge: Intel Corporation Xeon E7-8800/4800/2800/1400/1200/1100/5100/5200/7300/5400/5500/5600/6500/7500/3400/3600 Family Processor DMI2 (rev 11)
00:1a.0 USB controller: Intel Corporation 82801JI (ICH10 Family) USB2 EHCI Controller #2
00:1b.0 Audio device: Intel Corporation 82801JI (ICH10 Family) HD Audio Controller
00:1f.2 SATA controller: Intel Corporation 82801JI (ICH10 Family) SATA AHCI Controller
03:00.0 Ethernet controller: Intel Corporation 82576 Gigabit Network Connection (rev 01)
```

8086 是英特尔的厂商编号，冒号后面留空表示不限定具体设备，于是所有英特尔的设备都被找出来。若写成 -d 8086:3a22，则只匹配编号为 3a22 的 SATA 控制器。

**查看设备由哪个驱动接管**

用 -k 直接查看每个设备对应的内核驱动。

```bash
lspci -k -s 03:00.0
```

输出：

```
03:00.0 Ethernet controller: Intel Corporation 82576 Gigabit Network Connection (rev 01)
	Subsystem: Intel Corporation Gigabit ET Dual Port Server Adapter
	Kernel driver in use: igb
	Kernel modules: igb
```

Kernel driver in use 表明这块网卡当前由 igb 驱动管理，Kernel modules 列出系统里能够驱动它的模块。如果设备没有绑定驱动，前一行会缺失，这通常意味着需要安装或加载相应模块。

**始终显示 PCI 域编号**

用 -D 把默认省略的域号补上。

```bash
lspci -D | head -3
```

输出：

```
0000:00:00.0 Host bridge: Intel Corporation Xeon E7-8800/4800/2800/1400/1200/1100/5100/5200/7300/5400/5500/5600/6500/7500/3400/3600 Family Processor DMI2 (rev 11)
0000:00:01.0 PCI bridge: Intel Corporation 7500/5520/5500/X58 I/O Hub PCI Express Root Port 1 (rev 13)
0000:00:02.0 PCI bridge: Intel Corporation 7500/5520/5500/X58 I/O Hub PCI Express Root Port 2 (rev 13)
```

地址从 00:00.0 变成 0000:00:00.0，最前面的四位是 PCI 域编号。只有单个域的机器上域号恒为 0000 所以平时被省略，多域系统上显式显示域号才能唯一确定设备位置。

**输出便于脚本解析的机器可读格式**

用 -vmm 输出以标签和值组成的详细记录，适合程序按字段提取。

```bash
lspci -vmm -s 00:1f.2
```

输出：

```
Slot:	00:1f.2
Class:	SATA controller
Vendor:	Intel Corporation
Device:	82801JI (ICH10 Family) SATA AHCI Controller
SVendor:	Intel Corporation
SDevice:	82801JI (ICH10 Family) SATA AHCI Controller
Rev:	02
ProgIf:	01
Driver:	ahci
Module:	ahci
```

每个设备是一段记录，标签与值之间用制表符分隔，段与段之间用空行隔开。Slot 总是第一条标签，Class、Vendor、Device 分别给出类别、厂商和设备名称，SVendor 与 SDevice 是子系统信息，Rev 是修订号，ProgIf 是编程接口，Driver 和 Module 与 -k 的输出对应。新版本的工具可能增加新的标签，写解析代码时应当忽略不认识的标签。
