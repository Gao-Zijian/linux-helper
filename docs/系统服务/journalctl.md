# journalctl

## 功能

查询 systemd 日志

## 基本用法

```bash
journalctl [选项] [匹配表达式...]
journalctl -u 服务名 --since 时间 --until 时间 -p 优先级
```

journalctl 用来读取并筛选 systemd 日志服务收集下来的日志。不带任何参数时，它把当前用户有权限看到的所有条目按时间从早到晚全部显示出来，而且默认会送进 less 分页器，一屏一屏地看，按 q 退出。输出采用的是 short 格式，每条日志占一行，典型形态是 `Jan 15 10:00:00 server01 nginx[1234]: 消息正文`。这一行可以拆成四段来理解：第一段是时间戳，默认是月、日、时、分、秒，不带年份和时区；第二段是产生日志的主机名；第三段是进程名或 syslog 标识，后面方括号里是进程号；冒号之后才是消息正文。内核消息这一段的形态略有不同，显示为 `kernel:`，方括号里的进程号会省略，因为内核消息并不来自某个用户态进程。

多个筛选选项可以同时使用，它们之间是「并且」的关系，同时满足所有条件的条目才会显示。按服务筛选用 -u，后面跟单元名，例如 nginx.service 或 sshd.service；按启动周期筛选用 -b，省略参数表示本次开机以来的日志；按时间范围筛选用 --since 和 --until；按优先级筛选用 -p；按消息内容筛选用 -g 加正则。这些条件叠加起来，就能从海量日志里精确圈定要找的那一段。

优先级一共八级，用数字 0 到 7 表示，也可以用名字。0 是 emerg 紧急，1 是 alert 警报，2 是 crit 严重，3 是 err 错误，4 是 warning 警告，5 是 notice 通知，6 是 info 信息，7 是 debug 调试。给 -p 指定单个级别时，显示的是这个级别以及比它更严重的条目，也就是数字小于等于该值的条目，所以 -p err 会把 emerg 到 err 四级一并列出；要限定一个区间，可以写成 3..5 这样的范围。

起止时间的写法相当自由。推荐写成完整形式 `2024-01-15 10:00:00`，日期和时间之间空一格；省略时间部分则当天的零点，省略秒则补成零秒，只写时间则默认是今天。yesterday、today、tomorrow、now 这些词可以直接用，前面加减号或加号还能表示相对当前时间的偏移。若想把日志交给别的程序处理，加上 --no-pager 让输出不经过分页器；-o 用来切换输出格式，short 是默认的一行式，short-full 会补上星期、年份和时区，short-iso 采用 ISO 格式的时间戳，verbose 列出条目的全部字段，json 和 json-pretty 把每条日志编码成便于程序解析的 JSON 对象，cat 则只保留消息正文。

实时观察日志用 -f，它会先显示最近的若干条，然后停在原地，每当有新日志写入就立刻打印出来，直到按下 Ctrl-C 为止。只想看最新几条用 -n 加条数，默认是 10 条；在条数前加加号则改成从最早的条目开始取。-a 让被折叠的长字段和不可打印内容完整显示。日志默认按时间正序排列，加 --reverse 就倒过来，最新的排在最前面，排查近期故障时用得很多。

日志会以文件形式落盘，时间久了可能占用可观的磁盘空间。--disk-usage 把已归档和当前正在写的日志文件占用加起来给出一个总数。清理用 --vacuum-time 加时长，单位是秒、分、时、天、周、月、年，例如 7d 表示删除早于七天的已归档文件；它不会动当前正在写入的活动文件，操作通常需要管理员权限，类似的还有按体积清理的 --vacuum-size 和按文件个数清理的 --vacuum-files。

## 常用选项

- `-u 单元` / `--unit=单元`：只显示指定 systemd 单元的日志，也能写匹配模式来一次匹配多个单元。该匹配基于条目的 _SYSTEMD_UNIT 字段，同时会带上 systemd 关于该单元的消息以及该单元的 coredump 记录；这个选项可以重复指定多次。

- `-b [编号]` / `--boot[=编号]`：只显示某一次启动周期的日志。不带参数表示本次开机，正数是按时间从早到晚数第几次启动，零和负数则是从最新一次往前数，-1 表示上一次开机。用 --list-boots 可以查出每次启动的编号与标识串。

- `-f` / `--follow`：先显示最新的条目，随后持续跟踪并打印新写入的日志，适合一边操作服务一边观察输出，按 Ctrl-C 结束。它会自动隐含按条数限制显示的语义，默认给出最近的十条。

