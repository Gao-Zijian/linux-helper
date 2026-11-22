# ss

## 功能

查看系统 socket 统计信息并列出网络连接与监听端口

## 基本用法

```bash
ss [选项] [过滤表达式]
```

ss 是查看本机网络连接的工具。不带任何参数执行时，它会列出那些已经建立、正在通信的连接，每行告诉你本地用了哪个地址和端口、对端是谁、连接处于什么状态。加上选项后，它能切换视角：只看监听端口、只看某类协议、只看某个进程，或者把内部细节全部展开。

它的数据直接来自内核，通过 netlink 接口获取，因此响应非常快，即使机器上有上万个连接也能瞬间列出。输出按列组织，标题行给出各列含义，理解这些列是用好 ss 的关键。最常打交道的几列是：协议类型、连接状态、收发队列、本地地址端口、对端地址端口，以及占用它的进程。

ss 擅长按状态、地址、端口做过滤。你可以在命令末尾直接写过滤条件，比如 `state established` 只看已建立连接，`dport = :443` 只看目标是 443 端口的连接，`src 192.168.1.0/24` 只看来自某个网段的连接。表达式支持 and、or、not 和括号，能组合出相当精确的查询，不必再从海量输出里手工 grep。

显示进程信息通常需要相应权限，查别人的进程要加 sudo。默认 ss 会尝试把端口解析成服务名（如 22 显示为 ssh），生产排障时一般加 -n 保持数字输出，既快又避免 DNS 解析卡住。需要深入排查延迟、丢包、拥塞等问题时，-i 能显示 TCP 的内部指标如 RTT、拥塞窗口、重传情况，这是 ss 很有价值的一面。

## 常用选项

- `-t` / `--tcp`：只显示 TCP socket。想看 HTTP、SSH 这类连接时加上它。

- `-u` / `--udp`：只显示 UDP socket。DNS、DHCP 等无连接协议用它查看。

- `-l` / `--listening`：只显示处于监听状态的 socket，也就是服务端打开等着连接的端口。默认情况下监听 socket 是被省略的。

- `-a` / `--all`：显示所有 socket，包括监听中的和已建立连接的。想看全貌时用它。

- `-p` / `--processes`：显示占用 socket 的进程信息，通常形如 `users:(("sshd",pid=678,fd=3))`，给出进程名、PID 和文件描述符。查看其他用户的进程需要 root 权限。

- `-n` / `--numeric`：不解析服务名和主机名，端口以数字显示（如 22 而非 ssh），带宽显示精确数值。排障时几乎总该加它。

- `-e` / `--extended`：显示扩展信息，格式为 `uid:<uid> ino:<inode> sk:<cookie>`，分别是所属用户 ID、VFS inode 号和 socket 标识，便于追查归属。

- `-m` / `--memory`：显示每个 socket 的内存使用情况，形如 `skmem:(r...,rb...,t...,tb...,...)`，涵盖接收/发送缓冲区、已用内存、丢弃包数等。

- `-i` / `--info`：显示 TCP 内部信息，如 `rtt`（往返时间）、`cwnd`（拥塞窗口）、`rto`（重传超时）、`mss`、`bytes_acked`、`segs_out` 等，是诊断网络性能的重要依据。这也是 ss 相比传统 netstat 的明显优势之一，后者基本看不到这些 TCP 内部细节。

- `-s` / `--summary`：打印总览统计，按协议和状态汇总 socket 数量。它不逐条解析 socket，在连接数极大时特别快。

- `-4` / `--ipv4`：只显示 IPv4 socket，等价于 `-f inet`。

- `-6` / `--ipv6`：只显示 IPv6 socket，等价于 `-f inet6`。

- `-o` / `--options`：显示定时器信息，形如 `timer:(keepalive,12min,0)`，包含定时器类型、还有多久触发、已重传次数，可观察连接处于保活、TIME-WAIT、零窗口探测等状态。

- `-K` / `--kill`：尝试强制关闭显示的 socket，成功关闭的会被列出，内核不支持关闭的会被跳过，仅支持 IPv4 和 IPv6。属于破坏性操作，慎用。

- `-d` / `--dccp`：显示 DCCP（数据报拥塞控制协议）socket，这类连接较少见，通常输出为空。

- `-f <协议族>` / `--family=<协议族>`：显示指定协议族的 socket，支持的族有 `unix`、`inet`、`inet6`、`link`、`netlink`、`vsock`、`tipc`、`xdp`。

- `-H` / `--no-header`：不显示标题行，便于用 awk、cut 等工具做脚本化处理。

