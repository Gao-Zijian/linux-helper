# lsusb

## 功能

列出系统USB总线上所有设备及其控制器的详细信息

## 基本用法

```bash
lsusb [选项]
```

lsusb 把系统里所有 USB 总线以及挂在这些总线上的设备列出来。它通过读取保存设备描述的内核接口来获取信息，再借助硬件数据库把十六进制的厂商编号和产品编号翻译成容易读懂的名称。不带选项时，每个设备显示为一行，依次给出总线编号、设备编号、厂商与产品的十六进制编号，以及对应的名称文字。这里的总线编号是主机控制器在系统中的序号，设备编号则是设备插入后在该总线上分配到的序号，两者合起来可以在这一刻唯一确定一个设备。

输出里那些名为 root hub 的项是根集线器，它们并不是外接的硬件，而是主机控制器本身呈现出来的逻辑设备。每条 USB 总线都有一个根集线器，作为这条总线的最上层节点，其他设备都通过它或它下面的外部集线器接入。厂商编号和产品编号非常重要，前者由标准组织分配给厂商，后者由厂商自己定义，两者成对出现就能精确标识一款设备。名称一栏来自硬件数据库，新设备或没有收录的设备可能只显示编号，或者显示为未知设备。

选项可以分成几类。-t 把设备按物理连接关系组织成树，能看出哪个设备插在哪个集线器的哪个端口上；-v 展开设备的各种描述符，包括 USB 版本、设备类别、厂商与产品编号、制造商与产品字符串、配置与接口以及端点信息。-s 按总线号和设备号筛选，号数用十进制，可以只给其中一个；-d 按厂商与产品编号筛选，编号用十六进制。-D 允许直接从指定的设备文件读取信息而不是扫描所有设备，需要特权。-t 和 -v 可以叠加使用，叠加后 -v 出现两次还能得到更详细的树形内容。

使用时要清楚，总线编号和设备编号会在系统启动或设备重新插拔后发生变化，写脚本时不应当把它们当作设备的固定标识。相比之下，厂商与产品编号以及设备在树中的接口类别更稳定，适合用来做匹配判断。另外，详细的描述符信息里会出现很多 bLength、bDescriptorType 这样的字段，它们是 USB 规范定义的描述符结构成员，开头的小写字母 b 表示一个字节、w 表示两个字节，日常排查只需关注 USB 版本、设备类别、厂商产品编号和驱动名称等少数几项即可。

## 常用选项

- `-v` / `--verbose`：显示设备的详细信息，把设备描述符、配置描述符、接口描述符和端点描述符逐项打印出来，包括 USB 版本、设备类别、制造商与产品字符串等。这个选项可以和 -t 一起使用。

- `-t` / `--tree`：按物理层级把 USB 设备画成一棵树，展示总线、端口、集线器和连接在后面的设备。连续使用两次 -v 能进一步提高树的详细程度。

- `-s` `[[总线]:][设备号]`：只显示指定总线或设备号的设备。总线号和设备号都用十进制表示，可以只写其中一个，例如 -s 002:4 表示 2 号总线上编号为 4 的设备，-s 002: 表示整条 2 号总线。

- `-d` `[厂商]:[产品]`：只显示指定厂商编号和产品编号的设备，两个编号都用十六进制表示，可以省略其中一部分。例如 -d 046d: 表示罗技公司的所有设备。

- `-D` `设备文件`：不扫描标准设备目录，而是只读取指定设备文件的信息，例如 /dev/bus/usb/001/004。这个选项会输出类似 -v 的详细信息，通常需要特权才能读取。

- `-V` / `--version`：显示 lsusb 工具自身的版本信息并退出。

需要说明的是，有些字母在其他总线查看工具里表示"按总线编号缩小范围"或"按设备文件路径读取"，但它们并不是 lsusb 的选项。lsusb 中达到同样目的的做法是使用 -s 并在冒号前写上总线号，例如 -s 001: 表示只看 1 号总线；按设备文件读取信息则用 -D 选项，后面跟 /dev/bus/usb 目录下对应的设备文件。

## 常用用法示例

**列出所有 USB 设备**

不带选项直接运行，得到所有总线上设备的清单。

```bash
lsusb
```

输出：

```
Bus 001 Device 001: ID 1d6b:0002 Linux Foundation 2.0 root hub
Bus 001 Device 002: ID 1d6b:0003 Linux Foundation 3.0 root hub
Bus 001 Device 003: ID 8087:0026 Intel Corp. AX201 Bluetooth
Bus 001 Device 004: ID 0bda:b009 Realtek Semiconductor Corp. 802.11ac NIC
Bus 002 Device 001: ID 1d6b:0001 Linux Foundation 1.1 root hub
Bus 002 Device 002: ID 0781:5581 SanDisk Corp. Ultra
Bus 003 Device 001: ID 1d6b:0001 Linux Foundation 1.1 root hub
Bus 003 Device 002: ID 046d:c52b Logitech, Inc. Unifying Receiver
```

