# nohup

## 功能

忽略挂断信号运行命令并把输出保存到文件

## 基本用法

```bash
nohup 命令 [参数...]
nohup 选项
```

nohup 的核心作用是让一条命令忽略挂断信号（SIGHUP），从而在你退出终端、关闭 SSH 连接之后依然继续运行。正常来说，终端关闭时内核会向相关进程发出 SIGHUP，进程收到后就被终止；被 nohup 包装过的进程会把这个信号忽略掉，所以会话断开不会打断它。它常用于在远程机器上启动耗时脚本、编译任务或者需要长时间运行的服务。

除了忽略信号，nohup 还会自动处理输入输出。如果标准输入来自终端，它会把输入改成不可读的来源，让进程读不到键盘输入，避免它在后台等待用户敲键而卡住。如果标准输出是终端，nohup 会把输出追加到当前目录的 nohup.out 文件；当前目录不可写时，就改写到 $HOME/nohup.out。如果标准错误也是终端，它会被重定向到标准输出的同一去处，因此错误信息同样落进 nohup.out，不会在终端上乱跑。注意这些重定向只在对应的流确实连着终端时才会发生；如果你已经用 > 把输出重定向到别的文件，nohup 就不会再改动它。

最常见的用法是在命令末尾加 &，把它丢到后台，这样终端立刻返回提示符，你可以继续做别的事甚至直接退出登录。典型形式是 nohup command > output.log 2>&1 &，其中 > 指定自己的日志文件，2>&1 把标准错误合并进去，& 负责后台运行。启动后终端会打印一个作业编号和进程号，可以用 jobs 查看后台作业，用 ps 或 pgrep 确认进程仍在，日志则随时用 tail -f 跟踪。

nohup 只忽略 SIGHUP 这一种信号，SIGTERM、SIGKILL 等其他信号照样能终止进程，所以 kill 仍然对它有效。另外，nohup 并不会把进程从当前 shell 的作业表里移除，也不会切断它与控制终端的联系；它只是让进程忽略一种信号，并顺手把输入输出安排好。这些差别决定了它和纯粹调整作业表、或者创建新会话的手段并不等价，具体选择要结合场景判断。

## 常用选项

- `--help`：显示帮助信息并退出。帮助中会说明忽略挂断信号、输入输出重定向规则，以及推荐的文件保存写法，忘记默认日志文件时可以直接查它。

- `--version`：输出版本信息并退出。返回的第一行包含程序名与版本号，后面是许可证和作者说明；不同发行版自带的版本可能不同，排查行为差异时先确认版本很有帮助。

nohup 只有上面这两个选项，而且都没有短选项形式；其余行为通过命令参数和 shell 的重定向语法控制，例如用 > 指定日志文件、用 & 放入后台。

## 常用用法示例

**让命令忽略挂断信号**

直接用 nohup 启动脚本，脚本的输出会被写进 nohup.out 而不是显示在终端上。

```bash
nohup ./long_task.sh
```

终端提示（因环境而异）：

```
nohup: ignoring input and appending output to 'nohup.out'
```

这行提示说明标准输入已被忽略、输出正在追加到 nohup.out。此时命令仍在前台运行，终端会一直等待；按 Ctrl+C 仍可终止它。

**配合 & 放到后台运行**

加上 & 后终端立即返回，可以同时做别的事情。

```bash
nohup ./long_task.sh &
```

输出（作业编号与进程号因环境而异）：

```
[1] 20480
nohup: ignoring input and appending output to 'nohup.out'
```

`[1]` 是 shell 分配的作业编号，20480 是进程号；后面的提示来自 nohup，说明输出去了 nohup.out。两行出现的先后顺序可能因终端而异。

**用 jobs 查看后台作业**

jobs 能列出当前 shell 里还没有结束的后台作业。

```bash
jobs
```

输出：

```
[1]+  Running                 nohup ./long_task.sh &
```

逐字段解释：`[1]` 是作业编号，末尾的 `+` 表示这是最近放到后台的作业；Running 是作业当前状态，不再是 Running 时可能显示 Stopped 或 Done；最后一列是启动时的完整命令行。注意 jobs 只认识当前 shell 启动的作业，换一个终端窗口就看不到它了。

**用 ps 确认进程仍在运行**

要跨终端、跨会话确认进程，用系统级工具更可靠；先用 pgrep 找到进程号，再用 ps 查看它的状态。

```bash
pgrep -af long_task
ps -p 20480 -o pid,stat,etime,cmd
```

输出（进程号与运行时长因环境而异）：

```
20480 /bin/bash ./long_task.sh
  PID STAT  ELAPSED CMD
20480 S       02:15 /bin/bash ./long_task.sh
```

第一行来自 pgrep：前面的数字是进程号，后面是完整命令行，`-a` 表示同时显示命令行。第二组来自 ps，逐字段解释：PID 是进程号；STAT 是状态，S 表示正在睡眠等待，说明进程活着；ELAPSED 是已经运行的时间；CMD 是对应的命令行。两者搜索的都是整个系统的进程表，不受当前 shell 的作业表限制。

**把输出保存到指定文件**

自己指定日志文件，便于分类管理和后续分析。

```bash
nohup ./backup.sh > backup.log 2>&1 &
```

