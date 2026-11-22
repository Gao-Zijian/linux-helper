# ifconfig

## 功能

配置和查看网络接口参数

## 基本用法

```bash
ifconfig [选项] [接口]
ifconfig [接口] [地址族] 参数...
```

ifconfig 是配置和查看网络接口的传统工具，最早的名字来自 network interface configuration。不带任何参数运行时，它会列出当前处于活动状态的接口及其详细情况，包括分配到的 IP 地址、子网掩码、广播地址、MAC 地址，以及收发数据包的各种计数。如果只想看某一个接口，在命令后面跟上接口名即可，例如 ifconfig eth0。

它的第二种用法是修改接口配置，这时在接口名后面给出具体的参数。最常见的操作是给接口设置 IP 地址和掩码，比如 ifconfig eth0 192.168.1.10 netmask 255.255.255.0，一条命令就完成了地址分配和掩码设置并顺带把接口启用。启停接口用 up 和 down，设置最大传输单元用 mtu，开关混杂模式用 promisc 和 -promisc，添加或删除地址用 add 和 del。这些参数可以组合使用，按需要拼接在接口名之后。

ifconfig 还能通过 -a 显示包括未启用在内的所有接口，通过 -s 输出类似简短统计表的列表，通过 -v 在出错时给出更详细的提示。在支持接口别名的系统上，可以用 eth0:0 这样的名字给同一块网卡绑定多个地址。

使用时要记住两点。一是修改类操作通常需要管理员权限，普通用户只能查看。二是通过 ifconfig 做的改动只作用于当前运行状态，系统重启或网络服务重启后就会丢失，永久配置要写进对应的网络配置文件。另外它显示的硬件地址受底层机制限制，通常只展示前 8 字节，对于 Infiniband 这类地址更长的设备信息不完整，查看链路层详情更适合用 ip link。

## 常用选项

命令级选项：

- `-a`：显示所有当前存在的接口，包括那些处于 down 状态、默认不会列出的接口，检查某块网卡是否存在时很有用。

- `-s`：以简短列表的形式显示接口统计，输出风格类似 netstat -i，只给出每个接口的收发包概况，适合快速浏览。

- `-v`：对某些错误条件输出更详细的信息，排障时帮助定位为什么某次配置失败。

- `interface`：指定要查看或配置的接口名，通常是驱动名加编号，例如 eth0 表示第一个以太网接口，支持别名时还能写 eth0:0 表示 eth0 的第一个别名。删除别名接口可用 ifconfig eth0:0 down。

地址族参数（放在接口名后，用于指定如何解码和显示地址）：

- `inet`：TCP/IP 协议族，也就是 IPv4，是默认的地址族。

- `inet6`：IPv6 协议族，处理 IPv6 地址时需要显式给出或由地址自动判定。

- `ax25`：AMPR 分组无线协议。

- `ddp`：AppleTalk Phase 2 协议。

- `ipx`：Novell IPX 协议。

- `netrom`：AMPR NET/ROM 协议。

接口配置参数（可用 - 前缀禁用对应特性）：

- `up`：激活接口，让它进入可用状态。给接口分配地址时会隐式地把它设为 up；在别名后加 -（如 eth0:0-）可抑制这一行为。

- `down`：停用接口，关闭对应驱动。也可用来删除别名接口，例如 ifconfig eth0:0 down。

- `arp`：在该接口上启用 ARP 协议；`-arp` 则禁用 ARP。

- `promisc`：开启混杂模式，让接口接收网络上经过的所有数据包而不只是发给本机的；`-promisc` 关闭混杂模式。抓包工具通常会自动开启它。

- `allmulti`：开启组播混杂模式，让接口接收网络上所有的组播包；`-allmulti` 关闭该模式。

- `mtu M`：把接口的最大传输单元设置为 M 字节，调整这个值会影响单次传输能承载的数据量。

- `address`：分配给该接口的 IP 地址，直接跟在接口名后即可，是设置 IPv4 地址最简洁的写法。

- `netmask addr`：设置接口的网络掩码。默认值通常按 IP 地址所属的 A、B、C 类推导，也可以指定任意掩码值。

- `broadcast [addr]`：给定地址时设置接口的广播地址；不给地址时则设置 IFF_BROADCAST 标志。`-broadcast [addr]` 用来清除该标志。

- `add addr/prefixlen`：向接口添加一个地址，prefixlen 是前缀长度，常用于给同一接口追加 IPv6 地址。

- `del addr/prefixlen`：从接口删除一个地址，写法与 add 对应。

- `dstaddr addr`：设置点对点链路远端的 IP 地址，这个关键字已废弃，应改用 pointopoint。

- `pointopoint [addr]`：启用点对点模式，表示两台机器之间的直接链路；给定地址时同时设置链路对端的协议地址。`-pointopoint [addr]` 用来清除该标志。

- `hw hwclass hwaddr`：设置接口的硬件地址，前提是驱动支持。hwclass 可以是 ether（以太网）、ax25、ARCnet、netrom，hwaddr 是可打印的硬件地址字符串。

