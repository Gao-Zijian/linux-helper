# strace

## 功能

跟踪进程的系统调用和信号以诊断程序行为

## 基本用法

```bash
strace [选项] 命令 [参数...]
strace [选项] -p 进程号
```

strace 是一个诊断工具，它把程序运行期间与内核之间的交互全部记录下来。程序要读文件、写数据、建立网络连接、申请内存，都必须通过系统调用向内核提出请求，strace 利用内核的跟踪机制截获每一次调用，打印出调用了什么、传了哪些参数、返回了什么结果。当某个程序莫名报错、卡住不动或者行为异常时，strace 往往能直接告诉你它到底尝试做了什么，尤其是它在哪里碰了壁。

输出的基本格式是两列，左边是系统调用名加上括号包围的参数，右边是等号加返回值。例如 `openat(AT_FDCWD, "/etc/hosts", O_RDONLY) = 3` 表示程序以只读方式成功打开 /etc/hosts，内核分配的文件描述符是 3。返回值是 0 通常代表成功，是正数往往代表文件描述符或字节数，是 -1 则说明出错，紧跟着会有一个错误码常量和括号里的文字说明，例如 `= -1 ENOENT (No such file or directory)` 表示要找的文件不存在，ENOENT 是"没有这个文件或目录"的错误码，其他常见的还有 EACCES 权限不足、ECONNREFUSED 连接被拒绝、ETIMEDOUT 连接超时。程序退出时常用 `exit_group(0) = ?` 表示正常结束，最后一行 `+++ exited with 0 +++` 汇总退出状态。

strace 有两种工作方式。一种是把要跟踪的命令直接写在后面，strace 会启动它并从第一条指令开始跟踪，适合分析程序启动阶段的问题；另一种是用 -p 附加到一个已经在运行的进程上，适合排查服务程序在运行中卡住的情况，跟踪结束后按 Ctrl-C 即可脱离，被跟踪的进程会继续正常运行。如果程序会派生子进程或创建线程，默认只跟踪父进程，加上 -f 才能把子进程和线程的调用也一并纳入，这时每行输出前面会加上 `[pid  1234]` 这样的前缀来区分来源。

由于系统调用数量巨大，strace 提供了多种收敛手段。-e 可以按类别或具体名字筛选，例如 `-e trace=file` 只看文件相关调用，`-e trace=network` 只看网络相关调用，`-e trace=process` 只看进程管理相关调用。默认输出不含时间信息，加上 -t 或 -tt 能看到每行发生的时间，-T 能显示每个调用耗费的时间，-c 则不打印逐条记录而是给出一张按调用次数和耗时排序的统计汇总表。字符串参数默认最多显示 32 个字符，超过会被截断并用省略号表示，用 -s 可以调大这个上限。-o 把输出写入文件而不是混在终端上，这在输出量很大时尤其有用。普通用户只能跟踪自己的进程，跟踪其他用户的进程通常需要 root 权限。

```bash
strace -e trace=file ls /tmp
strace -f -p 1234 -o /tmp/trace.log
```

## 常用选项

- `-p 进程号`：附加到一个已经在运行的进程上开始跟踪，可以指定多个进程号用逗号隔开。按 Ctrl-C 结束跟踪后，被跟踪进程不受影响继续运行。

- `-f`：跟踪由 fork、vfork、clone 产生的子进程和线程，输出中用 `[pid  编号]` 前缀标明每条记录来自哪个进程。需要跟踪多线程程序时通常还要加上 -ff 让每个进程写入单独的文件。

- `-e trace=类别或调用名`：按类别或具体名字筛选要跟踪的系统调用。常用类别有 file 文件操作、network 网络操作、process 进程管理、signal 信号处理、ipc 进程间通信、desc 文件描述符、memory 内存管理、all 全部；也可以写具体调用名如 `-e trace=openat,read`，还能用感叹号取反。

- `-o 文件名`：把跟踪结果写入指定文件而不是标准错误，每个被跟踪的进程对应一个文件，用 -ff 时文件名会自动加上进程号后缀。

- `-c`：不输出逐条调用记录，程序结束后打印一张汇总表，列出每个系统调用的次数、错误次数和耗占比，用于快速找出程序把时间花在哪里。

- `-t`：在每行开头加上时间戳，精确到秒。

- `-tt`：在每行开头加上精确到微秒的时间戳，比 -t 更细，格式类似 12:30:01.123456。

- `-T`：在每行末尾用尖括号显示该次系统调用耗费的时间，例如 <0.000123> 表示 123 微秒，用于定位耗时长的调用。

- `-s 长度`：设置字符串参数显示的最大字符数，默认 32，超过部分会被截断并显示省略号，调大它能看到完整的路径名或数据内容。

