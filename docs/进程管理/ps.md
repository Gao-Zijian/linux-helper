# ps

## 功能

报告当前系统的进程快照

## 基本用法

```bash
ps [选项]
```

ps 用来给系统里的进程拍一张快照。它读取内核中当前进程的信息，按你指定的格式列出来。默认直接敲 ps，只显示当前终端下、属于当前用户的少量进程，通常只有四列：PID、TTY、TIME 和 CMD。

要想看到机器上几乎所有进程，通常会加上 aux 或 -ef 这样的选项组合。aux 是 BSD 风格，输出中包含 CPU、内存占用和进程状态，并且能列出没有关联终端的进程；-ef 是 Unix 风格，输出更强调父子关系，能看到 UID、PID、PPID 和完整的启动命令。两者覆盖面接近，只是字段和风格不同，日常排障时挑一个顺手即可。

ps 的另一个常见用途是和其他命令配合。因为输出是纯文本，可以很方便地用 grep 过滤出某个名字的进程，用 head、tail 取占用资源最高的前几名，或者用 awk 提取某一列。配合 -o 还能只挑出自己关心的字段，例如只打印 PID 和命令名，方便脚本读取。

有几个细节值得留意。一是 ps 显示的是调用那一刻的静态状态，不会自动持续刷新；想观察进程随时间的变化，需要反复执行它。二是要区分 u 和 -u：不带横线的 u 表示输出用户导向的详细格式，带横线的 -u 表示按有效用户筛选进程，两者含义完全不同。三是 --sort 前可以加 + 或 - 来控制升序降序，负号表示降序，也就是从大到小。

## 常用选项

- `a`：解除 BSD 风格只显示当前用户进程的限制。单独使用时会显示其他用户的进程，和 x 合用时可以列出系统上几乎所有进程。

- `x`：解除 BSD 风格必须关联终端的限制。它是 aux 里的那个 x，加上后能显示没有控制终端的后台进程和守护进程；若只想要自己终端下的进程就不要加。

- `u`：以用户导向格式输出，会多出 USER、%CPU、%MEM、VSZ、RSS、STAT、START 等列。它是 aux 里的那个 u，注意与按用户筛选的 -u 不是一回事。

- `-e`：选择所有进程，等同于 -A。它只管筛选范围，不改变输出列，所以常和 -f 或 -o 搭配使用。

- `-A`：选择所有进程，等同于 -e。两种写法完全等价，选一个顺手的即可。

- `-a`：选择除会话首进程和未关联终端进程之外的所有进程。它比 -e 范围略小，是 POSIX 风格里常用的"看得广但不全"选项。

- `-d`：选择除会话首进程之外的所有进程。与 -a 的差别在于是否包含未关联终端的进程。

- `-f`：完整格式输出，会显示 UID、PID、PPID、C、STIME、TTY、TIME、CMD，并给出命令的完整参数。它是 -ef 里的那个 f。

- `-F`：超完整格式，隐含 -f，并额外显示 SZ、RSS、PSR 等更多列。需要更详细的内存和处理器绑定信息时用。

- `-l`：长格式输出，常与 -y 合用，会显示 F、S、UID、PID、PPID、C、PRI、NI、ADDR、SZ、WCHAN、TTY、TIME、CMD 等字段。

- `l`：BSD 风格的长格式，和 -l 的列集合略有不同。

- `-o 格式`：自定义输出列，是控制输出最常用的选项。多个列用逗号分隔，例如 -o pid,ppid,cmd；列名后面可以跟 = 重命名表头，跟 : 指定列宽。

- `o 格式`：BSD 风格的自定义格式，作用等同于 -o 和 --format。

- `--format 格式`：GNU 长选项形式的自定义格式，等同于 -o。

- `-p PID列表`：按进程 ID 筛选，列表可以是逗号分隔，也可以多次指定。例如 -p 1,2048 只看这两个进程。

- `p PID列表`：BSD 风格按 PID 筛选，等同于 -p 和 --pid。

- `--pid PID列表`：长选项形式按 PID 筛选。

- `--ppid PID列表`：按父进程 ID 筛选，也就是列出这些 PID 的所有子进程。排查某个服务派生了哪些子进程时很有用。

- `-C 命令名列表`：按可执行文件名筛选，匹配的是命令名本身而不是完整命令行。例如 -C nginx 只看名字为 nginx 的进程。

