# netstat

## 功能

查看网络连接路由表和接口统计信息

## 基本用法

```bash
netstat [选项]
```

netstat 是一个综合性的网络状态查看工具，能打印正在建立的网络连接、内核路由表、网络接口的收发统计、每种协议的汇总数据、伪装连接以及组播成员关系。不带参数运行时，它列出当前所有已打开的连接套接字，涵盖系统配置的各种地址族；默认会省略处于监听状态的套接字，想看监听端口必须加上 -l 或 -a。

这类命令有一组常用的"开关式"选项，可以按需组合。-t 只看 TCP，-u 只看 UDP，-l 只看监听中的套接字，-a 同时显示监听和非监听的，-n 用数字显示地址和端口而不做名称解析，-p 把连接对应到具体的进程 PID 和程序名。把这些组合起来，例如 netstat -tulnp，就能一次性列出所有正在监听的 TCP 和 UDP 端口及其对应进程，这是排查"端口被谁占用"最常用的写法。

查看连接之外，netstat 还有几种独立的工作模式。-s 输出每种协议的 SNMP 汇总统计，如 TCP 主动打开、被动打开、重传次数等，适合从宏观上判断协议层是否有异常；-r 显示内核路由表，效果与 route -e 相同；-i 显示各网络接口的收发包与错误计数，与 ifconfig -s 的输出一致；-g 显示 IPv4 和 IPv6 的组播组成员关系；-M 列出被伪装（NAT）的连接；-c 让选定的信息每秒持续刷新一次，相当于动态监控。

输出里 State 一列对 TCP 连接尤其重要，它反映连接处于生命周期的哪个阶段，LISTEN 表示正在等待接入，ESTABLISHED 表示连接已建立可传数据，TIME_WAIT 和 CLOSE_WAIT 则分别对应主动关闭和被动关闭后的等待状态。大量连接长期停留在某个状态，往往提示应用层或网络存在问题。查看其他用户进程的 PID 与程序名需要足够权限，没有权限或套接字属于内核时会显示为连字符。此外，-n 能避免因 DNS 反查造成的延迟，在连接很多时尤其明显。

## 常用选项

显示模式（决定显示哪类信息）：

- （无参数）：默认显示所有已打开的套接字，监听状态的套接字除外。

- `-r`、`--route`：显示内核路由表，输出与 route -e 相同。

- `-g`、`--groups`：显示 IPv4 和 IPv6 的组播组成员信息。

- `-i`、`--interfaces`：显示所有网络接口及其收发错误计数表；不加 -e 时与 ifconfig -s 输出相同，加 -e 则显示详细列表。

- `-M`、`--masquerade`：显示被伪装（NAT）的连接列表。

- `-s`、`--statistics`：显示每种协议的汇总统计信息，可配合 -t、-u 等只显示特定协议。

- `-V`、`--version`：显示版本信息。

- `-h`、`--help`：显示帮助信息。

连接显示选项：

- `-a`、`--all`：显示监听和非监听两类的套接字；与 -i 一起用时，还会显示没有启用的接口。

- `-t`、`--tcp`：只显示 TCP 协议的连接。

- `-u`、`--udp`：只显示 UDP 协议的连接。

- `-U`、`--udplite`：只显示 UDPLite 协议的连接。

- `-S`、`--sctp`：只显示 SCTP 协议的连接。

- `-w`、`--raw`：只显示 raw 原始套接字。

- `-l`、`--listening`：只显示处于监听状态的套接字，这些套接字默认不会输出。

- `-n`、`--numeric`：以数字形式显示地址、端口和用户，不做名称解析，能显著加快输出。

- `--numeric-hosts`：只把主机地址显示为数字，不影响端口和用户的名称解析。

- `--numeric-ports`：只把端口显示为数字，不影响主机和用户的名称解析。

- `--numeric-users`：只把用户显示为数字 UID，不影响主机和端口的解析。

