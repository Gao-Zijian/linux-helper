# ping

## 功能

利用 ICMP 回显请求测试主机间网络连通性

## 基本用法

```bash
ping [选项] 目标主机
```

ping 是最常用的网络连通性测试工具。它向目标主机发送一串 ICMP 回显请求报文，对方收到后会回送 ICMP 回显应答。通过统计应答是否返回、返回用了多久、有多少包丢失，就能判断两台机器之间是否连通、链路质量如何。只要给出一个域名或 IP 地址，例如 ping www.example.com，它就会持续发包，直到你按 Ctrl+C 中断为止。

每一行的回显信息里藏着几个关键数字。icmp_seq 是报文的序列号，从 1 开始递增，用来把应答和请求对应起来，也能看出有没有丢包或乱序。time 是往返时间，也就是一个包从本机出发到对方再回来的总耗时，单位是毫秒，数值越小说明链路越快。ttl 是 IP 报文的生存时间，每经过一个路由器就减 1，减到 0 就被丢弃，因此它能粗略反映中间经过了多少跳；常见初始值有 64、128、255，用初始值减去收到的值就能估计跳数。网络正常时，同一目标的 time 会比较稳定，首包的时间往往明显偏高，这是因为第一次通信需要先做 ARP 地址解析、查找路由缓存，等这些准备工作完成后后续包就快了。

统计行里的 min、avg、max、mdev 分别是往返时间的最小值、平均值、最大值和平均偏差，mdev 反映波动程度，越稳定网络质量越好。丢包率是直接观察网络状况的窗口，少量丢包可能是临时拥塞，持续丢包则要认真排查。

ping 不通的原因有很多：目标主机关机或网卡故障、中间链路断开、目标或防火墙用 iptables 等规则屏蔽了 ICMP 报文、TTL 在途中被耗尽、DNS 解析失败导致找不到地址，等等。需要注意的是，很多服务器出于安全考虑会禁止 ping，此时 ping 不通并不代表服务不可用，通常要改用 telnet 或 nc 去测具体端口。结束时 ping 会打印一份汇总统计；不指定次数的 ping 不会自己停，按 Ctrl+C 才会停止并显示统计，用 -c 指定次数则可以自动结束。

## 常用选项

- `-c 次数`：指定发送回显请求的次数，达到次数后自动停止并输出统计。这是脚本和自动化测试里最常用的选项，因为不加 -c 的 ping 会一直运行，例如 ping -c 4 192.168.1.1 只发四个包就结束。

- `-i 秒数`：设置两次发包之间的间隔，默认是 1 秒。调大间隔可以降低对网络的扰动，例如 ping -i 2 表示每两秒发一个包；普通用户通常不能把间隔设得小于 0.2 秒，更小的值需要 root 权限。

- `-W 秒数`：设置等待单个应答的超时时间，超过了就认为这个包丢失。网络很慢或延迟很高时适当调大，例如 ping -W 3 表示最多等三秒。

- `-w 秒数`：设置整个 ping 运行的截止时间，无论发出或收到多少包，到点就退出。它和 -c 可以同时使用，谁先满足谁生效，例如 ping -c 10 -w 5 表示最多发十个包，但五秒后无论如何都会停。

- `-s 字节数`：指定每次发送的数据字节数，默认是 56，加上 8 字节 ICMP 头正好是 64 字节。加大数据包可以测试大包在链路上是否能正常传输，例如 ping -s 1472 常用来配合以太网 MTU（1500）验证路径 MTU；注意包太大且中途设备不支持分片时会被丢弃。

- `-M 策略`：设置路径 MTU 发现策略，可选 do、want、dont 三种。do 表示设置不分片标志并探测路径 MTU，want 表示先探测但允许分片，dont 表示不分片也不探测；排查大包不通的问题时经常用到。

