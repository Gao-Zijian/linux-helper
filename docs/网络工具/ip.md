# ip

## 功能

显示和操作网络接口路由表及隧道

## 基本用法

```bash
ip [选项] 对象 {命令 | help}
```

ip 是 Linux 上统一管理网络的核心工具，它把过去分散在好几个程序里的功能整合到一条命令中。它的运用方式很有规律，先给出一个"对象"告诉它要操作哪一类东西，再给出"命令"告诉它要做什么。常用的对象包括 link 代表网络接口设备本身，addr 代表接口上的 IP 地址，route 代表路由表条目，neigh 代表邻居表也就是 ARP 缓存，rule 代表策略路由规则，此外还有 tunnel、tuntap、monitor 等。命令则通常是 show 或 list 用来查看，add 用来新增，del 用来删除，set 用来修改属性。对象名和命令都能缩写，比如 addr 可以简写成 a 或 address，neigh 也能写成 neighbour。

最典型的场景是查看当前网络状态。直接敲 ip addr 会列出所有接口的 IP 地址、MAC 地址和各种标志，敲 ip route 会显示内核的路由表，告诉你去往某个目标该走哪个网关、从哪个接口出去。排障时先看地址有没有拿到、接口是不是 UP、默认路由在不在，往往就能定位大部分网络问题。想让某个接口临时启用或停用，用 ip link set 接口名 up 或 down；想临时给接口加一个 IP，用 ip addr add 地址 dev 接口；想加一条静态路由，用 ip route add 目标 via 网关 dev 接口。

修改类的操作需要注意两点。一是这些改动直接作用于内核，立即生效但都是临时的，系统重启或者网络服务重启后会丢失，要永久保存必须写进发行版对应的网络配置文件或者使用 NetworkManager 之类的工具。二是增删地址和路由通常需要管理员权限，普通用户只能查看。ip 还擅长一次性批量处理，比如 ip addr flush 可以清掉某个接口上的所有地址，配合 -4 或 -6 就能只处理 IPv4 或只处理 IPv6。

查看输出时可以用一些选项改变呈现方式，让结果更易读或更便于脚本处理。-br 让地址和接口信息压缩成简短的表格，-j 把结果输出成 JSON 供程序解析，-s 追加统计信息，-n 后面跟命名空间名字可以切换到指定的网络命名空间去执行。这些选项放在对象前面，属于全局参数。

## 常用选项

全局选项（放在对象之前）：

- `-V`、`-Version`：打印 ip 工具的版本号并退出，用于确认当前安装的版本。

- `-h`、`-human`、`-human-readable`：把统计数字按人类可读的方式显示，自动带上 K、M、G 这类单位后缀，查看流量计数时更直观。

- `-b`、`-batch <文件名>`：从指定文件或标准输入读取一批命令依次执行，遇到第一条错误就停止，用于批量自动化配置。

- `-force`：配合 -b 使用，遇到错误时不中止，继续执行后续命令，但只要有命令出错，最终返回码仍不为零。

- `-s`、`-stats`、`-statistics`：输出更详细的信息，通常是统计数据或时间值；这个选项出现两次或更多时信息量进一步增加，常和 ip link、ip addr 搭配看收发包计数。

- `-d`、`-details`：输出更详细的说明，显示比默认更多的字段细节。

- `-l`、`-loops <数量>`：指定执行 ip address flush 时放弃前的最大循环次数，默认是 10，设为 0 表示一直循环直到地址全部清除。

- `-f`、`-family <协议族>`：指定要使用的协议族，取值可以是 inet、inet6、bridge、mpls 或 link；不指定时 ip 会根据其他参数推断，推断不出来就回退到默认值。link 是特殊值，表示不涉及网络协议。

- `-4`：`-family inet` 的简写，只处理 IPv4 相关对象。

- `-6`：`-family inet6` 的简写，只处理 IPv6 相关对象。

- `-B`：`-family bridge` 的简写，处理桥接相关对象。

- `-M`：`-family mpls` 的简写，处理 MPLS 相关对象。

- `-0`：`-family link` 的简写，表示不涉及网络协议。

- `-o`、`-oneline`：把每条记录压缩输出到单独一行，用反斜杠代替换行符，方便用 wc 统计行数或用 grep 过滤。

