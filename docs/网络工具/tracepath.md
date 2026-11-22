# tracepath

## 功能

探测到目标的路径并自动发现路径 MTU

## 基本用法

```bash
tracepath [选项] 目标主机
```

tracepath 用来追踪一个数据包从本机到目标主机所经过的路由，并顺便测出整条路径的最大传输单元（MTU）。它和 traceroute 很像：把探测包的 TTL 从 1 开始逐跳递增，每一跳的路由器把 TTL 减到 0 后回送 ICMP 超时报文，于是就能逐跳列出路径。最直接的用法是 tracepath www.example.com，它会打印每一跳的地址和往返时间，并在过程中自动尝试不同大小的包来发现路径 MTU。

它最大的特点是无需 root 权限。tracepath 使用普通的 UDP socket，靠接收 ICMP 报文来获取路径信息，不需要构造原始报文，因此普通用户也能直接运行，不像 traceroute 那样常常需要 setuid 或 CAP_NET_RAW。这种设计牺牲了一部分灵活性——它不能像 traceroute 那样切换 ICMP、TCP 等多种探测协议，可调的选项也少得多——但换来的是更高的安全性，不必给程序提升权限，更适合在多用户环境或受限容器里使用。

输出里除了逐跳的时间，还会出现 pmtu 字样，表示探测到的路径 MTU。网络设备的 MTU 往往默认为 1500 字节，如果路径中某一段更小，大包就会在那里被丢弃或被分片，tracepath 能帮你把这个问题暴露出来。每一行末尾的时间是该跳的往返耗时，单位毫秒；若某跳显示 no reply，说明这次探测没有收到回应，可能是设备不回复或对其做了限速，并不一定代表链路故障。最后一行 Resume 汇总了发现的 MTU、去程和回程的跳数。

## 常用选项

- `-n`：只显示数字 IP 地址，不做反向 DNS 解析。DNS 不可用或解析很慢时加上它，输出更快也更干净，例如 tracepath -n 8.8.8.8。

- `-m 跳数`：设置探测的最大跳数，也就是 TTL 上限，默认是 30。目标很远或想看更长的路径时调大，例如 tracepath -m 64 host；结构简单时调小可以更快结束。

- `-p 端口`：指定探测使用的目标 UDP 起始端口。探测包会从该端口开始发送，换端口有时能绕过基于特定端口的过滤，例如 tracepath -p 40000 host。

- `-b`：同时打印 IP 地址和主机名。默认输出通常在两者之间择一显示，加上 -b 后每一跳会同时给出名字和数值地址，方便对照，例如 tracepath -b 8.8.8.8。

- `-l 长度`：设置探测报文的初始长度，单位是字节。通过从一个较大的包开始探测，可以更快地逼近路径 MTU；若怀疑链路 MTU 偏小，可用它指定合适的起始值，例如 tracepath -l 1472 host。

## 常用用法示例

**追踪路径并查看路径 MTU**

最典型的用法是直接打印逐跳结果和自动探测到的 MTU。

```bash
tracepath www.example.com
```

输出：

```
 1?: [LOCALHOST]                      pmtu 1500
 1:  192.168.1.1                                            1.234ms 
 1:  192.168.1.1                                            1.123ms 
 2:  10.0.0.1                                               8.234ms 
 2:  10.0.0.1                                               8.012ms 
 3:  no reply
 4:  93.184.216.34                                        12.345ms reached
     Resume: pmtu 1500 hops 4 back 4
```

逐行说明：第一行里的 `1?: [LOCALHOST] pmtu 1500` 表示从本机（LOCALHOST）出发，问号是第 1 跳的标记，pmtu 1500 说明当前探测到的路径 MTU 是 1500 字节。随后每行开头是跳数序号，中间是该跳的地址，末尾是往返时间（毫秒）；同一跳可能出现两行，因为程序用不同大小的包各探测一次。第 3 行的 no reply 表示这一跳没有回应，可能是不回复 ICMP 或做了限速。带 reached 的行表示包已到达目标。最后 Resume 一行汇总：pmtu 1500 是最终确认的路径 MTU，hops 4 是去程跳数，back 4 是回程跳数。

**不解析主机名**

用 -n 只显示数字地址，避免反向 DNS 的开销。

```bash
tracepath -n 8.8.8.8
```

输出：

```
 1?: [LOCALHOST]                      pmtu 1500
 1:  192.168.1.1                                            1.123ms 
 2:  10.0.0.1                                               7.882ms 
 3:  72.14.214.66                                         11.234ms 
 4:  8.8.8.8                                              12.345ms reached
     Resume: pmtu 1500 hops 4 back 4
```

输出中不再出现主机名，全部以 IP 显示，适合脚本解析。

**限制最大跳数**

用 -m 10 把探测范围限制在 10 跳以内。

```bash
tracepath -m 10 www.example.com
```

输出：

```
 1?: [LOCALHOST]                      pmtu 1500
 1:  192.168.1.1                                            1.123ms 
 2:  10.0.0.1                                               8.234ms 
 3:  93.184.216.34                                        12.345ms reached
     Resume: pmtu 1500 hops 3 back 3
```

目标只隔了 3 跳就到达，远小于设定的上限 10。

**指定探测端口**

用 -p 40000 更改探测包使用的目标端口。

```bash
tracepath -p 40000 8.8.8.8
```

输出：