- `-Q 服务类型`：设置 ICMP 报文的 IP 服务类型字段（TOS/DSCP），可以用十进制或十六进制表示，例如 ping -Q 0x28 给报文打上特定的 DSCP 标记，用于验证网络设备的 QoS 策略是否生效。

- `-4`：强制使用 IPv4 解析和发送，目标同时有 A 和 AAAA 记录时避免走到 IPv6。例如 ping -4 www.example.com 一定走 IPv4。

- `-6`：强制使用 IPv6。只有目标支持 IPv6、本机也有 IPv6 地址时才有意义，例如 ping -6 ipv6.google.com。

- `-q`：安静模式，只在开始和结束时打印汇总行，不显示每一个回显应答。适合只关心丢包率和平均延迟的场景，例如 ping -c 10 -q host 只输出开头的 PING 行和结尾的统计。

- `-f`：洪泛模式，以极快速度连续发包，每收到一个应答打印一个退格符，丢包则打印一个点，能密集地反映丢包情况。这个模式会产生大量流量，可能造成网络拥塞甚至被当作攻击行为，普通用户通常无权使用，务必只在受控的测试环境中谨慎使用。

- `-D`：在每行输出前打印 UNIX 时间戳（含小数部分），便于把 ping 结果和其他日志按时间对齐，做精确的网络故障分析。

- `-n`：只以数字形式显示 IP 地址，不做反向 DNS 解析。当 DNS 服务器有问题或解析很慢时，加上 -n 可以让输出更快、更纯粹。

- `-R`：记录路由，让沿途路由器把地址写进报文并在返回时打印出来，从而看到包走过的路径（仅 IPv4 有效，且受报文长度限制最多记录若干跳）。例如 ping -R -c 1 host 会附上一行路由记录。

- `-p 模式`：用指定的十六进制字节填充待发报文的数据区，最多 16 字节，例如 ping -p ff host 把数据区填满 0xff。它用于排查与数据内容相关的网络故障，比如某些链路对特定字节序列处理异常。

- `-I 接口或地址`：指定发送报文所用的网卡名或源 IP 地址，例如 ping -I eth0 8.8.8.8 强制从 eth0 发出，多网卡主机上用来验证特定出口的连通性。

- `-t 跳数`：设置 IP 报文的 TTL 值，例如 ping -t 64 host。调小 TTL 可以人为限制包能经过的路由器数量，用来排查路由环路或判断路径长度。

## 常用用法示例

**测试连通性并查看完整统计**

最典型的用法是发四个包后自动停止，从回显行和统计行判断链路状况。

```bash
ping -c 4 www.example.com
```

输出：

```
PING www.example.com (93.184.216.34) 56(84) bytes of data.
64 bytes from 93.184.216.34: icmp_seq=1 ttl=56 time=11.6 ms
64 bytes from 93.184.216.34: icmp_seq=2 ttl=56 time=10.8 ms
64 bytes from 93.184.216.34: icmp_seq=3 ttl=56 time=12.1 ms
64 bytes from 93.184.216.34: icmp_seq=4 ttl=56 time=10.9 ms

--- www.example.com ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3004ms
rtt min/avg/max/mdev = 10.800/11.350/12.100/0.520 ms
```

逐行说明：第一行 PING 后的括号里是域名解析出的 IP，56(84) 表示发送 56 字节数据，加上 8 字节 ICMP 头和 20 字节 IP 头共 84 字节。接下来四行是每个应答：64 bytes from 表示收到 64 字节的回显应答（56 字节数据加 8 字节 ICMP 头）；icmp_seq 是序列号，用于对应请求和应答并检查丢包；ttl=56 是收到的生存时间，若对方初始值是 64，可粗略推断中间经过了 8 跳；time=11.6 ms 是往返时间，单位为毫秒。空行后的 statistics 段里，4 packets transmitted 是发出包数，4 received 是收到包数，0% packet loss 是丢包率，time 3004ms 是整次测试历时；最后的 rtt min/avg/max/mdev 分别是往返时间的最小、平均、最大和平均偏差，mdev 越小说明延迟越稳定。注意首包 time 往往偏高，因为首次通信要做 ARP 解析和查找路由缓存；后续包稳定后延迟才反映真实链路状况。