- `-r`、`-resolve`：用系统的名称解析服务把主机地址反查成域名显示，可能因为 DNS 查询而变慢。

- `-n`、`-netns <名称>`：切换到指定的网络命名空间去执行命令，本质上是 `ip netns exec 名称 ip ...` 的简化写法。注意这里的 -n 是命名空间，不是数字化的意思。

- `-N`、`-Numeric`：直接打印协议、作用域、dsfield 等的数字值，而不是转换成易读的名字。

- `-a`、`-all`：对所有对象执行指定的命令，是否支持取决于具体对象。

- `-c`、`-color[=always|auto|never]`：控制彩色输出。省略参数或写 always 时始终着色，auto 时仅在标准输出是终端才着色，never 时禁用；如果同时用了 -json 则该选项被忽略。

- `-t`、`-timestamp`：配合 monitor 使用时显示当前时间。

- `-ts`、`-tshort`：类似 -timestamp，但使用更简短的时间格式。

- `-rc`、`-rcvbuf <大小>`：设置 netlink 套接字的接收缓冲区大小，默认是 1MB，处理大量对象时可适当调大避免丢消息。

- `-iec`：以 IEC 单位显示人类可读的速率，例如 1Ki 代表 1024，而不是 1000。

- `-br`、`-brief`：只打印基本信息并以表格形式呈现，提高可读性，目前仅 ip addr show、ip link show 和 ip neigh show 支持。

- `-j`、`-json`：以 JSON 格式输出结果，便于程序解析，自动输出紧凑格式。

- `-p`、`-pretty`：让 JSON 输出带缩进和换行，便于人阅读，通常和 -j 一起使用。

- `-echo`：请求内核把刚应用的配置回显出来，用于确认配置是否真正生效。

常用对象（object）：

- `link`：网络设备，用于查看和改动接口本身的属性，如启停、改名、改 MAC、改 MTU。

- `addr`（`address`、`a`）：设备上的协议地址，也就是接口上配置的 IPv4 或 IPv6 地址。

- `addrlabel`：协议地址选择的标签配置。

- `route`：路由表条目，用于查看和增删路由。

- `rule`：路由策略数据库中的规则，用于实现基于源地址等条件的策略路由。

- `neigh`（`neighbor`、`neighbour`）：邻居表条目，管理 ARP（IPv4）或 NDISC（IPv6）缓存。

- `tunnel`：IP 上的隧道，用于创建和管理 GRE、SIT 等隧道接口。

- `tuntap`：管理 TUN/TAP 虚拟网络设备。

- `monitor`：持续监听 netlink 消息，实时观察网络对象的变化，如接口上下线、地址变动、路由更新。

- `maddress`：组播地址。

- `mroute`、`mrule`：组播路由缓存条目和组播策略路由规则。

- `netns`：管理网络命名空间。

- `xfrm`：管理 IPsec 安全策略。

- `help`：显示帮助信息，任何对象后跟 help 都会列出该对象可用的命令与语法。

## 常用用法示例

**查看所有接口的 IP 地址**

不带参数时 ip addr 列出所有接口的地址信息，这是排查网络时最常用的一条命令。

```bash
ip addr
```

输出（典型）：

```
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host
       valid_lft forever preferred_lft forever
2: enp0s3: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
    link/ether 08:00:27:3c:9a:1f brd ff:ff:ff:ff:ff:ff
    inet 10.0.2.15/24 brd 10.0.2.255 scope global dynamic enp0s3
       valid_lft 86342sec preferred_lft 86342sec
    inet6 fe80::a00:27ff:fe3c:9a1f/64 scope link
       valid_lft forever preferred_lft forever
```

逐字段解释：

