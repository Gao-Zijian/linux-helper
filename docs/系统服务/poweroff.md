# poweroff

## 功能

关闭系统运行并切断机器电源

## 基本用法

```bash
poweroff [选项]
```

poweroff 用来把系统关闭并切断电源。执行时它先向所有登录用户发出警告广播，然后让各个服务依次退出，把内存中的数据同步回磁盘，接着停止系统运行，最后给机器断电。走完这一整套流程后，主机处于完全断电的状态，只有重新按下电源键才会启动。

和只让系统停下来不同，poweroff 完成后的标志是电源指示灯熄灭、风扇停转。这一点决定了它的适用场景：远程维护结束后希望机器彻底关掉，或者机房需要节约用电、降低噪音时，用的就是这种动作。因为断电后无法通过网络唤醒，执行前要确认自己有别的途径能重新开机。

不带选项直接执行是最常见的用法，它会在所有终端上留下一条广播，告诉用户系统即将断电。广播发出后几乎没有缓冲时间，因此适合已经提前通知过用户、或者确认机器上没有正在进行的敏感任务时使用。

选项用来调整执行细节。-f 跳过正常流程直接断电，速度最快但风险最高；-n 省略磁盘同步，只在特殊情况下使用；-w 不真的断电而只是记录日志；-p 明确要求断电，对 poweroff 本身来说这已经是默认行为，保留它主要是为了兼容旧的调用习惯。

有几个细节值得留意。执行断电需要相应的权限，普通用户直接运行会被拒绝。广播能否送达取决于用户终端是否接收消息。强制类选项会绕过服务正常退出和数据同步的步骤，正在写入的数据可能丢失，文件系统也可能在下一次启动时被检查修复，除非万不得已不要使用。另外，一旦断电，所有会话立即中断，必须人工重新上电才能恢复系统。

## 常用选项

- `-f`：强制立即断电，不调用正常的关机流程，不发警告广播，也不等待服务逐个退出。动作非常迅速，但正在写盘的数据可能丢失，属于高风险选项。

- `-n`：断电之前不做磁盘同步。正常流程会先把内存中的脏数据写回磁盘，加上这个选项会跳过该步骤，只有在磁盘已经无法正常响应等特殊情形下才考虑使用。

- `-w`：不真的断电，只把这次操作写入系统的登录日志。它用于测试记录机制或留下一条操作痕迹，系统本身继续运行。

- `-p`：明确要求切断电源。对 poweroff 而言断电本就是默认行为，所以这个选项通常不改变结果，主要作用是让脚本里的意图更清楚，以及兼容按旧习惯写出的调用。

- `--help`：显示帮助信息并退出，列出所有可用选项。

## 常用用法示例

**正常关闭并断电**

不带选项执行，走完广播、服务退出、数据同步的完整流程后切断电源。

```bash
poweroff
```

输出（各登录终端收到广播）：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for power off NOW!
```

字段说明：Broadcast message from 后面是发送者及其终端 root@server01 (pts/0)，括号内是发出时间，下一行的 power off NOW 表明系统立即进入断电流程。广播之后会话断开，机器很快彻底断电。

**强制立即断电**

用 -f 跳过所有正常步骤直接断电，适合系统已经卡死、常规方式无法生效的场景。

```bash
poweroff -f
```

输出：

（无输出）

-f 会跳过警告广播，所以终端上不会留下提示。它也不会通知服务退出和同步磁盘，正在写入的数据可能丢失，下一次启动时文件系统可能被强制检查，除非确实别无选择否则不要使用。

**断电前跳过磁盘同步**

用 -n 省略同步步骤，让机器尽快断电。

```bash
poweroff -n
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for power off NOW!
```

广播和正常断电一样，差别在于内部少了把缓存数据写回磁盘的环节。如果此时磁盘上还有未写完的数据，这些内容会丢失，因此只在磁盘子系统已经异常、同步操作会卡住时才考虑。

**仅记录不真正断电**

用 -w 把操作写入日志，系统继续运行。

```bash
poweroff -w
```

输出：

（无输出）

命令本身不打印任何内容，但会在登录日志中留下一条断电记录。可以用下面这条命令查看效果。

```bash
last -x | head -n 3
```

输出：

```
root     pts/0        Mon Nov 23 10:30   still logged in
shutdown system down  Mon Nov 23 10:30 - 10:30  (00:00)
reboot   system boot  Mon Nov 23 08:00   still running
```

其中 shutdown system down 这一行就是 -w 写入的记录，它是一次模拟的断电事件，实际机器并没有断电。

**用 -p 明确表达断电意图**

在脚本里加上 -p，让代码读起来就能看出是要断电。

```bash
poweroff -p
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for power off NOW!
```

因为断电本来就是 poweroff 的默认行为，所以输出和不带 -p 时完全相同。这个选项的价值在于可读性，以及让从旧系统迁移过来的脚本无需修改。

**普通用户执行被拒绝**

非特权用户试图切断电源时会收到权限错误。

```bash
poweroff
```

输出：

```
Failed to issue method call: Access denied
```

系统的关机接口只允许授权用户调用，普通用户需要通过 sudo 提权后才能执行。这条错误说明请求根本没有到达执行阶段。

**在远程会话中断电**

通过 SSH 登录后执行，广播会带上对应的伪终端标识。

```bash
poweroff
```

输出：

```
Broadcast message from root@server01 (pts/1) (Mon 2026-11-23 10:31:00 CST):

The system is going down for power off NOW!
```

这里的 pts/1 表明广播来自编号为 1 的伪终端，也就是一次远程登录会话。其他登录用户会在自己的终端上看到同样的内容。执行之后远程连接会断开，而且由于机器断电，无法再次连入。

**强制与跳过同步的组合**

同时给出 -f 和 -n 时，两项效果叠加，系统会在不同步数据的情况下直接断电。

```bash
poweroff -f -n
```

输出：

（无输出）

因为 -f 抑制了广播，所以看不到提示。此时既没有通知服务退出，也没有把缓存数据写回磁盘，是直接断电中最危险的一种组合，只应作为系统完全无响应时的最后手段。

**查看帮助信息**

用 --help 查阅 poweroff 支持的全部选项。

```bash
poweroff --help
```

输出：

```
poweroff [OPTIONS...]

Power off the system.

     --help      Show this help
 -f --force      Force immediate halt/power-off/reboot/kexec
 -p --poweroff   Power-off the machine (the default for poweroff)
 -n --no-sync    Don't sync before halting the machine
 -w --wtmp-only  Don't halt/power-off/reboot, just write wtmp record
    --no-wall    Don't send wall message before halting
```

帮助信息确认了 -p 是 poweroff 的默认行为，-f 表示强制立即执行，-w 表示只写记录不真的断电，与前面各例子的表现一致。
