# reboot

## 功能

终止系统当前的运行并重新启动机器

## 基本用法

```bash
reboot [选项]
```

reboot 用来重新启动正在运行的系统。它执行时会先向所有登录用户发出警告广播，然后让各个服务依次退出，把内存中的数据同步回磁盘，接着停止系统并立刻引导启动过程。整个流程走完后，机器会经历一次完整的自检和加载，重新进入可用的系统状态。

不带选项直接执行是最常见的用法。它会在所有终端上留下一条广播，告诉用户系统即将重启，随后很快开始重启。因为缓冲时间很短，适合已经提前通知过用户、或者确认机器上没有正在进行的敏感任务时使用。

重启和停机断电的根本区别在于最后一步：停机是让系统停下来，断电是让机器失去电源，而重启是在系统停下之后马上重新引导。因此执行 reboot 之后不需要人工按电源键，机器会自动回到登录界面或服务状态，这也是它在系统更新内核、安装驱动之后被广泛使用的原因。

选项用来调整执行细节。-f 跳过正常流程直接重启，速度最快但风险最高；-n 省略磁盘同步，只在特殊情况下使用；-w 不真的重启而只是记录日志；-d 则相反，重启但不写日志。这些选项各自对应不同的运维场景，默认情况下都不启用，走的是安全稳妥的正常路径。

有几个细节值得留意。执行重启需要相应的权限，普通用户直接运行会被拒绝。广播能否送达取决于用户终端是否接收消息。强制类选项会绕过服务正常退出和数据同步的步骤，正在写入的数据可能丢失，文件系统也可能在下一次启动时被检查修复，除非万不得已不要使用。另外，一旦开始重启，当前会话会被断开，需要等待系统重新引导完成后才能再次登录。

## 常用选项

- `-f`：强制立即重启，不调用正常的关机流程，不发警告广播，也不等待服务逐个退出。它的特点是动作迅速，但正在写盘的数据可能丢失，属于高风险选项。

- `-n`：重启之前不做磁盘同步。正常流程会先把内存中的脏数据写回磁盘，加上这个选项会跳过该步骤，只有在磁盘已经无法正常响应等特殊情形下才考虑使用。

- `-w`：不真的重启，只把这次操作写入系统的登录日志。它用于测试记录机制或留下一条操作痕迹，系统本身继续运行。

- `-d`：重启但不写入登录日志，效果与 -w 相反。适合不希望这次重启在日志查询里留下显式记录的场合。

- `--help`：显示帮助信息并退出，列出所有可用选项。

## 常用用法示例

**正常重启系统**

不带选项执行，走完广播、服务退出、数据同步的完整流程后重新引导。

```bash
reboot
```

输出（各登录终端收到广播）：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for reboot NOW!
```

字段说明：Broadcast message from 后面是发送者及其终端 root@server01 (pts/0)，括号内是发出时间，下一行的 reboot NOW 表明系统立即进入重启流程。广播之后会话断开，机器随后重新引导。

**强制立即重启**

用 -f 跳过所有正常步骤直接重启，适合系统已经卡死、常规方式无法生效的场景。

```bash
reboot -f
```

输出：

（无输出）

-f 会跳过警告广播，因此终端上不会留下提示。它也不会通知服务退出和同步磁盘，正在写入的数据可能丢失，下一次启动时文件系统可能被强制检查，除非确实别无选择否则不要使用。

**重启前跳过磁盘同步**

用 -n 省略同步步骤，让系统尽快重启。

```bash
reboot -n
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for reboot NOW!
```

广播和正常重启一样，差别在于内部少了把缓存数据写回磁盘的环节。如果此时磁盘上还有未写完的数据，这些内容会丢失，因此只在磁盘子系统已经异常、同步操作会卡住时才考虑。

**仅记录不真正重启**

用 -w 把操作写入日志，系统继续运行。

```bash
reboot -w
```

输出：

（无输出）

命令本身不打印任何内容，但会在登录日志中留下一条重启记录。可以用下面这条命令查看效果。

```bash
last -x | head -n 3
```

输出：

```
root     pts/0        Mon Nov 23 10:30   still logged in
shutdown system down  Mon Nov 23 10:30 - 10:30  (00:00)
reboot   system boot  Mon Nov 23 08:00   still running
```

其中 shutdown system down 这一行就是 -w 写入的记录，它是一次模拟的重启事件，实际系统并没有重启，最后一行的 system boot 仍是当天早上八点的那次真实启动。

**重启但不写日志**

用 -d 执行重启，同时不在登录日志中留下这次操作的记录。

```bash
reboot -d
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for reboot NOW!
```

广播照常发出，用户仍会收到提醒，区别只在日志层面。用 last -x 查看时不会看到这次重启对应的记录，适合不希望此次操作被显式记录的场合。

**普通用户执行被拒绝**

非特权用户试图重启系统时会收到权限错误。

```bash
reboot
```

输出：

```
Failed to issue method call: Access denied
```

系统的关机重启接口只允许授权用户调用，普通用户需要通过 sudo 提权后才能执行。这条错误说明请求根本没有到达执行阶段。

**在远程会话中重启**

通过 SSH 登录后执行，广播会带上对应的伪终端标识。

```bash
reboot
```

输出：

```
Broadcast message from root@server01 (pts/1) (Mon 2026-11-23 10:31:00 CST):

The system is going down for reboot NOW!
```

这里的 pts/1 表明广播来自编号为 1 的伪终端，也就是一次远程登录会话。其他登录用户会在自己的终端上看到同样的内容。重启开始后 SSH 连接断开，等系统重新引导完成才能再次连入。

**内核升级后重启生效**

安装新内核之后执行重启，让新版本在引导时加载。

```bash
reboot
```

输出：

```
Broadcast message from root@server01 (pts/0) (Mon 2026-11-23 10:30:00 CST):

The system is going down for reboot NOW!
```

重启完成后可以用 uname -r 确认运行的是不是新内核。这是 reboot 最常见的实际用途之一：很多系统和驱动的变更只有经过一次完整重启才会生效。

**查看帮助信息**

用 --help 查阅 reboot 支持的全部选项。

```bash
reboot --help
```

输出：

```
reboot [OPTIONS...]

Reboot the system.

     --help      Show this help
 -f --force      Force immediate halt/power-off/reboot/kexec
 -d --no-wtmp    Don't write a wtmp record
 -n --no-sync    Don't sync before rebooting the machine
 -w --wtmp-only  Don't halt/power-off/reboot, just write wtmp record
    --no-wall    Don't send wall message before rebooting
```

帮助信息里 -f 被描述为强制立即执行，-w 与 -d 分别对应只写记录和只重启不写记录，正好互为反向操作，与前面各例子的行为一致。
