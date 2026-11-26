# lsof

## 功能

列出当前系统打开的所有文件以及与之相关的进程信息

## 基本用法

```bash
lsof [选项] [对象...]
```

在 Linux 中几乎一切都被当作文件来看待，普通的数据文件算文件，目录算文件，正在运行的程序算文件，网络连接和套接字同样算文件。lsof 正是基于这一观念工作的，它把内核里记录的所有打开文件逐一列举出来，让你看到究竟是哪个进程打开了哪个对象。不带任何参数直接运行 lsof 时，它会输出系统中所有进程打开的所有文件，数量往往非常庞大，所以实际使用时几乎总要配合选项来缩小范围。

输出中的每一行代表一个被打开的文件，最关键的几列是 COMMAND、PID、USER、FD、TYPE 和 NAME。COMMAND 是进程名，PID 是进程号，USER 是运行该进程的用户，TYPE 说明这个文件的类型，NAME 则是文件的具体名字或网络地址。理解 FD 列是读懂 lsof 输出的核心，它的取值有几种情形。cwd 表示进程的当前工作目录，rtd 表示进程的根目录，txt 表示进程正在执行的程序代码本身，mem 表示被映射到内存中的文件，而一个纯数字则代表真正的整数文件描述符，例如 0、1、2 分别对应标准输入、标准输出和标准错误。数字后面常跟一个字母后缀，u 表示这个文件以读写方式打开，r 表示只读，w 表示只写，空格则表示权限未知。

TYPE 列描述了对象的类型，REG 是普通文件，DIR 是目录，IPv4 和 IPv6 是网络套接字，UNIX 是本地 UNIX 域套接字，CHR 和 BLK 分别是字符设备和块设备，FIFO 是命名管道。当你看到某行的 TYPE 是 IPv4 而 NAME 是 TCP *:80 (LISTEN)，就能立刻判断出有一个进程正在 80 端口上监听。NAME 列对网络套接字会显示协议、本地地址到远端地址的箭头以及连接状态，对普通文件则显示完整路径。

lsof 提供了多种筛选手段，可以按进程、按用户、按命令名、按端口、按文件描述符、按目录去查，而且这些条件可以用 -a 组合成交集。当你怀疑某个端口被占用却找不到是哪个程序时，用 -i 加上端口是最直接的办法；当你想卸载一个分区却提示设备忙时，用 +D 或 -m 找出占用目录内文件的进程；当你只想拿到进程号交给 kill 处理时，-t 能让输出变得非常干净。需要留意的是，普通用户运行 lsof 只能看到自己有权限查看的进程信息，要完整查看其他用户的进程和网络套接字，通常需要 root 权限。

```bash
lsof -i :80
lsof -p 1024 -a -i
```

## 常用选项

- `-i[地址]`：列出符合条件网络套接字。不带参数时列出所有网络连接；写成 `-i :端口` 查占用某个端口的进程，写成 `-iTCP` 或 `-iUDP` 限定协议，写成 `-iTCP:22` 把协议和端口一起指定，还可以写成 `-i4`、`-i6` 分别只看 IPv4 或 IPv6。

- `-s[协议:状态]`：按套接字状态筛选，通常和 -i 配合。例如 `-sTCP:LISTEN` 只显示处于监听状态的 TCP 套接字，`-sTCP:ESTABLISHED` 只显示已建立的连接，状态名可以有多个并用逗号隔开。

- `-p PID列表`：只显示指定进程号打开的文件，多个进程号用逗号隔开，例如 `-p 1024,1025`。它常与 -a 和其他条件联用，用来查看某个特定进程的网络连接或文件。

- `-c 命令名`：只显示命令名以给定字符串开头的进程所打开的文件，例如 `-c nginx` 会匹配 nginx 及其工作进程。这个匹配是按开头进行的，而且区分大小写。

- `-u 用户名或UID`：只显示指定用户拥有的进程所打开的文件，多个用户用逗号隔开。可以用用户名也可以用数字 UID，在用户名前加插入符号表示排除该用户。