- `-u 用户列表`：按有效用户 ID 或用户名筛选，是 -ef 之外最常用来缩小范围的选项。

- `U 用户列表`：BSD 风格按有效用户筛选，等同于 -u 和 --user。

- `--user 用户列表`：长选项按有效用户筛选。

- `-U 用户列表`：按真实用户 ID 或用户名筛选。当进程的真实用户和有效用户不同（例如设置了 setuid）时，它和 -u 的结果会不一样。

- `--User 用户列表`：长选项按真实用户筛选，等同于 -U。

- `-t 终端列表`：按终端筛选，可写完整路径 /dev/ttyS1 或简写 ttyS1、S1；单独一个 - 表示无终端的进程。

- `t 终端列表`：BSD 风格按终端筛选，等同于 -t 和 --tty。

- `-g 会话或组列表`：按会话 ID 或有效组名筛选；当列表全是数字时按会话 ID 解释。

- `-G 组列表`：按真实组 ID 或组名筛选。

- `--group 组列表`：按有效组 ID 或组名筛选。

- `--Group 组列表`：按真实组 ID 或组名筛选，等同于 -G。

- `-s 会话列表`：按会话 ID 筛选。

- `--sid 会话列表`：长选项按会话 ID 筛选。

- `-q PID列表`：快速模式按 PID 筛选，只读取指定 PID 的信息，不做额外筛选和排序，速度更快。

- `-H`：以层级方式显示进程，效果类似进程树。

- `f`：ASCII 字符画出进程层级，也就是森林视图，能直观看到父子关系。它是 auxf 里的那个 f。

- `--forest`：GNU 长选项形式的森林视图，等同于 f。

- `-L`：显示线程，会多出 LWP 和 NLWP 列，默认线程是混在进程里不单独列出的。

- `-T`：显示线程，可能带 SPID 列，是另一种查看线程的写法。

- `H`：BSD 风格把线程当进程显示。注意它与选项 -H 不是一回事。

- `m`：在进程后面列出它的线程；-m 是对应的短选项形式。

- `c`：把命令行显示换成真实的可执行文件名，来自 comm 字段而不是完整的 argv。

- `-c`：为 -l 显示不同的调度信息，等同于 -O cls,pri。

- `e`：在命令后面显示环境变量，常和 -f 或 -o 搭配查看进程启动时的环境。

- `--sort 排序键`：指定排序字段，等同于 k。字段名前面加 - 表示降序、加 + 表示升序，例如 --sort=-%cpu 按 CPU 占用从高到低排。

- `k 排序键`：BSD 风格的排序写法，语法是 [+|-]键名，可逗号分隔多个键，等同于 --sort。

- `--no-headers`：完全不打印表头行。写脚本解析输出时常用，别名是 --no-heading。

- `h`：不显示表头。由于历史差异，更推荐用 --no-headers 明确关闭表头。

- `--headers`：每一页都重复打印表头行，长输出分页查看时更清晰。

- `-w`：宽输出，使用两次表示不限制宽度，适合查看很长的命令行。

- `w`：BSD 风格的宽输出，用法与 -w 相同。

- `--width 列数`：设置输出宽度，--cols、--columns 是同义写法。

- `--lines 行数`：设置输出高度，--rows 是同义写法。

- `--delimiter 字符`：用单个字符替代默认的空格作为列分隔符，方便后续按字符切分。

- `-D 格式`：设置 lstart 字段的日期显示格式，由 strftime 规则解析；--date-format 是同义长选项。

- `-M`：增加安全相关列，等同于 Z，主要用于 SELinux 环境。

- `Z`：BSD 风格增加安全上下文列，等同于 -M。

- `--context`：显示安全上下文格式，等同于 -o pid,context,cmd。

- `S`：把已死亡子进程的部分信息（如 CPU 时间）汇总到父进程显示。

- `--cumulative`：包含已死亡子进程的数据并与父进程累加。

- `-y`：不显示 flags 字段，在 -l 中用 rss 替代 addr，只能与 -l 合用。

- `n`：以数字形式输出 WCHAN 和 USER，避免名称解析。

- `-N`：排除满足指定条件的进程，等同于 --deselect，用于反向选择。

- `--deselect`：反向选择，列出所有不满足条件的进程。

- `V`：打印 procps 版本；BSD 风格写法。