逐字段解释如下。Bus 001 是总线编号，Device 002 是设备在这条总线上的编号。ID 1d6b:0003 是厂商编号与产品编号，中间用冒号分隔，都是十六进制数；1d6b 是 Linux 基金会的编号，0003 对应 USB 3.0 根集线器。后面的 Linux Foundation 3.0 root hub 是从硬件数据库查到的名称。可以看到三条总线各自都有编号为 1 的根集线器，分别对应 2.0、3.0 和 1.1 规范，它们是主机控制器的逻辑表示。总线 001 上还有蓝牙适配器和无线网卡，总线 002 上插着一个闪存盘，总线 003 上是一个罗技无线接收器。设备编号会随插拔顺序变化，重新插一次可能变成另一个数字。

**以树形结构展示连接层级**

用 -t 把设备按端口和集线器的实际连接关系画成树。

```bash
lsusb -t
```

输出：

```
/:  Bus 01.Port 1: Dev 1, Class=root_hub, Driver=xhci_hcd/16p, 480M
    |__ Port 3: Dev 2, If 0, Class=Wireless, Driver=btusb, 12M
    |__ Port 5: Dev 4, If 0, Class=Vendor Specific Class, Driver=r8152, 480M
/:  Bus 02.Port 1: Dev 1, Class=root_hub, Driver=xhci_hcd/10p, 5000M
    |__ Port 4: Dev 2, If 0, Class=Mass Storage, Driver=usb-storage, 5000M
/:  Bus 03.Port 1: Dev 1, Class=root_hub, Driver=ehci-pci/2p, 480M
    |__ Port 2: Dev 2, If 0, Class=Human Interface Device, Driver=usbhid, 12M
        |__ Port 1: Dev 3, If 0, Class=Human Interface Device, Driver=usbhid, 12M
```

每行开头的斜杠表示 USB 总线的根。Bus 01 后面的 Port 1 和 Dev 1 是根集线器所在的端口和设备编号，Class=root_hub 说明这是根集线器，Driver=xhci_hcd/16p 表示由可扩展主机控制器驱动管理且有 16 个端口，末尾的 480M 是这条总线的速率。带竖线和下划线的行是接在下一层的设备，Port 3 说明它插在根集线器的第 3 个端口上，Class=Wireless 是设备类别，Driver=btusb 是内核驱动，12M 是设备实际协商到的速率。最后一条总线上出现了再下一层的缩进，说明那里接了一个外部集线器，集线器后面又连着另一个设备。这棵树在排查设备到底接在哪个端口、速率是否达标时非常直观。

**查看设备的详细描述符**

用 -v 加上 -s 限定设备，展开完整的描述符信息。

```bash
lsusb -v -s 001:002
```

输出（节选）：

```
Bus 001 Device 002: ID 1d6b:0003 Linux Foundation 3.0 root hub
Device Descriptor:
  bLength                18
  bDescriptorType         1
  bcdUSB               3.00
  bDeviceClass            9 Hub
  bDeviceSubClass         0
  bDeviceProtocol         3
  bMaxPacketSize0         9
  idVendor           0x1d6b Linux Foundation
  idProduct          0x0003 3.0 root hub
  bcdDevice            5.15
  iManufacturer           3 Linux 5.15.0-88-generic xhci-hcd
  iProduct                2 xHCI Host Controller
  iSerial                 1 0000:00:14.0
  bNumConfigurations      1
  Configuration Descriptor:
    bLength                 9
    bDescriptorType         2
    wTotalLength       0x0019
    bNumInterfaces          1
    bConfigurationValue     1
    bmAttributes         0xe0
      Self Powered
      Remote Wakeup
    MaxPower                0mA
    Interface Descriptor:
      bLength                 9
      bDescriptorType         4
      bInterfaceNumber        0
      bInterfaceClass         9 Hub
      bInterfaceProtocol      1 Full speed (or root) hub
      bNumEndpoints           1
      Endpoint Descriptor:
        bLength                 7
        bDescriptorType         5
        bEndpointAddress     0x81  EP 1 IN
        bmAttributes            3
          Transfer Type            Interrupt
        wMaxPacketSize     0x0004  1x 4 bytes
        bInterval              12
```

重点看几项。bcdUSB 为 3.00，说明这个设备遵循 USB 3.0 规范。bDeviceClass 为 9 表示设备类别是集线器。idVendor 和 idProduct 与默认输出里的 ID 一致，分别是 1d6b 和 0003。iManufacturer、iProduct 和 iSerial 是从设备读取的字符串，这里显示内核版本、主机控制器名称和它的 PCI 地址。bNumConfigurations 说明设备提供一种配置。配置描述符里列出接口数量和供电属性，Self Powered 表示设备自供电。接口描述符的 bInterfaceClass 仍为 9，端点描述符中的 bEndpointAddress 为 0x81 表示这是编号为 1 的输入端点，传输类型是中断传输，主机靠它感知集线器端口上的插拔变化。

