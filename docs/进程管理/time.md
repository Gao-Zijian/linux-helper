# time

## 功能

测量命令执行所消耗的时间与系统资源

## 基本用法

```bash
time 命令 [参数...]
```

time 用来测量一条命令从头到尾跑了多久，以及这段时间都花在了什么地方。用法非常直接：把想测量的命令写在 time 后面，命令正常执行，等它结束后，time 会把统计信息打印到终端上。例如 time sleep 2 会让进程睡 2 秒，然后给出三行结果，告诉你实际过去了多久、其中有多少是 CPU 在计算、有多少是内核在处理。

这三行信息的区别很有价值：墙钟时间是从启动到结束真正流逝的时间，它包含等待 I/O、睡眠、被别的进程抢占等所有时间；用户态时间是进程自己在用户态做计算消耗的 CPU 时间；内核态时间是进程因为系统调用、文件读写等陷入内核所消耗的 CPU 时间。把它们放在一起看，就能判断一条命令到底是慢在 CPU 计算上，还是慢在等待磁盘、网络这类 I/O 上——如果墙钟时间远大于用户态加内核态之和，说明大部分时间都在等待。

time 常用于比较两种写法的快慢、排查脚本为什么耗时、确认某个操作是不是卡在等待上。要注意的是，统计信息默认写到标准错误而不是标准输出，所以当你把命令的输出用管道接走或重定向到文件时，时间信息通常仍会留在终端上，不会被一起写入文件；如果需要把它保存下来，得用相应选项显式指定输出文件或借助 shell 的重定向。另外 time 测量的是它后面那条命令本身，测量对象越纯粹，结果越有参考价值。

## 常用选项

在很多 shell（例如 bash）里，直接输入 time 调用的是 shell 自带的 time 关键字，它只输出固定的三行时间信息，能力有限；而系统里通常还有一个独立的 /usr/bin/time 程序，选项丰富得多，能自定义输出格式、把结果写入文件、给出内存与 I/O 等详细统计。由于 shell 关键字会被优先解析，想用功能完整版就必须写全路径 /usr/bin/time。下面列出的选项都属于这个外部命令；shell 关键字只支持 time -p 这类简单形式，并不认识 -v、-f、-o 等。

- `-f 格式`，`--format=格式`：用指定的格式字符串输出统计信息，是最灵活的方式。格式里普通文字原样打印，反斜杠转义 \t、\n、\\ 会被解释，百分号后跟一个字母表示一项数据。例如 `-f '%e 秒, 退出码 %x'` 只打印耗时和退出状态。它还可能覆盖环境变量 TIME 里设定的格式。

- `-p`，`--portability`：使用可移植的 POSIX 输出格式，即固定三行 real、user、sys，单位为秒。当脚本需要在不同系统间通用、只想要标准的时间信息时用它，输出形如 `real 2.00`、`user 0.00`、`sys 0.00`。shell 关键字也支持 time -p。

- `-o 文件`，`--output=文件`：把统计信息写入指定文件，而不是默认的终端（标准错误）。需要长期记录多次测量的结果时很有用；注意默认情况下它是覆盖写入，文件原有内容会被清掉。

- `-a`，`--append`：与 -o 配合使用，把统计信息追加到文件末尾而不是覆盖。做多组对比实验、想把每次结果都保留下来时，用 `-o log -a` 就能累积记录。

- `-v`，`--verbose`：输出非常详细的资源统计，包括用户态与内核态时间、CPU 占用率、墙钟时间、各类内存大小、缺页次数、上下文切换次数、文件系统 I/O、信号数、页大小和退出状态等。想深入了解命令的资源消耗、排查内存或 I/O 问题时用它。

- `-q`，`--quiet`：不报告程序的异常终止（被信号杀死）或非零退出状态。默认情形下，如果被计时命令异常结束，time 会附带一句警告；加上 -q 后这类提示被抑制，只保留统计数字。

- `--help`：显示命令的帮助信息并退出，列出各选项与默认格式串。

- `-V`，`--version`：显示版本号并退出。

- `--`：表示选项结束，其后的内容都作为要执行的命令及其参数，当命令名以减号开头时用得着。

-f 的格式占位符按类别整理如下。时间相关：`%e` 是以秒为单位的墙钟耗时（小数），`%E` 是同样的耗时但写成 [时:]分:秒，`%U` 是用户态 CPU 秒数，`%S` 是内核态 CPU 秒数，`%P` 是 CPU 占用百分比（约等于 (%U+%S)/%e）。内存相关：`%M` 是进程生命周期内的最大常驻集大小（单位 KB，最常用，代表物理内存峰值），`%t` 是平均常驻集，`%K` 是平均总内存（数据+栈+代码），`%D` 是平均私有数据区，`%p` 是平均私有栈，`%X` 是平均共享代码段，`%Z` 是系统页大小（字节）。页错误与切换：`%F` 是主要缺页次数（需要读磁盘），`%R` 是次要缺页次数（可从已有页恢复），`%W` 是换出次数，`%c` 是非自愿上下文切换次数（时间片到期被抢占），`%w` 是自愿上下文切换次数（主动让出 CPU，如等待 I/O）。I/O 与其他：`%I` 是文件系统输入次数，`%O` 是文件系统输出次数，`%r` 是接收的套接字消息数，`%s` 是发送的套接字消息数，`%k` 是进程收到的信号数，`%C` 是被计时命令名及其参数，`%x` 是命令的退出状态。写格式时用 `%%` 表示一个真正的百分号。