- `-q`：静默模式，不输出关于进程附加和脱离的提示信息，在解析输出或跟踪多个进程时让结果更干净。

- `-r`：显示相邻两次调用之间的时间差，也就是相对时间，而不是绝对时钟时间，便于观察调用之间的间隔。

- `-y`：在文件描述符参数后面用尖括号附上对应的路径，例如 3</etc/hosts>，让输出能直接看出操作的是哪个文件。用 -yy 还会显示网络协议相关的细节。

- `-xx`：把所有字符串以十六进制形式打印，包括可打印字符，适合分析含有不可见字符或二进制内容的数据；-x 只把非 ASCII 字符转成十六进制。

- `-k`：在每条系统调用后打印该调用发生时的用户态函数调用栈，需要程序带有调试符号，用于定位某次调用是从代码的哪一层发起的。

- `-v`：显示未缩写的结构体内容，把默认以省略号略过的字段完整打印出来。

- `-a 列号`：设置输出中返回值对齐的列位置，默认 40，把多列输出排整齐便于阅读。

- `-E 变量=值`：在被跟踪程序的环境中设置或移除环境变量，例如 `-E VAR=value` 设置变量，`-E VAR` 移除变量。

## 常用用法示例

**跟踪一条简单命令**

把命令直接写在 strace 后面即可从启动开始跟踪，下面看 ls 列出了 /tmp 目录时发生了什么。

```bash
strace ls /tmp
```

输出（节选）：

```
execve("/usr/bin/ls", ["ls", "/tmp"], 0x7ffd5a3b6c80 /* 24 vars */) = 0
brk(NULL)                               = 0x55e0a1b2d000
openat(AT_FDCWD, "/etc/ld.so.cache", O_RDONLY|O_CLOEXEC) = 3
fstat(3, {st_mode=S_IFREG|0644, st_size=54321, ...}) = 0
mmap(NULL, 54321, PROT_READ, MAP_PRIVATE, 3, 0) = 0x7f9c2a1b3000
close(3)                                = 0
openat(AT_FDCWD, "/tmp", O_RDONLY|O_NONBLOCK|O_CLOEXEC|O_DIRECTORY) = 3
getdents64(3, /* 8 entries */, 32768)    = 248
getdents64(3, /* 0 entries */, 32768)    = 0
close(3)                                = 0
write(1, "file1.txt  file2.txt  test\n", 26) = 26
exit_group(0)                           = ?
+++ exited with 0 +++
```

每行遵循"调用名(参数) = 返回值"的格式。开头的 execve 是加载并执行 ls 程序，返回 0 表示成功。中间 openat 打开动态链接库缓存和 /tmp 目录，返回的 3 是内核分配的文件描述符，后面的 getdents64 读取目录项，第一次返回 248 字节表示读到了 8 个条目，第二次返回 0 表示读完了。write(1, ...) 中的 1 是标准输出，把文件名列表写到终端，返回 26 是写出的字节数。最后的 exit_group(0) 表示进程以状态码 0 正常退出，末行再次确认退出状态为 0。

**定位文件不存在的错误**

`-e trace=file` 只保留文件相关调用，跟踪一个访问不存在路径的 ls，错误一眼可见。

```bash
strace -e trace=file ls /nonexistent
```

输出（节选）：

```
execve("/usr/bin/ls", ["ls", "/nonexistent"], 0x7ffe1a2b3c40 /* 24 vars */) = 0
openat(AT_FDCWD, "/etc/ld.so.cache", O_RDONLY|O_CLOEXEC) = 3
openat(AT_FDCWD, "/lib/x86_64-linux-gnu/libselinux.so.1", O_RDONLY|O_CLOEXEC) = 3
newfstatat(AT_FDCWD, "/nonexistent", 0x7ffd3c9e8f20, AT_SYMLINK_NOFOLLOW) = -1 ENOENT (No such file or directory)
write(2, "ls: cannot access '/nonexistent': No such file or directory\n", 60) = 60
exit_group(2)                           = ?
+++ exited with 2 +++
```

关键一行是 newfstatat 对 /nonexistent 的检查返回 `-1 ENOENT (No such file or directory)`。返回值 -1 表示这次调用失败，ENOENT 是错误码常量，代表"没有这个文件或目录"，括号里是它的文字解释。紧接着 write(2, ...) 向标准错误打印了熟悉的报错信息，2 代表标准错误。最后 exit_group(2) 说明程序以状态码 2 退出。这种"找到出错的那次调用"的能力，正是 strace 排查问题的核心价值。

**附加到正在运行的进程**

用 -p 附加到一个已经卡住的进程上，跟踪它此刻在做什么，按 Ctrl-C 结束后进程继续运行。