**限制发包次数**

用 -c 指定只发两个包，适合快速确认主机是否在线。

```bash
ping -c 2 192.168.1.1
```

输出：

```
PING 192.168.1.1 (192.168.1.1) 56(84) bytes of data.
64 bytes from 192.168.1.1: icmp_seq=1 ttl=64 time=0.823 ms
64 bytes from 192.168.1.1: icmp_seq=2 ttl=64 time=0.945 ms

--- 192.168.1.1 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1001ms
rtt min/avg/max/mdev = 0.823/0.884/0.945/0.061 ms
```

局域网内 time 通常不到 1 毫秒，ttl=64 说明对方初始 TTL 就是 64、中间没有经过路由器。

**拉长发包间隔**

用 -i 2 把间隔设为两秒，降低对网络的持续压力。

```bash
ping -c 3 -i 2 10.0.0.1
```

输出：

```
PING 10.0.0.1 (10.0.0.1) 56(84) bytes of data.
64 bytes from 10.0.0.1: icmp_seq=1 ttl=63 time=5.12 ms
64 bytes from 10.0.0.1: icmp_seq=2 ttl=63 time=4.87 ms
64 bytes from 10.0.0.1: icmp_seq=3 ttl=63 time=5.03 ms

--- 10.0.0.1 ping statistics ---
3 packets transmitted, 3 received, 0% packet loss, time 4008ms
rtt min/avg/max/mdev = 4.870/5.007/5.120/0.103 ms
```

注意整次测试历时约 4 秒，因为前两个包之间隔了两秒。

**限制总运行时间**

用 -w 设定 5 秒的截止时间，到点无论发多少包都退出。

```bash
ping -w 5 192.168.1.254
```

输出：

```
PING 192.168.1.254 (192.168.1.254) 56(84) bytes of data.
64 bytes from 192.168.1.254: icmp_seq=1 ttl=64 time=1.02 ms
64 bytes from 192.168.1.254: icmp_seq=2 ttl=64 time=1.10 ms
64 bytes from 192.168.1.254: icmp_seq=3 ttl=64 time=0.98 ms
64 bytes from 192.168.1.254: icmp_seq=4 ttl=64 time=1.05 ms

--- 192.168.1.254 ping statistics ---
5 packets transmitted, 4 received, 20% packet loss, time 4012ms
rtt min/avg/max/mdev = 0.980/1.037/1.100/0.045 ms
```

这里发了 5 个包只回来 4 个，丢包率显示 20%，说明第 5 个包发出后还没等到应答就被截止时间叫停了。

**设置等待应答的超时**

用 -W 1 把单个包的等待时间限制在 1 秒，加快对无响应主机的判断。

```bash
ping -c 3 -W 1 203.0.113.99
```

输出：

```
PING 203.0.113.99 (203.0.113.99) 56(84) bytes of data.

--- 203.0.113.99 ping statistics ---
3 packets transmitted, 0 received, 100% packet loss, time 2045ms
```

一个应答都没有，丢包率 100%，可能是主机关机、链路不通，或中间防火墙丢弃了 ICMP 报文。

**调整数据包大小**

用 -s 1472 发送大包，验证链路能否承载接近以太网 MTU 的报文。

```bash
ping -c 2 -s 1472 192.168.1.1
```

输出：

```
PING 192.168.1.1 (192.168.1.1) 1472(1500) bytes of data.
1480 bytes from 192.168.1.1: icmp_seq=1 ttl=64 time=1.23 ms
1480 bytes from 192.168.1.1: icmp_seq=2 ttl=64 time=1.31 ms

--- 192.168.1.1 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1002ms
rtt min/avg/max/mdev = 1.230/1.270/1.310/0.040 ms
```

