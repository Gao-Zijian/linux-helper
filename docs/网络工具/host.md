# host

## 功能

执行 DNS 查询并显示域名与地址之间的解析结果

## 基本用法

```bash
host [-aCdlnrsTvWw] [-c 类别] [-N ndots] [-R 次数] [-t 类型] [-W 秒数] [-m 标志] [-4|-6] 名称 [服务器]
```

host 是一个轻量的 DNS 查询工具，最常做的事情是把域名翻译成 IP 地址，或者反过来把 IP 地址翻译回域名。直接输入 host 加一个域名，例如 host example.com，它会按需要自动发起 A、AAAA 和 MX 查询，把结果用一句句自然语言打印出来；如果给的是点分十进制的 IPv4 地址或冒号分隔的 IPv6 地址，它会自动改做反向查询，去找这个地址对应的主机名。输出里的每一句都对应一种记录，读起来比原始 DNS 报文直观得多。

它默认查询本机 /etc/resolv.conf 里配置的名称服务器。如果后面再跟一个参数作为服务器，例如 host example.com 8.8.8.8，就会改为向指定的服务器发问，这在验证某台服务器的数据是否已经更新时很有用。想查的记录类型可以用 -t 明确指定，比如 MX、NS、TXT、SOA、CNAME 等；不指定时它会自动挑选合适的类型。默认使用 UDP 查询，需要 TCP 时可以加 -T，想限制传输协议可以用 -4 或 -6。

host 也提供了一些偏诊断的用法。-a 相当于开启详细输出并查询 ANY 类型，能一次看到几乎所有记录；-d 和 -v 都会打印更详细的应答信息；-C 会逐台询问该域的权威服务器并比较它们持有的 SOA 记录，用来发现各服务器数据不一致的问题；-l 则对指定区域做区域传送，列出其中的 NS、PTR 和地址记录。此外还能控制超时（-W）、重试次数（-R）、递归开关（-r）、搜索域判定（-N）等。如果需要更完整、更结构化的 DNS 报文细节，通常会转而使用功能更强的查询工具，但做日常解析核对时 host 的简明输出已经足够。

## 常用选项

- `-a`：等价于同时设置 -v 和发起 ANY 类型查询。它会显示主机几乎所有可用的记录，并把应答细节也打印出来，适合想一次性看清某个域名全部信息时使用。

- `-C`：查询区域 name 的 SOA 记录，但会对该区域的所有权威名称服务器逐一发问并分别显示结果。由于 SOA 里包含序列号，这个功能常用来检查各台权威服务器的数据是否同步一致。

- `-c 类别`：指定查询类别，默认是 IN（Internet）。可以用它查询 Hesiod 或 Chaosnet 类别的资源记录。

- `-d`：开启详细输出，打印应答的完整内容。它与 -v 等价，早期版本中 -d 偏调试跟踪、-v 偏详细输出，现在两者已合并为同一行为。

- `-l`：列表模式，对指定区域执行区域传送，打印出该区域的 NS、PTR 和地址记录（A/AAAA）。与 -a 合用时则打印全部记录。注意只有被允许对该区域做传送的服务器才会返回结果。

- `-v`：开启详细输出，作用与 -d 相同。适合在结果不符合预期时查看响应细节。

- `-4`：强制只使用 IPv4 作为查询传输，避免在双栈环境里走到 IPv6 链路。

- `-6`：强制只使用 IPv6 作为查询传输，用于验证 IPv6 DNS 连通性。

- `-W 秒数`：设置等待应答的时间为指定的秒数。若设置值小于 1，则按 1 秒处理。网络较慢或服务器响应迟缓时可以适当调大。

- `-w`：让 host 几乎无限期地等待应答，直到收到回复或达到系统允许的最大整数秒。与 -W 指定具体秒数不同。

- `-R 次数`：设置查询未得到应答时的 UDP 重试次数，默认是 1。设置为 0 或负数时会回退为 1。

- `-r`：发起非递归查询，清除查询中的 RD（recursion desired）标志位。此时服务器通常只回答自己权威区内的数据或返回指向其他服务器的参考信息，用于模拟名称服务器的行为。

- `-N ndots`：设置名称中需要出现多少个点才被视为绝对名称。默认取 /etc/resolv.conf 中 ndots 的值，未配置时为 1。点数不足的名称会被当作相对名称，按 search 或 domain 指令定义的后缀去搜索。

- `-T`：查询时使用 TCP 连接而不是默认的 UDP。需要可靠传输或应答较大时可显式指定，区域传送（AXFR）会自动改用 TCP。

- `-s`：当某台服务器返回 SERVFAIL 时不再继续尝试下一台服务器，这与普通 stub 解析器的默认行为相反，便于排查特定服务器的问题。

- `-m 标志`：设置内存使用调试标志，可选 record、usage、trace，用于诊断 host 自身的内存行为，日常查询不需要。

- `-t 类型`：指定查询的资源记录类型，可以是 CNAME、NS、SOA、MX、TXT、AXFR 等任何可识别类型。不指定时 host 会自动选择：默认查 A、AAAA 和 MX，用了 -C 则查 SOA，给定 IP 地址则查 PTR。查询 IXFR 时可在类型后接 =序列号，如 -t IXFR=12345678。

- `-i`：让 IPv6 地址的反向查询使用 RFC1886 定义的 IP6.INT 域而不是默认的 IP6.ARPA。仅在需要兼容旧系统时才用。

## 常用用法示例

**查询域名的地址与邮件记录**

最常用的形式。host 会自动查 A、AAAA 和 MX，并用易读的句子输出结果。

```bash
host example.com
```