- `-V`：打印 procps 版本。

- `--version`：长选项形式打印版本信息。

- `L`：列出所有可用的输出格式关键字，想自定义列又忘了字段名时可以先查这个。

- `--info`：打印调试信息。

- `--help`：打印帮助信息。后面可跟 simple、list、output、threads、misc、all（可缩写为首字母）来选择不同章节。

## 常用用法示例

**列出几乎所有进程的详细信息**

ps aux 是日常最常用的命令之一，a 表示显示其他用户的进程，u 表示用户导向的详细格式，x 表示包含无终端的进程。

```bash
ps aux
```

输出（因系统而异）：

```
USER       PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
root         1  0.0  0.1 168932 11476 ?        Ss   Nov18   0:07 /sbin/init splash
root         2  0.0  0.0      0     0 ?        S    Nov18   0:00 [kthreadd]
root         3  0.0  0.0      0     0 ?        I<   Nov18   0:00 [rcu_gp]
mysql     1024  0.3  4.2 1823456 342188 ?      Ssl  Nov18   2:31 /usr/sbin/mysqld
www-data  1180  0.1  1.1 265432  89640 ?       S    Nov18   0:45 nginx: worker process
root      2048  0.0  0.2 178900 16204 ?        Ss   Nov18   0:03 /usr/sbin/sshd -D
root      3012  1.2  0.5 245678 41234 pts/0    Ss   10:23   0:12 -bash
root      3105  0.0  0.0 112828   948 pts/0    R+   10:35   0:00 ps aux
```

各字段含义如下，这是读 ps 输出的基础：

- USER：进程的所属用户，决定这个进程以谁的身份运行。
- PID：进程 ID，是系统里唯一标识这个进程的数字，发信号、查子进程都要用它。
- %CPU：进程占用的 CPU 时间百分比，反映它消耗处理器的比例。
- %MEM：进程占用的物理内存百分比，等于 RSS 除以系统总内存。
- VSZ：虚拟内存大小，单位是 KiB，表示进程占用的虚拟地址空间总量，包括映射的文件、共享库和尚未真正使用的部分。
- RSS：常驻内存大小，单位是 KiB，表示当前真正驻留在物理内存中的部分，是进程实际占用的 RAM。
- TTY：进程关联的终端，pts/0 表示伪终端，问号 ? 表示没有关联终端，通常是后台服务或内核线程。
- STAT：进程状态字符，例如 Ss、Ssl、R+、I<，由基础状态和附加标记组合而成，详细读法见后面的专门说明。
- START：进程启动的时刻，如果进程是今天启动的显示为时:分，否则显示为日期如 Nov18。
- TIME：进程启动以来累计占用 CPU 的时间，格式是分:秒，注意它和 START 完全不同。
- COMMAND：启动进程时执行的命令及其参数，内核线程的命令名会用方括号括起来。

**START 与 TIME 的区别**

用 -o 同时打印 start 和 time 两列，可以直观对比这两个时间字段。

```bash
ps -o pid,start,time,cmd -p 3012
```

输出：

```
  PID START     TIME CMD
 3012 10:23   00:00:12 -bash
```

这两个字段都是时间，但含义完全不同，很容易看错。START 是墙上时钟时间，回答的是"这个进程几点被启动"，比如 10:23 或 Nov18；TIME 是 CPU 累计时间，回答的是"这个进程从启动到现在一共占用了处理器多久"，比如 0:12 表示累计用了 12 秒 CPU 时间。一个从早跑到晚但大部分时间在睡眠等待的守护进程，START 可能显示几天前，而 TIME 可能只有几秒。反过来，一个刚启动的密集计算进程，START 是刚刚，TIME 却可能已经涨到几十秒。看进程是否卡住、是否空转，TIME 的增长速度比 START 有用得多。

**VSZ 与 RSS 的区别**

把 vsz、rss 和 %mem 三列放在一起看，最能说明虚拟内存与实际占用的差别。

```bash
ps -o pid,vsz,rss,%mem,cmd -p 1024
```

输出：

```
  PID   VSZ   RSS %MEM CMD
 1024 1823456 342188  4.2 /usr/sbin/mysqld
```