```
 1?: [LOCALHOST]                      pmtu 1500
 1:  192.168.1.1                                            1.234ms 
 2:  10.0.0.1                                               8.012ms 
 3:  8.8.8.8                                              12.123ms reached
     Resume: pmtu 1500 hops 3 back 3
```

端口改变不会影响输出格式，但能避开针对默认端口的过滤规则。

**同时显示主机名和 IP**

用 -b 让每一跳同时给出名字和数值地址。

```bash
tracepath -b 8.8.8.8
```

输出：

```
 1?: [LOCALHOST]                      pmtu 1500
 1:  router.local (192.168.1.1)                             1.234ms 
 2:  10.0.0.1 (10.0.0.1)                                    8.012ms 
 3:  dns.google (8.8.8.8)                                  12.345ms reached
     Resume: pmtu 1500 hops 3 back 3
```

每一行在地址后面用括号补上 IP，便于把名字和实际地址对应起来。

**指定初始包长度**

用 -l 1472 从一个较大的包开始探测 MTU。

```bash
tracepath -l 1472 www.example.com
```

输出：

```
 1?: [LOCALHOST]                      pmtu 1500
 1:  192.168.1.1                                            1.234ms 
 1:  192.168.1.1                                            1.123ms 
 2:  10.0.0.1                                               8.234ms 
 3:  93.184.216.34                                        12.345ms reached
     Resume: pmtu 1500 hops 3 back 3
```

从 1472 字节的载荷开始探测，能更快逼近链路的实际 MTU；若某段 MTU 更小，就会在对应的 pmtu 行上体现出来。

**探测 IPv6 目标**

tracepath 同样支持 IPv6 地址。

```bash
tracepath ipv6.google.com
```

输出：

```
 1?: [LOCALHOST]                      pmtu 1500
 1:  2404:6800:4005:80c::200e                               8.234ms 
 2:  2404:6800:4005:80c::200e                               8.012ms reached
     Resume: pmtu 1500 hops 2 back 2
```

IPv6 地址直接显示在跳数后面，pmtu 的含义和 IPv4 相同。

**发现较小的路径 MTU**

当路径中存在 MTU 较小的链路时，pmtu 会如实反映。

```bash
tracepath 10.1.1.1
```

输出：

```
 1?: [LOCALHOST]                      pmtu 1500
 1:  192.168.1.1                                            1.234ms 
 1:  192.168.1.1                                            1.123ms pmtu 1400
 2:  10.1.1.1                                               8.234ms reached
     Resume: pmtu 1400 hops 2 back 2
```

注意第 1 跳后面的 pmtu 从 1500 降到了 1400，说明路径中某处链路的 MTU 只有 1400 字节，最终 Resume 也确认了这一结果；这对排查大包无法通过的故障非常关键。

**遇到不回应的跳**

某些路由器不回复探测报文，会显示 no reply。

```bash
tracepath 8.8.8.8
```

输出：

```
 1?: [LOCALHOST]                      pmtu 1500
 1:  192.168.1.1                                            1.234ms 
 2:  no reply
 3:  8.8.8.8                                              12.345ms reached
     Resume: pmtu 1500 hops 3 back 3
```

第 2 跳没有回应，但第 3 跳仍能到达，说明这只是该设备不响应探测，链路本身是通的。

**先确认连通再追踪**

可先用 ping 确认目标在线，再用 tracepath 看路径。

```bash
ping -c 2 8.8.8.8 && tracepath 8.8.8.8
```

输出：

```
PING 8.8.8.8 (8.8.8.8) 56(84) bytes of data.
64 bytes from 8.8.8.8: icmp_seq=1 ttl=117 time=12.1 ms
64 bytes from 8.8.8.8: icmp_seq=2 ttl=117 time=11.8 ms

--- 8.8.8.8 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1001ms
rtt min/avg/max/mdev = 11.800/11.950/12.100/0.150 ms
 1?: [LOCALHOST]                      pmtu 1500
 1:  192.168.1.1                                            1.234ms 
 2:  10.0.0.1                                               8.234ms 
 3:  8.8.8.8                                              12.345ms reached
     Resume: pmtu 1500 hops 3 back 3
```

用 && 串起来，只有 ping 成功才继续追踪，避免对不通的目标做无用探测。

**定位大包丢弃的位置**

结合 -l 设置大包，找出路径上 MTU 的瓶颈。

```bash
tracepath -l 2000 8.8.8.8
```

输出：

```
 1?: [LOCALHOST]                      pmtu 1500
 1:  192.168.1.1                                            1.234ms 
 1:  192.168.1.1                                            1.123ms pmtu 1400
 2:  10.0.0.1                                               8.234ms 
 3:  8.8.8.8                                              12.345ms reached
     Resume: pmtu 1400 hops 3 back 3
```

即使从 2000 字节的大包开始，tracepath 也会逐步下调并在第 1 跳后把 pmtu 收敛到 1400，说明瓶颈就在这一跳之后。

**普通用户直接运行**

无需任何提权即可使用，这是 tracepath 相比 traceroute 的显著优势。

```bash
tracepath 192.168.1.1
```

输出：

```
 1?: [LOCALHOST]                      pmtu 1500
 1:  192.168.1.1                                            0.823ms 
 1:  192.168.1.1                                            0.945ms reached
     Resume: pmtu 1500 hops 1 back 1
```

目标就在同一局域网，1 跳直达，普通用户无需 sudo 就能得到完整结果。