- `-n 行数` / `--lines=行数`：只显示指定条数的日志，默认取最近的十条。数字前加加号表示改为取最早的若干条；写成 all 则取消条数限制。与 -g 一起使用时，默认会隐含倒序显示。

- `-p 优先级` / `--priority=优先级`：按优先级过滤，可用 0 到 7 的数字或 emerg 到 debug 的名字。指定单个级别时会连同更严重的级别一起显示，写成 FROM..TO 则只显示该区间内的条目。

- `-S 时间` / `--since=时间`：只显示不早于给定时间的条目。推荐写成 `2024-01-15 10:00:00`，也支持 yesterday、today、now 以及带正负号的相对时间；省略日期时按当天算，省略秒时按零秒算。

- `-U 时间` / `--until=时间`：只显示不晚于给定时间的条目，写法与 --since 完全一致，两个选项搭配即可框定一个闭区间。

- `-o 格式` / `--output=格式`：指定输出格式。常用的有 short 默认一行式、short-full 带完整年月日和时区、short-iso 用 ISO 时间戳、verbose 列出全部字段、json 与 json-pretty 输出 JSON 对象、cat 只留消息正文。

- `-k` / `--dmesg`：只显示内核消息，等价于按 _TRANSPORT=kernel 过滤，并且默认限定在本次启动范围内。

- `-g 正则` / `--grep=正则`：按消息正文做正则过滤，使用兼容 Perl 的正则语法。模式全为小写字母时不区分大小写，含有大写字母时区分大小写，也可以显式要求区分大小写。

- `--no-pager`：不把输出送进分页器，直接打印到终端。写脚本或把结果通过管道交给其他命令时通常需要它。

- `--disk-usage`：显示当前所有日志文件的磁盘占用总和，包含已归档的活动之外的文件和正在写入的活动文件，常用于判断是否需要清理。

- `--vacuum-time=时长`：删除早于给定时长的已归档日志文件，单位可用秒、分、时、天、周、月、年，例如 7d 表示一周。它不删除活动文件，通常需要管理员权限。

- `-a` / `--all`：完整显示所有字段，包括被折叠成「blob data」的长字段和不可打印内容。在 json 输出中它还能避免超过一定长度的字段被写成 null。

- `--reverse`：把结果按时间倒序显示，最新的条目排在最前面，查看近期发生的事件时比默认的正序更顺手。

- `--list-boots`：列出系统历次启动的编号、标识串以及起止时间，方便在用 -b 指定某次启动前先查清编号。

## 常用用法示例

**查看最近的日志并认识默认输出格式**

用 -n 限制条数，用 --no-pager 让结果直接打印而不进入分页器，下面给出完整输出并逐字段解释。

```bash
journalctl -n 5 --no-pager
```

输出：

```
Jan 15 10:00:00 server01 systemd[1]: Started nginx.service.
Jan 15 10:00:05 server01 nginx[1234]: 192.168.1.1 - - [15/Jan/2024:10:00:05 +0800] "GET / HTTP/1.1" 200 612
Jan 15 10:00:12 server01 sshd[2015]: Accepted publickey for root from 192.168.1.10 port 54321 ssh2: RSA SHA256:abc123
Jan 15 10:01:03 server01 CRON[2048]: (root) CMD (/usr/local/bin/backup.sh >> /var/log/backup.log 2>&1)
Jan 15 10:02:17 server01 kernel: eth0: link becomes ready
```

每行都由时间、主机名、进程标识和消息四部分组成。第一行的 Jan 15 10:00:00 是时间戳，默认为月 日 时:分:秒，想看到年份和时区可以改用 -o short-full；server01 是主机名；systemd[1] 表示由进程号 1 的 systemd 发出，systemd 作为初始化系统通常是所有服务的父进程；冒号后的 Started nginx.service 是消息正文，说明 nginx 服务已启动。

第二行的 nginx[1234] 是进程号为 1234 的 nginx 进程，消息正文是一条 Web 访问记录：192.168.1.1 是客户端地址，方括号里是请求时间并带 +0800 时区，引号内依次是请求方法 GET、路径 / 和协议 HTTP/1.1，最后的 200 是响应状态码，612 是返回给客户端的字节数。第三行由 sshd[2015] 发出，记录 root 从地址 192.168.1.10 的 54321 端口用公钥成功登录，末尾是密钥指纹。第四行的 CRON[2048] 是定时任务进程，括号里的 root 表明以该用户身份执行，CMD 后面就是被执行的命令。第五行的标识是 kernel 而非进程名加进程号，这是因为内核消息不带用户态进程号，正文表示网卡 eth0 的链路已经就绪。