VSZ 是虚拟地址空间大小，它统计的是进程"声称"要用到的地址范围，包括已映射但还没真正写入的内存、共享库映射、mmap 的文件，甚至包括已经换出到交换分区的部分。RSS 是常驻集大小，只统计当前真正放在物理内存里的页，不包括已被换出的部分和从未使用的预留空间。所以 VSZ 通常远大于 RSS，一个进程 VSZ 很大并不代表它真占了那么多内存，判断实际内存压力主要看 RSS 和 %MEM。反过来，当系统内存紧张发生交换后，RSS 会下降而 VSZ 基本不变，两者差距会进一步拉大。

**用完整格式查看进程**

ps -ef 是 System V 风格里最常用的组合，-e 选择所有进程，-f 输出完整格式。

```bash
ps -ef
```

输出（因系统而异）：

```
UID        PID  PPID  C STIME TTY          TIME CMD
root         1     0  0 Nov18 ?        00:00:07 /sbin/init splash
root         2     0  0 Nov18 ?        00:00:00 [kthreadd]
mysql     1024     1  0 Nov18 ?        00:02:31 /usr/sbin/mysqld
www-data  1180     1  0 Nov18 ?        00:00:45 nginx: worker process
root      2048     1  0 Nov18 ?        00:00:03 /usr/sbin/sshd -D
root      3012  2048  0 10:23 pts/0    00:00:12 -bash
root      3105  3012  0 10:35 pts/0    00:00:00 ps -ef
```

各字段含义如下：

- UID：进程所属用户的 ID，这里显示用户名而不是数字。
- PID：进程 ID。
- PPID：父进程 ID，是创建这个进程的进程的 PID，通过它可以还原进程的父子关系。例如上面 nginx 和 mysqld 的 PPID 是 1，说明它们被 init 接管。
- C：进程的 CPU 使用率，是较老的字段，现代系统更常看 %CPU。
- STIME：进程启动时间，等同于 aux 输出里的 START。
- TTY：关联的终端。
- TIME：累计占用 CPU 的时间，格式是 时:分:秒，比 aux 里的分:秒更精确。
- CMD：完整的命令行，包含程序名及其参数。

**STAT 状态字符逐字解读**

先取几行真实的 STAT 列，再逐个拆解这些组合字符。

```bash
ps -eo pid,stat,cmd | head -8
```

输出：

```
  PID STAT CMD
    1 Ss   /sbin/init splash
    2 S    [kthreadd]
    3 I<   [rcu_gp]
 1024 Ssl  /usr/sbin/mysqld
 1180 S    nginx: worker process
 3012 Ss   -bash
 3105 R+   ps -eo pid,stat,cmd
 3200 Z    [python] <defunct>
```

STAT 列由一个基础状态字符和若干附加字符组成，读的时候先读第一个字母，再读后面的修饰标记。基础状态共有这些：R 表示正在运行或可运行，也就是在运行队列里等待或正在被处理器执行；S 表示可中断睡眠，进程在等某个事件（比如等用户输入、等网络数据），可以被信号唤醒；D 表示不可中断睡眠，通常是在等磁盘或网络 I/O，这个状态下连信号也不响应，所以有时 kill 杀不掉处于 D 状态的进程；T 表示被作业控制信号停止，比如按了 Ctrl+Z 或收到 SIGSTOP；t 表示被调试器在跟踪过程中停止，例如gdb断点命中；Z 表示僵尸进程，进程已经退出但父进程还没回收它；I 表示空闲内核线程，这类线程不参与负载统计；X 表示死亡状态，通常只是内核里的瞬间状态，几乎不会在输出里看到；W 表示分页，从 Linux 2.6 起已失效，基本不会遇到。

附加字符跟在基础状态后面，用来补充进程属性：< 表示高优先级，对其他用户不礼让；N 表示低优先级，也就是 nice 值较高、对其他用户礼让；L 表示有页面被锁定在内存中，常见于实时任务；s 是小写字母，表示这个进程是会话首进程；l 是小写字母 L，表示进程是多线程的，比如使用了 NPTL 线程库；+ 表示进程位于前台进程组。

把组合起来看就很好懂：Ss 是可中断睡眠的会话首进程，通常是各种守护进程；Ssl 是多线程的会话首进程，比如数据库服务；R+ 是正在前台运行的可运行进程，比如你刚敲下的 ps 命令；I< 是高优先级的空闲内核线程；Z 是已经退出的僵尸。

**僵尸进程的成因与处理**

