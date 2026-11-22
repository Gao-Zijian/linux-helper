# wget

## 功能

在命令行按 URL 下载文件并支持递归抓取整个站点

## 基本用法

```bash
wget [选项] <URL>...
```

wget 是一个专心做下载的命令行工具。给它一个或多个 URL，它会连上服务器、发起请求、把响应内容保存成磁盘文件，整个过程都在终端里有清晰的进度提示。最典型的用法是 `wget http://example.com/file.zip`，它会在当前目录生成同名文件，一边下载一边刷新进度条，结束后告诉你花了多少时间、平均速度多快、文件多大。

它比简单的"取回一个文件"强在递归和续传。递归模式下，wget 会顺着页面里的链接一层层抓取，把整个目录甚至整站镜像到本地，还能只保留指定类型的文件、跳过上级目录、把页面依赖的图片和样式表一并下下来。断点续传则是它的招牌能力：网络中断后重新执行同一个命令，它会从已下载的位置接着传，而不是从头再来，这对大文件非常实用。

wget 默认把下载内容和运行状态分开处理：文件写到当前目录，进度和日志写到标准错误。它会自动按服务器给的名字保存，也允许你用 -O 指定文件名。遇到暂时性失败时，它默认会重试若干次；遇到 404 这类永久错误则不会傻等。它支持 HTTP、HTTPS、FTP 以及通过代理访问，对 HTTPS 会校验证书，必要时可用 --no-check-certificate 放宽（仅限测试）。

使用中要注意几点。一是 wget 默认不覆盖同名文件，重复下载时会生成 `file.zip.1`、`file.zip.2` 这样的副本，想覆盖需加 -O 或 -nc 反向控制。二是递归下载可能给对方服务器带来压力，应当配合 --wait、--limit-rate 控制节奏，并遵守站点的 robots.txt。三是它和 curl 定位不同：wget 以"把资源保存到磁盘、批量抓取"见长，自动续传和镜像是内置能力，语法也更简单；curl 则以"把数据送到标准输出、灵活构造各种请求"见长，更适合调试 API 和脚本里处理响应。两者各有侧重，按是否需要保存和递归来选择即可。

## 常用选项

- `-O <文件>` / `--output-document=<文件>`：把下载内容写到指定文件，相当于自定义保存名。注意 wget 这里是大写 -O，和 curl 的小写 -o 含义不同；下载单个文件时常用它来改名。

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

- `--user=<用户>` / `--password=<密码>`：提供 HTTP 或 FTP 认证凭据。为避免密码出现在命令行，可放进 `.wgetrc` 或用交互提示。

## 常用用法示例

**下载单个文件并观察进度输出**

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
Saving to: 'file.zip'

file.zip            100%[===================>]   1.00M  --.-KB/s    in 0.1s    

2024-01-15 10:30:01 (10.2 MB/s) - 'file.zip' saved [1048576/1048576]
```

逐行解释：第一行给出开始时间和要下载的 URL；`Resolving` 显示 DNS 解析得到的 IP；`Connecting` 显示 TCP 连接是否成功。`HTTP request sent, awaiting response... 200 OK` 表示请求已发出且服务器返回 200；`Length` 给出文件字节数、易读大小和 MIME 类型；`Saving to` 是保存路径。进度行依次是文件名、完成百分比、ASCII 进度条、已下载大小、实时速度和已用时间。最后一行是结束时间、平均速度，以及保存结果和总字节数。

**下载时自定义保存文件名**

用 -O 指定输出文件名，而不是沿用服务器给的名字。

```bash
wget -O myfile.zip http://example.com/file.zip
```

输出末尾：

```
2024-01-15 10:31:02 (9.8 MB/s) - 'myfile.zip' saved [1048576/1048576]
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
Saving to: 'file.zip'
2024-01-15 10:32:10 (11.3 MB/s) - 'file.zip' saved [1048576/1048576]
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

wget 会依次下载这三个文件。结合 -q 和 -o 可以做成无人值守的批量抓取脚本。