- `multicast`：设置接口的组播标志，通常由驱动自动设置，一般无需手动干预。

- `txqueuelen length`：设置接口的发送队列长度。对低速高延迟设备可设小一些，避免大批量传输影响 telnet 这类交互流量。

- `irq I`：设置设备使用的中断线编号，并非所有设备都支持动态修改 IRQ。

- `io_addr Mem`：设置设备在 I/O 空间中的起始地址，只有少数老旧设备需要。

- `mem_start Mem`：设置设备使用的共享内存起始地址，同样只有老旧设备需要。

- `media type`：设置设备使用的物理端口或介质类型，常见值有 10base2、10baseT、AUI，auto 表示让驱动自动检测；不是所有驱动都支持。

- `tunnel ::aa.bb.cc.dd`：创建一个新的 SIT（IPv6-over-IPv4）设备，并建立到指定目标的隧道。

- `name newname`：把接口改名，前提是接口必须先处于关闭状态。

## 常用用法示例

**查看所有活动接口**

不带参数直接运行，列出当前启用的接口的完整信息，这是最常用的查看方式。

```bash
ifconfig
```

输出（典型）：

```
enp0s3: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet 10.0.2.15  netmask 255.255.255.0  broadcast 10.0.2.255
        inet6 fe80::a00:27ff:fe3c:9a1f  prefixlen 64  scopeid 0x20<link>
        ether 08:00:27:3c:9a:1f  txqueuelen 1000  (Ethernet)
        RX packets 124531  bytes 8912345 (8.4 MiB)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 98712  bytes 2345678 (2.2 MiB)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0

lo: flags=73<UP,LOOPBACK,RUNNING>  mtu 65536
        inet 127.0.0.1  netmask 255.0.0.0
        inet6 ::1  prefixlen 128  scopeid 0x10<host>
        loop  txqueuelen 1000  (Local Loopback)
        RX packets 320  bytes 24560 (23.9 KiB)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 320  bytes 24560 (23.9 KiB)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
```

逐字段解释：

- `enp0s3` 是接口名，`lo` 是回环接口。
- `flags=4163<UP,BROADCAST,RUNNING,MULTICAST>` 中的 flags 是接口标志位，UP 表示接口已启用，BROADCAST 表示支持广播，RUNNING 表示接口正在运行，MULTICAST 表示支持组播；lo 上的 LOOPBACK 表示回环。
- `mtu 1500` 是最大传输单元，lo 的 65536 是回环接口特有的大数值。
- `inet 10.0.2.15` 是接口的 IPv4 地址。
- `netmask 255.255.255.0` 是子网掩码。
- `broadcast 10.0.2.255` 是广播地址。
- `inet6 fe80::...` 是 IPv6 地址，`prefixlen 64` 是它的前缀长度，`scopeid 0x20<link>` 表示作用域为链路。
- `ether 08:00:27:3c:9a:1f` 是以太网的硬件地址也就是 MAC 地址，lo 上对应显示为 loop 表示回环设备没有真实 MAC。
- `txqueuelen 1000` 是发送队列长度，`(Ethernet)` 表明接口类型是以太网。
- `RX packets 124531` 是接收的数据包总数，`bytes 8912345` 是接收的总字节数。
- `RX errors 0` 是接收时出错的包数，`dropped 0` 是被丢弃的包数，`overruns 0` 是因缓冲区溢出丢失的包数，`frame 0` 是帧格式错误的包数。
- `TX packets 98712` 是发送的数据包总数，`bytes 2345678` 是发送的总字节数。
- `TX errors 0` 是发送出错的包数，`dropped 0` 是被丢弃的发送包数，`carrier 0` 是载波错误数，`collisions 0` 是冲突次数。

持续观察 errors、dropped、collisions 是否在增长，是判断网卡或链路健康状况的常用手段。

**查看所有接口包括未启用的**

用 -a 把 down 掉的接口也列出来，确认某块网卡是否被系统识别时很有用。

```bash
ifconfig -a
```

输出除了活动接口外，还会出现处于 down 状态的接口，这些接口没有 inet 地址行，flags 中也不含 UP 和 RUNNING。

**显示简短统计列表**

-s 输出每个接口的收发包概况，比完整输出紧凑得多。

```bash
ifconfig -s
```

输出：

```
Iface      MTU    RX-OK RX-ERR RX-DRP RX-OVR    TX-OK TX-ERR TX-DRP TX-OVR Flg
enp0s3     1500   124531      0      0      0    98712      0      0      0 BMRU
lo        65536      320      0      0      0      320      0      0      0 LRU
```

各列依次是接口名、MTU、接收成功包数 RX-OK、接收错误 RX-ERR、接收丢弃 RX-DRP、接收溢出 RX-OVR、发送成功 TX-OK、发送错误 TX-ERR、发送丢弃 TX-DRP、发送溢出 TX-OVR 和标志 Flg。

**只查看某一个接口**

在命令后跟接口名，输出就只包含这块网卡，信息更聚焦。

```bash
ifconfig enp0s3
```

