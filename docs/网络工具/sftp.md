# sftp

## 功能

基于 SSH 的安全交互式文件传输

## 基本用法

```bash
sftp [选项] [user@host[:路径]]
sftp [选项] -b 批处理文件 [user@host]
```

sftp 是一个运行在 SSH 连接之上的文件传输程序，所有命令和数据都经过加密通道传送，因此即便在不安全的网络里使用也不会泄露口令或文件内容。它提供的是一个交互式会话：连上远程主机后出现 `sftp>` 提示符，你在这个提示符后输入命令，就像操作一个迷你的文件管理 shell。命令分两类，一类作用于远程主机，例如 ls、cd、get、put、mkdir、rm；另一类作用于本地主机，通常以 l 开头，例如 lcd、lls、lmkdir。用 pwd 看远程当前目录，用 lpwd 看本地当前目录，这是分辨自己站在哪一边的常用办法。

最简单的用法是 sftp 后跟 user@host，回车后按提示输入口令即进入交互界面。也可以把远程路径直接写在主机名后面，例如 sftp alice@host:/var/log，登录后远程当前目录就是 /var/log，省去再 cd 一次。会话里输入 help 或 ? 可以列出全部可用命令，输入 bye 或 quit 结束会话并退出，输入 exit 也是一样的效果。

由于底层就是 SSH，认证和加密都由 SSH 负责，会话里的口令、命令和文件内容都受到保护。命令体系里既有作用于远端的 ls、cd、get、put、mkdir、rm，也有以 l 开头的本地侧命令，还有基于 SSH 的端口、密钥和跳板机选项；因为没有独立的数据连接，也不存在主动模式、被动模式这类需要设置的概念。

除了交互式使用，sftp 还支持 -b 批处理模式，把一串命令写在文件里让它自动执行，配合密钥认证就能放进 cron 做定时同步，无需人工输入口令。批处理模式下一旦某条关键命令失败，sftp 会立即中止，适合对结果要求严格的自动化场景。传输过程中默认显示进度条，包含文件名、百分比、已传字节数、速率和预计剩余时间，想关掉可以用 -q。

使用中要注意几点。递归传输目录时用 get -r 或 put -r，sftp 在递归遍历时不会跟随符号链接，链接会被保留为链接而不是复制其指向的内容。远程文件名含空格或通配符时要恰当加引号。连接端口不是 22 时要用大写 -P 指定，不要误写成小写。认证方式既可以是口令也可以是公钥，生产环境推荐用密钥并禁用密码登录，以避免口令被暴力破解。

## 常用选项

- `-4`：强制只使用 IPv4 地址进行解析和连接，例如 sftp -4 alice@host。当主机同时有 IPv4 和 IPv6 地址而你希望走 IPv4 时用。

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

- `-X sftp_option`：指定控制 SFTP 协议行为的选项。可用子选项有 nrequests=value（同时进行的读写请求数，默认 64）和 buffer=value（单次读写缓冲区大小，默认 32KB），例如 sftp -X nrequests=128 alice@host。

## 常用用法示例

**连接远程主机并进入交互式会话**

直接用用户名和主机名连接，按提示输入口令后进入 sftp> 提示符，随后就可以输入交互命令。

```bash
sftp alice@192.168.1.10
```

输出：

```
alice@192.168.1.10's password:
Connected to 192.168.1.10.
sftp>
```

逐行含义：第一行是口令提示，输入时屏幕不会回显字符；第二行表示 SSH 连接和认证都已成功；第三行的 sftp> 是交互提示符，等待你输入命令。若主机密钥首次连接未被信任，还会先出现 The authenticity of host ... can't be established 的确认提示，输入 yes 并回车后才会继续到口令环节。输入 bye 或 quit 即可结束会话。从 ftp 转过来的人会注意到两点不同：这里不需要设置主动或被动模式，因为所有数据都走 SSH 连接，明文口令和抓包风险也随之消失；get、put、ls、cd 这些命令虽然名字相似，但还多出 lcd、lls 这类专门操作本地一侧的命令，认证则直接复用 SSH 的用户名和密钥。

**使用非默认端口连接**

远程 sshd 监听在 2222 端口时用大写 -P 指定，和 ssh 的小写 -p 不同。

```bash
sftp -P 2222 alice@192.168.1.10
```

输出：

```
alice@192.168.1.10's password:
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
cat > batch.txt <<'EOF'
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

ConnectTimeout 让连接超时失败快速返回，避免脚本长时间挂起；跳板机需要允许 TCP 转发。多个跳板机可用逗号分隔，例如 -J jump1,jump2。
