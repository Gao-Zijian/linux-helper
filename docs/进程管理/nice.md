# nice

## 功能

以指定的谦让度启动命令并影响其调度优先级

## 基本用法

```bash
nice [选项] [命令 [参数...]]
```

nice 用来以调整后的 niceness（中文常称“谦让度”或“优先级值”）运行一条命令。这个数值影响内核调度器对进程的照顾程度：数值越小，进程越“不谦让”，越容易抢到 CPU 时间；数值越大，进程越“客气”，越愿意把 CPU 让给别人。合法范围是 -20 到 19，-20 最有利，19 最不利；不指定调整值时，默认在当前基础上加 10。如果只输入 nice 而不带任何命令，它会打印出当前 shell 的 niceness，通常是 0。

典型场景是让耗时又不紧急的后台任务变得礼貌一些。比如压缩大文件、跑批量计算、做全盘备份时，用 nice -n 10 把它们的谦让度调高，这样当你在终端里敲命令、浏览网页时，交互程序会优先得到响应，而不会觉得机器被明显拖慢。反过来，如果确实想让某个重要任务跑得更快，就要给它一个负的谦让度，但这属于提高优先级，普通用户做不到。

这里有一条硬性规则：普通用户只能把自己的任务往更谦让的方向调，也就是只能增加 nice 值；想减小 nice 值（提高优先级）必须持有 root 权限。普通用户如果硬写 nice -n -5，在 Linux 上会看到 Permission denied 的提示，命令仍按 0 调整继续执行；而 root 或借助 sudo 则能顺利设成负数。

数字的含义是“调整量”，会在待启动命令原有的 niceness 基础上累加，而不是直接把命令设成这个值。所以 nice nice 会先让第二个 nice 以 10 的谦让度运行，它再打印自己看到的值，结果就是 10；连续嵌套时调整量会叠加。填进去的数字如果越过边界，会被截到最近的端点，例如写一个巨大的正数，最终得到的是 19。

习惯上还可以把 -n 省掉，直接写成 nice -10 命令，效果等同于 nice -n 10 命令；要写负数则写成 nice --5 命令。为了不让前导减号和选项解析混在一起，新脚本更稳妥的写法是始终带上 -n 或用 --adjustment=。

验证效果时常用 ps 或 top 观察 NI 和 PR 两列。NI 就是 niceness，取值 -20 到 19；PR 是调度器实际使用的优先级别，在普通分时进程里两者满足 PR = 20 + NI，例如 NI 为 0 时 PR 是 20，NI 为 10 时 PR 是 30，NI 为 -5 时 PR 是 15。PR 数值越小代表越优先，因此 NI 越小、PR 越小、优先级越高。实时进程的 PR 在 top 里会显示成 rt，不走这套换算。

## 常用选项

- `-n 调整值` / `--adjustment=调整值`：把命令的 niceness 增加指定的整数，而不是使用默认的 10。这是最常用也最推荐的写法，例如 nice -n 15 tar ... 让打包任务更谦让。若调整值为负且当前用户没有相应权限，nice 会给出警告并按 0 调整执行，不会真的提高优先级；长选项必须用等号连接数值，写成 --adjustment=15，不能写成 --adjustment 15。

- `-调整值`：兼容旧写法的简写形式，把数字直接跟在减号后面，例如 nice -10 command 等价于 nice -n 10 command。注意减号后跟的数字仍被当作“增加多少”，所以 nice -10 是 +10 而不是 -10；要表达负数时写成两个减号，如 nice --5 command 得到 -5（同样需要特权）。这种写法容易和选项解析混淆，编写新脚本时建议改用 -n。

- `--help`：显示命令的帮助信息并退出。帮助里会列出取值范围 -20 到 19、默认调整量 10 以及各选项写法，忘记参数格式时可以直接查它，不必去翻手册。

- `--version`：输出版本信息并退出。返回的第一行包含程序名与版本号，末尾通常还有许可证和作者说明；不同发行版自带的版本可能不同，排查行为差异时先确认版本很有帮助。

## 常用用法示例

**查看当前的谦让度**

不带任何命令时，nice 打印当前 shell 的 niceness，默认是 0。

```bash
nice
```

输出：

```
0
```

注意这是“查看”而不是“修改”；在脚本里直接调用 nice 可以用来确认当前环境的基础值。

**用默认调整值启动命令**

默认会把命令的 niceness 增加 10，这里用 nice 自身来观察结果。

```bash
nice nice
```

输出：

```
10
```

第一个 nice 把第二个 nice 以 10 的谦让度启动，第二个 nice 因为没有带命令，就打印出自己看到的 niceness，于是得到 10。

**用 -n 指定调整量**

```bash
nice -n 5 nice
```