僵尸进程是 STAT 显示为 Z 的进程。它的成因是：子进程调用 exit 退出后，内核会释放它的内存、关闭文件描述符，但会在进程表里保留一个表项，用来存放退出状态码，等待父进程调用 wait 或 waitpid 来回收。如果父进程一直没有调用 wait，或者父进程自己卡住、陷入了死循环，这个表项就会一直留着，于是你看到一个"死掉却没消失"的 Z 进程。僵尸进程不再占用内存和 CPU，但它占着一个 PID，如果大量堆积，可能耗尽系统的 PID 资源。

处理僵尸进程要注意：它对 kill 信号没有反应，因为它本来就已经死了，直接 kill 这个 PID 是无效的。真正的办法是处理它的父进程——如果父进程还活着，可以尝试通知它去回收子进程（例如向它发送 SIGCHLD），或者排查并修复程序里缺失的 wait 逻辑；如果父进程已经异常或无法恢复，终止父进程后，这些僵尸会被 init 进程接管并自动回收。所以排查时先用 ps -o pid,ppid,stat,cmd 找到僵尸的 PPID，再决定如何处理父进程。

```bash
ps -eo pid,ppid,stat,cmd | awk '$3 ~ /Z/ {print}'
```

**查看指定终端下的进程**

```bash
ps -t tty1
```

输出：

```
  PID TTY          TIME CMD
  880 tty1     00:00:03 login
  912 tty1     00:00:01 bash
```

**查看当前用户的进程**

```bash
ps -u root
```

输出：

```
  PID TTY          TIME CMD
    1 ?        00:00:07 init
 2048 ?        00:00:03 sshd
 3012 pts/0    00:00:12 bash
```

**查看指定用户拥有的进程**

```bash
ps -U mysql
```

输出：

```
  PID TTY          TIME CMD
 1024 ?        00:02:31 mysqld
```

上面两条用户筛选命令 -u 和 -U 的区别在于：前者按有效用户匹配，后者按真实用户匹配。当进程设置了 setuid 导致真实用户和有效用户不一致时，结果才会不同。

**按进程 ID 精确查看**

```bash
ps -p 1,2048 -o pid,ppid,stat,comm
```

输出：

```
  PID  PPID STAT COMMAND
    1     0 Ss   init
 2048     1 Ss   sshd
```

**按命令名查找进程**

-C 匹配的是可执行文件名，不是完整命令行，适合查找某个服务的所有实例。

```bash
ps -C nginx -o pid,ppid,stat,cmd
```

输出：

```
  PID  PPID STAT CMD
 1180     1 S    nginx: worker process
 1181     1 S    nginx: worker process
```

**用管道过滤出目标进程**

ps 的输出是纯文本，配合 grep 可以按名字或参数过滤。注意 grep 本身也会出现在结果里，所以常见写法是再过滤掉 grep 那一行。

```bash
ps -ef | grep sshd | grep -v grep
```

输出：

```
root      2048     1  0 Nov18 ?        00:00:03 /usr/sbin/sshd -D
root      3200  2048  0 10:40 pts/0    00:00:00 sshd: root@pts/0
```

**查看占用 CPU 最高的进程**

把所有进程按 %CPU 降序排列，再取前几行，就能快速定位吃满处理器的程序。

```bash
ps aux --sort=-%cpu | head -5
```

输出：

```
USER       PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
root      4200 95.2  0.8 312456 68234 ?        R    Nov18 142:33 /usr/bin/python3 train.py
mysql     1024  0.3  4.2 1823456 342188 ?      Ssl  Nov18   2:31 /usr/sbin/mysqld
root      3012  0.1  0.5 245678 41234 pts/0    Ss   10:23   0:12 -bash
root         1  0.0  0.1 168932 11476 ?        Ss   Nov18   0:07 /sbin/init splash
root         2  0.0  0.0      0     0 ?        S    Nov18   0:00 [kthreadd]
```

**查看占用内存最高的进程**

```bash
ps -eo pid,comm,%mem,rss --sort=-%mem | head -5
```

输出：

```
  PID COMMAND     %MEM   RSS
 1024 mysqld       4.2 342188
 1180 nginx        1.1  89640
 3012 bash         0.5  41234
    1 init         0.1  11476
 2048 sshd         0.2  16204
```

**自定义输出字段**

只打印需要的列，输出更干净，也便于脚本解析。

