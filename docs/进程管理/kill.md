# kill

## 功能

向指定进程或进程组发送信号以控制其运行

## 基本用法

```bash
kill [-s 信号 | -信号 | --signal 信号] PID...
kill -l [信号]
kill -L
```

kill 名字里带"杀"，但它真正做的事情是发送信号，终止进程只是信号带来的一种效果。它把信号投递给列出的进程 ID，进程收到信号后如何反应，取决于信号种类以及进程自己有没有安排应对办法。默认不指定信号时发送的是 SIGTERM（编号 15），这是一条"请正常退出"的请求，进程可以捕获它，在退出前保存数据、关闭文件、释放资源，因此它比直接强杀温和得多。想用 kill 结束一个进程，通常先用 ps、pgrep 或 jobs 找到目标 PID，再把 PID 作为参数交给它，例如 kill 3268。发送信号需要权限，普通用户只能给自己的进程发信号，给别人的进程发信号会被拒绝，root 则不受这个限制。

信号的写法很灵活，可以写编号，也可以写名字，名字带不带 SIG 前缀都行，-9、-SIGKILL、-KILL 三种写法完全等价。更规范的方式是用 -s 或 --signal 后跟信号名或编号，这样即使目标参数里出现负数也不会产生歧义。除了按 PID 操作，kill 还能处理进程组和 shell 作业：在 PID 前面加负号表示整个进程组，例如 kill -TERM -1234 是给进程组 1234 里的所有进程发信号，这里必须先写信号再写负 PID，否则命令无法分辨这个负号到底代表信号还是进程组；在 shell 里用百分号加作业号，例如 kill %1，表示终止当前 shell 启动的第 1 号后台作业，这是作业控制里最常用的形式。

不同信号带来的效果差别很大，理解它们的区别才能用对。SIGHUP（1）传统上表示终端挂断，很多守护进程把它当作"重新读取配置文件"的指令；SIGINT（2）相当于在终端按 Ctrl+C；SIGQUIT（3）相当于 Ctrl+\，默认还会生成 core 文件；SIGCONT（18）让被停止的进程继续运行；SIGSTOP（19）强制暂停进程；SIGTSTP（20）是终端发出的暂停请求，相当于 Ctrl+Z。其中最需要记住的是 SIGTERM 可以被进程捕获、阻塞或忽略，所以有些程序收到后不会立刻退出，而 SIGKILL（9）由内核强制执行，不能捕获、不能阻塞、也不能忽略，是最后的强制手段，代价是进程来不及清理现场，可能造成数据丢失；SIGSTOP 同样不能捕获、阻塞或忽略，只能靠 SIGCONT 恢复。信号 0 是个特例，它不发送任何信号，只用来检查目标是否存在以及自己是否有权限给它发信号，常用于脚本里的预先判断。

kill 还提供查看信号的方法：kill -l 列出所有信号的编号与名称，kill -l 9 可以把编号翻译成名称或反过来，kill -L 则以表格形式输出更详细的信息。最后要注意，已经变成僵尸状态的进程对信号不再有反应，需要由它的父进程回收，这时用 SIGKILL 也解决不了问题。

## 常用选项

- `-l [信号]`（`--list [信号]`）：不带参数时列出所有可用信号的编号和名称，一行显示多个；带上参数时把信号名转换成编号，或把编号转换成信号名。例如 kill -l 9 输出 SIGKILL，kill -l KILL 输出 9。

- `-L`（`--table`）：以表格形式列出信号，每行包含编号、信号名、十六进制信号掩码和简短英文描述，比 -l 的信息更完整，便于查看每个信号的含义。

- `-s 信号`（`--signal 信号`）：显式指定要发送的信号，信号可以用名称或编号。当后面的目标需要写成负数（进程组）时，用这种写法最安全，因为信号和目标的位置一目了然，不会产生歧义。

- `-信号`、`-SIG`、`-信号编号`：把信号直接写成紧跟在 kill 后面的短横线形式，例如 -9、-KILL、-SIGKILL 三者等价。这是最简洁的写法，但要注意 -1 到 -64 这类纯数字既可能是信号编号，也可能是进程组，必要时改用 -s 明确区分。

- `-q 值`（`--queue 值`）：使用 sigqueue 而不是普通的 kill 系统调用来发送信号，并额外携带一个整数值。接收方如果为这个信号安装了带 SA_SIGINFO 标志的处理函数，就能通过 siginfo_t 结构的 si_value 字段读取这个值，适用于需要传递附加数据的场合。

- 不写任何信号选项时默认发送 SIGTERM（15），这是最常用也最安全的终止请求，给进程留下清理的机会。

## 常用用法示例

**列出全部信号的编号与名称**

kill -l 不带参数时输出系统支持的全部信号，每行按"编号) 名称"排列。

```bash
kill -l
```

输出：