1472 字节数据加上 8 字节 ICMP 头和 20 字节 IP 头正好是 1500 字节，若链路 MTU 更小，这样的包就会因无法分片而丢失。

**只输出统计摘要**

用 -q 让输出安静下来，只看开头和结尾，便于脚本提取丢包率。

```bash
ping -c 5 -q 8.8.8.8
```

输出：

```
PING 8.8.8.8 (8.8.8.8) 56(84) bytes of data.

--- 8.8.8.8 ping statistics ---
5 packets transmitted, 5 received, 0% packet loss, time 4006ms
rtt min/avg/max/mdev = 14.200/15.100/16.300/0.780 ms
```

中间的回显行被省略，适合只关心结果的自动化场景。

**不解析主机名**

用 -n 只显示数字地址，避免反向 DNS 带来的延迟和干扰。

```bash
ping -c 2 -n 8.8.8.8
```

输出：

```
PING 8.8.8.8 (8.8.8.8) 56(84) bytes of data.
64 bytes from 8.8.8.8: icmp_seq=1 ttl=117 time=14.5 ms
64 bytes from 8.8.8.8: icmp_seq=2 ttl=117 time=15.1 ms

--- 8.8.8.8 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1001ms
rtt min/avg/max/mdev = 14.500/14.800/15.100/0.300 ms
```

若不加 -n，回显行里的来源可能显示为主机名而不是 IP。

**洪泛模式快速探测丢包**

用 -f 高速发包，每丢一个包打印一个点，密集反映链路质量。

```bash
sudo ping -f -c 100 192.168.1.1
```

输出：

```
PING 192.168.1.1 (192.168.1.1) 56(84) bytes of data.
....................

--- 192.168.1.1 ping statistics ---
100 packets transmitted, 80 received, 20% packet loss, time 1015ms
rtt min/avg/max/mdev = 0.900/1.050/1.400/0.120 ms
```

输出中的点代表丢包，正常时每秒会刷出大量退格符把收到的应答"擦掉"。要注意洪泛模式流量极大，可能造成网络拥塞甚至被视作攻击，仅在受控环境谨慎使用，且通常需要 root 权限。

**给每行加时间戳**

用 -D 在每行前打印 UNIX 时间戳，便于和其他日志按时间对齐。

```bash
ping -c 2 -D 192.168.1.1
```

输出：

```
PING 192.168.1.1 (192.168.1.1) 56(84) bytes of data.
[1700000000.123456] 64 bytes from 192.168.1.1: icmp_seq=1 ttl=64 time=0.85 ms
[1700000000.123789] 64 bytes from 192.168.1.1: icmp_seq=2 ttl=64 time=0.91 ms

--- 192.168.1.1 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1001ms
rtt min/avg/max/mdev = 0.850/0.880/0.910/0.030 ms
```

方括号里是从 UNIX 纪元起的秒数和小数部分，精确到微秒。

**强制使用 IPv4**

域名同时有 IPv4 和 IPv6 记录时，用 -4 确保走 IPv4。

```bash
ping -4 -c 2 www.example.com
```

输出：

```
PING www.example.com (93.184.216.34) 56(84) bytes of data.
64 bytes from 93.184.216.34: icmp_seq=1 ttl=56 time=11.2 ms
64 bytes from 93.184.216.34: icmp_seq=2 ttl=56 time=10.7 ms

--- www.example.com ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1001ms
rtt min/avg/max/mdev = 10.700/10.950/11.200/0.250 ms
```

**强制使用 IPv6**

用 -6 测试目标的 IPv6 连通性。

```bash
ping -6 -c 2 ipv6.google.com
```

输出：

```
PING ipv6.google.com(2404:6800:4005:80c::200e (2404:6800:4005:80c::200e)) 56 data bytes
64 bytes from 2404:6800:4005:80c::200e: icmp_seq=1 ttl=117 time=8.34 ms
64 bytes from 2404:6800:4005:80c::200e: icmp_seq=2 ttl=117 time=8.91 ms

--- ipv6.google.com ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1001ms
rtt min/avg/max/mdev = 8.340/8.625/8.910/0.285 ms
```