输出（进程号因环境而异）：

```
[1] 20495
```

这里没有出现“appending output to 'nohup.out'”的提示，因为标准输出已经被 > 重定向到 backup.log，nohup 不再接管它。`2>&1` 把标准错误合并到同一文件；随后可以用 tail -f backup.log 实时跟踪进度。

**让标准错误和标准输出进入同一个文件**

显式演示 2>&1 的合并效果，错误信息不会漏掉。

```bash
nohup sh -c 'echo "普通输出"; echo "错误信息" >&2' > both.log 2>&1
cat both.log
```

输出：

```
普通输出
错误信息
```

第一行来自标准输出，第二行来自标准错误；因为 2>&1 把错误流指向了标准输出的同一目标，两条信息都落在 both.log 里。如果去掉 2>&1，错误信息就会留在终端上。

**观察默认的 nohup.out 文件**

当标准输出是终端且没有自己指定文件时，nohup 会自动创建 nohup.out。

```bash
nohup echo "hello nohup"
cat nohup.out
```

终端提示：

```
nohup: ignoring input and appending output to 'nohup.out'
```

cat 的输出：

```
hello nohup
```

注意 echo 的结果并没有直接显示在终端上，而是先进入 nohup.out。再次用 nohup 运行时，新内容会追加到这个文件末尾，不会覆盖旧内容。

**当前目录不可写时写入家目录**

nohup 会先尝试当前目录，失败后退回 $HOME/nohup.out。

```bash
cd /etc
nohup ./some_job.sh
```

终端提示（路径因用户而异）：

```
nohup: ignoring input and appending output to '/home/alice/nohup.out'
```

提示里的路径变成了家目录下的 nohup.out，说明当前目录没有写权限。如果家目录也不可写，nohup 会启动失败并报错。

**关闭 SSH 连接后任务继续运行**

这是 nohup 最典型的使用场景：远程启动任务后放心退出登录。

```bash
ssh user@server
nohup ./deploy.sh > deploy.log 2>&1 &
exit
# 重新登录后检查
pgrep -af deploy.sh
```

输出（进程号因环境而异）：

```
30812 /bin/bash ./deploy.sh
```

进程仍然存在，说明断开连接没有终止它。检查时也可以看 ps 输出：PPID 变成 1 表示原 shell 退出后由系统进程接管，TTY 列显示为 ? 表示已经没有控制终端。

**验证 nohup 只忽略 SIGHUP**

信号不被忽略的部分依然有效，用 kill 可以正常终止任务。

```bash
nohup sleep 300 > /dev/null 2>&1 &
pid=$!
kill $pid
ps -p $pid -o pid,cmd
```

输出：

```
  PID CMD
```

ps 只打印了表头、没有进程行，说明进程已经被 kill 发出的 SIGTERM 终止。nohup 只针对 SIGHUP，SIGTERM 和 SIGKILL 仍然能结束它；这正是停止一个 nohup 任务的正确方式。

**与 disown 的区别**

disown 是 shell 内建命令，作用是把自己从 shell 的作业表里摘掉。

```bash
sleep 300 > /dev/null 2>&1 &
disown %1
```

这条命令没有输出。disown 之后，shell 退出时不会再向该作业发送 SIGHUP，但进程本身并没有“忽略”这个信号——如果有人直接对它发送 SIGHUP，它仍会被终止；而且 disown 不会帮你重定向输出，必须自己写 > 和 < /dev/null。nohup 则是在进程层面忽略 SIGHUP，并自动安排输入输出，两者作用的层次不同。

**与 setsid 的区别**

setsid 让进程进入一个全新的会话，彻底脱离控制终端。

```bash
setsid ./long_task.sh > task.log 2>&1 < /dev/null &
```

这条命令没有标准输出。setsid 创建新的会话和进程组，进程不再拥有原来的控制终端，因此终端产生的 SIGHUP 根本不会发给它；nohup 只是让进程忽略 SIGHUP，进程与控制终端的联系仍然存在。若脚本会读标准输入，记得加上 < /dev/null，否则它可能在后台等待输入。

**查看帮助信息**

```bash
nohup --help
```

输出（因版本而异）：

```
Usage: nohup COMMAND [ARG]...
  or:  nohup OPTION
Run COMMAND, ignoring hangup signals.

      --help     display this help and exit
      --version  output version information and exit

If standard input is a terminal, redirect it from an unreadable file.
If standard output is a terminal, append output to 'nohup.out' if possible,
'$HOME/nohup.out' otherwise.
If standard error is a terminal, redirect it to standard output.
To save output to FILE, use 'nohup COMMAND > FILE'.
```

帮助里完整列出了输入、输出、错误三类流的处理规则，以及保存输出到文件的推荐写法。

**查看版本信息**

```bash
nohup --version
```

输出（因版本而异）：

```
nohup (GNU coreutils) 8.32
Copyright (C) 2020 Free Software Foundation, Inc.
License GPLv3+: GNU GPL version 3 or later <https://gnu.org/licenses/gpl.html>.
This is free software: you are free to change and redistribute it.
There is NO WARRANTY, to the extent permitted by law.

Written by Jim Meyering.
```

第一行给出程序名与版本号，末尾是作者信息；排查不同机器上的行为差异时，先确认版本很有帮助。