- `1:`、`2:` 是接口的索引号，内核给每个接口分配的唯一编号。
- `lo`、`enp0s3` 是接口名，lo 是回环接口，enp0s3 是一块按可预测命名规则命名的以太网卡。
- `<BROADCAST,MULTICAST,UP,LOWER_UP>` 是接口标志，BROADCAST 表示支持广播，MULTICAST 表示支持组播，UP 表示接口已被启用，LOWER_UP 表示物理链路已连通（网线插着、对端有信号）。
- `mtu 1500` 是该接口的最大传输单元，即一次能承载的最大数据包字节数。
- `qdisc fq_codel` 是接口的队列调度规则，这里用的是 fq_codel 算法；lo 上是 noqueue 表示不排队。
- `state UP` 是接口的运行状态，UP 表示可正常工作，DOWN 表示未启用，UNKNOWN 常见于回环接口。
- `group default` 表示接口所属的接口组，这里是默认组。
- `qlen 1000` 是发送队列的长度。
- `link/ether 08:00:27:3c:9a:1f brd ff:ff:ff:ff:ff:ff` 是链路层信息，ether 表明是以太网，前面是这块网卡的 MAC 地址，brd 后面是广播 MAC 地址。
- `inet 10.0.2.15/24` 是一个 IPv4 地址及 CIDR 前缀长度，/24 相当于子网掩码 255.255.255.0。
- `brd 10.0.2.255` 是该网段的广播地址。
- `scope global` 是地址作用域，global 表示全局有效可用来对外通信，host 表示仅主机内部有效，link 表示仅在本链路有效。
- `dynamic` 表示这个地址是 DHCP 动态获取的；静态配置的地址通常没有这个词或显示为 permanent。
- 末尾的 `enp0s3` 再次标明该地址所属接口。
- `valid_lft 86342sec` 和 `preferred_lft 86342sec` 是地址的有效生存期和首选生存期，倒计时结束后 DHCP 地址会续租或失效；forever 表示永不过期。
- `inet6 fe80::.../64 scope link` 是 IPv6 链路本地地址，fe80 开头，只在本地链路有效。

**用简洁模式查看地址**

接口多的时候完整输出很长，-br 把每个接口压成一行，只留最关键的信息，适合快速浏览。

```bash
ip -br addr
```

输出：

```
lo               UNKNOWN        127.0.0.1/8 ::1/128
enp0s3           UP             10.0.2.15/24 fe80::a00:27ff:fe3c:9a1f/64
```

每行依次是接口名、运行状态、以及分配给它的 IP 地址。注意 lo 显示 UNKNOWN 属正常现象。

**只看 IPv4 或只看 IPv6 地址**

用 -4 或 -6 过滤输出，在只关心某一协议族时很省事。

```bash
ip -4 addr
ip -6 addr
```

第一条只显示 IPv4 地址，第二条只显示 IPv6 地址，其余格式与 ip addr 完全相同。

**查看所有接口的链路层信息**

ip link 关注接口本身而不是上面的 IP，适合确认接口是否存在、是否启用、MAC 是多少。

```bash
ip link show
```

输出：

```
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN mode DEFAULT group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
2: enp0s3: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP mode DEFAULT group default qlen 1000
    link/ether 08:00:27:3c:9a:1f brd ff:ff:ff:ff:ff:ff
```

各字段含义与上一示例相同，这里多了 `mode DEFAULT` 表示接口的工作模式为默认。

**查看接口的收发包统计**

加 -s 会在每个接口后面追加两行计数，分别统计接收和发送方向，排障时看 errors、dropped 是否增长很有用。

```bash
ip -s link show enp0s3
```

输出：

```
2: enp0s3: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP mode DEFAULT group default qlen 1000
    link/ether 08:00:27:3c:9a:1f brd ff:ff:ff:ff:ff:ff
    RX:  bytes    packets     errors    dropped    missed    mcast
         8912345    124531          0          0         0      142
    TX:  bytes    packets     errors    dropped    carrier    colls
         2345678     98712          0          0         0        0
```

RX 是接收方向，TX 是发送方向，bytes 是字节数，packets 是包数，errors 是错误包数，dropped 是被丢弃的包数；carrier 和 colls 分别是以太网载波错误和冲突次数。持续观察这些数字是否在异常增长，可以判断网卡或链路是否有问题。

**启用或停用某个接口**

用 ip link set 加 up 或 down 来临时启停接口，效果等同于插拔网线的软件版本。

```bash
sudo ip link set enp0s3 down
sudo ip link set enp0s3 up
```

执行后可用 ip link show enp0s3 确认 state 是否从 DOWN 变为 UP。注意这属于临时改动，重启后接口状态由系统配置决定。

**临时给接口添加 IP 地址**

给接口加地址的写法是 ip addr add 地址/前缀 dev 接口，加完立即生效。

```bash
sudo ip addr add 192.168.1.10/24 dev enp0s3
```

随后用 ip addr show enp0s3 能看到新加的 `inet 192.168.1.10/24 scope global enp0s3`。注意原地址不会被覆盖，新地址是叠加的；这种改动重启即失效。