- `--fib-lookup`：部分较新版本 iproute2 提供的选项，用于查询内核 FIB（转发信息库）的路由决策，判断访问某个目的地址时流量会从哪个接口、经哪个网关出去，作用类似 `ip route get`。需要注意主流 ss 手册页并未收录此选项，可用性因发行版和版本而异，使用前请先执行 `ss --help` 确认；若系统不支持，请改用 `ip route get <地址>` 达到同样目的。

- 过滤表达式写在命令末尾，常用 `state <状态>` 按状态过滤，以及 `dst`/`src` 按地址、`dport`/`sport` 按端口过滤，多个条件可用 `and`、`or`、`not` 和括号组合，例如 `ss -tn 'state established and dport = :443'`。

## 常用用法示例

**查看所有 TCP 和 UDP 监听端口及对应进程**

这是最常用的组合，`ss -tulnp` 一眼看清机器上开了哪些服务。下面逐字段解释输出。

```bash
sudo ss -tulnp
```

输出：

```
Netid   State    Recv-Q  Send-Q  Local Address:Port   Peer Address:Port   Process
udp     UNCONN   0       0       0.0.0.0:53            0.0.0.0:*            users:(("dnsmasq",pid=1234,fd=5))
tcp     LISTEN   0       128     0.0.0.0:22            0.0.0.0:*            users:(("sshd",pid=678,fd=3))
tcp     LISTEN   0       128     [::]:22               [::]:*               users:(("sshd",pid=678,fd=4))
tcp     LISTEN   0       511     127.0.0.1:3306        0.0.0.0:*            users:(("mysqld",pid=901,fd=12))
```

逐列解释：`Netid` 是 socket 的协议类型，这里是 tcp 或 udp（若开了 IPv6 会出现 tcp6、udp6）；`State` 是状态，监听的 TCP 显示 LISTEN，未连接的 UDP 显示 UNCONN；`Recv-Q` 是接收队列，表示尚未被应用读取的数据量；`Send-Q` 是发送队列，表示已发出但未确认的数据量，对监听 socket 往往和 backlog 容量相关。

`Local Address:Port` 是本机绑定的地址和端口，`0.0.0.0:22` 表示在所有 IPv4 地址的 22 端口监听，`[::]:22` 是 IPv6 的等价写法，`127.0.0.1:3306` 表示只在本地回环地址监听，外部无法访问；`Peer Address:Port` 是对端地址端口，监听或 UDP 未连接时通常是 `0.0.0.0:*` 或 `[::]:*`。`Process` 由 -p 产生，`users:(("进程名",pid=PID,fd=FD))` 给出占用该 socket 的进程名、PID 和文件描述符。

**按 TCP 状态查看所有连接**

`ss -tan` 列出所有状态的 TCP 连接，不带 -p 所以没有进程列。

```bash
ss -tan
```

输出：

```
State      Recv-Q  Send-Q  Local Address:Port   Peer Address:Port
LISTEN     0       128     0.0.0.0:22           0.0.0.0:*
ESTAB      0       0       192.168.1.10:22      192.168.1.20:45678
ESTAB      0       36      192.168.1.10:44620   151.101.52.249:443
TIME-WAIT  0       0       192.168.1.10:54321   93.184.216.34:80
```

这里各列含义同上，只是 State 更丰富：`LISTEN` 表示服务端在监听；`ESTAB`（established，已建立）表示连接正常通信中，第一行是别人连进来的 SSH，第二行是本机主动访问外部 443；`TIME-WAIT` 是主动关闭连接后的等待状态，用于确保最后的 ACK 可靠送达并让旧报文失效，短暂出现属正常，过多则可能耗尽端口。其他常见状态还有 `SYN-SENT`（已发 SYN 等待回应）、`SYN-RECV`（收到 SYN 等待确认）、`CLOSE-WAIT`（对端已关闭、本地应用还没关）、`FIN-WAIT-1/2`（关闭过程进行中）。

**查看默认输出**

不带选项时，ss 列出已建立的连接。

```bash
ss
```

输出：

```
Netid  State   Recv-Q  Send-Q  Local Address:Port  Peer Address:Port
tcp    ESTAB   0       0       192.168.1.10:51422  151.101.52.249:443
tcp    ESTAB   0       0       192.168.1.10:51424  140.82.114.4:443
```

默认省略监听 socket，只显示像上面这样正在通信的连接。

**只看 TCP 监听端口**

-t 限制协议，-l 限制状态，组合后精确定位监听服务。

```bash
ss -tln
```

输出：

```
State   Recv-Q  Send-Q  Local Address:Port  Peer Address:Port
LISTEN  0       128     0.0.0.0:22          0.0.0.0:*
LISTEN  0       511     127.0.0.1:3306      0.0.0.0:*
```

**只看 UDP socket**

用 -u 查看无连接协议。

```bash
ss -uln
```

输出：