```bash
strace -p 1234
```

输出：

```
strace: Process 1234 attached
read(5, "\x16\x03\x01\x02\x00", 5)      = 5
futex(0x55d2a3b4c960, FUTEX_WAIT_PRIVATE, 2, NULL) = 0
write(7, "GET / HTTP/1.1\r\nHost: example.com\r\n\r\n", 38) = 38
epoll_wait(4, [{events=EPOLLIN, data={u32=5, u64=94489284331264}}], 64, -1) = 1
^Cstrace: Process 1234 detached
```

开头的提示说明已成功附加到 PID 1234。中间几行显示进程先从 fd 5 读了 5 个字节，用 futex 做了线程同步，然后向 fd 7 写出一个 HTTP 请求，接着调用 epoll_wait 等待网络事件并返回 1 个就绪事件。最后一行的 ^C 是用户按下 Ctrl-C，strace 打印脱离提示并退出，被跟踪的进程本身不会终止。如果是服务卡住，长时间停在 futex 或 epoll_wait 上往往意味着它在等待某个永远不来的信号。

**跟踪子进程和线程**

程序派生子进程时默认看不到子进程的系统调用，加 -f 后每行会带上进程号前缀。

```bash
strace -f -e trace=process sh -c 'ls > /dev/null'
```

输出（节选）：

```
Process 2200 attached with 2 threads
[pid  2200] clone(child_stack=NULL, flags=CLONE_CHILD_CLEARTID|SIGCHLD, ...) = 2201
[pid  2200] wait4(2201, [{WIFEXITED(s) && WEXITSTATUS(s) == 0}], 0, NULL) = 2201
[pid  2201] execve("/usr/bin/ls", ["ls"], 0x55e0a1b2d3a0 /* 24 vars */) = 0
[pid  2201] exit_group(0)                 = ?
[pid  2201] +++ exited with 0 +++
[pid  2200] exit_group(0)                 = ?
+++ exited with 0 +++
```

每行开头的 `[pid  2200]` 和 `[pid  2201]` 区分了父 shell 和它派生出来的 ls 进程。clone 创建子进程返回 2201，父进程用 wait4 等待它结束，子进程用 execve 加载 ls，最后各自调用 exit_group 退出。没有 -f 的话，pid 2201 的这些调用都会被漏掉。

**查看网络相关的系统调用**

`-e trace=network` 只保留 socket、connect、收发数据等调用，可以还原一次网络请求的完整过程。

```bash
strace -e trace=network curl -s http://example.com -o /dev/null
```

输出（节选）：

```
socket(AF_INET, SOCK_STREAM|SOCK_CLOEXEC, IPPROTO_TCP) = 3
connect(3, {sa_family=AF_INET, sin_port=htons(80), sin_addr=inet_addr("93.184.216.34")}, 16) = 0
getsockopt(3, SOL_SOCKET, SO_ERROR, [0], [4]) = 0
sendto(3, "GET / HTTP/1.1\r\nHost: example.com\r\nUser-Agent: curl\r\n\r\n", 58, MSG_NOSIGNAL, NULL, 0) = 58
recvfrom(3, "HTTP/1.1 200 OK\r\nContent-Length: 1256\r\nContent-Type: text/html\r\n\r\n...", 8192, 0, NULL, NULL) = 8192
close(3)                                = 0
```

socket 创建一个 IPv4 的 TCP 套接字并返回 fd 3，connect 连到 93.184.216.34 的 80 端口返回 0 表示连接成功，sendto 发出 GET 请求返回 58 字节，recvfrom 收到以 200 OK 开头的响应，close 关闭套接字。如果连接失败，connect 那一行会返回类似 `-1 ECONNREFUSED (Connection refused)`，从而定位网络问题。

**生成系统调用统计汇总**

`-c` 不打印逐条记录，而是给出一张汇总表，快速看出程序把时间花在了哪些调用上。

```bash
strace -c ls > /dev/null
```

输出：

```
% time     seconds  usecs/call     calls    errors syscall
------ ----------- ----------- --------- --------- ----------------
 35.20    0.001234           4       300           getdents64
 22.15    0.000776           2       350           close
 15.40    0.000540           1       500           fstat
 12.80    0.000449           1       420           mmap
  8.30    0.000291           3        95           openat
  5.15    0.000180           1       180           read
  1.00    0.000035           0        35           write
------ ----------- ----------- --------- --------- ----------------
100.00    0.003505                    1880           total
```

各列含义如下。% time 是该调用耗时占总时间的比例，seconds 是它的绝对耗时秒数，usecs/call 是平均每次调用耗费的微秒数，calls 是调用总次数，errors 是返回错误的次数，syscall 是调用名称。这张表里 getdents64 占比最高，说明 ls 主要在枚举目录项；errors 列若有数字，则提示对应调用有失败情况值得深挖。最后一行 total 汇总全部调用。