- `-a`：把多个筛选条件按逻辑与组合。默认情况下不同条件是取并集，加上 -a 后只有同时满足所有条件的文件才会显示，例如 `-u www -a -i` 表示只看 www 用户进程打开的网络文件。

- `-d FD列表`：只显示指定文件描述符的文件，可以是数字、范围或名字，例如 `-d 0-2` 看标准输入输出和错误，`-d cwd` 看当前工作目录，`-d txt` 看程序文件，多个值用逗号隔开。

- `-n`：不把 IP 地址解析成主机名。直接显示数字地址，既能加快输出速度，也能避免因为 DNS 查询受阻而卡住。

- `-P`：不把端口号解析成服务名。加上它之后 80 就显示为 80 而不是 http，22 显示为 22 而不是 ssh，同样可以避免查询 /etc/services 带来的延迟。

- `-F[字符]`：以 machine-readable 的字段格式输出，每个字段由 describing 字符加值组成并以换行分隔，便于脚本用 awk 等工具解析，例如 `-Fpctn` 只输出进程号、命令名、类型和网络号。

- `+D 目录`：递归搜索指定目录，列出其中正被进程打开的文件。注意这里是加号 D 而不是减号 d，+D 会递归进入子目录，而 -d 只查看目录本身这一层。

- `-t`：只输出进程号，不输出其他任何列。它专门配合命令替换使用，例如把结果交给 kill 去结束占用端口的进程。

- `+d 目录`：只搜索指定目录本身一层，不递归进入子目录，是 +D 的非递归版本。

- `-l`：显示数字 UID 而不把它转换成用户名，在用户名解析服务异常的场合能保证输出正常。

- `-N`：只列出 NFS 文件相关的条目，普通文件与网络连接会被过滤掉。一般网络文件与连接的查看由 -i 负责，这个选项专门针对网络文件系统挂载的文件。

- `-R`：额外显示父进程号 PPID 列，便于看清进程之间的父子关系。

- `-r [秒]`：按指定秒数间隔重复输出，直到按 Ctrl-C 结束，用于观察打开文件的动态变化。

- `-v`：显示版本信息后退出。

- `-V`：列出在命令行上被要求查找、但实际没有找到匹配项的搜索条件，用于排查为什么某个过滤条件没有结果。

## 常用用法示例

**查看占用 80 端口的进程**

这是排查端口冲突最常用的命令，`-i :80` 会列出所有本地端口为 80 的套接字，包括监听和已建立的连接。

```bash
lsof -i :80
```

输出：

```
COMMAND   PID   USER   FD   TYPE DEVICE SIZE/OFF NODE NAME
nginx    1024   root    6u  IPv4  29876      0t0  TCP *:http (LISTEN)
nginx    1025 www-data   6u  IPv4  29876      0t0  TCP *:http (LISTEN)
nginx    1025 www-data   8u  IPv4  31204      0t0  TCP 192.168.1.10:http->192.168.1.20:54321 (ESTABLISHED)
```

逐列解释这次输出的九个字段。**COMMAND** 是进程名，这里是 nginx。**PID** 是进程号，1024 是主进程，1025 是工作进程。**USER** 是进程所有者，分别是 root 和 www-data。**FD** 是文件描述符，6u 表示第 6 号描述符且以读写方式（u）打开，8u 同理；如果是 cwd 表示当前工作目录，txt 表示程序代码文件，纯数字加 u、r、w 后缀分别表示读写、只读、只写。**TYPE** 是对象类型，IPv4 表明这是 IPv4 网络套接字，此外常见的还有 IPv6、REG 普通文件、DIR 目录、UNIX 本地套接字。**DEVICE** 是设备号，内核内部使用。**SIZE/OFF** 是文件大小或偏移量，网络套接字没有文件偏移所以显示为 0t0。**NODE** 是 inode 号，这里指套接字对应的内核节点。**NAME** 是最有用的一列，它给出协议和地址，第一二行的 `*:http (LISTEN)` 表示在 80 端口监听，第三行的 `192.168.1.10:http->192.168.1.20:54321 (ESTABLISHED)` 表示本机 80 端口与远端 54321 端口之间有一条已建立的连接。如果加上 -n -P，这里的 http 就会显示成数字 80。