**删除接口上的 IP 地址**

把 add 换成 del，地址和掩码要和添加时一致才能精确删掉。

```bash
sudo ip addr del 192.168.1.10/24 dev enp0s3
```

如果接口上有多个地址，删除其中一个不会影响其他地址。

**清空接口上的所有地址**

flush 会清掉指定接口上的全部地址，配合 -4 可只清 IPv4，操作时务必确认接口名，以免误断连接。

```bash
sudo ip -4 addr flush dev enp0s3
```

这条命令会移除 enp0s3 上所有 IPv4 地址。通过 SSH 远程操作时如果清掉了正在用的地址，会立刻断开连接，要格外小心。

**查看路由表**

ip route 列出内核路由表，决定去往各目标的数据包从哪走，这是排查"网络不通"的关键一步。

```bash
ip route
```

输出（典型）：

```
default via 10.0.2.2 dev enp0s3 proto dhcp metric 100
10.0.2.0/24 dev enp0s3 proto kernel scope link src 10.0.2.15
169.254.0.0/16 dev enp0s3 scope link metric 1000
```

逐字段解释：

- 第一行 `default` 表示默认路由，当目标地址不匹配任何其他条目时走这条，也就是上网的出口。
- `via 10.0.2.2` 是下一跳网关的地址，数据包先交给它转发。
- `dev enp0s3` 是数据包发出的接口。
- `proto dhcp` 表示这条路由由 DHCP 协议下发产生；static 表示手工配置，kernel 表示内核根据接口地址自动生成。
- `metric 100` 是路由的度量值，数值越小优先级越高，多条路由可选时优先用小的。
- 第二行 `10.0.2.0/24` 是目标网段，意思是去往 10.0.2.0/24 这个局域网的数据直接从 enp0s3 出去，不需要网关。
- `scope link` 表示作用域是本地链路，目标就在直连的网络里。
- `src 10.0.2.15` 指定走这条路由时优先使用的源地址。
- `proto kernel` 说明这条是内核根据接口配置的地址自动生成的直连路由。
- 第三行 169.254.0.0/16 是链路本地地址段的路由，metric 1000 优先级较低。

**添加默认网关**

给系统指定上网出口的写法是 default via 网关 dev 接口。

```bash
sudo ip route add default via 192.168.1.1 dev enp0s3
```

如果系统原本已有默认路由，这条会因重复而报错，需要先删除旧的或改用 replace 动作。网关地址必须和本机某个接口在同一网段、可直接到达。

**添加一条到指定网段的静态路由**

去往某个特定网段走指定网关时，用网段加 via 网关的形式。

```bash
sudo ip route add 172.16.0.0/16 via 192.168.1.254 dev enp0s3 metric 100
```

这条路由告诉内核，访问 172.16.0.0/16 的数据包交给 192.168.1.254 转发，metric 100 用于参与路由优先级比较。

**删除一条路由**

删除时把 add 换成 del，参数要能唯一确定这条路由。

```bash
sudo ip route del 172.16.0.0/16
sudo ip route del default via 192.168.1.1
```

删除默认路由时最好把网关和接口写全，避免误删。删除后可用 ip route 核对结果。

**查询去往某个目标的路由**

get 动作会告诉内核按当前路由表去往某地址会怎么走，不真正发包，是验证路由是否正确的好办法。

```bash
ip route get 8.8.8.8
```

输出：

```
8.8.8.8 via 10.0.2.2 dev enp0s3 src 10.0.2.15 uid 1000
    cache
```

意思是去往 8.8.8.8 要经过网关 10.0.2.2、从 enp0s3 出去、源地址用 10.0.2.15。如果只显示 dev 而没有 via，说明目标是直连可达的。

**查看邻居表（ARP 缓存）**

ip neigh 显示的是内核的邻居表，IPv4 下就是常说的 ARP 缓存，记录了 IP 到 MAC 地址的映射。

```bash
ip neigh
```

输出：

```
192.168.1.1 dev enp0s3 lladdr 00:11:22:33:44:55 REACHABLE
192.168.1.20 dev enp0s3 lladdr aa:bb:cc:dd:ee:ff STALE
```

