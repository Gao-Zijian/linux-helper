# ftp

## 功能

通过 FTP 协议与远程服务器交互式传输文件

## 基本用法

```bash
ftp [选项] [user@host [端口]]
```

ftp 是 FTP 协议的命令行客户端，用来连接远程 FTP 服务器、浏览目录、上传和下载文件。启动后如果不带主机参数，会进入 `ftp>` 交互提示符，等待你逐条输入命令；如果命令行带了主机名，则会立即尝试连接该主机，连上后再进入交互界面。交互命令大致分为连接管理（open、user、pass、close、bye）、目录浏览（ls、cd、pwd、lcd）、文件传输（get、put、mget、mput）和传输设置（binary、ascii、prompt、passive）几类，命令名可以简写到最短的唯一前缀。

连接时最常用的流程是：先 open 主机建立控制连接，再按提示输入用户名和密码，成功后用 ls 看目录、cd 切换远程目录、get 下载、put 上传，最后 bye 结束会话。也可以把用户名写成 user@host 的形式由命令行直接给出，此时通常只提示输入密码。FTP 使用两条连接：一条是控制连接，默认在 21 端口，用来传命令和响应；另一条是数据连接，用来真正传文件内容。主动模式下由服务器回连客户端的某个端口，被动模式下由客户端连服务器给出的端口，因此客户端位于防火墙或 NAT 之后时通常要用被动模式，否则数据连接建立不起来。

必须严肃提醒：传统 FTP 以明文传输一切，包括用户名、密码和文件内容，任何能抓到网络流量的人都能看到这些敏感信息。它也不验证服务器身份，容易遭遇中间人攻击。因此 FTP 只适合在可信的封闭网络中使用，或者传输公开的、不敏感的资料；涉及账号密码和私密数据的传输应改用基于 SSH 的 sftp 或 scp。这个安全缺陷是 FTP 协议本身的，任何客户端选项都无法弥补。

关于模式选择，-p 启用被动模式，-A 启用主动模式。在 GNU inetutils 的实现里主动模式是 ftp 的默认模式，而以 pftp 名字启动时默认进入被动模式；有些其他实现则把被动模式作为默认。由于被动模式对客户端防火墙更友好，实践中经常显式用 -p。命令行选项大多有对应的交互命令，例如 -i 对应 prompt off、-g 对应 glob、-n 对应不让自动登录，理解这种对应关系有助于在两个层面灵活使用。

自动化场景下可以把一串命令通过管道或 here-doc 喂给 ftp，配合 -i 关闭逐个确认、-n 配合 .netrc 提供凭据，就能实现免交互的批量传输。不过由于明文协议的安全性问题，新的自动化任务更推荐直接用 sftp 的批处理模式。

## 常用选项

- `-i, --no-prompt`：关闭多文件传输时的交互式提示。使用 mget、mput 批量传文件时不加它会对每个文件询问是否传输，加上后一次性全部传完，适合脚本。对应交互命令 prompt off。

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

- `-N netrc, --netrc=netrc`：指定一个替代的 .netrc 文件位置，覆盖 NETRC 环境变量和默认的 $HOME/.netrc。当不同服务器用不同凭据文件时有用，注意该文件通常以明文保存密码，权限应设为 600。

- `--usage`：显示简短的用法说明并退出。

- `-?, --help`：显示帮助列表并退出，列出所有可用选项。

- `-V, --version`：显示程序版本并退出，用于确认当前实现是 GNU inetutils 还是其他版本，因为不同实现的选项和默认行为有差异。

## 常用用法示例

**连接服务器并完成一次登录**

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
ftp -i 192.168.1.10 <<'EOF'
user alice secretpassword
binary
cd /var/log
mget *.log
bye
EOF
```

最后一行 221 Goodbye. 是对 bye 的正常响应。不过这里的用户名和密码出现在脚本里并以明文传输，任何能看到脚本或抓到流量的人都能拿到凭据；自动化任务应优先改用基于 SSH 的 sftp 批处理，并只把 ftp 用在可信网络内的公开资源上。