**列出所有处于监听状态的 TCP 端口**

`-iTCP` 限定只看 TCP 连接，`-sTCP:LISTEN` 再只要监听状态的，`-n -P` 让地址和端口都以数字显示，结果清晰且不会被 DNS 查询拖慢。

```bash
lsof -iTCP -sTCP:LISTEN -n -P
```

输出：

```
COMMAND   PID   USER   FD   TYPE DEVICE SIZE/OFF NODE NAME
sshd      890   root    3u  IPv4  21034      0t0  TCP *:22 (LISTEN)
sshd      890   root    4u  IPv6  21036      0t0  TCP *:22 (LISTEN)
nginx    1024   root    6u  IPv4  29876      0t0  TCP *:80 (LISTEN)
mysqld   1340  mysql   12u  IPv4  33210      0t0  TCP 127.0.0.1:3306 (LISTEN)
```

可以看到 sshd 同时在 IPv4 和 IPv6 的 22 端口监听，nginx 在 80 端口监听，而 mysqld 只绑定在回环地址 127.0.0.1 的 3306 端口，意味着它只接受本机连接。NAME 列里星号表示绑定在所有网络接口上。

**查看 UDP 套接字**

把协议换成 `-iUDP` 就能列出使用 UDP 的进程，UDP 没有连接状态所以 NAME 列通常只显示本地地址。

```bash
lsof -iUDP
```

输出：

```
COMMAND     PID   USER   FD   TYPE DEVICE SIZE/OFF NODE NAME
systemd-r   620 systemd- 12u  IPv4  19876      0t0  UDP 127.0.0.53:domain 
avahi-dae   760  avahi   13u  IPv4  20432      0t0  UDP *:mdns 
avahi-dae   760  avahi   14u  IPv6  20433      0t0  UDP *:mdns 
```

第一行是 systemd-resolve 提供的本地 DNS 服务监听在 127.0.0.53 的 53 端口，后面两行是 avahi 守护进程在 IPv4 和 IPv6 上监听组播 DNS 服务端口。

**查看某个进程打开的所有文件**

用 `-p` 指定进程号可以看到它打开的全部对象，这一输出很好地展示了 FD 和 TYPE 列的多样性。

```bash
lsof -p 1024
```

输出（节选）：

```
COMMAND   PID USER   FD   TYPE DEVICE SIZE/OFF   NODE NAME
nginx    1024 root  cwd    DIR  253,1     4096      2 /
nginx    1024 root  rtd    DIR  253,1     4096      2 /
nginx    1024 root  txt    REG  253,1  1164544 131073 /usr/sbin/nginx
nginx    1024 root  mem    REG  253,1  1023424 131089 /usr/lib/x86_64-linux-gnu/libssl.so.3
nginx    1024 root    6u  IPv4  29876      0t0    TCP *:http (LISTEN)
nginx    1024 root    7u  IPv6  29877      0t0    TCP *:http (LISTEN)
```

这里 cwd 表示进程的当前工作目录是根目录，rtd 表示根目录同样是斜杠，txt 表示正在执行的可执行文件是 /usr/sbin/nginx，mem 表示内存映射了动态链接库 libssl.so.3。最后两行的纯数字 6u 和 7u 是真正的整数文件描述符，对应两个监听套接字。TYPE 列中 DIR 表示目录，REG 表示普通文件，IPv4 和 IPv6 表示网络套接字。

**按命令名查找进程打开的文件**

`-c` 按命令名的开头匹配，适合在不知道确切进程号时用名字去查。

```bash
lsof -c nginx
```

输出：

```
COMMAND   PID   USER   FD   TYPE DEVICE SIZE/OFF NODE NAME
nginx    1024   root  cwd    DIR  253,1   4096      2 /
nginx    1024   root  txt    REG  253,1 1164544 131073 /usr/sbin/nginx
nginx    1025 www-data  cwd   DIR  253,1   4096      2 /
nginx    1025 www-data    6u  IPv4  29876 0t0     TCP *:http (LISTEN)
```