**按服务过滤日志**

用 -u 指定单元名，下面查看 nginx 最近的几条记录，输出中既有 nginx 自身的访问日志，也有 systemd 对该单元的状态变更记录。

```bash
journalctl -u nginx.service -n 5 --no-pager
```

输出：

```
Jan 15 10:00:00 server01 systemd[1]: Started nginx.service.
Jan 15 10:00:05 server01 nginx[1234]: 192.168.1.1 - - [15/Jan/2024:10:00:05 +0800] "GET / HTTP/1.1" 200 612
Jan 15 10:00:18 server01 nginx[1234]: 192.168.1.1 - - [15/Jan/2024:10:00:18 +0800] "GET /favicon.ico HTTP/1.1" 404 153
Jan 15 10:01:05 server01 nginx[1234]: 192.168.1.2 - - [15/Jan/2024:10:01:05 +0800] "POST /api/login HTTP/1.1" 200 89
Jan 15 10:03:41 server01 nginx[1235]: 192.168.1.3 - - [15/Jan/2024:10:03:41 +0800] "GET /index.html HTTP/1.1" 304 0
```

-u 添加的是针对 _SYSTEMD_UNIT 字段的匹配，因此输出里的进程标识都是 nginx，唯独第一条来自 systemd，这是 journalctl 特意附带的相关消息，用来说明这个单元何时被启动。访问日志里的状态码值得留意：200 表示成功，404 表示请求的文件不存在，304 表示资源未修改、客户端可使用缓存且没有响应正文，所以字节数为 0。进程号 1234 和 1235 分别对应 nginx 的主进程和工作进程，说明服务在正常运行。

**实时跟踪服务的日志**

-f 会停在跟踪状态，新日志一到就打印出来，这里跟踪 nginx 的访问情况。

```bash
journalctl -u nginx.service -f --no-pager
```

输出：

```
Jan 15 10:10:02 server01 nginx[1234]: 192.168.1.4 - - [15/Jan/2024:10:10:02 +0800] "GET /health HTTP/1.1" 200 2
Jan 15 10:10:17 server01 nginx[1234]: 192.168.1.4 - - [15/Jan/2024:10:10:17 +0800] "GET /health HTTP/1.1" 200 2
Jan 15 10:10:32 server01 nginx[1234]: 192.168.1.4 - - [15/Jan/2024:10:10:32 +0800] "GET /health HTTP/1.1" 200 2
```

命令执行后先给出最近已有的三条记录，随后光标停在最后一行下方，每当有新的 nginx 日志写入，新行就会接着出现，就像上面的三条那样每隔十五分钟一条健康检查请求。输出不会自行结束，观察完毕后必须按 Ctrl-C 中断。这个用法适合一边在浏览器里操作页面一边盯着日志，能立刻看到请求的结果。

**按时间范围查询日志**

--since 和 --until 搭配可以框定一个闭区间，下面查 10 点整到 10 点零五分之间的所有日志。

```bash
journalctl --since "2024-01-15 10:00:00" --until "2024-01-15 10:05:00" --no-pager
```

输出：

```
Jan 15 10:00:00 server01 systemd[1]: Started nginx.service.
Jan 15 10:00:05 server01 nginx[1234]: 192.168.1.1 - - [15/Jan/2024:10:00:05 +0800] "GET / HTTP/1.1" 200 612
Jan 15 10:00:18 server01 nginx[1234]: 192.168.1.1 - - [15/Jan/2024:10:00:18 +0800] "GET /favicon.ico HTTP/1.1" 404 153
Jan 15 10:02:17 server01 kernel: eth0: link becomes ready
Jan 15 10:04:55 server01 systemd[1]: Reloaded nginx.service.
```

两个端点都包含在结果里，10 点整的启动记录和 10 点 04 分 55 秒的重新加载记录都出现了，而 10 点 05 分之后的条目被排除。时间写法上，把时分秒省略成 `2024-01-15 10:00` 也是可以的，秒会自动补零；只写 `2024-01-15` 则从当天零点开始。需要注意默认的时间戳不含年份，因此肉眼核对时要结合 --since 的条件判断条目归属哪一年。

**按优先级过滤错误日志**

-p err 会列出错误以及比错误更严重的条目，-b 把范围限定在本次开机以内。

```bash
journalctl -p err -b -n 5 --no-pager
```

输出：

