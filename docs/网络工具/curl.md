# curl

## 功能

在命令行发起网络请求并按用户意图传输数据

## 基本用法

```bash
curl [选项] <URL>...
```

curl 是一个把网址变成数据的搬运工。你在命令行给出一个 URL，它就去把那个地址对应的资源取回来，默认直接打印到屏幕上。比如访问一个网页，它会把服务器返回的 HTML 原样输出到终端；下载一个文件，它会把文件字节流送到标准输出或磁盘。它本身不解析也不渲染内容，只忠实地传输，因此特别适合在脚本里自动化地抓取、提交和检查网络资源。

它支持的协议远不止 HTTP，还包括 HTTPS、FTP、SFTP、SCP、TFTP、LDAP、SMTP、POP3、IMAP、FILE 等一大串，但日常绝大多数场景还是围绕 HTTP 和 HTTPS 展开，所以理解它的重点应放在 HTTP 请求上：你可以指定请求方法、添加请求头、提交表单和 JSON、携带 Cookie、做认证、跟随重定向，这些能力让它既能当浏览器用，也能当 API 调试客户端用。

curl 的默认行为是把响应主体写到标准输出，把进度和诊断信息写到标准错误。这个分工很关键：正因为主体走标准输出，你才能用大于号把结果重定向进文件，或用管道交给其他命令继续处理；而进度信息走标准错误，所以不会污染你重定向保存的数据。如果想知道请求过程中发生了什么，加上 -v 就能看到从建立连接、TLS 握手，到发出的请求头、收到的响应头这一整套细节，这是排查网络问题最常用的手段。

使用中有几个要点值得记住。一是 curl 默认不会自动跟随 HTTP 重定向，服务器返回 301、302 时它只会把响应头吐出来，需要显式加 -L 才会继续跳转。二是命令行参数里的用户名密码在进程列表中是可见的，涉及敏感凭据时更稳妥的做法是从文件或标准输入读取。三是它对失败的 HTTP 状态码（如 404、500）默认是正常结束，不会因此返回非零退出码，脚本里要判断成败通常加 -f 让它把 4xx、5xx 当作错误。四是所有超时和重试行为都需要主动设置，默认情况下遇到网络卡顿可能长时间挂起。

## 常用选项

- `-X <方法>` / `--request <方法>`：指定 HTTP 请求方法。默认 GET，加 `-X POST` 改用 POST，`-X PUT`、`-X DELETE` 同理。注意它只改方法字符串，要真正带上请求体还需配合 -d 或 --data。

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

- `-v` 的详细输出里，以 `*`、`>`、`<` 开头的行分别代表不同类型的信息：`*` 是 curl 自己的状态说明（连接、握手、证书），`>` 是发出的请求头，`<` 是收到的响应头，理解这个规律就能读懂整个交互过程。

## 常用用法示例

**获取一个网页并在屏幕上显示内容**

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
*  subjectAltName: host "example.com" matched cert's "example.com"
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
curl -H "Content-Type: application/json" -H "Authorization: Bearer token123" \
     -d '{"name":"alice"}' https://api.example.com/users
```

输出（服务端返回的 JSON）：

```
{"id": 101, "name": "alice", "created": "2024-01-15T03:20:00Z"}
```

这里 -H 指定了 JSON 类型和令牌，-d 提交的是 JSON 字符串，因此服务端按 JSON 解析。

**指定请求方法 PUT 和 DELETE**

用 -X 改变方法，适合操作遵循 REST 风格的资源。

```bash
curl -X PUT -H "Content-Type: application/json" -d '{"name":"bob"}' https://api.example.com/users/101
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
curl -s -o /dev/null -w "status=%{http_code} time=%{time_total}s size=%{size_download}\n" https://example.com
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

响应头里会出现 `Content-Encoding: gzip`，curl 收到后自动解压，正文仍是明文，而网络上实际传输的字节数大大减少。
