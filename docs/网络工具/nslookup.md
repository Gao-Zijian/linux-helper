# nslookup

## 功能

向 DNS 名称服务器查询域名信息并支持交互式操作

## 基本用法

```bash
nslookup [-选项] [名称 | -] [服务器]
```

nslookup 用来向 DNS 名称服务器查询域名相关的信息，它有两种工作模式。非交互模式下，把要查询的域名作为第一个参数直接写在命令行上，例如 nslookup example.com，它会打印出结果就退出，这种一次一查的形式很适合放进脚本。交互模式则是在不带任何参数、或者第一个参数是减号并带上服务器地址时进入，此时会出现一个 `>` 提示符，你可以连续输入多个域名反复查询，也可以在里面切换服务器、更改查询类型，最后输入 exit 退出。

一次典型的非交互查询会先显示两段服务器信息，再给出答案。`Server:` 后面是本次查询实际使用的 DNS 服务器名称，`Address:` 后面是它的 IP 地址和服务端口（通常是 53），这两行告诉你结果是谁给的。紧接着常见的 `Non-authoritative answer:` 表示这个答案不是由该域的权威服务器直接给出的，而是某台服务器从缓存中取出的非权威应答；只有当直接询问权威服务器时，这行提示才会消失。再往下才是具体的 `Name:` 和 `Address:` 等记录内容。

查询类型默认为 A，也就是取 IPv4 地址；要查别的记录可以用 -type 或 -querytype 指定，例如 MX、NS、TXT、AAAA、SOA、ANY 等。给一个 IP 地址作为查询对象时，它会自动去做反向解析，返回对应的主机名。服务器默认取 /etc/resolv.conf 中配置的解析器，也可以在域名后面再写一个地址临时指定别的服务器，用来对比不同 DNS 的解析是否一致。此外还可以控制超时、重试、递归开关、端口、调试输出等，以便在网络排障时观察更细的过程。

## 常用选项

- `-type=类型`：指定要查询的资源记录类型，默认 A。可选值包括 A（IPv4 地址）、AAAA（IPv6 地址）、MX（邮件交换）、NS（权威服务器）、TXT（文本）、SOA（起始授权）、CNAME（别名）、PTR（反向指针）、ANY（全部）等。它也常写作 -querytype=类型，两者等价。

- `-querytype=类型`：与 -type 完全同义，用来指定查询类型。交互模式里对应的设置命令是 set type=类型。

- `-class=类别`：指定查询类别，常用 IN（Internet，默认）、CH（Chaos）、HS（Hesiod）以及 ANY（通配）。类别决定所查信息所属的协议组，交互模式下用 set class=类别 修改。

- `-server=服务器`：指定要查询的名称服务器。在多数实现里更常见的写法是把服务器作为第二个位置参数（如 nslookup example.com 8.8.8.8）；部分实现支持 -server=地址 的写法。进入交互模式后，可以用 server 命令随时把当前服务器切换到另一台。

- `-debug`：打开调试输出，显示服务器返回的完整应答报文以及查询过程中的中间报文。输出会比较冗长，适合排查应答细节。

- `-d2`：开启更详细的二级调试模式，打印比 -debug 更多的处理信息，用于深入分析 nslookup 自身的解析行为。

- `-vc`：强制使用虚拟电路（TCP）向服务器发送请求，而不是默认的 UDP。交互模式下用 set vc 设置，默认关闭。

- `-tcp`：部分版本提供的写法，作用与 -vc 相同，同样是用 TCP 进行查询。传统手册中正式列出的选项名是 -vc，遇到 -tcp 时可按 -vc 理解。

- `-norecurse`：关闭递归请求，告诉服务器若自己没有数据就不要替你去向其他服务器查询，只返回权威答案或参考信息。交互模式下用 set norecurse，默认行为是递归开启。

- `-domain=名称`：设置搜索列表为指定名称。对于点数不足、未以点结尾的查询名，nslookup 会依次追加搜索列表中的域去尝试解析。

- `-port=端口`：指定查询使用的名称服务器端口，默认 53。测试监听在非标准端口上的服务器时用它。

- `-timeout=秒数`：设置等待应答的初始超时时间，单位为秒。服务器响应慢时可以适当调大。

- `-retry=次数`：设置查询失败后的重试次数。网络不稳定时增加重试可以提高成功率。

- `-silent`：静默模式，不显示开头的相关提示与警告信息，只保留查询结果。在脚本中解析输出时可以让结果更干净。

## 常用用法示例

**查询域名的 IP 地址并读懂输出**

最常用的一次性查询。输出包含服务器信息、是否权威的提示和最终答案。

```bash
nslookup www.example.com
```

输出：

```
Server:         192.168.1.1
Address:        192.168.1.1#53

Non-authoritative answer:
Name:   www.example.com
Address: 93.184.215.14
```

逐行解释：`Server: 192.168.1.1` 是本次查询使用的 DNS 服务器；`Address: 192.168.1.1#53` 是该服务器的 IP 与端口，#53 表示 DNS 服务端口；空行之后的 `Non-authoritative answer:` 表示答案来自缓存而非该域的权威服务器；`Name:` 是查到的名称，`Address:` 是返回的 IPv4 地址。若直接询问权威服务器，这行 Non-authoritative 提示就不会出现。

**向指定服务器查询**

在域名后追加服务器地址，可以对比不同 DNS 的解析结果。

```bash
nslookup example.com 8.8.8.8
```

输出：

```
Server:         8.8.8.8
Address:        8.8.8.8#53

Non-authoritative answer:
Name:   example.com
Address: 93.184.215.14
```

