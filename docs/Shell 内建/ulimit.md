# ulimit

## 功能

显示或设置 shell 及其子进程可使用的资源上限

## 基本用法

```bash
ulimit [-HS] [-abcdefiklmnpqrstuvx] [限制值]
```

ulimit 用来查看或设置当前 shell 以及由它启动的进程所能占用的各种资源上限。如果一条资源选项都不给，它默认按 -f 处理，也就是文件大小限制；如果给了资源选项却不带限制值，它就显示该资源当前的限制值。限制值除了普通数字，还可以写成 hard、soft 和 unlimited，分别表示当前硬限制、当前软限制和不加限制。所以 `ulimit -n` 是查看最大打开文件数，`ulimit -n 4096` 是把它设成 4096，而 `ulimit -n unlimited` 是取消这一限制。

这里要分清硬限制和软限制两个概念。软限制是内核真正拿来约束进程的值，普通用户可以把它调低，也可以在不超过硬限制的范围内调高；硬限制则是软限制的天花板，由内核强制，普通用户一旦把它降低就不能再自行提高，只有具备相应特权的用户才能突破。显示时默认看到的是软限制，加 -H 才看硬限制；设置时如果 -H 和 -S 都不写，软限制和硬限制会被一起设置，若只想改其中一种就要明确加上对应选项。比如 `ulimit -Sn` 查看软限制、`ulimit -Hn` 查看硬限制，`ulimit -Sn 2048` 只调软限制。

它的常见用途很集中：用 -c 0 禁止生成 core 文件以免磁盘被占满，或者反过来用 -c unlimited 打开 core 便于排查崩溃；用 -f 限制单个文件大小；用 -n 提高进程能同时打开的文件描述符数量；用 -s 调整栈大小；用 -t 限制程序占用的 CPU 时间；还可以约束内存、虚拟内存、进程数、文件锁等。资源限制是随进程继承的，shell 里设好的限制会被它后续启动的子进程继承下去，因此在 shell 启动时设定一次，对其后运行的所有程序都有效。

限制值要长期生效靠的是配置文件。系统级的持久限制通常写在 /etc/security/limits.conf（由 PAM 的 pam_limits.so 在登录时读取）里，按用户或组分别指定 soft、hard 值，改动后需要重新登录才生效；也可以把 ulimit 命令直接写进 /etc/profile、~/.bash_profile 或 ~/.bashrc，让 shell 每次启动时自动执行。要注意各资源的单位并不统一：-c 和 -f 以 1024 字节的块为单位，-p 以 512 字节的块为单位，-t 以秒计，其余多数以 KB 或纯数量表示，设置时别把单位搞混。

## 常用选项

- `-H`：使用硬限制。单独给出时显示硬限制的值，与资源选项组合如 `ulimit -Hn` 查看硬限制；与限制值组合则设置硬限制。硬限制降低后普通用户无法再自行提高。

- `-S`：使用软限制。单独给出时显示软限制的值（这也是不写 -H/-S 时的默认显示方式），与限制值组合则只设置软限制，新值不能超过硬限制。

- `-a`：显示全部当前资源限制，每行对应一种资源并列出单位与对应选项字符。默认显示软限制，配合 -H 显示所有硬限制，是排查资源问题时最常用的入口。

- `-c`：单个 core 文件的最大大小，单位为 1024 字节块。设为 0 可禁止生成 core 文件，设为 unlimited 则不限制。程序异常崩溃时是否落盘 core 以及能写多大，都受它约束。

- `-d`：进程数据段的最大大小，单位 KB。它限制程序动态分配数据可占用的空间，超限通常导致内存分配失败。

- `-f`：shell 及其子进程可写入文件的最大大小，单位为 1024 字节块，并且是未指定资源选项时的默认值。超过该大小时写入进程会收到 SIGXFSZ 信号，shell 往往报"File size limit exceeded"。

- `-l`：可以锁定在物理内存（RAM）中的最大内存量，单位 KB。锁定内存会阻止被换出，常用于对实时性要求高的程序，普通用户能锁定的量通常很小。