**按总线和设备编号筛选**

用 -s 只看某条总线上的某个设备。

```bash
lsusb -s 002:002
```

输出：

```
Bus 002 Device 002: ID 0781:5581 SanDisk Corp. Ultra
```

这里给的总线号 002 和设备号 2 都是十进制，与输出中显示的数字直接对应。若写成 -s 002:，就会列出 2 号总线上的全部设备，包括那条总线的根集线器。若省略总线号只写 -s :2，则列出各条总线上编号为 2 的设备。

**按厂商与产品编号筛选**

用 -d 加十六进制编号查找指定的设备型号。

```bash
lsusb -d 046d:c52b
```

输出：

```
Bus 003 Device 002: ID 046d:c52b Logitech, Inc. Unifying Receiver
```

046d 是罗技的厂商编号，c52b 是这款无线接收器的产品编号。这两个编号来自设备本身，不会因为换插到别的 USB 端口而改变，所以适合写进脚本做精确匹配。只用厂商编号时写 -d 046d: 即可列出该厂商的全部设备。

**查看某条总线上的全部设备**

只给出总线号，观察一条特定总线的设备构成。

```bash
lsusb -s 001:
```

输出：

```
Bus 001 Device 001: ID 1d6b:0002 Linux Foundation 2.0 root hub
Bus 001 Device 002: ID 1d6b:0003 Linux Foundation 3.0 root hub
Bus 001 Device 003: ID 8087:0026 Intel Corp. AX201 Bluetooth
Bus 001 Device 004: ID 0bda:b009 Realtek Semiconductor Corp. 802.11ac NIC
```

同一条总线上既有 2.0 也有 3.0 的根集线器，这是因为现代主机控制器会为不同速率规范分别呈现一条逻辑总线。蓝牙适配器和无线网卡虽然是两个独立设备，却可能共用同一个无线芯片组，这在笔记本电脑上很常见。

**查看树形结构的详细信息**

把 -t 和 -v 叠加，让树里带上更详细的设备描述。

```bash
lsusb -tv
```

输出（节选）：

```
/:  Bus 01.Port 1: Dev 1, Class=root_hub, Driver=xhci_hcd/16p, 480M
    ID 1d6b:0002 Linux Foundation 2.0 root hub
    |__ Port 3: Dev 2, If 0, Class=Wireless, Driver=btusb, 12M
        ID 8087:0026 Intel Corp. AX201 Bluetooth
    |__ Port 5: Dev 4, If 0, Class=Vendor Specific Class, Driver=r8152, 480M
        ID 0bda:b009 Realtek Semiconductor Corp. 802.11ac NIC
```

相比只用 -t，每个设备下面多了一行 ID 与名称，这样既保留了连接层级，又能直接看到设备的具体型号。再多加一个 -v 会展开每个设备的完整描述符，输出量很大，一般只在深入分析设备问题时使用。

**从指定设备文件读取信息**

用 -D 直接读取某个设备的节点文件而不扫描全部总线。

```bash
lsusb -D /dev/bus/usb/002/002
```

输出（节选）：

```
Device: ID 0781:5581 SanDisk Corp. Ultra
Device Descriptor:
  bLength                18
  bDescriptorType         1
  bcdUSB               2.10
  bDeviceClass            0
  bDeviceSubClass         0
  bDeviceProtocol         0
  bMaxPacketSize0        64
  idVendor           0x0781 SanDisk Corp.
  idProduct          0x5581 Ultra
  bcdDevice            1.00
  iManufacturer           1 SanDisk
  iProduct                2 Ultra
  iSerial                 3 4C530001120714115271
  bNumConfigurations      1
```

路径中间的 002 是总线号，末尾的 002 是设备号，与默认输出中的 Bus 002 Device 002 对应。这种方式绕过了目录扫描，直接针对一个设备节点工作，在设备节点因权限受限而无法被常规扫描读取时很有用，不过读取完整描述符通常需要特权。bcdUSB 为 2.10 说明这个闪存盘遵循 USB 2.0 规范，iSerial 是它的序列号。

**结合 grep 快速定位设备**

把默认输出交给 grep 过滤，用厂商或类别关键字找到关心的设备。

```bash
lsusb | grep -i "storage\|SanDisk"
```

输出：

```
Bus 002 Device 002: ID 0781:5581 SanDisk Corp. Ultra
```

输出里只有闪存盘这一行。也可以用 grep 匹配厂商编号或产品编号来做更精确的过滤，例如 grep 0781: 同样能找到它。这种写法适合在脚本里快速判断某个设备是否已经接入。