输出格式与不带参数时该接口的那一段完全一致，不会显示其他接口。

**停用和启用接口**

down 和 up 用来临时关闭或开启接口，效果立即生效。

```bash
sudo ifconfig enp0s3 down
sudo ifconfig enp0s3 up
```

执行后可再次用 ifconfig enp0s3 观察 flags 中 UP 和 RUNNING 标志是否消失或恢复。远程操作时误停当前使用的接口会导致连接中断，需要谨慎。

**给接口设置 IP 地址和掩码**

直接在接口名后写地址并用 netmask 指定掩码，是最常见的配置写法。

```bash
sudo ifconfig enp0s3 192.168.1.10 netmask 255.255.255.0
```

这条命令会把 enp0s3 的地址设为 192.168.1.10、掩码设为 255.255.255.0，并自动把接口启用。原来的旧地址会被这个新地址替换，而不是叠加。

**只修改子网掩码**

如果地址不变只想改掩码，可以只给 netmask 参数。

```bash
sudo ifconfig enp0s3 netmask 255.255.0.0
```

执行后用 ifconfig enp0s3 确认 netmask 字段已经更新。掩码写错会导致网络连通性异常，修改前要确认网段规划。

**设置广播地址**

用 broadcast 指定该接口使用的广播地址。

```bash
sudo ifconfig enp0s3 broadcast 192.168.1.255
```

随后查看输出中的 broadcast 字段应变成 192.168.1.255。多数情况下系统能根据地址和掩码自动推导广播地址，无需手动设置。

**修改 MTU 值**

用 mtu 调整接口的最大传输单元，隧道或特殊网络环境常需要减小它。

```bash
sudo ifconfig enp0s3 mtu 1400
```

执行后输出里的 mtu 字段变为 1400。PPPoE、VPN 等场景常把 MTU 调小以避免分片，普通以太网保持默认 1500 即可。

**开启和关闭混杂模式**

promisc 让网卡接收网络上所有数据包，抓包分析时必须开启，用完应及时关闭。

```bash
sudo ifconfig enp0s3 promisc
sudo ifconfig enp0s3 -promisc
```

开启后 flags 中出现 PROMISC 标志；-promisc 则把它关掉。混杂模式会让网卡接收大量原本不属于本机的包，增加系统负载，也可能带来安全风险，不宜长期开启。

**添加一个地址**

add 用于给接口追加地址而不覆盖已有地址，IPv6 场景中特别常用。

```bash
sudo ifconfig enp0s3 add 2001:db8::1/64
```

这条命令给 enp0s3 增加一个 IPv6 地址，原有地址保持不变。删除时用 del 加同样的地址和前缀：sudo ifconfig enp0s3 del 2001:db8::1/64。

**修改 MAC 地址**

hw ether 用来改变接口的硬件地址，前提是该网卡驱动支持修改。

```bash
sudo ifconfig enp0s3 down
sudo ifconfig enp0s3 hw ether 00:11:22:33:44:55
sudo ifconfig enp0s3 up
```

修改 MAC 通常需要先把接口停用，改完再启用。执行后 ifconfig enp0s3 的 ether 字段会显示新地址。部分虚拟网卡和较老驱动不支持此操作，会报错。

**调整发送队列长度**

txqueuelen 用来改变接口的发送队列长度，低速高延迟链路调小有助于改善交互体验。

```bash
sudo ifconfig enp0s3 txqueuelen 200
```

执行后 txqueuelen 字段变为 200。普通以太网很少需要调整，主要用在拨号、ISDN 这类慢速设备上。

**使用详细输出模式**

-v 在配置出错时给出更详细的说明，帮助判断失败原因。

```bash
ifconfig -v enp0s3
```

正常情况下输出与普通查看基本一致，当接口不存在或参数有误时会附带更多诊断文字。

**创建接口别名绑定多个地址**

在支持别名的系统上，可以用接口名加冒号编号的方式给同一块网卡配第二个地址。

```bash
sudo ifconfig enp0s3:0 192.168.1.20 netmask 255.255.255.0
ifconfig enp0s3:0
```

第二条命令能看到别名的配置信息。要删除别名用 sudo ifconfig enp0s3:0 down；注意删除某个接口的第一个主地址时，同一网段下的所有别名也会被一起删除。

**注意配置的临时性**

ifconfig 的所有修改都只在当前运行内核中有效，不会写入磁盘。

```bash
sudo ifconfig enp0s3 192.168.1.10 netmask 255.255.255.0
sudo systemctl restart NetworkManager
ifconfig enp0s3
```

重启网络服务后再查看，之前手工设置的地址就会被配置文件中的设置覆盖或消失。要永久生效，必须修改 /etc/network/interfaces、NetworkManager 连接或其他发行版提供的持久化配置。

需要补充的是，ifconfig 属于较早一代的网络工具集，现代的 ip 命令已经能完成它的全部功能并且在持续维护，官方发行版也逐渐不再默认安装它。但由于它历史悠久、语法直观，至今仍有大量运维脚本、教程和旧系统在使用，因此了解它依然很有实际价值。