```
Jan 15 09:58:12 server01 kernel: EXT4-fs error (device sda1): ext4_find_entry:1455: inode #262145: comm nginx: reading directory lblock 0
Jan 15 09:59:03 server01 sshd[1988]: error: Could not load host key: /etc/ssh/ssh_host_ed25519_key
Jan 15 10:03:20 server01 nginx[1234]: 2024/01/15 10:03:20 [error] 1234#0: *17 open() "/usr/share/nginx/html/missing.html" failed (2: No such file or directory), client: 192.168.1.5
Jan 15 10:04:41 server01 systemd[1]: nginx.service: Main process exited, code=exited, status=1/FAILURE
Jan 15 10:04:41 server01 systemd[1]: nginx.service: Failed with result 'exit-code'.
```

err 对应数字 3，所以这里显示的是优先级 0 到 3 的条目，警告和下面级别的记录都被过滤掉了。第一行是文件系统报错，指出设备 sda1 上的 ext4 在读取目录时遇到错误，涉及进程 nginx；第二行是 sshd 无法加载 ed25519 主机密钥；第三行来自 nginx 自身的错误日志，说明客户端请求的文件不存在，错误号 2 的含义是文件或目录缺失；最后两行由 systemd 发出，说明 nginx 主进程以退出码 1 结束，单元的结果是 exit-code，这两行时间完全相同，属于同一次故障的连续记录。

**倒序查看最近日志**

--reverse 把最新的条目排在最前面，配合 -n 取五条，适合快速确认刚刚发生了什么。

```bash
journalctl -u sshd.service -n 5 --reverse --no-pager
```

输出：

```
Jan 15 10:20:11 server01 sshd[2103]: Failed password for invalid user admin from 203.0.113.7 port 40122 ssh2
Jan 15 10:19:58 server01 sshd[2103]: pam_unix(sshd:auth): authentication failure; logname= uid=0 euid=0 tty=ssh ruser= rhost=203.0.113.7
Jan 15 10:19:52 server01 sshd[2101]: Connection closed by 203.0.113.7 port 40118 [preauth]
Jan 15 10:18:30 server01 sshd[2099]: Accepted publickey for root from 192.168.1.10 port 54319 ssh2: RSA SHA256:abc123
Jan 15 10:17:05 server01 sshd[2088]: Server listening on 0.0.0.0 port 22.
```

时间从 10 点 20 分递减到 10 点 17 分，最新的登录失败排在最上面。这几条串起来能读出一段经过：sshd 先监听 22 端口，随后 root 用公钥从内网地址成功登录，之后外部地址 203.0.113.7 尝试用不存在的用户 admin 登录并在 10 点 20 分 11 秒密码认证失败，此前的 PAM 模块也报告了认证失败。进程号从 2088 变化到 2103，说明 SSH 服务为每次连接派生了新的子进程。

**以 JSON 格式输出交给程序处理**

-o json 把每条日志编码成一行 JSON 对象，字段名和值都可直接被脚本读取。

```bash
journalctl -u nginx.service -n 1 -o json --no-pager
```

输出：

```
{ "__CURSOR" : "s=2a5b7c; i=2c3; d=9f1e; t=1705293605001234; x=c1", "__REALTIME_TIMESTAMP" : "1705293605001234", "__MONOTONIC_TIMESTAMP" : "452301234", "_BOOT_ID" : "8f3c2d1e4a5b4c8d9e0f1a2b3c4d5e6f", "_TRANSPORT" : "journal", "_PID" : "1234", "_UID" : "0", "_GID" : "0", "_SYSTEMD_UNIT" : "nginx.service", "_HOSTNAME" : "server01", "SYSLOG_IDENTIFIER" : "nginx", "MESSAGE" : "192.168.1.1 - - [15/Jan/2024:10:00:05 +0800] \"GET / HTTP/1.1\" 200 612" }
```

这里只取了最新的一条，因此只有一行 JSON。带双下划线的字段由 journald 自己生成：__CURSOR 是这条日志的唯一游标，可用来精确定位；__REALTIME_TIMESTAMP 是自 1970 年以来的微秒数时间戳；__MONOTONIC_TIMESTAMP 是开机以来的单调时钟计数。带单下划线的字段是日志条目受信任的元数据：_BOOT_ID 标识本次启动，_TRANSPORT 为 journal 表示经日志服务写入，_PID、_UID、_GID 分别是进程号和用户组编号，_SYSTEMD_UNIT 就是 -u 过滤所依据的单元名，_HOSTNAME 是主机名。SYSLOG_IDENTIFIER 是进程自报的标识，MESSAGE 则是消息正文，其中引号前的反斜杠是 JSON 对双引号的转义。超过一定长度的字段值默认会变成 null，加上 -a 才能拿到完整内容；想要缩进美观的多行 JSON 可以改用 -o json-pretty。