## 常用用法示例

**测量 sleep 的墙钟时间与 CPU 时间**

最经典的例子，用 shell 的 time 测量一次 2 秒的休眠，展示三条固定输出。

```bash
time sleep 2
```

输出（bash 的 time 关键字格式，数值因机器而异）：

```
real    0m2.002s
user    0m0.001s
sys     0m0.001s
```

逐行解释：

- `real    0m2.002s`：实际流逝的墙钟时间，约 2 秒，多出的 0.002 秒是进程调度等开销。它包含等待、睡眠和 I/O 的全部时间。
- `user    0m0.001s`：进程在用户态消耗的 CPU 时间，几乎为零。
- `sys     0m0.001s`：进程在内核态消耗的 CPU 时间，也几乎为零。

real 远大于 user 与 sys 之和，说明这 2 秒进程一直挂起休眠，没有真正占用 CPU。这正是区分"慢在等待"和"慢在计算"的关键信号。

**用 POSIX 格式输出**

time -p 给出传统三行格式，适合写进对格式有要求的脚本。

```bash
time -p sleep 1
```

输出：

```
real 1.00
user 0.00
sys 0.00
```

这里没有 `0m...s` 的时分秒包装，直接是秒数，便于程序解析。shell 关键字同样支持 time -p。

**调用外部 time 的 POSIX 格式**

写全路径可以明确使用外部程序，再用 -p 得到可移植输出。

```bash
/usr/bin/time -p sleep 1
```

输出：

```
real 1.00
user 0.00
sys 0.00
```

注意如果直接写 `time -p`，shell 会用自带关键字处理；写 `/usr/bin/time` 才是功能完整的外部命令。

**用 -f 自定义输出格式**

-f 可以只挑出你关心的字段，做成简洁的一行报告。

```bash
/usr/bin/time -f '耗时 %e 秒, 用户态 %U, 内核态 %S, 退出码 %x' sleep 1
```

输出：

```
耗时 1.00 秒, 用户态 0.00, 内核态 0.00, 退出码 0
```

`%e` 是墙钟秒数，`%U`、`%S` 是两种 CPU 时间，`%x` 是被计时命令的退出状态。想加内存峰值就再加 `%M`。

**输出详细的资源统计（逐字段解释）**

-v 一次性给出它能统计到的全部信息，适合深入排查。

```bash
/usr/bin/time -v sleep 1
```

输出（典型结果，具体数值因系统与命令而异）：

```
Command being timed: "sleep 1"
User time (seconds): 0.00
System time (seconds): 0.00
Percent of CPU this job got: 0%
Elapsed (wall clock) time (h:mm:ss or m:ss): 0:01.00
Average shared text size (kbytes): 0
Average unshared data size (kbytes): 0
Average stack size (kbytes): 0
Average total size (kbytes): 0
Maximum resident set size (kbytes): 0
Average resident set size (kbytes): 0
Major (requiring I/O) page faults: 0
Minor (reclaiming a frame) page faults: 108
Voluntary context switches: 1
Involuntary context switches: 2
Swaps: 0
File system inputs: 0
File system outputs: 0
Socket messages sent: 0
Socket messages received: 0
Signals delivered: 0
Page size (bytes): 4096
Exit status: 0
```

逐字段解释：

- `Command being timed`：被计时的命令行，即 `sleep 1`。
- `User time (seconds)`：用户态 CPU 秒数，`sleep` 几乎不计算所以是 0。
- `System time (seconds)`：内核态 CPU 秒数，同样接近 0。
- `Percent of CPU this job got`：进程占用 CPU 的百分比，约等于 (用户态+内核态)/墙钟时间，休眠进程自然接近 0%。
- `Elapsed (wall clock) time`：实际流逝的墙钟时间，写成 分:秒，这里是 1 秒。
- `Average shared text size`：平均共享代码段大小（KB）。
- `Average unshared data size`：平均私有数据段大小（KB）。
- `Average stack size`：平均栈大小（KB）。
- `Average total size`：平均总内存大小（KB）。
- `Maximum resident set size`：峰值常驻集大小（KB），即进程占用的物理内存最高峰，是判断内存消耗最重要的指标；这个字段对应格式占位符 `%M`。
- `Average resident set size`：平均常驻集大小（KB）。
- `Major (requiring I/O) page faults`：主要缺页次数，需要从磁盘读入页面，代价高；0 表示没有发生磁盘换页。
- `Minor (reclaiming a frame) page faults`：次要缺页次数，只需更新页表、数据仍在内存，开销小。
- `Voluntary context switches`：自愿上下文切换次数，进程主动让出 CPU（如等待 I/O）。
- `Involuntary context switches`：非自愿上下文切换次数，时间片到期被调度器抢占。
- `Swaps`：进程被换出到交换区的次数。
- `File system inputs` / `File system outputs`：文件系统输入、输出次数，反映磁盘 I/O 的频繁程度。
- `Socket messages sent` / `Socket messages received`：发送、接收的套接字消息数，反映网络活动。
- `Signals delivered`：进程运行期间收到的信号数量。
- `Page size (bytes)`：系统内存页的字节大小，是系统常量，常见值为 4096。
- `Exit status`：被计时命令的退出状态，0 表示正常结束。