```bash
ps -eo pid,ppid,user,stat,etime,cmd | head -5
```

输出：

```
  PID  PPID USER     STAT     ELAPSED CMD
    1     0 root     Ss        03:12:45 /sbin/init splash
    2     0 root     S         03:12:45 [kthreadd]
 1024     1 mysql    Ssl       03:10:02 /usr/sbin/mysqld
 2048     1 root     Ss        03:08:31 /usr/sbin/sshd -D
 3012  2048 root     Ss        00:18:22 -bash
```

其中 etime 表示进程已经运行的总时长，格式是 时:分:秒，注意它和 TIME 的含义不同，etime 是墙上时间，TIME 是 CPU 时间。

**查看进程的父子关系（森林视图）**

f 会用 ASCII 线条把父子关系画出来，缩进表示层级，排查某个服务派生了哪些子进程时很直观。

```bash
ps -ef --forest
```

输出：

```
UID        PID  PPID  C STIME TTY          TIME CMD
root         1     0  0 Nov18 ?        00:00:07 /sbin/init splash
root      2048     1  0 Nov18 ?        00:00:03 /usr/sbin/sshd -D
root      3012  2048  0 10:23 pts/0    00:00:12  \_ -bash
root      3105  3012  0 10:35 pts/0    00:00:00      \_ ps -ef --forest
mysql     1024     1  0 Nov18 ?        00:02:31 /usr/sbin/mysqld
```

从缩进可以看出 sshd 是 init 的子进程，bash 是 sshd 的子进程，而当前的 ps 命令又是 bash 的子进程。--forest 与 f 效果相同，-H 也能显示层级但不用 ASCII 线条。

**查看进程里的线程**

-L 会把线程单独列出，LWP 是线程 ID，NLWP 是该进程的线程总数。

```bash
ps -L -p 1024 -o pid,lwp,nlwp,stat,comm | head -6
```

输出：

```
  PID  LWP NLWP STAT COMMAND
 1024 1024    8 Ss   mysqld
 1024 1025    8 Ss   mysqld
 1024 1026    8 Ss   mysqld
 1024 1027    8 Ss   mysqld
 1024 1028    8 Ss   mysqld
 1024 1029    8 Ss   mysqld
```

**无表头输出，便于脚本处理**

--no-headers 去掉表头，配合 awk 可以只取 PID 列，常用于写监控脚本或批量杀进程的场景。

```bash
ps -eo pid,comm --no-headers | awk '$2 == "nginx" {print $1}'
```

输出：

```
1180
1181
```

**用自定义分隔符输出**

--delimiter 用一个字符替代默认的空格分隔列，后续按这个字符切分就不会被命令行里的空格干扰。

```bash
ps -eo pid,comm --delimiter=, | head -3
```

输出：

```
PID,COMMAND
1,systemd
2,kthreadd
```

**查看进程的完整命令行与环境变量**

-e 在命令后显示进程启动时的环境变量，排查配置错误时很有用。

```bash
ps -e -f -p 1024 | head -1
```

输出：

```
UID        PID  PPID  C STIME TTY          TIME CMD
mysql     1024     1  0 Nov18 ?        00:02:31 /usr/sbin/mysqld --user=mysql --datadir=/var/lib/mysql
```

**查看进程所属的安全上下文**

在启用 SELinux 的系统上，可以用 --context 查看进程的安全标签。

```bash
ps -e --context | head -3
```

输出：

```
  PID CONTEXT                         CMD
    1 system_u:system_r:init_t:s0     /sbin/init splash
    2 system_u:system_r:kernel_t:s0   [kthreadd]
    3 system_u:system_r:kernel_t:s0   [rcu_gp]
```

**查看所有可用输出字段**

忘了字段名时可以用 L 列出全部关键字，再从里面挑需要的配合 -o 使用。

```bash
ps L | grep -E 'pid|ppid|stat|etime'
```

输出（节选）：

```
pid           PID      process ID
ppid          PPID     parent process ID
stat          STAT     multi-character process state
etime         ELAPSED  elapsed time since the process was started
```

**统计进程数量**

把表头去掉再数行数，就能知道当前一共有多少个进程，--no-headers 让计数更准确。

```bash
ps -e --no-headers | wc -l
```

输出：

```
213
```

注意这个数字会包含当前执行 ps 命令自身产生的进程，数量极大概率与实际值有一两个的出入。