```
 1) SIGHUP       2) SIGINT       3) SIGQUIT      4) SIGILL       5) SIGTRAP
 6) SIGABRT      7) SIGBUS       8) SIGFPE       9) SIGKILL     10) SIGUSR1
11) SIGSEGV     12) SIGUSR2     13) SIGPIPE     14) SIGALRM     15) SIGTERM
16) SIGSTKFLT   17) SIGCHLD     18) SIGCONT     19) SIGSTOP     20) SIGTSTP
21) SIGTTIN     22) SIGTTOU    23) SIGURG      24) SIGXCPU     25) SIGXFSZ
26) SIGVTALRM   27) SIGPROF     28) SIGWINCH    29) SIGIO       30) SIGPWR
31) SIGSYS      34) SIGRTMIN    35) SIGRTMIN+1  36) SIGRTMIN+2  37) SIGRTMIN+3
38) SIGRTMIN+4  39) SIGRTMIN+5  40) SIGRTMIN+6  41) SIGRTMIN+7  42) SIGRTMIN+8
43) SIGRTMIN+9  44) SIGRTMIN+10 45) SIGRTMIN+11 46) SIGRTMIN+12 47) SIGRTMIN+13
48) SIGRTMIN+14 49) SIGRTMIN+15 50) SIGRTMAX-14 51) SIGRTMAX-13 52) SIGRTMAX-12
53) SIGRTMAX-11 54) SIGRTMAX-10 55) SIGRTMAX-9  56) SIGRTMAX-8  57) SIGRTMAX-7
58) SIGRTMAX-6  59) SIGRTMAX-5  60) SIGRTMAX-4  61) SIGRTMAX-3  62) SIGRTMAX-2
63) SIGRTMAX-1  64) SIGRTMAX
```

第一行末尾是 SIGTRAP，最后一行末尾是 SIGRTMAX，编号从 1 排到 64。编号 32 和 33 被线程库内部占用，所以列表里直接跳过；34 到 64 属于实时信号，用 SIGRTMIN 和 SIGRTMAX 表示范围，具体编号在不同架构上可能略有差异。列表里最需要记住的几个信号是：SIGHUP（1）用于通知终端挂断，常被守护进程用来重载配置；SIGINT（2）对应 Ctrl+C 中断；SIGQUIT（3）对应 Ctrl+\ 并默认生成 core 文件；SIGKILL（9）强制终止，不可捕获、不可阻塞、不可忽略；SIGTERM（15）常规终止请求，可被捕获以完成清理，是 kill 的默认信号；SIGCONT（18）继续已停止的进程；SIGSTOP（19）强制停止，同样不可捕获、不可阻塞、不可忽略，只能用 SIGCONT 唤醒；SIGTSTP（20）终端暂停请求，对应 Ctrl+Z，可以被捕获或忽略。

**以表格形式查看信号**

kill -L 输出的表格比 -l 更详细，包含十六进制掩码和描述。

```bash
kill -L
```

输出（节选）：

```
 1 SIGHUP        0x00000001  Hangup
 2 SIGINT        0x00000002  Interrupt
 3 SIGQUIT       0x00000003  Quit
 9 SIGKILL       0x00000009  Killed
15 SIGTERM       0x0000000f  Terminated
18 SIGCONT       0x00000012  Continued
19 SIGSTOP       0x00000013  Stopped (signal)
20 SIGTSTP       0x00000014  Stopped
```

每行的四个字段依次是十进制编号、信号名、十六进制信号掩码和简短描述。例如 19 SIGSTOP 0x00000013 Stopped (signal) 表示编号 19 的 SIGSTOP 默认动作是停止进程，且无法被进程自己拦截；15 SIGTERM 的描述是 Terminated，它是默认的终止请求。

**在名称和编号之间转换信号**

给 kill -l 一个参数，就能把名字换成编号，或把编号换成名字。

```bash
kill -l 9
kill -l SIGTERM
```

输出：

```
SIGKILL
15
```

第一条把编号 9 翻译成 SIGKILL，第二条把 SIGTERM 翻译成编号 15，两个方向都支持，写参数时带不带 SIG 前缀都可以。

**发送默认信号让进程正常退出**

只写 PID 时，kill 发送 SIGTERM，给进程留下清理资源的机会。

```bash
ps -ef | grep vim
kill 3268
```

输出：

```
root      3268  2884  0 16:21 pts/1    00:00:00 vim install.log
```

先用 ps 找到 vim 的 PID 是 3268，再执行 kill 3268 发出终止请求。这条命令通常没有输出，进程是否退出取决于程序自身：多数程序收到 SIGTERM 后会正常结束，但如果它捕获并忽略了这个信号，就不会退出，这时才需要考虑更强的信号。

**用信号名强制终止进程**

指定 SIGKILL 可以强行结束那些不响应 SIGTERM 的进程。

```bash
kill -s KILL 3268
kill -SIGKILL 3268
```

输出：无。

这两条命令效果相同，SIGKILL 不能捕获、不能阻塞、也不能忽略，内核会直接回收进程。由于进程没有机会保存数据，它应当作为最后手段，而不是第一选择。

**用信号编号指定信号**

数字编号是最紧凑的信号写法。

```bash
kill -9 3268
```

输出：无。