- `192.168.1.1` 是邻居的 IP 地址。
- `dev enp0s3` 是通过哪个接口可达。
- `lladdr 00:11:22:33:44:55` 是解析出的链路层地址也就是 MAC。
- `REACHABLE` 表示条目有效、近期确认过可达；`STALE` 表示条目已陈旧需要重新验证；其他状态还有 INCOMPLETE（还在解析）、DELAY、PROBE、FAILED 等。

过去常用 arp 命令查看和管理 ARP 缓存，ip neigh 是它在 iproute2 体系中的替代品，功能覆盖且同时支持 IPv6 的邻居发现协议 NDISC。

**手动添加或删除邻居条目**

在某些需要固定 IP 与 MAC 绑定的场景下，可以手工操作邻居表。

```bash
sudo ip neigh add 192.168.1.100 lladdr 00:11:22:33:44:66 dev enp0s3
sudo ip neigh del 192.168.1.100 dev enp0s3
```

第一条添加一条静态邻居条目，第二条删除它。手工添加的条目状态为 permanent，不会像动态条目那样过期；这类绑定更适合用 ARP 静态绑定在网关侧统一处理。

**查看策略路由规则**

ip rule 显示路由策略数据库，决定在什么条件下查哪张路由表，实现"不同源地址走不同出口"这类高级需求。

```bash
ip rule
```

输出：

```
0: from all lookup local
32766: from all lookup main
32767: from all lookup default
```

每行开头是规则的优先级，数字越小越先匹配。`from all lookup main` 表示所有来源都查 main 主路由表，平时 ip route 看到的就是 main 表。local 表存放本机地址的特殊路由，default 表通常为空。

**添加一条基于源地址的策略路由**

想让来自特定地址的数据走单独的路由表时，先建表加路由，再加规则。

```bash
sudo ip route add 192.168.2.0/24 dev enp0s4 table 100
sudo ip rule add from 192.168.1.50 table 100
```

第一条在编号 100 的路由表里加路由，第二条规定源地址为 192.168.1.50 的包去查 100 号表。注意自定义表号和规则优先级要根据实际规划选择。

**实时监听网络对象的变化**

monitor 会持续输出内核发出的 netlink 事件，接口上下线、地址增删、路由变动都会即时打印，观察动态行为时非常有用。

```bash
ip monitor
```

运行后保持不动，另一个终端里执行 ip link set enp0s3 down，这里就会打印出相应的状态变更信息。按 Ctrl+C 结束监听。

**用 JSON 格式输出便于脚本处理**

-j 把结果转成 JSON，-p 再加上缩进方便阅读，写自动化脚本解析时很实用。

```bash
ip -j -p addr show enp0s3
```

输出是结构化的 JSON，字段如 `ifindex`、`ifname`、`flags`、`addr_info` 等，可以用 jq 等工具进一步提取。注意此时 -c 彩色输出会被自动忽略。

**查看或创建隧道接口**

ip tunnel 管理 IP 隧道，可以把一种协议的报文封装在另一种协议里传输。

```bash
sudo ip tunnel add gre1 mode gre remote 203.0.113.5 local 198.51.100.10 ttl 64
sudo ip addr add 10.9.0.1/30 dev gre1
sudo ip link set gre1 up
ip tunnel show
```

前几条创建一个 GRE 隧道接口 gre1、给它配地址并启用，最后一条查看现有隧道。隧道两端的 remote 和 local 地址要填对，且中间网络允许相应协议通过。

**创建 TUN/TAP 虚拟设备**

tuntap 用于创建虚拟网络设备，常被 VPN、虚拟机和容器网络使用，TUN 工作在网络层，TAP 工作在链路层。

```bash
sudo ip tuntap add dev tun0 mode tun
sudo ip link set tun0 up
ip tuntap show
```

第一条创建一个名为 tun0 的 TUN 设备，第二条启用它，第三条列出已有的 TUN/TAP 设备。删除时用 `ip tuntap del dev tun0 mode tun`。

**注意改动的临时性**

以上所有 add、del、set 类操作都只在当前内核中生效，不会写入磁盘配置。

```bash
ip addr show enp0s3
sudo systemctl restart NetworkManager
ip addr show enp0s3
```

如果在重启网络服务前加过临时地址，服务重启后再次查看，那个地址就消失了。要永久生效，必须修改 /etc/network/interfaces、NetworkManager 连接配置或发行版提供的其他持久化配置方式。