- `-m`：进程常驻内存集（RSS）的最大大小，单位 KB。注意在 Linux 上这个限制多数情况下并不真正生效，很多人改用 -v 来限制地址空间。

- `-n`：单个进程可以打开的文件描述符的最大数量。默认值往往偏小（常见 1024），高并发服务通常需要调大，它同时影响可打开的套接字数量。

- `-p`：管道缓冲区的大小，单位为 512 字节块，含义与上面按 KB 计的选项不同，设置时要按 512 字节一块来换算。

- `-s`：进程栈的最大大小，单位 KB。递归过深或巨大的局部变量会撑爆栈，遇到栈溢出时可适当调大。

- `-t`：进程可占用的最大 CPU 时间，单位为秒。超时后进程会被 SIGXCPU 信号终止，可用来防止某个程序无休止地消耗 CPU。

- `-u`：当前用户最多可以创建的进程数。它限制的是每个用户的进程总量，常用来防止用户无意中耗尽系统进程资源。

- `-v`：shell 可用虚拟内存的最大大小，单位 KB。在 Linux 上这是限制进程地址空间、进而限制内存使用的常用手段，设得过小会导致程序连加载都失败。

- `-x`：单个进程可以持有的最大文件锁数量，单位为个数。用于限制文件锁定资源。

- `-b`：套接字缓冲区的最大大小，单位为 1024 字节块。

- `-e`：最大调度优先级，也就是 nice 值上限，取值为优先级数值而非字节量。

- `-i`：单个进程可排队的最大挂起信号数量，单位为个数。

- `-q`：POSIX 消息队列中可存放的最大字节数，单位为字节。

- `-r`：最大实时调度优先级，取值为优先级数值。

- `-T`：单个用户可用的最大线程数，这是较新版本 Bash 才加入的选项。

## 常用用法示例

**查看当前所有资源限制**

不带选项时 -a 列出软限制全貌，每行给出资源、单位和对应选项字符。输出因系统而异，下面是一台典型 Linux 主机的内容。

```bash
ulimit -a
```

输出：

```
core file size          (blocks, -c) 0
data seg size           (kbytes, -d) unlimited
scheduling priority             (-e) 0
file size               (blocks, -f) unlimited
pending signals                 (-i) 7893
max locked memory       (kbytes, -l) 65536
max memory size         (kbytes, -m) unlimited
open files                      (-n) 1024
pipe size            (512 bytes, -p) 8
POSIX message queues     (bytes, -q) 819200
real-time priority              (-r) 0
stack size              (kbytes, -s) 8192
cpu time               (seconds, -t) unlimited
max user processes              (-u) 7893
virtual memory          (kbytes, -v) unlimited
file locks                      (-x) unlimited
```

注意各行的单位：core 与文件大小是 blocks（1024 字节），数据是 kbytes，管道是 512 bytes，CPU 时间是 seconds。

**查看所有硬限制**

加 -H 后 -a 显示的是硬限制，可以和上一条的软限制对照。

```bash
ulimit -Ha
```

输出（节选，因系统而异）：

```
core file size          (blocks, -c) unlimited
data seg size           (kbytes, -d) unlimited
file size               (blocks, -f) unlimited
open files                      (-n) 1048576
stack size              (kbytes, -s) unlimited
cpu time               (seconds, -t) unlimited
max user processes              (-u) 7893
```

硬限制通常比软限制宽松，这里是节选，完整输出还包括其余资源。

**查看最大打开文件数**

只给选项不带数值就是查询，默认显示软限制。

```bash
ulimit -n
```

输出：

```
1024
```

表示当前每个进程最多能同时打开 1024 个文件描述符。

**分别查看软限制与硬限制**

用 -S 和 -H 配合 -n，能清楚看到软限制和硬限制各自的值。

```bash
ulimit -Sn
ulimit -Hn
```

输出：

```
1024
1048576
```

第一行是软限制 1024，第二行是硬限制 1048576，普通用户只能在两者之间调整软限制。