**以 verbose 格式查看全部字段**

-o verbose 把一条日志的所有字段逐行列全，适合确认某条记录究竟带有哪些元数据。

```bash
journalctl -u nginx.service -n 1 -o verbose --no-pager
```

输出：

```
Mon 2024-01-15 10:00:05.001234 CST [s=2a5b7c; i=2c3; d=9f1e; t=1705293605001234; x=c1]
    _BOOT_ID=8f3c2d1e4a5b4c8d9e0f1a2b3c4d5e6f
    _MACHINE_ID=a1b2c3d4e5f6
    _HOSTNAME=server01
    _SYSTEMD_SLICE=system.slice
    _SYSTEMD_UNIT=nginx.service
    _PID=1234
    _UID=0
    _GID=0
    _TRANSPORT=journal
    SYSLOG_IDENTIFIER=nginx
    MESSAGE=192.168.1.1 - - [15/Jan/2024:10:00:05 +0800] "GET / HTTP/1.1" 200 612
```

首行是完整时间戳，包含星期、年月日、微秒和时区 CST，方括号内是这条记录的游标。下面每行是一个字段，形式为字段名等号加取值。以单下划线开头的字段由 journald 依据内核信息可靠地填入：_BOOT_ID 标识启动实例，_MACHINE_ID 是机器标识，_HOSTNAME 是主机名，_SYSTEMD_SLICE 和 _SYSTEMD_UNIT 说明该进程属于 system.slice 切片下的 nginx 单元，_PID、_UID、_GID 是进程与身份编号，_TRANSPORT 指明来源。SYSLOG_IDENTIFIER 是应用自己声明的标识，MESSAGE 是日志正文。这种格式字段最全，排查「这条日志到底是谁发出来的」这类问题时很有用。

**查看内核日志**

-k 只看内核产生的消息，默认的短格式里这些行的标识统一显示为 kernel 且不带进程号。

```bash
journalctl -k -n 5 --no-pager
```

输出：

```
Jan 15 09:58:12 server01 kernel: EXT4-fs error (device sda1): ext4_find_entry:1455: inode #262145: comm nginx: reading directory lblock 0
Jan 15 10:02:17 server01 kernel: eth0: link becomes ready
Jan 15 10:05:33 server01 kernel: device eth0 entered promiscuous mode
Jan 15 10:08:19 server01 kernel: TCP: request_sock_TCP: Possible SYN flooding on port 80. Sending cookies.
Jan 15 10:11:02 server01 kernel: Out of memory: Killed process 2345 (python3) total-vm:2048000kB, anon-rss:1500000kB.
```

这些条目全部来自内核，因此进程标识段只有 kernel 而没有方括号里的进程号，这是内核消息的典型特征。第一条是 ext4 文件系统在读取目录时报错并点名涉及的进程 nginx；第二条说网卡链路就绪；第三条说 eth0 进入混杂模式，会接收所有经过的数据包，出现时需要确认是否有抓包程序在运行；第四条是内核检测到 80 端口可能遭遇 SYN 洪水攻击，启用了 SYN cookie 防护；第五条是内存耗尽，内核依据 OOM 机制杀掉了进程号为 2345 的 python3 进程，并给出其虚拟内存和常驻内存大小。

**查看日志磁盘占用并清理旧日志**

先用 --disk-usage 看占用，再用 --vacuum-time 清理一周前的归档文件，最后复查占用变化。

```bash
journalctl --disk-usage
sudo journalctl --vacuum-time=7d
journalctl --disk-usage
```

输出：

```
Archived and active journals take up 324.5M in the file system.
Vacuuming done, freed 208.3M of archived journals from /var/log/journal.
Archived and active journals take up 116.2M in the file system.
```

第一行说明已归档和正在写入的日志文件合计占用 324.5M 磁盘空间。第二行是清理结果，表示删除了 /var/log/journal 目录下早于七天的已归档日志，释放出 208.3M。7d 中的 d 表示天，也可以使用 s、m、h、weeks、months、years 等单位。第三行复查时占用降到 116.2M，与释放量基本吻合。需要注意清理只作用于已归档文件，当前正在写入的活动日志不会被动到，因此清理后马上又会有新的日志产生；该操作需要管理员权限，若希望按体积而非时间控制，可以改用 --vacuum-size。