只有本机和目标都支持 IPv6 时才会成功，否则会报地址不可达。

**设置 TTL 值**

用 -t 64 指定报文的初始生存时间。

```bash
ping -c 2 -t 16 8.8.8.8
```

输出：

```
PING 8.8.8.8 (8.8.8.8) 56(84) bytes of data.
64 bytes from 8.8.8.8: icmp_seq=1 ttl=55 time=14.1 ms
64 bytes from 8.8.8.8: icmp_seq=2 ttl=55 time=14.6 ms

--- 8.8.8.8 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1001ms
rtt min/avg/max/mdev = 14.100/14.350/14.600/0.250 ms
```

这里初始 TTL 设为 16，但收到的却是 55，说明对端回包时重新使用了自己的初始 TTL，回程 TTL 和去程无关。

**记录路由路径**

用 -R 让沿途路由器把地址写入报文，返回时打印出来。

```bash
ping -c 1 -R 192.168.1.1
```

输出：

```
PING 192.168.1.1 (192.168.1.1) 56(84) bytes of data.
64 bytes from 192.168.1.1: icmp_seq=1 ttl=64 time=0.95 ms
RR:      192.168.1.1
         192.168.1.1

--- 192.168.1.1 ping statistics ---
1 packets transmitted, 1 received, 0% packet loss, time 0ms
rtt min/avg/max/mdev = 0.950/0.950/0.950/0.000 ms
```

RR 行列出记录到的路由器地址，由于报文空间有限，只能在去程和回程各记录少数几跳，仅 IPv4 有效。

**填充特定字节模式**

用 -p ff 把数据区填满 0xff，排查与数据内容相关的故障。

```bash
ping -c 2 -p ff 192.168.1.1
```

输出：

```
PING 192.168.1.1 (192.168.1.1) 56(84) bytes of data.
64 bytes from 192.168.1.1: icmp_seq=1 ttl=64 time=0.88 ms
64 bytes from 192.168.1.1: icmp_seq=2 ttl=64 time=0.93 ms

--- 192.168.1.1 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1001ms
rtt min/avg/max/mdev = 0.880/0.905/0.930/0.025 ms
```

输出外观和普通 ping 一样，区别在于实际发出的载荷内容被替换成了指定字节。

**指定源地址或网卡**

多网卡主机上用 -I 强制从指定网卡发包。

```bash
ping -c 2 -I eth0 8.8.8.8
```

输出：

```
PING 8.8.8.8 (8.8.8.8) from 192.168.1.100 eth0: 56(84) bytes of data.
64 bytes from 8.8.8.8: icmp_seq=1 ttl=117 time=13.8 ms
64 bytes from 8.8.8.8: icmp_seq=2 ttl=117 time=14.2 ms

--- 8.8.8.8 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1001ms
rtt min/avg/max/mdev = 13.800/14.000/14.200/0.200 ms
```

首行会显示源地址和接口名，便于确认流量确实从预定出口发出。

**设置服务类型标记**

用 -Q 给报文打上 DSCP 标记，验证 QoS 策略。

```bash
ping -c 2 -Q 0x28 192.168.1.1
```

输出：

```
PING 192.168.1.1 (192.168.1.1) 56(84) bytes of data.
64 bytes from 192.168.1.1: icmp_seq=1 ttl=64 time=0.91 ms
64 bytes from 192.168.1.1: icmp_seq=2 ttl=64 time=0.96 ms

--- 192.168.1.1 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1001ms
rtt min/avg/max/mdev = 0.910/0.935/0.960/0.025 ms
```

输出本身看不出标记，需要配合抓包或网络设备的统计来确认 DSCP 值是否被正确携带和处理。
