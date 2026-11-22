# renice

## 功能

调整已运行进程的谦让度与调度优先级

## 基本用法

```bash
renice [-n 优先级 | --priority 优先级 | --relative 增量] [-g | -p | -u] 标识符...
```

renice 用来修改已经在运行的进程的调度优先级，也就是它的 niceness。它面对的是此刻就存在于系统里的进程，只要知道它们的编号或所属用户，就能当场改变这些进程占用 CPU 的积极程度。nice 值越小进程越优先，越大越谦让，合法范围同样是 -20 到 19。

命令的第一个参数是目标值，后面的参数是被调整的对象。默认情况下这些对象被当作进程 ID，所以最省事的写法是 renice 10 1234，把 PID 为 1234 的进程调成 10。加上 -p 可以明确写出这是 PID，加上 -g 则把后续参数解释为进程组 ID，影响该组内所有进程；加上 -u 则按用户名或 UID 处理，一次调整该用户拥有的全部进程。几种标识符还能在同一条命令里混用，只是每次切换类型都要重新写上对应的选项。

优先级默认是绝对值：renice 10 1234 就是把该进程的 nice 值直接设成 10，而不是在原来的基础上加 10。若想做相对调整，可以使用 --relative，它会在原有值上加减你给出的增量。需要注意 -n 的行为：在 Linux 上它默认也是设置绝对值，只有当环境变量 POSIXLY_CORRECT 被设置时才按相对值解释，所以 -n 用时最好放在所有参数的最前面，以免和后面的标识符混淆。

权限规则需要记牢。普通用户只能调整自己拥有的进程，而且只能把 nice 值调大，也就是只能让进程变得更谦让，不能反向调小；一旦调大，普通用户通常没法再调回去，除非该用户的 nice 资源限制允许。只有 root 才能随意调整任何进程，并把它设成 -20 到 19 之间的任意值。实际使用中，19 意味着几乎只在系统空闲时才运行，0 是普通的基准值，负数则让进程跑得更积极。

验证结果最直接的办法是用 ps 观察 NI 列。调整前后各执行一次 ps -o pid,ni,comm -p PID，对比 NI 从旧值变成新值即可；NI 就是 nice 值，PR 是调度器实际使用的优先级，普通分时进程里 PR = 20 + NI，数值越小越优先。还有一点值得留意：nice 值是按线程记录的，给某个 PID 调整不会自动波及它已有的子线程或子进程。

## 常用选项

- `-n 优先级`：指定要设置的目标值。在 Linux 上默认按绝对值解释，例如 renice -n 10 -p 1234 把该进程直接设成 10；只有当环境变量 POSIXLY_CORRECT 被设置时才变成相对增量。这个选项可以省略，但一旦使用就必须放在命令的第一个参数位置，否则后面的数字可能被误当成标识符；同时它也能指定负数，前提是操作者有足够权限。

- `--priority 优先级`：明确指定一个绝对值优先级，和默认行为一致，但不受 POSIXLY_CORRECT 环境变量影响。当脚本运行环境的变量设置不确定时，用这个长选项能保证“直接设成某个值”的语义不会改变。

- `--relative 增量`：指定相对调整量，在进程原有 niceness 上加减给定的数值。例如原来 NI 是 10，执行 --relative 5 后变成 15；这个选项同样不受 POSIXLY_CORRECT 影响，适合“在当前基础上再让一点”的场景。

- `-g, --pgrp`：把后面的标识符解释为进程组 ID，一次调整该进程组内的所有进程。进程组常对应一条管道或一次作业启动的整组命令，例如用 -g 9999 可以让流水线上的各个阶段一起变谦让。

- `-p, --pid`：把后面的标识符解释为进程 ID，这是 renice 的默认行为。显式写出来主要用于在一长串参数中切换回 PID 模式，方便和其他类型标识符混用。

- `-u, --user`：把后面的标识符解释为用户名称或 UID，一次调整该用户当前拥有的所有进程。它只影响此刻已存在的进程，不会给该用户以后新启动的任务设定默认值。

- `-h, --help`：显示帮助信息并退出。帮助中列出了全部选项及语法格式，忘记某个长选项的写法时可以直接查它。

- `-V, --version`：输出版本信息并退出。返回内容包含程序名、版本号和许可证说明，不同发行版自带的版本可能不同，排查语法差异时可以先确认版本。

## 常用用法示例

**按 PID 调整单个进程的优先级**

把 PID 为 4821 的进程从 0 调到 10，让它更谦让。

```bash
renice 10 -p 4821
```

输出：

```
4821 (process ID) old priority 0, new priority 10
```

输出确认了调整成功：括号里是标识符类型，old priority 是调整前的 nice 值，new priority 是调整后的值。

**省略 -n 直接给出目标值**

renice 的第一个参数默认就是优先级，-n 可以省略。

```bash
renice 5 2371
```

输出：

```
2371 (process ID) old priority 0, new priority 5
```

这里的 5 是绝对值而不是增量，即使进程原来是 10，执行后也会变成 5（当然，往回调需要相应权限）。

**调整前后用 ps 对比效果**

先记录当前状态，调整后再看一次，用 NI 列确认变化。

```bash
ps -o pid,ni,comm -p 1234
renice -n 15 -p 1234
ps -o pid,ni,comm -p 1234
```

输出：