-9 等价于 -KILL 和 -SIGKILL。要注意纯数字写法在遇到进程组时可能产生歧义，例如 kill 123 -9 既可以理解为给进程 123 发信号 9，也可以理解为给进程 123 和进程组 9 发默认信号，所以涉及负参数时更推荐用 -s 明确写出信号。

**一次给多个进程发送信号**

kill 接受多个 PID，信号会逐个投递给它们。

```bash
kill 1201 1202 1203
```

输出：无。

三个进程都会收到默认的 SIGTERM。批量操作前最好先用 ps -p 或 pgrep 核对这些 PID，避免把号填错误伤其他进程。

**向整个进程组发送信号**

在 PID 前加负号表示进程组，适合一次停掉由同一个父进程派生的一整组进程。

```bash
ps -o pid,pgid,cmd -p 1200,1201,1202
kill -TERM -1200
```

输出：

```
  PID  PGID CMD
 1200  1200 nginx: master process /usr/sbin/nginx
 1201  1200 nginx: worker process
 1202  1200 nginx: worker process
```

输出里 PGID 一列显示三个进程同属进程组 1200，kill -TERM -1200 会把 SIGTERM 发给这个组里的所有进程。这里必须先写信号再写负数，否则负号会被误解为信号编号；进程组号可以用 ps 的 PGID 列查询。

**按作业号终止当前 shell 的后台任务**

在交互式 shell 里，用百分号加作业号比记 PID 更方便。

```bash
jobs -l
kill %1
```

输出：

```
[1]+  3268 Stopped                 vim install.log
```

jobs -l 的输出中，[1]+ 表示 1 号作业且它是当前作业，3268 是作业主进程的 PID，Stopped 是状态，最后是命令行。kill %1 给这个作业发默认信号，从而终止它；作业号只在当前 shell 会话内有效，换一个终端就要重新查询。

**向所有有权限的进程发送信号**

PID 写成 -1 是一个特殊值，表示除 kill 自身和 init 进程之外的所有进程。

```bash
kill -HUP -1
```

输出：无。

这条命令会让当前用户有权限操作的所有进程都收到 SIGHUP，常被用来批量通知守护进程重载配置，但影响范围极大，必须确认意图后再执行，root 用户尤其要谨慎。

**用信号 0 检查进程是否存在**

信号 0 不真正发送信号，只做存在性和权限检查。

```bash
kill -0 1234
echo $?
```

输出：

```
0
```

echo $? 显示上一条 kill 的退出码：0 表示进程存在且自己有权限给它发信号；非 0 表示进程不存在，或者存在但无权操作。这个技巧常用于脚本在发信号前先做判断，避免误报错误。

**通知守护进程重新读取配置**

很多守护进程把 SIGHUP 当作重载配置的信号，不必重启服务。

```bash
kill -HUP 1200
```

输出：无。

PID 1200 是 nginx 的主进程，收到 SIGHUP 后会重新读取配置文件并平滑生效，正在处理的连接一般不中断。具体是否支持这种用法取决于程序自身，使用前应查阅对应服务的文档。

**向进程发送中断信号**

SIGINT 的效果等同于在终端上按 Ctrl+C。

```bash
kill -INT 3268
```

输出：无。

进程收到 SIGINT 后通常会终止，但程序可以捕获它并决定如何处理，因此它比 SIGKILL 温和。对于前台进程，直接按 Ctrl+C 往往更方便；kill -INT 的优势是可以精确指定目标。

**暂停并恢复进程**

SIGSTOP 强制暂停进程，SIGCONT 让它继续运行，两者常配合使用。

```bash
kill -STOP 3268
ps -o pid,stat,cmd -p 3268
kill -CONT 3268
```

输出：

```
  PID STAT CMD
 3268 T    vim install.log
```

ps 的 STAT 列出现 T，表示进程已被停止。执行 kill -CONT 后进程恢复运行，STAT 会变回 S 或 R。SIGSTOP 不能捕获、不能阻塞、也不能忽略，而 SIGTSTP 是可以被程序处理的终端暂停信号，两者不要混用。

**发送终端暂停信号**

SIGTSTP 对应在终端按 Ctrl+Z，用于把任务挂起放入后台。

```bash
kill -TSTP 3268
jobs -l
```

输出：

```
[1]+  3268 Stopped                 vim install.log
```

进程进入停止状态后，可以用 fg 把它放回前台，或用 bg 让它在后台继续运行。与 SIGSTOP 不同，SIGTSTP 可以被进程捕获或忽略，某些程序会借此实现自己的挂起逻辑。

**与 pgrep 配合批量处理**

先用 pgrep 拿到 PID 列表，再交给 kill，适合按名字或命令行筛选目标。

```bash
pgrep -f 'python3 worker.py'
kill $(pgrep -f 'python3 worker.py')
```

输出：

```
2345
2346
```

pgrep 输出两个匹配进程的 PID，命令替换把它们展开成 kill 的两个参数。执行前建议先单独运行 pgrep 确认匹配结果，因为一旦筛选条件过宽，kill 会把信号发给所有匹配进程。