这里 Server 与 Address 都变成了 8.8.8.8，说明应答来自指定的公共 DNS。

**查询 MX 邮件记录**

用 -type 指定记录类型，查看域名的邮件服务器配置。

```bash
nslookup -type=MX example.com
```

输出：

```
Server:         192.168.1.1
Address:        192.168.1.1#53

Non-authoritative answer:
example.com     MX preference = 10, mail exchanger = mail.example.com
example.com     MX preference = 20, mail exchanger = mail2.example.com
```

preference 是优先级（数值越小越优先），mail exchanger 是邮件服务器主机名。

**查询 NS 权威服务器**

确认某个域由哪些服务器负责解析。

```bash
nslookup -type=NS example.com
```

输出（节选答案部分）：

```
Non-authoritative answer:
example.com     nameserver = a.iana-servers.net
example.com     nameserver = b.iana-servers.net
```

nameserver 后面就是该域的权威域名服务器。

**查询 TXT 文本记录**

TXT 常用于 SPF 策略和域名所有权验证。

```bash
nslookup -type=TXT example.com
```

输出（节选）：

```
Non-authoritative answer:
example.com     text = "v=spf1 -all"
```

text 后面引号里的内容就是 TXT 记录值。

**查询 AAAA 记录**

确认域名是否配置了 IPv6 地址。

```bash
nslookup -querytype=AAAA example.com
```

输出（节选）：

```
Non-authoritative answer:
Name:   example.com
Address: 2606:2800:21f:cb07:6820:80da:af6b:8b2c
```

返回的 Address 是一个 IPv6 地址。

**反向查询 IP 地址**

把 IP 作为查询对象，nslookup 会自动做 PTR 反向解析。

```bash
nslookup 8.8.8.8
```

输出（节选）：

```
Non-authoritative answer:
8.8.8.8.in-addr.arpa    name = dns.google
```

name 后面就是该地址对应的主机名。反向解析不一定存在，查不到时会提示找不到记录。

**查询所有记录**

用 ANY 类型一次列出服务器愿意返回的全部记录。

```bash
nslookup -type=ANY example.com
```

输出会同时包含 A、AAAA、NS、SOA、MX、TXT 等多种记录。需要注意不少服务器会限制或精简 ANY 查询的返回内容，实际条数因服务器而异。

**进入交互模式连续查询**

不带任何参数直接运行即可进入交互模式，使用默认服务器。

```bash
nslookup
```

进入后显示 `>` 提示符，可以依次输入域名查询，输入 exit 退出。典型会话如下：

```
> www.example.com
Server:         192.168.1.1
Address:        192.168.1.1#53

Non-authoritative answer:
Name:   www.example.com
Address: 93.184.215.14
> exit
```

**用减号加服务器进入交互模式**

第一个参数是减号、第二个参数是服务器时，也会进入交互模式并先把默认服务器切换到它。

```bash
nslookup - 8.8.8.8
```

提示符出现后，后续所有查询都会发往 8.8.8.8，直到用 server 命令再次切换。

**在交互模式中切换类型与服务器**

交互模式支持 set 命令修改状态，适合连续做多组对比查询。

```bash
nslookup
```

交互输入与输出：

```
> set type=MX
> example.com
Non-authoritative answer:
example.com     MX preference = 10, mail exchanger = mail.example.com
> server 8.8.8.8
Default server: 8.8.8.8
Address: 8.8.8.8#53
> exit
```

`set type=MX` 把查询类型改成 MX，`server 8.8.8.8` 把默认服务器切换过去；`lserver` 则总是用最初的服务器去查新服务器的地址。

**查看调试输出**

-debug 会打印完整的应答报文，用于核对细节。

```bash
nslookup -debug example.com
```

输出在常规答案之前会多出一段以 HEADER、QUESTION SECTION、ANSWER SECTION 等标识的原始报文内容，包含 opcode、status、flags 和各段计数，便于判断是否被截断或是否权威。

**查看更详细的二级调试信息**

-d2 比 -debug 输出更多处理过程信息。

```bash
nslookup -d2 example.com
```

输出会包含 nslookup 解析名称、选择服务器、处理应答等各步骤的跟踪信息，内容相当冗长，一般只在深入排查时使用。

**使用 TCP 查询**

-vc 或 -tcp 强制走 TCP，用于应答较大或需要可靠传输的场景。

```bash
nslookup -vc example.com
```

输出格式不变，但请求通过 TCP 连接发送；在只允许 TCP 查询或 UDP 被阻断的网络里，这个选项能避免查询失败。

**关闭递归查询**

-norecurse 让服务器只回答自己权威区内的数据或给出参考信息。

```bash
nslookup -norecurse example.com
```

当被查询服务器对该域不权威时，输出里不会出现 Non-authoritative answer 下的最终地址，而是返回若干 nameserver 参考信息。

**控制端口、超时与重试**

这些选项用于测试非标准端口和网络不稳定的情况。

```bash
nslookup -port=5353 -timeout=10 -retry=3 example.com 127.0.0.1
```

-port 把查询端口改成 5353，-timeout 把超时设为 10 秒，-retry 把重试次数设为 3，最后的 127.0.0.1 指定服务器。适合验证本地搭建的测试 DNS。

**设置搜索域并使用静默模式**

-domain 让点数不足的名称自动追加后缀，-silent 让输出更干净。

```bash
nslookup -domain=example.com -silent www
```

这里 www 会被补全为 www.example.com 再去查询；-silent 去掉开头的提示信息，输出中只保留查询结果，便于脚本解析。