输出：

```
example.com has address 93.184.215.14
example.com has IPv6 address 2606:2800:21f:cb07:6820:80da:af6b:8b2c
example.com mail is handled by 10 mail.example.com.
```

逐句解释：`has address` 对应 A 记录，给出 IPv4 地址 93.184.215.14；`has IPv6 address` 对应 AAAA 记录，给出 IPv6 地址；`mail is handled by` 对应 MX 记录，其中 10 是优先级（数值越小越优先），mail.example.com. 是邮件服务器名。若域名不存在，则会看到 Host ... not found 之类的提示。

**查询别名关系**

当查询的名称是 CNAME 时，host 会先指出别名指向谁，再给出最终地址。

```bash
host www.example.com
```

输出：

```
www.example.com is an alias for example.com.
example.com has address 93.184.215.14
example.com has IPv6 address 2606:2800:21f:cb07:6820:80da:af6b:8b2c
```

`is an alias for` 表示 CNAME 记录，说明 www.example.com 只是别名，真正的规范名称是 example.com，后面的地址属于规范名称。

**反向查询 IP 地址**

给 host 一个 IP，它会自动做 PTR 反向查询，返回主机名。

```bash
host 8.8.8.8
```

输出：

```
8.8.8.8.in-addr.arpa domain name pointer dns.google.
```

`domain name pointer` 表示 PTR 记录，把地址映射回域名；这里 8.8.8.8 对应的名字是 dns.google.。注意反向解析不一定存在，很多 IP 查不到对应主机名。

**指定查询 MX 记录**

用 -t 明确指定记录类型，只取所需信息。

```bash
host -t MX example.com
```

输出：

```
example.com mail is handled by 10 mail.example.com.
example.com mail is handled by 20 mail2.example.com.
```

多条 MX 会各占一行，按优先级配置给出；发信时优先尝试优先级数值小的服务器。

**指定查询 NS 记录**

查看域名由哪些权威服务器负责。

```bash
host -t NS example.com
```

输出：

```
example.com name server a.iana-servers.net.
example.com name server b.iana-servers.net.
```

`name server` 对应 NS 记录，列出该区的权威域名服务器。

**指定查询 TXT 记录**

TXT 常用来承载 SPF 策略或域名验证字符串。

```bash
host -t TXT example.com
```

输出：

```
example.com descriptive text "v=spf1 -all"
```

`descriptive text` 表示 TXT 记录，引号内是文本内容；这里是一条规定该域不发送邮件的 SPF 策略。

**指定查询 SOA 记录**

SOA 记录描述区域的基本属性，排障数据同步时常用。

```bash
host -t SOA example.com
```

输出：

```
example.com has SOA record a.iana-servers.net. hostmaster.iana.org. 2024010101 10800 3600 604800 86400
```

依次是主服务器、管理员邮箱、序列号、刷新时间、重试时间、过期时间和否定缓存时间，序列号用于判断区数据是否更新。

**用 -a 查看全部记录**

-a 相当于详细模式加 ANY 查询，一次列出几乎所有记录。

```bash
host -a example.com
```

输出会先显示查询与应答的头部信息，然后逐条列出 A、AAAA、NS、SOA、MX、TXT 等记录，每行带有 TTL、类别和类型等字段。由于 ANY 查询可能被服务器限制或精简，实际返回的记录条数因服务器策略而异。

**用 -v 查看详细输出**

结果异常时打开详细模式，观察应答的更多细节。

```bash
host -v example.com
```

输出比默认更完整，会包含查询类型、应答状态以及各条记录的信息，便于确认 host 实际发了什么查询、服务器回了什么。

**检查各权威服务器的 SOA 是否一致**

-C 会向区域内所有权威服务器逐一询问 SOA，用来发现数据不同步。

```bash
host -C example.com
```

输出会针对每台权威服务器给出一行 SOA 记录，比较其中的序列号即可判断它们是否持有相同版本的区数据；若某台序列号落后，说明复制可能存在问题。

**向指定服务器查询**

在域名后追加服务器地址，绕过本机默认解析器。

```bash
host example.com 8.8.8.8
```

输出与普通查询格式相同，但结果来自 8.8.8.8。若用域名作为服务器，host 会先把它解析成地址。

**强制使用 IPv4 或 IPv6 传输**

在双栈环境里限定查询协议，便于定位网络问题。

```bash
host -4 example.com
host -6 example.com
```

前者只经 IPv4 查询，后者只经 IPv6 查询；若其中一条失败而另一条成功，说明对应协议的 DNS 连通性有问题。

**设置等待时间与重试次数**

网络较慢或服务器响应不稳定时，可以放宽超时并增加重试。

```bash
host -W 5 -R 3 example.com
```

-W 5 把等待时间设为 5 秒，-R 3 把重试次数设为 3；默认等待时间由系统决定、重试次数默认为 1。

**使用 TCP 查询**

需要可靠传输或观察 TCP 上的 DNS 行为时用 -T。

```bash
host -T example.com
```

输出格式不变，但查询通过 TCP 连接完成；当应答较大或服务器要求时使用。

**使用非递归查询**

-r 清除递归标志，观察服务器只回答本区数据的情形。

```bash
host -r example.com
```

输出可能是权威答案，也可能是若干 `name server` 参考信息而非最终地址，取决于被查询服务器是否对该域权威。

**控制搜索域判定**

-N 决定名称是否被视为绝对名称，影响是否套用搜索后缀。

```bash
host -N 2 example.com
```

这里要求名称中至少有两个点才当作绝对名称；点数不足时会按 /etc/resolv.conf 的 search 列表补全后再查。