- `-N`、`--symbolic`：与 -n 相反，显示符号化的主机名、端口服务名和用户名。

- `-p`、`--program`：显示每个套接字所属进程的 PID 和程序名；查看不属于自己的进程需要管理员权限，内核持有的套接字或权限不足时显示为连字符。

- `-e`、`--extend`：显示扩展信息，如用户 UID 和 inode；写两次 -ee 可得到最详细的信息。

- `-o`、`--timers`：显示与网络定时器相关的信息，格式如 timer(保持时间/重传次数/状态)。

- `-v`、`--verbose`：详细模式，输出正在执行的动作说明，尤其是未配置地址族的相关信息。

- `-c`、`--continuous`：每秒持续输出选定的信息，用于动态观察变化，按 Ctrl+C 结束。

- `-W`、`--wide`：不截断地址的显示，按实际需要加宽输出，避免长地址被省略。

- `-F`：从 FIB（转发信息库）读取路由信息，这是默认行为。

- `-C`：从路由缓存读取路由信息；Linux 3.6 之后内核已不再提供路由缓存。

地址族与协议选项：

- `-4`、`--inet`：只显示 IPv4 相关连接。

- `-6`、`--inet6`：只显示 IPv6 相关连接。

- `-x`、`--unix`：只显示 Unix 域套接字。

- `-A <协议族>`、`--protocol=<协议族>`：指定要显示的地址族，可用逗号分隔多个值，如 inet、inet6、unix、ipx、ax25、netrom、ddp、bluetooth 等，作用等同于 -4、-6、-x 等选项。

## 常用用法示例

**查看所有已打开的连接**

不带参数运行，列出所有地址族中已打开的套接字，默认不含监听中的。

```bash
netstat
```

输出分为 Active Internet connections 和 Active UNIX domain sockets 两大部分，分别列出网络套接字和 Unix 域套接字。因为默认隐藏监听套接字，只看这个输出可能会漏掉服务端的端口。

**查看所有监听端口及对应进程**

这是排查端口占用最常用的组合：-t 只看 TCP，-u 包含 UDP，-l 只看监听，-n 用数字显示，-p 显示进程。

```bash
netstat -tulnp
```

输出（典型）：

```
Active Internet connections (only servers)
Proto Recv-Q Send-Q Local Address           Foreign Address         State       PID/Program name
tcp        0      0 0.0.0.0:22              0.0.0.0:*               LISTEN      1234/sshd
tcp        0      0 127.0.0.1:3306          0.0.0.0:*               LISTEN      2345/mysqld
tcp6       0      0 :::80                   :::*                    LISTEN      3456/nginx: master
udp        0      0 0.0.0.0:68              0.0.0.0:*                           789/dhclient
udp6       0      0 :::5353                 :::*                                890/avahi-daemon
```

逐字段解释：

- `Proto` 是套接字使用的协议，tcp 表示 IPv4 的 TCP，tcp6 表示 IPv6 的 TCP，udp 和 udp6 类似。
- `Recv-Q` 在连接建立状态下表示尚未被应用程序取走的数据字节数；在监听状态下，Linux 2.6.18 之后表示当前 accept 队列的长度，也就是等待接受的连接数。
- `Send-Q` 在连接建立状态下表示尚未被对端确认的数据字节数；在监听状态下表示 SYN backlog 的最大长度。
- `Local Address` 是本机一端的地址和端口，`0.0.0.0:22` 表示在本机所有 IPv4 地址的 22 端口监听，`127.0.0.1:3306` 表示只在本地回环地址监听，`:::80` 是 IPv6 的写法，表示在所有 IPv6 地址上监听 80 端口。
- `Foreign Address` 是远端一端的地址和端口，监听套接字上显示 `0.0.0.0:*` 或 `:::*`，表示尚未与任何远端建立连接。
- `State` 是套接字状态，监听套接字上是 LISTEN；UDP 没有连接状态，这一列为空。
- `PID/Program name` 是占用该端口的进程号和程序名，由 -p 产生；如果查看到的是连字符，说明没有权限查看该进程或该套接字属于内核，需要管理员权限重跑。

