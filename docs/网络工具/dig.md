# dig

## 功能

向 DNS 域名服务器发起查询并完整显示应答细节

## 基本用法

```bash
dig [@服务器] [-b 地址[#端口]] [-c 类别] [-f 文件] [-h] [-k 密钥文件] [-m] [-n] [-p 端口] [-q 名称] [-t 类型] [-x 地址] [-y [hmac:]名称:密钥] [-4|-6] [名称] [类型] [类别] [+查询选项...]
```

dig 是一个直接和 DNS 域名服务器对话的查询工具。你把要查的域名交给它，它就把查询发出去，再把服务器返回的应答原原本本地摊在你面前。最常见的调用是 dig 加一个域名，例如 dig example.com，此时它会查询该域名的 A 记录，也就是IPv4 地址；如果加上类型参数，比如 dig example.com MX，就能改查邮件交换记录，TXT、NS、CNAME、AAAA、SOA 等各种记录类型都可以这样查。它的输出不像简单工具只给一个结果，而是把应答拆成若干段落完整展示，所以排障时能看到答案来自哪里、是否被缓存、服务器有没有开启递归等关键线索。

默认情况下，dig 会读取本机 /etc/resolv.conf 里列出的名称服务器并把查询依次发给它们；如果不指定任何参数直接敲 dig，它会查询根域「.」的 NS 记录。如果你想绕过本机缓存、直接问某台权威服务器，就在最前面用 @ 加上服务器地址，例如 dig @8.8.8.8 example.com。当域名带的点数不足、被当成相对名称时，是否套用 /etc/resolv.conf 里的搜索后缀由 +search 控制，而默认是不套用的；给名称末尾补一个点（如 example.com.）即可明确表示绝对名称。

dig 的输出既能看得细，也能收得很短。用 +short 可以把冗长的分段输出压成一行答案，非常适合脚本里直接取 IP；用 +noall 关掉所有显示项、再配合 +answer 等开关，就能精确拼出自己想要的字段。排障解析链路时 +trace 会从根服务器开始一步步追踪委派过程，而 +recurse 与 +norecurse 可以分别打开和关闭查询里的递归标志，用来对比递归服务器与权威服务器 answering 的差异。此外它还支持批量模式（-f 从文件逐行读查询）、指定源地址（-b）、非标准端口（-p）、指定 IPv4 或 IPv6 传输（-4/-6）以及 DNSSEC 相关查询，足以覆盖从日常查记录到专业诊断的各种场景。

## 常用选项