**把统计结果写入文件**

-o 把结果存到文件，方便留存与回看，而不是混在终端输出里。

```bash
/usr/bin/time -o timing.log sleep 1
cat timing.log
```

输出：

```
0.00user 0.00system 0:01.00elapsed 0%CPU (0avgtext+0avgdata 0maxresident)k
0inputs+0outputs (0major+108minor)pagefaults 0swaps
```

这是外部 time 的默认格式串写入文件的结果。不指定 -o 时这些内容会打印到标准错误。

**追加记录而不覆盖**

配合 -a，多次测量的结果会依次累加到同一文件末尾。

```bash
/usr/bin/time -o timing.log -a sleep 1
/usr/bin/time -o timing.log -a sleep 2
```

文件里会先后出现两段统计（分别对应 1 秒和 2 秒）。若不加 -a，第二条会覆盖掉第一条。做一组对比实验时这个用法很实用。

**只关注内存峰值**

用 -f 配合 %M，可以在脚本里提取命令的内存占用峰值。

```bash
/usr/bin/time -f '最大常驻集: %M KB' ls
```

输出（数值因系统而异）：

```
最大常驻集: 1536 KB
```

`%M` 给出进程生命周期内占用的物理内存峰值，单位是 KB，常用来监控程序是否吃内存。

**测量管道命令**

外部 time 只能直接计时一条命令；要测量整条管道，用 sh -c 把管道包起来作为单个命令。

```bash
/usr/bin/time -f '%e 秒' sh -c 'cat /var/log/syslog | grep -c error'
```

输出：

```
0.03 秒
```

如果写成 `/usr/bin/time -f ... cat file | grep ...`，time 只会作用在 cat 上，管道后半段不计入。而 shell 关键字 `time cat file | grep ...` 默认测量的是整条管道。

**用 TIMEFORMAT 调整 shell time 的输出**

bash 允许用环境变量 TIMEFORMAT 自定义关键字 time 的格式，不必调用外部命令。

```bash
TIMEFORMAT='耗时 %3R 秒'; time sleep 1
```

输出：

```
耗时 1.001 秒
```

`%R` 表示墙钟秒数，`%3R` 指定保留 3 位小数。这是 shell 关键字特有的定制方式，和外部 time 的 -f 是两套不同的语法。

**比较两条命令的快慢**

把两条命令分别计时，就能量化它们的性能差异。

```bash
time sh -c 'for i in $(seq 1 1000); do echo $i; done'
time sh -c 'for i in $(seq 1 1000); do printf "%s\n" $i; done'
```

每条命令后面各跟一组 real/user/sys 输出。比较 real 行即可看出哪一种写法更快。测量时尽量保持环境一致、多跑几次取平均，结果才可靠。

**观察等待型与计算型命令的区别**

对比 sleep 与真正消耗 CPU 的命令，能直观看到 real 与 user+sys 的关系。

```bash
time sleep 2
time sh -c 'while :; do :; done' &
```

第一组输出中 real 约 2 秒而 user、sys 接近 0；第二条是个 CPU 密集循环（演示时记得用 kill 结束它），其 user 时间会随 real 一起增长。前者慢在等待，后者忙在计算。

**运行异常结束时抑制警告**

当被计时命令失败或被信号终止时，time 默认会附加警告；-q 可以关掉它。

```bash
/usr/bin/time -q -f '退出码 %x' sh -c 'exit 3'
```

输出：

```
退出码 3
```

不加 -q 时，对于非零退出或非正常终止还会多打印一句提示。在脚本里只要数字、不想要额外文字时用 -q 更干净。

**查看帮助与版本**

需要确认当前外部 time 的选项或版本时，用这两个参数快速查阅。

```bash
/usr/bin/time --help
/usr/bin/time --version
```

`--version` 输出类似（因系统而异）：

```
GNU time 1.9
```

注意 shell 关键字 time 本身没有 --help 这样的选项，这些属于 /usr/bin/time 程序。
