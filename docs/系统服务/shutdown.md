# shutdown

## 功能

在指定时刻关闭或重启系统并提前向所有登录用户广播警告

## 基本用法

```bash
shutdown [选项] 时间 [警告信息...]
```

shutdown 用来把系统平稳地带到停机或重启状态，它最特别的地方在于不会立刻动手，而是先给所有已经登录的用户发出广播警告，留出一段时间让大家保存工作、退出程序，时间到了才真正执行。这种先通知后行动的做法让它比直接断电安全得多，也是服务器上做计划维护时的首选工具。

最基本的调用方式是给出时间和动作。时间可以用 now 表示立即开始，可以用加号加数字表示若干分钟之后，例如 +10 表示十分钟后，也可以直接写一个 24 小时制的时刻如 22:30 表示当天晚上十点半。动作由选项决定，不带任何动作选项时多数系统默认执行关机。命令一下达，所有登录用户的终端上就会收到一条以 Broadcast message from 开头的提示，写明发送者、发出时刻以及系统将在什么时候关机或重启。

时间参数后面还可以跟一段自定义警告信息，这段信息会原样附在广播里一起发出，用来说明关机原因，例如内核升级或机房断电检修。多个词用空格分开即可，它们会被拼成一句话显示给用户。

在等待的这段时间里，shutdown 会按节奏反复广播提醒，临近结束时频率会逐渐加快，还会创建一个禁止新用户登录的标记，避免有人在这段时间刚登录进来就被中断。要是在倒计时期间改了主意，用 shutdown -c 就能取消这次计划，系统继续照常运行，之前排定的关机不会发生。

有几个细节值得留意。只有超级用户或者被授予相应权限的用户才能执行关机，普通用户直接运行会被拒绝。广播能否送达取决于用户的终端是否允许接收消息，用 mesg n 关闭了消息的用户收不到提示。真正执行动作时，系统会先通知各个服务正常停止、同步磁盘数据，再进入关机或重启流程，强行跳过这一步可能造成数据丢失。另外，明确写出 now 或 +N 总比省略时间参数稳妥，因为不同版本对省略参数的解释并不一致。

## 常用选项

- `-h`：让系统停机，进入停止运行状态。在采用 systemd 的系统中它通常等价于断电关机，日常说的关机多数时候用的就是 shutdown -h now。

- `-r`：重启系统，完成正常的停止流程后重新启动。常见写法是 shutdown -r +10，表示十分钟后重启。

- `-P`：切断电源关机，动作完成后机器电源被关闭。它是很多系统上不带动作选项时的默认行为。

- `-H`：只停止系统运行而不切断电源，机器停留在电源仍然接通、可以安全手动断电的状态。

- `-c`：取消已经排定的关机或重启计划，让系统继续正常运行。执行后会向所有用户广播一条取消通知。

- `-k`：只发送警告广播而不真的关机，用来演练通知流程或单纯提醒用户，到时间后系统不会停止，也不会断开任何会话。

- `--no-wall`：发送警告时不使用 wall 广播，登录用户不会在终端上收到提示。除非确定没有人在使用机器，否则不要轻易使用。

- `--help`：显示帮助信息并退出，列出所有可用选项和时间参数格式。

## 常用用法示例

**立即关机**

最直接的关机方式，now 相当于 +0，广播发出后系统马上开始停机流程。

```bash
shutdown -h now
```

输出（各登录终端都会收到）：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for system halt NOW!
```

逐字段说明：Broadcast message from 后面是发送者及其终端 root@server01 (pts/0)，括号里是广播发出的时间，下一行的 The system is going down for system halt NOW 表明系统立即进入停机流程。广播之后终端会断开连接，因为服务已经开始关闭。

**十分钟后重启**

给正在使用机器的用户留出十分钟保存工作，到时自动重启。

```bash
shutdown -r +10
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for reboot at Mon 2026-11-23 10:40:00 CST!
```

第一条广播在下达命令时立即发出，at 后面的时间是按当前时刻加上十分钟算出的实际重启时刻。倒计时期间系统还会在临近结束时再次广播，提醒频率逐渐加快。

**在指定时刻关机**

用 24 小时制时间指定当天晚上十点半关机。

```bash
shutdown -h 22:30
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:28:00 CST):