```
State   Recv-Q  Send-Q  Local Address:Port  Peer Address:Port
UNCONN  0       0       0.0.0.0:53          0.0.0.0:*
UNCONN  0       0       127.0.0.53:53       0.0.0.0:*
```

UDP 没有连接状态，未绑定对端时显示 UNCONN。

**按状态过滤已建立的连接**

用 state 表达式精确筛选。

```bash
ss -tn state established
```

输出只包含 ESTAB 行，适合统计当前活跃连接数，例如再接 `wc -l` 计数（记得减去标题行）。

**查看连接对应的进程**

加 -p 把端口和进程对应起来。

```bash
sudo ss -tnp
```

输出行末尾带进程信息：

```
ESTAB  0  0  192.168.1.10:51422  151.101.52.249:443  users:(("curl",pid=2345,fd=3))
```

由此能看出是哪个进程发起了这条连接。查看其他用户的进程需要 sudo。

**保持数字端口输出**

加 -n 避免服务名解析。

```bash
ss -tlnp -n
```

端口显示为 22、3306 等数字，而不是 ssh、mysql，速度更快也更直观。

**查看 socket 的扩展信息**

-e 显示 uid、inode 和 cookie。

```bash
ss -tn -e state established
```

输出行末尾出现：

```
uid:1000 ino:45678 sk:1234 <->
```

uid 是所属用户 ID，ino 是 socket 在内核中的 inode 号，可用于关联进程打开的文件描述符。

**查看 socket 内存使用**

-m 展示缓冲区内存情况。

```bash
ss -tn -m state established
```

输出行后有类似：

```
skmem:(r0,rb131072,t0,tb262144,f0,w0,o0,bl0,d0)
```

分别表示接收已用/接收缓冲上限、发送已用/发送缓冲上限、排队内存、丢弃包数等，内存偏高可能意味着数据处理不及时。

**查看 TCP 内部信息诊断性能问题**

-i 显示往返时间、拥塞窗口等指标，这是排查慢连接的利器。

```bash
ss -ti dst 151.101.52.249
```

输出行后附带：

```
cubic wscale:7,7 rto:204 rtt:12.3/2.1 ato:40 mss:1460 cwnd:10
bytes_acked:5231 bytes_received:8901 segs_out:12 segs_in:15
```

rtt 是平均往返时间及其波动，rto 是重传超时，cwnd 是拥塞窗口，mss 是最大报文段，bytes_acked 和 segs_out 是已确认字节和发出段数。相比 netstat 几乎不提供这类内部数据，ss 的 -i 能直接看到 TCP 的健康状况，这正是它更适合现代网络排障的原因。

**查看 socket 汇总统计**

-s 给出整体概览。

```bash
ss -s
```

输出：

```
Total: 312 (kernel 0)
TCP:   18 (estab 6, closed 4, orphaned 0, synrecv 0, timewait 4/0), ports 0

Transport Total     IP        IPv6
*         0         0         0
RAW       0         0         0
UDP       5         3         2
TCP       14        9         5
```

一眼看出各类 socket 的数量分布，连接数千上万时用它比逐条列出高效得多。

**只显示 IPv4 或 IPv6**

-4 和 -6 分别限定地址族。

```bash
ss -tln -4
ss -tln -6
```

第一条只列 IPv4 监听（地址形如 0.0.0.0:22），第二条只列 IPv6（形如 [::]:22）。

**查看定时器信息**

-o 展示连接处于哪种定时器状态。

```bash
ss -tn -o state time-wait
```

输出末尾带：

```
timer:(timewait,58sec,0)
```

表示处于 TIME-WAIT 定时器、还有 58 秒到期、重传次数为 0。保活连接会显示 keepalive。

**显示 DCCP socket**

-d 用于查看较少见的 DCCP 协议。

```bash
ss -d
```

多数系统没有 DCCP 连接，因此通常什么也不输出，属正常现象。

**按端口表达式过滤**

用 dport、sport 精确筛选端口。

```bash
ss -tn 'dport = :443'
ss -tnp '( sport = :22 or dport = :22 )'
```

第一条只看目的端口为 443 的连接，第二条用括号组合，找出所有源或目的端口为 22 的 SSH 相关连接。表达式要用引号包住。

**无表头输出便于脚本处理**

-H 去掉标题行，方便 awk 抽取。

```bash
ss -tlnH | awk '{print $4}'
```

只打印本地地址端口那一列（第 4 列），得到纯端口列表，适合写进自动化巡检脚本。

**强制关闭指定 socket**

-K 尝试关闭匹配的连接，属于危险操作。

```bash
sudo ss -K dst 192.168.1.100
```

会强制关闭与 192.168.1.100 通信的 socket，对端连接会被重置。仅在你明确知道后果时使用，避免误杀正常业务连接。