- `@服务器`：放在命令最前面，指定要查询的 DNS 服务器，可以是主机名、IPv4 地址或 IPv6 地址。写主机名时 dig 会先把它解析成地址再发查询；不写则使用 /etc/resolv.conf 中列出的服务器。想绕过本地缓存、验证某台权威服务器是否已生效时常用它，例如 dig @8.8.8.8 example.com。
- `-b 地址[#端口]`：设置查询使用的源 IP 地址，必须是本机某个网络接口上的合法地址，或 0.0.0.0、::。可在地址后追加 #端口 指定源端口。多网卡机器上想明确从某个接口发出查询时会用到。
- `-c 类别`：设置查询类别，默认是 IN（Internet），也可指定 CH（Chaosnet）、HS（Hesiod）等。查询 version.bind、hostname.bind 这类 Chaosnet 记录时会用 -c CH。
- `-f 文件`：进入批处理模式，从指定文件逐行读取查询请求，每行格式与命令行查询相同。需要一次性查询大量域名时非常方便。
- `-h`：打印命令行参数与选项的简要摘要后退出，忘记某个选项写法时可以快速查看。
- `-k 密钥文件`：指定 TSIG 密钥文件，用事务签名对发出的查询和收到的应答做签名与验证，常用于向支持 TSIG 的服务器做安全查询或区域传送。
- `-m`：开启内存使用调试，把内存分配情况输出到标准错误，主要用于排查 dig 自身的内存问题，日常查询用不到。
- `-n`：在较旧的 BIND 9 版本中是 nibble（半字节）开关，让 IPv6 反向查询改用 RFC1886 定义的 IP6.INT 域和半字节标签格式，而默认使用 IP6.ARPA。新版本把同一含义改写为 -i。由于 IP6.ARPA 已是标准做法，这个选项现在很少用到。
- `-p 端口`：指定查询发往服务器的目标端口，代替标准 DNS 端口 53。用于测试监听在非标准端口上的名称服务器，例如 dig -p 5353 @127.0.0.1 example.com。
- `-q 名称`：显式设置查询名称。当名称是以 - 开头的特殊字符串、或想把它与其他参数清楚区分开时，用 -q 避免被误认为选项。
- `-t 类型`：设置查询的记录类型，可以是 BIND 9 支持的任意有效类型，默认 A。类型写成 AXFR 表示请求完整区域传送，写成 ixfr=N 表示请求从序列号 N 之后的增量区域传送。
- `-x 地址`：反向查询的简写形式。给定 IPv4 或 IPv6 地址后，dig 会自动构造反向查询名（IPv4 为倒序加 in-addr.arpa，IPv6 为半字节加 ip6.arpa），并把类型设为 PTR、类别设为 IN，无需再手工写名称和类型。
- `-y [hmac:]名称:密钥`：在命令行直接给出 TSIG 密钥。hmac 为签名算法（默认 HMAC-MD5），名称是密钥名，密钥是 base64 字符串。注意在多用户系统上，密钥可能出现在 ps 输出和 shell 历史里，更安全的做法是改用 -k 从文件读取。
- `-4`：强制只使用 IPv4 作为查询传输，解析 @服务器 的主机名时也只看 A 记录。
- `-6`：强制只使用 IPv6 作为查询传输，解析 @服务器 的主机名时也只看 AAAA 记录。
- `+short` / `+noshort`：切换精简答案格式。开启后只输出答案的核心内容（如 IP 地址），省去所有分段与统计信息，适合脚本取值；默认关闭。该选项作用于全局，不能在单次查询里临时覆盖。
- `+noall` / `+all`：一次性清除或设置所有显示标志。+noall 把 HEADER、QUESTION、ANSWER、AUTHORITY、ADDITIONAL、统计等显示项全部关掉，常与 +answer、+short 等搭配，从零开始精确拼装输出。
- `+trace` / `+notrace`：开启后从根名称服务器开始做迭代查询，沿着委派路径一路跟随 referral，显示每一级服务器的应答，用来观察域名解析的完整链路。开启时递归会自动关闭，且会自动带上 +dnssec。默认关闭。
- `+recurse` / `+norecurse`：设置或清除查询中的 RD（recursion desired）位。默认设置，即 dig 发送递归查询；+norecurse 则关闭递归，让服务器只回答自己权威区内的数据或返回 referral。使用 +trace 或 +nssearch 时递归会自动关闭。
- `+multiline` / `+nomultiline`：以易读的多行格式并附带注释来打印记录，对 SOA、DNSKEY 这类字段较多的记录尤其有用。默认每条记录占一行，便于机器解析。
- `+search` / `+nosearch`：使用或不使用 /etc/resolv.conf 中 search 或 domain 指令定义的搜索列表。默认不使用；名称末尾带点时也不会触发搜索。
- `+dnssec` / `+nodnssec`：在查询的 OPT 记录中设置 DO（DNSSEC OK）位，请求服务器一并返回 DNSSEC 相关记录（如 RRSIG、DNSKEY），用于验证域名签名。默认关闭。
- `+subnet=地址[/前缀长度]` / `+nosubnet`：在查询中携带 EDNS Client Subnet 选项，把指定的 IP 或网段告知递归服务器，让其按该客户端位置返回就近结果。+subnet=0 或 +subnet=0.0.0.0/0 表示空地址和零前缀，明确告诉服务器不要使用客户端地址信息。默认不发送。
- `+tcp` / `+notcp`：强制使用或禁用 TCP 查询。默认用 UDP，仅 AXFR、IXFR 等需要可靠传输时自动改用 TCP。
- `+vc` / `+novc`：+tcp 的旧式同义写法，vc 意为虚电路，为向后兼容保留。
- `+time=T`：设置查询超时为 T 秒，默认 5 秒；小于 1 的值按 1 秒计。
- `+tries=T`：设置向服务器发送查询的总尝试次数，默认 3；小于等于 0 时按 1 处理。
- `+retry=T`：设置重试次数，默认 2，不包含首次查询。
- `+ndots=D`：设置名称中至少出现多少个点才被视为绝对名称，默认取 /etc/resolv.conf 的 ndots 值，没有配置时为 1。点数不足的名称会被当作相对名称，在搜索列表中查找。
- `+domain=名称`：把搜索列表设为单一域名称，效果类似 resolv.conf 的 domain 指令，同时启用类似 +search 的处理。
- `+comments` / `+nocomments`：显示或隐藏输出中的注释行（以分号开头的说明），默认显示。
- `+stats` / `+nostats`：显示或隐藏末尾的统计信息（查询时间、响应服务器、时间、消息大小），默认显示。
- `+cmd` / `+nocmd`：显示或隐藏输出开头关于 dig 版本和所用选项的注释，默认显示。
- `+qr` / `+noqr`：打印或不打印实际发出的查询报文，默认不打印，用于核对 dig 究竟发了什么。
- `+question` / `+noquestion`：显示或隐藏 QUESTION SECTION，默认以注释形式显示。
- `+answer` / `+noanswer`：显示或隐藏 ANSWER SECTION，默认显示，是 +noall 之后最常用的开关之一。
- `+authority` / `+noauthority`：显示或隐藏 AUTHORITY SECTION，默认显示。
- `+additional` / `+noadditional`：显示或隐藏 ADDITIONAL SECTION，默认显示。
- `+identify` / `+noidentify`：在 +short 模式下是否显示应答服务器的 IP 和端口，默认不显示。
- `+nssearch` / `+nonssearch`：查找被查询名称所在区的权威服务器，并列出每台服务器对该区的 SOA 记录，默认关闭。
- `+cdflag` / `+nocdflag`：设置或清除 CD（checking disabled）位，请求服务器跳过 DNSSEC 验证。
- `+bufsize=B`：设置通过 EDNS0 宣告的 UDP 缓冲区大小为 B 字节，范围 0 到 65535，非 0 值会发送 EDNS 查询。
- `+edns=#`：指定查询使用的 EDNS 版本，0 到 255，设置后会发送 EDNS 查询。
- `+ttlid` / `+nottlid`：打印记录时显示或不显示 TTL，默认显示。
- `+ttlunits` / `+nottlunits`：用 s、m、h、d、w 这类可读单位显示 TTL，隐含 +ttlid。
- `+cl` / `+nocl`：打印记录时显示或不显示 CLASS，默认不显示。
- `+fail` / `+nofail`：控制收到 SERVFAIL 或 referral 后是否尝试下一台服务器，默认行为由版本决定。
- `+ignore` / `+noignore`：忽略 UDP 应答里的截断标志而不改用 TCP 重试，默认会用 TCP 重试。
- `+onesoa` / `+noonesoa`：执行 AXFR 时只打印起始 SOA 还是同时打印起始和结束两条 SOA，默认两条都打印。
- `+nsid` / `+nonsid`：发送查询时携带 EDNS 名称服务器 ID 请求。
- `+split=W`：把资源记录中较长的十六进制或 base64 字段按 W 字符分段显示，0 表示不分段。