The system is going down for system halt at Mon 2026-11-23 22:30:00 CST!
```

时间参数 22:30 被解析成当天的时间点，广播里的 at 字段显示了完整的年月日和时分秒。如果指定的时刻已经过去，命令通常会给出错误提示而不是把关机排到第二天。

**附带自定义警告信息**

时间后面跟的文字会原样出现在广播里，适合说明维护原因。

```bash
shutdown -r +15 "系统即将重启进行内核升级 请及时保存工作"
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

系统即将重启进行内核升级 请及时保存工作

The system is going down for reboot at Mon 2026-11-23 10:45:00 CST!
```

自定义信息出现在标准提示之前，两行之间有一个空行分隔。这段文字会原样送到每个用户的终端，因此措辞要清楚明确。

**取消已计划的关机**

倒计时期间改变主意，用 -c 取消，系统会继续运行。

```bash
shutdown -c
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:32:00 CST):

The system shutdown has been cancelled
```

广播明确告诉用户原先排定的关机已经撤销，禁登录标记也会被移除，用户可以继续正常使用机器。

**只发警告不真的关机**

用 -k 模拟关机流程，用户会收到警告但系统照常运行，适合演练通知机制。

```bash
shutdown -k +5 "这是关机演练 无需任何操作"
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

这是关机演练 无需任何操作

The system is going down for system halt at Mon 2026-11-23 10:35:00 CST!
```

虽然广播的措辞和真实关机一模一样，但 -k 不会真的执行停机。到时间后不会有服务停止，也不会断开会话，用户需要依靠自定义信息里的说明来分辨这是演练。

**定时断电关机**

用 -P 明确要求动作完成后切断电源。

```bash
shutdown -P +20
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for power off at Mon 2026-11-23 10:50:00 CST!
```

提示中的 power off 表明这次动作会带来断电，而不只是让系统停下来。远程维护时一般优先用 power off 类动作，以免机器停在通电状态无法远程恢复。

**只停机不断电**

用 -H 让系统停止运行但保持电源接通，方便维护人员现场操作。

```bash
shutdown -H now
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for system halt NOW!
```

系统停止后电源风扇可能继续转动，这是 -H 与断电动作的差别所在。它适合需要给硬件加电但让操作系统停下的场景。

**不指定动作时的默认行为**

只给时间不给动作选项，多数系统默认按关机断电处理。

```bash
shutdown +5
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for power off at Mon 2026-11-23 10:35:00 CST!
```

默认动作由具体实现决定，上面显示的是按断电处理的情形。为了避免歧义，实际使用中建议始终写出 -h、-r、-H 或 -P 中的某一个。

**普通用户执行被拒绝**

非特权用户发起关机请求时会被系统拒绝。

```bash
shutdown -h now
```

输出：

```
Failed to set wall message, ignoring: Interactive authentication required.
Failed to power off system via logind: Interactive authentication required.
Failed to initiate shutdown: Interactive authentication required.
```

这几行提示说明广播和关机请求都因为需要身份认证而失败。普通用户需要先通过 sudo 提权，或者由管理员授予相应权限，才能执行关机。

**取消一个并不存在的计划**

在没有排定关机的情况下执行取消，系统会给出相应提示。

```bash
shutdown -c
```

输出：

```
No scheduled shutdown.
```

这条提示表明当前没有待执行的关机计划，因此没有东西可取消。它和取消成功时的广播通知形成对照。

**查看帮助信息**

用 --help 快速查阅支持的选项和参数写法。

```bash
shutdown --help
```

输出：

```
shutdown [OPTIONS...] [TIME] [WALL...]

Shut down the system.

     --help      Show this help
 -H --halt       Halt the machine
 -P --poweroff   Power-off the machine
 -r --reboot     Reboot the machine
 -h              Equivalent to --poweroff, overridden by --halt
 -k              Don't halt/power-off/reboot, just send warnings
    --no-wall    Don't send wall message before halt/power-off/reboot
 -c              Cancel a pending shutdown
```

帮助信息把每个动作选项的含义一一列出，其中 -h 被标注为等价于断电关机，并且会被 -H 覆盖，这解释了为什么同时给出两者时以停机为准。