**查看调用的时间点和耗时**

`-tt` 给出微秒级时间戳，`-T` 在行尾给出每次调用的耗时，两者结合能分析程序的性能瓶颈。

```bash
strace -tt -T -e trace=openat,read,close -p 1234
```

输出：

```
12:30:01.123456 openat(AT_FDCWD, "/etc/hosts", O_RDONLY|O_CLOEXEC) = 3 <0.000123>
12:30:01.123789 read(3, "127.0.0.1 localhost\n", 4096) = 20 <0.000045>
12:30:01.124012 close(3)                = 0 <0.000031>
```

每行开头如 12:30:01.123456 是调用发生的精确时刻，精确到微秒。行尾尖括号里的 <0.000123> 是这次调用耗费的时间，单位是秒，也就是 123 微秒。通过对比相邻行的时间戳能看出调用之间的间隔，通过尖括号里的数值能找出哪个调用特别慢。

**把结果保存到文件**

输出量很大时，用 -o 写入文件再慢慢检索，避免刷屏。

```bash
strace -o /tmp/trace.log -e trace=file ls /tmp
head -n 6 /tmp/trace.log
```

输出：

```
execve("/usr/bin/ls", ["ls", "/tmp"], 0x7ffd5a3b6c80 /* 24 vars */) = 0
openat(AT_FDCWD, "/etc/ld.so.cache", O_RDONLY|O_CLOEXEC) = 3
openat(AT_FDCWD, "/lib/x86_64-linux-gnu/libselinux.so.1", O_RDONLY|O_CLOEXEC) = 3
openat(AT_FDCWD, "/usr/lib/locale/locale-archive", O_RDONLY|O_CLOEXEC) = 3
openat(AT_FDCWD, "/tmp", O_RDONLY|O_NONBLOCK|O_CLOEXEC|O_DIRECTORY) = 3
newfstatat(3, "", {st_mode=S_IFDIR|1777, st_size=4096, ...}, AT_EMPTY_PATH) = 0
```

第一条命令运行后屏幕上什么也不显示，所有跟踪记录都写进了 /tmp/trace.log。用 head 查看前几行，能看到 execve 和一系列 openat 调用,包括打开动态库缓存、共享库和 /tmp 目录本身。配合 grep 可以在大日志里快速搜索某个路径或错误码。

**显示文件描述符对应的路径**

`-y` 会在每个数字文件描述符后面用尖括号附上它实际指向的路径，省去你自己去查的麻烦。

```bash
strace -y -e trace=read,write -p 1234
```

输出：

```
read(3</etc/hosts>, "127.0.0.1 localhost\n", 4096) = 20
write(1</dev/pts/0>, "hello\n", 6) = 6
```

第一个调用中 3</etc/hosts> 说明 fd 3 指向 /etc/hosts，读到了 20 字节；第二个调用中 1</dev/pts/0> 说明 fd 1 也就是标准输出连到了伪终端 /dev/pts/0，写出了 6 字节。没有 -y 的话只能看到裸数字 3 和 1，还得另想办法确认它们对应什么文件。

**显示完整的字符串或以十六进制查看**

`-s` 调大字符串长度上限，`-xx` 把字符串转成十六进制，适合查看被截断或含有不可见字符的数据。

```bash
strace -s 64 -xx -e trace=openat ls /tmp 2>&1 | head -n 3
```

输出：

```
openat(AT_FDCWD, "\x2f\x65\x74\x63\x2f\x6c\x64\x2e\x73\x6f\x2e\x63\x61\x63\x68\x65", O_RDONLY|O_CLOEXEC) = 3
openat(AT_FDCWD, "\x2f\x6c\x69\x62\x2f\x78\x38\x36\x5f\x36\x34\x2d\x6c\x69\x6e\x75\x78\x2d\x67\x6e\x75\x2f\x6c\x69\x62\x73\x65\x6c\x69\x6e\x75\x78\x2e\x73\x6f\x2e\x31", O_RDONLY|O_CLOEXEC) = 3
openat(AT_FDCWD, "\x2f\x74\x6d\x70", O_RDONLY|O_NONBLOCK|O_CLOEXEC|O_DIRECTORY) = 3
```

路径里的每个字符都被写成了 \x 加两位十六进制的形式，例如 \x2f 是斜杠，\x65 是字母 e，连起来第一行的参数就是 /etc/ld.so.cache。-s 64 确保较长的路径不会被提前截断。这种输出对分析二进制数据或不可见控制字符很有帮助，但可读性差，日常排查用默认字符串形式更方便。