## 常用用法示例

**查询 A 记录并逐段读懂完整输出**

下面用一次最典型的 A 记录查询展示 dig 的默认输出。注意其中 IP、TTL、查询耗时、消息 ID 和时间戳会随网络与环境变化，这里给出的是典型形态，重点是看懂每个段落和字段。

```bash
dig www.example.com A
```

输出：

```
; <<>> DiG 9.18.28 <<>> www.example.com A
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 52341
;; flags: qr rd ra; QUERY: 1, ANSWER: 1, AUTHORITY: 2, ADDITIONAL: 3

;; OPT PSEUDOSECTION:
; EDNS: version: 0, flags:; udp: 1232

;; QUESTION SECTION:
;www.example.com.               IN      A

;; ANSWER SECTION:
www.example.com.        86400   IN      A       93.184.215.14

;; AUTHORITY SECTION:
example.com.            86400   IN      NS      a.iana-servers.net.
example.com.            86400   IN      NS      b.iana-servers.net.

;; ADDITIONAL SECTION:
a.iana-servers.net.     86400   IN      A       199.43.135.53
b.iana-servers.net.     86400   IN      A       199.43.133.53
a.iana-servers.net.     86400   IN      AAAA    2001:500:8f::53

;; Query time: 21 msec
;; SERVER: 192.168.1.1#53(192.168.1.1)
;; WHEN: Sun Nov 22 10:30:15 CST 2026
;; MSG SIZE  rcvd: 178
```