**查看文件大小限制（默认资源）**

不写任何资源选项时 ulimit 默认查询 -f，这两条命令等价。

```bash
ulimit
ulimit -f
```

输出：

```
unlimited
unlimited
```

说明当前对写入文件大小没有限制。

**禁止生成 core 文件**

把 -c 设为 0，程序崩溃时不再落盘 core，避免占用大量磁盘。

```bash
ulimit -c 0
ulimit -c
```

输出：

```
0
```

这是生产服务器上常见的设置，需要保留 core 供调试时再调大。

**允许生成无限制的 core 文件**

把 -c 设为 unlimited，便于事后用调试器分析崩溃现场。

```bash
ulimit -c unlimited
ulimit -c
```

输出：

```
unlimited
```

是否能真正写出 core，还要看 /proc/sys/kernel/core_pattern 等内核设置。

**限制单个文件的大小**

-f 以 1024 字节块为单位，100 就代表约 100 KB。

```bash
ulimit -f 100
ulimit -f
```

输出：

```
100
```

此后若某个程序试图写超过 100 KB 的单个文件，会收到 SIGXFSZ 信号而被终止，shell 通常提示"File size limit exceeded"。

**提高打开文件数限制**

把软限制调到 4096，用来支持更多并发连接。

```bash
ulimit -n 4096
ulimit -n
```

输出：

```
4096
```

软限制不能超过硬限制，若想设得更高，需要先由管理员提高硬限制。

**只设置软限制而不动硬限制**

用 -S 明确只改软限制，再用 -Hn 确认硬限制未受影响。

```bash
ulimit -Sn 2048
ulimit -Sn
ulimit -Hn
```

输出：

```
2048
1048576
```

第一行是修改后的软限制，第二行说明硬限制仍是原来的值。

**调整栈大小**

把栈限制设为 8192 KB，即 8 MB。

```bash
ulimit -s 8192
ulimit -s
```

输出：

```
8192
```

遇到深递归导致的栈溢出时，可以适当增大这个值。

**限制 CPU 时间**

-t 以秒为单位，设为 1 后占用 CPU 超过 1 秒的进程会被终止。

```bash
ulimit -t 1
bash -c 'while :; do :; done'
```

输出：

```
Killed
```

死循环进程因超出 CPU 时间限制被 SIGXCPU 终止，这里用 Killed 表示它被信号结束。

**查看虚拟内存与常驻内存限制**

用 -v 和 -m 分别查看虚拟内存与常驻内存集的当前值。

```bash
ulimit -v
ulimit -m
```

输出：

```
unlimited
unlimited
```

在 Linux 上通常更依赖 -v 来约束进程的内存占用，-m 的限制多数情况下不生效。

**查看单用户进程数与文件锁限制**

-u 是每用户进程数上限，-x 是文件锁数量上限，二者都是纯数量值。

```bash
ulimit -u
ulimit -x
```

输出：

```
7893
unlimited
```

第一行表示当前用户最多可创建 7893 个进程，第二行表示文件锁数量不受限。

**通过配置文件让限制持久生效**

命令行的设置只在当前 shell 及其子进程中有效，重新登录后失效。要长期限制，可在 /etc/security/limits.conf 中按用户配置，例如下面两行把普通用户的打开文件数软、硬限制分别设为 4096 和 8192。

```bash
cat >> /etc/security/limits.conf <<'EOF'
*    soft    nofile    4096
*    hard    nofile    8192
EOF
```

写入后没有屏幕输出。这里第一列 `*` 表示对所有用户生效，也可写成具体用户名；soft 与 hard 分别对应软限制和硬限制；nofile 是"打开文件数"的别名。该项需要系统启用 pam_limits.so，并且要重新登录才会生效。

**取消某项限制**

把限制值设为 unlimited 即可取消对应的约束，前提是硬限制允许。

```bash
ulimit -v unlimited
ulimit -v
```

输出：

```
unlimited
```

若当前硬限制不是 unlimited，普通用户无法把软限制提到硬限制之上，此时需要管理员介入。