**以数字形式查看全部连接**

-a 同时显示监听和非监听，-n 直接用数字显示地址和端口，避免名称解析带来的延迟和歧义。

```bash
netstat -an
```

输出（典型）：

```
Active Internet connections (servers and established)
Proto Recv-Q Send-Q Local Address           Foreign Address         State
tcp        0      0 0.0.0.0:22              0.0.0.0:*               LISTEN
tcp        0      0 192.168.1.10:22         192.168.1.20:54321      ESTABLISHED
tcp        0      0 192.168.1.10:22         192.168.1.20:54320      TIME_WAIT
tcp        0      0 127.0.0.1:3306          0.0.0.0:*               LISTEN
udp        0      0 0.0.0.0:68              0.0.0.0:*
Active UNIX domain sockets (servers and established)
Proto RefCnt Flags       Type       State         I-Node   Path
unix  2      [ ACC ]     STREAM     LISTENING     12345    /run/dbus/system_bus_socket
unix  3      [ ]         STREAM     CONNECTED     23456    /tmp/.X11-unix/X0
```

逐字段解释：

- `Proto`、`Recv-Q`、`Send-Q`、`Local Address`、`Foreign Address` 的含义与上一示例相同。
- `State` 这一列在 TCP 上反映连接状态。这里的 `ESTABLISHED` 表示连接已经建立、双方可以正常传输数据；`TIME_WAIT` 表示本机主动关闭连接后正在等待，以确保最后的确认报文送达网络中、旧连接的重复包不会干扰新连接，通常会停留几十秒到几分钟，大量 TIME_WAIT 多见于高并发短连接场景，一般属正常现象；`LISTEN` 表示正在等待外部接入。
- Unix 域套接字部分中，`RefCnt` 是引用该套接字的进程数，`Flags` 中 ACC 表示正在接受连接，`Type` 是套接字类型如 STREAM 或 DGRAM，`State` 有 LISTENING、CONNECTED 等，`I-Node` 是对应的 inode 编号，`Path` 是该套接字绑定的文件路径。

其他常见的 TCP 状态还包括 SYN_SENT（主动发起连接、等待对方响应）、SYN_RECV（收到连接请求、等待确认）、FIN_WAIT1 和 FIN_WAIT2（本机已关闭、等待对端关闭）、CLOSE_WAIT（对端已关闭、等待本机应用程序关闭，大量堆积通常意味着程序没有正确关闭连接）、LAST_ACK（等待对端对关闭的确认）、CLOSING（双方都已关闭但还有数据待送达）、CLOSE（未使用）和 UNKNOWN（状态未知）。

**只看监听中的 TCP 端口**

-t 限定 TCP，-l 限定监听，-n 数字显示，比 -tulnp 更聚焦。

```bash
netstat -tln
```

输出只包含 tcp 和 tcp6 的 LISTEN 行，不会混入 UDP 和已建立的连接，检查某个服务端口是否起来时很直观。

**查看所有 TCP 连接**

-at 组合表示显示所有 TCP 套接字，包括监听和已建立的。

```bash
netstat -at
```

输出中 State 列会同时出现 LISTEN、ESTABLISHED、TIME_WAIT 等多种状态，是观察 TCP 连接全貌的常用方式。

**查看 UDP 连接**

-u 只显示 UDP 套接字。

```bash
netstat -au
```

输出中 Proto 为 udp 或 udp6，State 列通常为空，因为 UDP 是无连接的协议，没有 TCP 那样的状态机。

**查看指定端口上的连接**

netstat 的输出可以交给 grep 做进一步过滤，这里筛选 80 端口。

```bash
netstat -tulnp | grep :80
```