逐段解释如下。开头以分号开头的前两行是注释，`<<>>` 之间是 dig 的版本号和本次参数，`global options: +cmd` 表示启用了显示开头注释的选项。

HEADER 段是应答头部。`opcode: QUERY` 说明这是一次标准查询；`status: NOERROR` 是应答状态码，NOERROR 表示查询成功，常见的其他取值还有 NXDOMAIN（域名不存在）、SERVFAIL（服务器内部错误）、REFUSED（服务器拒绝应答）、FORMERR（格式错误）；`id: 52341` 是查询的事务 ID，用于把应答和请求配对。`flags` 里的 qr 表示这是一条应答报文，rd 表示请求了递归，ra 表示服务器支持递归，如果是权威服务器直接回答还会出现 aa 标志。`QUERY: 1, ANSWER: 1, AUTHORITY: 2, ADDITIONAL: 3` 分别给出问题、答案、授权、附加四个段里的记录条数。

OPT PSEUDOSECTION 是 EDNS 伪记录段，`version: 0` 表示 EDNS0，`udp: 1232` 是服务器愿意接收的 UDP 报文大小；它不属于真正的回答内容，只承载扩展信息。

QUESTION SECTION 复述了发出的提问。`;www.example.com.` 是查询名，末尾的点代表根、表示这是绝对名称；`IN` 是类别；`A` 是查询类型。

ANSWER SECTION 是真正的核心答案。每行依次为名称、TTL、类别、类型、记录数据：`www.example.com.` 是记录名，`86400` 是 TTL（存活时间，单位秒，表示这条结果可被缓存 86400 秒即一天），`IN` 是类别，`A` 是记录类型，`93.184.215.14` 是返回的 IPv4 地址。常见记录类型中，A 把域名指向 IPv4 地址，AAAA 指向 IPv6 地址，CNAME 表示别名并指向另一个域名，MX 给出邮件服务器及其优先级，NS 给出负责该区的权威服务器，TXT 携带任意文本（常用于 SPF、域名验证），SOA 则描述一个区的起始授权信息。

AUTHORITY SECTION 列出该区的权威服务器，这里是两条 NS 记录，说明 example.com 由 a.iana-servers.net 和 b.iana-servers.net 负责。

ADDITIONAL SECTION 是附加信息，通常给出授权服务器的地址，省去客户端再查一次。这里包含两台 NS 的 A 记录和一条 AAAA 记录。

最后是统计行：`Query time` 是查询耗时，`SERVER` 显示应答服务器的地址和端口，`WHEN` 是查询发生的时间，`MSG SIZE rcvd` 是收到的报文字节数。这几行在排障缓存和延迟时很有价值。

**指定公共 DNS 服务器查询**

用 @ 绕过本机缓存，直接向指定服务器发问，常用于确认解析是否已经在全球生效。

```bash
dig @8.8.8.8 example.com A
```

输出（节选 ANSWER 与统计行）：

```
;; ANSWER SECTION:
example.com.            300     IN      A       93.184.215.14

;; Query time: 12 msec
;; SERVER: 8.8.8.8#53(8.8.8.8)
```

这里 SERVER 一行明确显示应答来自 8.8.8.8，而不是本机的默认解析器。

**用 +short 取精简答案**

脚本里通常只要一个 IP，+short 会把所有分段和注释都去掉，只留下答案值。

```bash
dig +short example.com A
```

输出：

```
93.184.215.14
```

如果域名有多条 A 记录，会每行一个依次列出。

**用 +noall +answer 精确控制输出**

想保留答案段的完整字段（含 TTL 和类型）但不要其他内容时，先关掉所有显示再打开答案段。

```bash
dig +noall +answer example.com MX
```

输出：

```
example.com.            3600    IN      MX      10 mail.example.com.
example.com.            3600    IN      MX      20 mail2.example.com.
```

MX 记录的数字是优先级，数值越小越优先。

**查询 MX 邮件交换记录**

排查邮件收发问题时查看域名的邮件服务器配置。

```bash
dig example.com MX +short
```

输出：

```
10 mail.example.com.
20 mail2.example.com.
```

**查询 AAAA 记录**

确认域名是否配置了 IPv6 地址。

```bash
dig AAAA example.com +short
```

输出（若已配置 IPv6）：

```
2606:2800:21f:cb07:6820:80da:af6b:8b2c
```

**查询 NS 记录**

查看某个域由哪些权威服务器负责。

```bash
dig example.com NS +short
```