输出中同时出现了主进程 1024 和工作进程 1025，因为这些进程的命令名都以 nginx 开头。如果只想看网络部分，可以再加 `-a -i` 把结果收窄。

**查看某个用户打开的文件**

`-u` 按用户筛选，在排查某个账户的进程占用了哪些资源时很有用。

```bash
lsof -u www-data -a -i
```

输出：

```
COMMAND   PID   USER     FD   TYPE DEVICE SIZE/OFF NODE NAME
nginx    1025 www-data   6u  IPv4  29876      0t0  TCP *:http (LISTEN)
nginx    1025 www-data   8u  IPv4  31204      0t0  TCP 192.168.1.10:http->192.168.1.20:54321 (ESTABLISHED)
```

这里用 -a 把 `-u www-data` 和 `-i` 两个条件取交集，只显示 www-data 用户进程打开的网络文件。若不用 -a，两个条件默认会取并集，结果会包含该用户的所有文件以及所有用户的网络文件，与预期不符。

**查找目录内被打开的文件**

`+D` 会递归搜索指定目录，列出其中正在被进程打开的文件，卸载分区前常用它来找出是谁占着文件不放。

```bash
lsof +D /var/log
```

输出：

```
COMMAND   PID USER   FD   TYPE DEVICE SIZE/OFF   NODE NAME
rsyslogd  640 root    4w  REG  253,1  204800 393216 /var/log/syslog
nginx    1025 www-data 11w  REG  253,1   15360 393301 /var/log/nginx/access.log
nginx    1025 www-data 12w  REG  253,1    8192 393302 /var/log/nginx/error.log
```

FD 列的 4w、11w、12w 表示这些日志是以只写方式打开的普通文件。注意加号 D 会递归进入子目录，所以能看到 nginx 子目录下的 access.log 和 error.log；若写成减号 d 则只搜 /var/log 这一层，看不到子目录中的文件。

**查看进程的标准输入输出和错误**

`-d 0-2` 限定只看 0、1、2 三个文件描述符，它们分别对应标准输入、标准输出和标准错误。

```bash
lsof -d 0-2 -p 1340
```

输出：

```
COMMAND   PID  USER   FD   TYPE DEVICE SIZE/OFF   NODE NAME
mysqld   1340 mysql   0r  CHR    1,3      0t0      6 /dev/null
mysqld   1340 mysql   1w  CHR    1,3      0t0      6 /dev/null
mysqld   1340 mysql   2w  REG  253,1    4096 527041 /var/log/mysql/error.log
```

FD 后缀 r 表示只读、w 表示只写，TYPE 为 CHR 说明 /dev/null 是字符设备，而 error.log 是 REG 普通文件。守护进程常把标准输入输出指向 /dev/null，把错误重定向到日志文件。

**只输出进程号并结束占用端口的进程**

`-t` 让 lsof 只打印 PID，没有任何表头和其他列，因此可以方便地嵌入到命令替换中交给 kill。

```bash
lsof -t -i :8080
```

输出：

```
2345
2346
```

拿到这两个进程号后，就可以一次性结束占用 8080 端口的进程。

```bash
kill -9 $(lsof -t -i :8080)
```

输出：

```
（无输出）
```

kill 成功执行时本身不打印任何内容，所以这里没有输出。执行后可以再次运行 `lsof -i :8080` 确认端口已经释放。这种做法要格外小心，因为强杀进程可能导致数据丢失，务必先确认这些进程确实可以终止。

**以数字方式查看端口并配合 awk 提取字段**

`-n -P` 关闭名称和端口解析，输出更适合被脚本处理，下面用 awk 只打印进程名和地址两列。

```bash
lsof -n -P -i :80 | awk 'NR>1 {print $1, $9}'
```

输出：

```
nginx *:80
nginx *:80
nginx 192.168.1.10:80->192.168.1.20:54321
```

第一行表头被 NR>1 跳过，剩下每行只保留 COMMAND 和 NAME 两列，端口都以数字显示，便于后续的自动化脚本判断。