输出只保留本地或远端端口包含 80 的行，快速确认 Web 服务是否在监听以及由哪个进程提供。端口过滤也可用 grep 加更精确的锚点，避免误匹配到包含 80 的其他数字。

**显示进程信息**

-p 把每个套接字关联到具体的进程，排障端口冲突时不可或缺。

```bash
sudo netstat -tnp
```

输出多出 PID/Program name 一列。需要查看其他用户进程的归属时必须用管理员权限，否则对应位置显示为连字符；这一列的信息并不完全可靠，进程退出但套接字尚未关闭时也可能残留显示。

**显示扩展信息**

-e 追加用户和 inode 等扩展字段。

```bash
netstat -tne
```

输出会多出 User 列（套接字所有者的用户名或 UID）和 Inode 列，需要把连接和进程文件描述符对应起来时会用到。写两次 -ee 可得到最详细的信息。

**查看每种协议的统计汇总**

-s 输出各协议的 SNMP 风格统计数据。

```bash
netstat -s
```

输出按 Ip、Icmp、Tcp、Udp 等协议分组，列出转发报文数、输入报文数、重传次数、主动打开与被动打开次数等计数。配合 -t 或 -u 可只看特定协议，适合从协议层面评估网络健康状况。

**查看内核路由表**

-r 显示路由表，效果与 route -e 一致。

```bash
netstat -rn
```

输出包含 Destination、Gateway、Genmask、Flags、MSS、Window、irtt、Iface 等列，加 -n 可避免把网关地址解析成主机名，各列含义与 route 命令一致。

**查看网络接口统计**

-i 显示各接口的收发包概况。

```bash
netstat -i
```

输出：

```
Kernel Interface table
Iface      MTU    RX-OK RX-ERR RX-DRP RX-OVR    TX-OK TX-ERR TX-DRP TX-OVR Flg
enp0s3     1500   124531      0      0      0    98712      0      0      0 BMRU
lo        65536      320      0      0      0      320      0      0      0 LRU
```

各列含义与 ifconfig -s 相同，RX-OK 和 TX-OK 是成功收发的包数，RX-ERR、RX-DRP、TX-ERR 等是错误和丢弃的包数，Flg 是接口标志。加 -e 可切换为类似 ifconfig 的详细输出。

**查看组播组成员**

-g 显示各接口加入的 IPv4 和 IPv6 组播组。

```bash
netstat -g
```

输出按接口列出加入的组播地址，用于确认组播应用是否正确加入了目标组。

**查看伪装连接**

-M 列出经 NAT 伪装的连接。

```bash
netstat -M
```

输出展示被伪装的连接及其对应的原始地址映射，在排查 NAT 网关上的连接问题时有用。加 -n 可以让地址以数字形式呈现。

**持续刷新显示**

-c 让选定信息每秒刷新一次，实现简单的动态监控。

```bash
netstat -c -tn
```

屏幕会不断刷新 TCP 连接的状态变化，按 Ctrl+C 结束。想观察连接建立和关闭的动态过程时很方便。

**显示连接相关的定时器**

-o 添加定时器信息。

```bash
netstat -no
```

输出中每条连接会多出一列如 `timer:(keepalive,120sec,0)` 的信息，表示 keepalive 定时器将在 120 秒后触发，括号里依次是定时器类型、剩余时间和重传次数；常见类型还有 on、off 和 timewait，用于分析连接的保活与重传行为。

**注意工具的定位**

netstat 属于较早一代的网络工具集，现代系统推荐用 ss 查看套接字、用 ip route 查看路由、用 ip -s link 查看接口统计、用 ip maddr 查看组播地址。ss 在连接很多时速度更快，能显示的信息也更丰富。

```bash
netstat -tulnp
ss -tulnp
```

两条命令的输出内容大体对应，但 ss 的列格式和状态表述略有不同。尽管 netstat 已被标记为过时且在部分新发行版中不再默认安装，它凭借直观的选项和丰富的资料，在运维实践中依然被广泛使用。