输出：

```
a.iana-servers.net.
b.iana-servers.net.
```

**查询 TXT 记录**

TXT 常用于 SPF 反垃圾邮件策略和域名所有权验证。

```bash
dig example.com TXT +short
```

输出：

```
"v=spf1 -all"
```

**查询 CNAME 别名**

确认一个名称是否指向另一个规范名称。

```bash
dig www.example.com CNAME +short
```

输出：

```
example.com.
```

**查询 SOA 并以多行显示**

SOA 字段较多，配合 +multiline 会加上注释，读起来更清楚。

```bash
dig example.com SOA +multiline +noall +answer
```

输出：

```
example.com.            86400 IN SOA a.iana-servers.net. hostmaster.iana.org. (
                                2024010101 ; serial
                                10800      ; refresh (3 hours)
                                3600       ; retry (1 hour)
                                604800     ; expire (1 week)
                                86400      ; minimum (1 day)
                                )
```

其中 serial 是区数据的序列号，每次修改区文件都应递增；refresh、retry、expire、minimum 分别是从服务器刷新、重试、过期和否定缓存的时间。

**反向查询 IP 对应的域名**

用 -x 把地址反解为主机名，无需手工拼 in-addr.arpa。

```bash
dig -x 8.8.8.8 +short
```

输出：

```
dns.google.
```

等价的手写形式是 dig 8.8.8.8.in-addr.arpa PTR。

**追踪完整解析链路**

+trace 从根服务器开始逐级追踪委派，用来定位解析在哪一层出错。

```bash
dig +trace example.com A
```

输出会依次列出根服务器、顶级域服务器、权威服务器的应答，每段都带有收到来自哪台服务器的注释，最终在权威服务器段给出答案。若某一级返回 SERVFAIL 或迟迟没有 referral，问题通常就出在那里。

**对比递归与非递归查询**

+norecurse 关闭递归，可观察服务器是给出权威答案还是只返回 referral。

```bash
dig +norecurse example.com A
```

输出（节选 HEADER 与 AUTHORITY）：

```
;; flags: qr; QUERY: 1, ANSWER: 0, AUTHORITY: 2, ADDITIONAL: 0

;; AUTHORITY SECTION:
example.com.            86400   IN      NS      a.iana-servers.net.
example.com.            86400   IN      NS      b.iana-servers.net.
```

注意 flags 里不再有 ra/rd 的组合含义所暗示的完整答案，ANSWER 为 0，服务器只给出 NS 参考信息。

**查询 DNSSEC 签名记录**

+dnssec 请求服务器一并返回签名，用于验证应答的真实性。

```bash
dig example.com A +dnssec +noall +answer
```

输出：

```
example.com.            300     IN      A       93.184.215.14
example.com.            300     IN      RRSIG   A 8 2 300 20261201000000 20261101000000 12345 example.com. ...
```

RRSIG 记录保存了对 A 记录的数字签名，配合 DNSKEY 可以完成验证链。

**携带 EDNS 客户端子网信息**

+subnet 把客户端所在网段告知递归服务器，便于返回就近节点。

```bash
dig @8.8.8.8 example.com +subnet=203.0.113.0/24 +short
```

输出：

```
93.184.215.14
```

应答中的 OPT 段会回显所收到的子网信息，可用 dig @8.8.8.8 example.com +subnet=203.0.113.0/24 查看完整输出确认。

**批处理模式一次查多个域名**

把多条查询写进文件，每行一条，用 -f 一次读完，适合批量核对。

```bash
cat queries.txt
dig -f queries.txt +short
```

queries.txt 内容：

```
example.com A
example.org MX
example.net NS
```

输出：

```
93.184.215.14
10 mail.example.org.
a.iana-servers.net.
b.iana-servers.net.
```

**向非标准端口查询**

测试监听在其他端口上的名称服务器时用 -p 指定端口。

```bash
dig @127.0.0.1 -p 5353 example.com +short
```

输出为测试服务器返回的答案；若端口上没有服务，通常会得到超时或 REFUSED。

**强制使用 IPv4 或 IPv6 传输**

在多栈网络里可以限制查询只走某一种协议，便于验证连通性。

```bash
dig -4 example.com +short
dig -6 @2001:4860:4860::8888 example.com +short
```

输出均为对应域名解析出的地址；第一条走 IPv4 传输，第二条经 IPv6 地址向服务器查询。