输出：

```
5
```

注意 -n 后面跟的是“增加多少”，不是“设成多少”。

**用长选项 --adjustment 指定调整量**

长选项的效果和 -n 完全一样，只是必须用等号连接数值。

```bash
nice --adjustment=8 nice
```

输出：

```
8
```

**用 - 简写指定调整量**

旧写法允许把数字直接跟在减号后面，这里的 10 表示增加 10。

```bash
nice -10 nice
```

输出：

```
10
```

注意这种写法遇到负数要写成两个减号，例如 nice --5 nice 得到 -5（在 Linux 上需要特权）。为了减少歧义，建议新脚本统一使用 -n。

**普通用户尝试提高优先级被拒绝**

在 Linux 上普通用户不能减小 niceness，也就是不能提高优先级。

```bash
nice -n -5 nice
```

输出：

```
nice: cannot set niceness: Permission denied
0
```

第一行是权限报错；第二行的 0 是内层 nice 打印出的实际 niceness，说明内核按“不调整”执行了命令，而不是按 -5。Linux 下要真正提高优先级得借助 sudo。

**用 sudo 获得负的谦让度**

提权之后就可以设置负值，让任务更容易抢到 CPU。

```bash
sudo nice -n -10 nice
```

输出：

```
-10
```

只有 root（或通过 sudo 提权）才能把任务设成负 niceness；这会让它明显更优先，不要对不熟悉的任务随意使用。

**超出范围的值会被截断**

填入边界之外的数字时，系统会把它当成最近的合法端点。

```bash
nice -n 100 nice
```

输出：

```
19
```

19 是允许的最大谦让度，任何更大的值都被当成 19；同理，小于 -20 的值会被当成 -20。

**嵌套调用时调整量会累加**

连续用多个 nice 时，每一层都会在前一层的 niceness 上继续增加。

```bash
nice nice -n 3 nice
```

输出：

```
13
```

最外层 nice 把第二层设成 10，第二层又把第三层再加 3，最内层打印出的就是 13。这说明调整量是相对当前值叠加的。

**以较高谦让度启动任务并用 ps 验证**

把任务以 15 的谦让度放到后台，再用 ps 查看它的 NI 列确认生效。

```bash
nice -n 15 yes > /dev/null &
pid=$!
ps -o pid,ni,comm -p $pid
```

输出（进程号因环境而异）：

```
  PID  NI COMMAND
 20431  15 yes
```

逐字段解释：PID 是进程编号，每次运行都不同；NI 是谦让度，这里正是设定的 15；COMMAND 是进程对应的命令名 yes。注意 yes 会不停输出，这里把输出重定向到 /dev/null 丢弃；验证完记得用 kill $pid 结束它。

**让压缩任务在后台低调运行**

用最大的谦让度跑压缩，只有系统空闲时它才明显推进。

```bash
nice -n 19 gzip -k bigfile.log &
```

输出（进程号因环境而异）：

```
[1] 20450
```

`[1]` 是后台作业编号，20450 是进程号。输出被 `&` 放到后台，终端不会等待它结束；可以用 jobs 查看，用 fg 调回前台。

**配合 nohup 让低优先级任务脱离终端**

把忽略挂断信号、调整谦让度和放入后台三种手段叠加使用。

```bash
nohup nice -n 10 ./backup.sh > backup.log 2>&1 &
```

输出（进程号因环境而异）：

```
[1] 20468
```

nohup 负责忽略挂断信号并把输出存进 backup.log，nice 负责让脚本以 10 的谦让度运行，`&` 把它丢到后台；三者可以组合在一起使用。

**查看帮助信息**

```bash
nice --help
```

输出（节选，因版本而异）：

```
Usage: nice [OPTION] [COMMAND [ARG]...]
Run COMMAND with an adjusted niceness, which affects process scheduling.
With no COMMAND, print the current niceness.  Niceness values range from
-20 (most favorable to the process) to 19 (least favorable to the process).

  -n, --adjustment=N   add integer N to the niceness (default 10)
      --help     display this help and exit
      --version  output version information and exit
```

帮助里再次确认了默认调整值是 10，以及取值范围是 -20 到 19。

**查看版本信息**

```bash
nice --version
```

输出（因版本而异）：

```
nice (GNU coreutils) 8.32
Copyright (C) 2020 Free Software Foundation, Inc.
License GPLv3+: GNU GPL version 3 or later <https://gnu.org/licenses/gpl.html>.
This is free software: you are free to change and redistribute it.
There is NO WARRANTY, to the extent permitted by law.

Written by David MacKenzie.
```

第一行给出程序名与版本号，末尾是作者信息；排查不同机器的行为差异时，先确认版本很有帮助。