```
  PID  NI COMMAND
 1234   0 sleep
1234 (process ID) old priority 0, new priority 15
  PID  NI COMMAND
 1234  15 sleep
```

逐字段解释：PID 是进程编号；NI 是 nice 值，从 0 变成了 15；COMMAND 是进程名 sleep。中间的 renice 输出再次确认了 old 与 new 两个值，两者一致说明调整生效。

**按进程组统一调整**

用 -g 指定进程组 ID，一次改变整组进程。

```bash
renice 5 -g 9999
```

输出：

```
9999 (process group ID) old priority 0, new priority 5
```

括号里显示 process group ID 表明这次是按进程组处理；进程组常包含一条管道上的多个命令，适合整组一起降速。

**按用户名调整其全部进程**

用 -u 指定用户，影响该用户当前拥有的所有进程。

```bash
sudo renice 15 -u backup
```

输出（每个进程一行，PID 因环境而异）：

```
1001 (user ID) old priority 0, new priority 15
1002 (user ID) old priority 0, new priority 15
```

这里显示的是用户 ID 而不是用户名，每一行对应一个进程；调大 nice 值不需要特权，但当进程较多时用 sudo 可以避免中途因权限中断。

**用 --priority 明确指定绝对值**

长选项的语义固定为绝对值，不受环境变量干扰。

```bash
renice --priority 10 -p 4821
```

输出：

```
4821 (process ID) old priority 10, new priority 10
```

即使原来已经是 10，命令仍会报告一次调整结果；在环境变量可能变化的脚本里，用 --priority 比 -n 更稳妥。

**用 --relative 做相对调整**

在原有 nice 值上增加指定的增量，而不是直接设成该值。

```bash
renice --relative 5 -p 4821
```

输出：

```
4821 (process ID) old priority 10, new priority 15
```

原来是 10，加 5 后变成 15；这正是与绝对值写法最明显的区别，适合“再让一点”的渐进调整。

**一条命令混合多种标识符**

不同类型标识符可以写在一起，每切换一种类型就重新写上对应选项。

```bash
renice +1 987 -u daemon root -p 32
```

输出（节选，标识符与数值因环境而异）：

```
987 (process ID) old priority 0, new priority 1
32 (process ID) old priority 0, new priority 1
100 (user ID) old priority 0, new priority 1
```

这里默认把 987 当作 PID，`-u daemon root` 把 daemon 和 root 两个用户的进程都设为 1，随后 `-p 32` 又切回 PID 模式。注意切换选项之后，它后面的所有参数都按新类型解释。

**普通用户尝试调低自己的 nice 值被拒绝**

普通用户只能把 nice 值调大，不能调小。

```bash
renice 5 -p 3001
renice 0 -p 3001
```

输出：

```
3001 (process ID) old priority 0, new priority 5
renice: failed to set priority for 3001 (process ID): Permission denied
```

第一条把值从 0 调大到 5，属于允许的操作；第二条想调回 0，属于提高优先级，因此被拒绝。这与 nice 的行为不同：nice 被拒绝后仍会继续执行，renice 则直接报错退出。

**用 sudo 提高进程优先级**

只有 root 才能把 nice 值设成负数。

```bash
sudo renice -n -10 -p 8123
```

输出：

```
8123 (process ID) old priority 0, new priority -10
```

负的 nice 值会让进程在竞争 CPU 时明显更优先；这项权限影响系统整体响应，操作前请确认目标进程确实值得提速。

**把失控任务设成最谦让**

遇到占用 CPU 过高的后台任务，可以先把它降到 19。

```bash
renice 19 -p 8123
```

输出：

```
8123 (process ID) old priority 0, new priority 19
```

19 意味着只有系统没有其他需求时该进程才明显推进，是很安全的“降温”手段；注意它只能影响 CPU 调度，磁盘 I/O 优先级需要用其他工具处理。

**用 -p 明确指定多个 PID**

显式写出 -p 可以让参数含义更清楚，也方便和后面的其他类型标识符区分。

```bash
renice 10 -p 2043 2044 2045
```

输出（每个 PID 一行）：

```
2043 (process ID) old priority 0, new priority 10
2044 (process ID) old priority 0, new priority 10
2045 (process ID) old priority 0, new priority 10
```

一次给出多个 PID 时，它们会被设成同一个目标值；如果其中某个进程刚好退出，renice 会针对那个 PID 单独报错，其余进程仍然调整成功。

**查看帮助信息**

```bash
renice --help
```

输出（节选，因版本而异）：

```
Usage:
 renice [-n] <priority> [-p|--pid] <pid>...
 renice [-n] <priority>  -g|--pgrp <pgid>...
 renice [-n] <priority>  -u|--user <user>...

Options:
 -g, --pgrp <id>        interpret argument as process group ID(s)
 -p, --pid <id>         interpret argument as process ID(s)
 -u, --user <name>      interpret argument as username(s)
 -h, --help             display help text and exit
 -V, --version          display version information and exit
```

帮助里清楚地列出了三种标识符选项以及帮助、版本选项的短长两种写法。

**查看版本信息**

```bash
renice --version
```

输出（因版本而异）：

```
renice from util-linux 2.37.4
```

这一行的格式与 GNU 工具略有不同，它直接给出所属项目与版本号；确认版本有助于判断某些选项是否可用。
