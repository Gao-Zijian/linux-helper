# systemd-analyze

## 功能

分析系统启动过程各阶段所消耗的时间

## 基本用法

```bash
systemd-analyze [子命令] [参数...]
```

systemd-analyze 是用来分析系统启动性能的工具，它能告诉你开机这件事到底花掉的时间都用在了哪里。当你觉得机器启动变慢，想知道是内核初始化拖了后腿，还是某个后台服务在启动阶段磨蹭，就可以用它来定位。它读取 systemd 在启动过程中记录下来的时间戳，把数据整理成各种便于阅读的形式。

不带任何子命令直接执行 systemd-analyze，等同于执行 time 子命令，它给出启动耗时的总览：内核用了多久、用户空间用了多久、两者相加总共多久，以及系统到达某个目标状态用了多久。这里的内核时间指从内核接管硬件到启动用户空间初始化程序之间的阶段，用户空间时间则是 systemd 启动以来拉起各个服务、直到进入默认目标所花的阶段。

blame 子命令把所有参与启动的单元按初始化耗时从多到少排列，耗时最长的排在最上面。这是找「罪魁祸首」最直接的办法：排在前面的服务就是最值得优化的对象。critical-chain 则换一个角度，它不比谁最慢，而是找出决定总启动时长的那条关键路径。因为服务之间有依赖关系，有些服务必须等另一些先就绪才能开始，真正决定开机快慢的是这条最长的依赖链，链上任何一环变慢都会拖累整体。输出用树状结构展示链上的每个单元，并标注每个单元等待了多久、自身又消耗了多久。

除了看数字，还能生成图形。plot 子命令把启动过程画成一张按时间轴排布的 SVG 图片，各服务的启动时段一目了然，适合直观展示或保存分析。dot 子命令以 DOT 语言输出单元之间的依赖关系图，可以交给 graphviz 这类工具渲染成图片，用来理清服务之间的依赖结构。verify 子命令用来检查单元文件的写法是否正确，在让 systemd 加载某个自己编写的单元之前先用它校验，能提前发现配置错误。calibrate 子命令则测量固件、加载器和内核这几个早期阶段各自的耗时，它需要在支持该功能的系统上以管理员权限运行，结果帮助我们了解开机最初那段时间花在了什么地方。

这些子命令大多是查询性质，普通用户就能执行，只有 calibrate 通常需要管理员权限。分析的结果依赖 systemd 记录的时间戳，因此要在本次开机已经完成、系统正常运行的状态下查看才有意义。针对某个具体服务做进一步分析时，可以把单元名作为参数传给相应的子命令，例如只看某个服务所在的关键路径。

```bash
systemd-analyze
systemd-analyze blame
systemd-analyze critical-chain nginx.service
```

## 常用选项

- `time`：显示启动耗时总览，分别给出内核阶段、用户空间阶段的用时以及两者之和，并指出到达默认目标所花的时间。不带子命令直接执行 systemd-analyze 时默认执行的就是它。

- `blame`：按初始化耗时从长到短列出各个单元，排在越前面的单元占用启动时间越多。用它来快速找出拖慢开机的服务，是启动优化时最先查看的视图。

- `critical-chain`：显示决定整体启动时长的关键路径，以树状结构列出相互依赖的单元，并标注每个单元的等待时间与自身启动时间。可跟单元名参数，只显示通向该单元的关键链。

- `plot`：生成一张按时间轴展示各服务启动过程的 SVG 图，通常配合输出重定向保存到文件。图片直观呈现每个服务占用时间段的起止位置，便于可视化分析。

- `dot`：以 DOT 图描述语言输出单元之间的依赖关系，供 graphviz 等工具渲染成依赖图。可跟单元名参数以缩小范围，默认输出整个依赖关系。

- `verify`：检查单元文件的语法与配置是否正确，发现问题时会打印警告或错误信息。在部署新写的单元文件之前用它校验，可避免因配置错误导致服务启动失败。

- `calibrate`：测量并输出固件、加载器和内核阶段各自的耗时，帮助分析开机最初期的性能。通常需要管理员权限，且依赖系统对此功能的支持。

## 常用用法示例

**查看启动耗时总览**

不带子命令直接执行，或显式使用 time，得到启动时间的整体概况。

```bash
systemd-analyze time
```

输出：

```
Startup finished in 2.345s (kernel) + 4.567s (userspace) = 6.912s
graphical.target reached after 4.512s in userspace
```

第一行中，2.345s (kernel) 是内核阶段耗时，即从内核开始初始化到用户空间初始化程序接手的时间；4.567s (userspace) 是用户空间阶段耗时，即 systemd 启动以来拉起各服务的总时间；等号后的 6.912s 是两者相加的启动总时长。第二行表示系统到达 graphical.target 这个默认目标，在用户空间阶段用掉了 4.512s，它比用户空间总耗时略短，因为到达目标之后仍可能有少量服务在继续启动。部分机器的输出还会多出 firmware 和 loader 两段，分别表示固件和引导加载器的耗时。

**按耗时列出拖慢启动的单元**

blame 按初始化用时长短排序，最慢的排在最前。

```bash
systemd-analyze blame
```

输出（节选）：

```
7.234s snapd.service
4.012s NetworkManager-wait-online.service
2.891s apt-daily.service
1.203s systemd-journald.service
1.045s plymouth-start.service
  863ms systemd-udev-trigger.service
  642ms dev-sda1.device
  511ms nginx.service
  328ms ssh.service
  205ms cron.service
```

每行左边是该单元初始化所花的时间，右边是单元名。排在最前的 snapd.service 用了 7.234s，是最耗时的一项，其次是等待网络连通的 NetworkManager-wait-online.service 用时 4.012s。注意这些时间是从单元开始启动到启动完成各自独立计算的，很多服务是并行启动的，所以把这里的时间简单相加会远大于启动总时长。优化时应优先关注排在前面的服务。

**查看决定总时长的启动关键链**

critical-chain 展示真正左右开机速度的依赖链，并标出每环的等待与自身耗时。

```bash
systemd-analyze critical-chain
```

输出：

```
The time after the unit is active or started is printed after the "@" character.
The time the unit takes to start is printed after the "+" character.

graphical.target @4.512s
└─multi-user.target @4.512s
  └─nginx.service @4.301s +211ms
    └─network-online.target @4.300s
      └─NetworkManager-wait-online.service @2.287s +2.012s
        └─NetworkManager.service @2.180s +105ms
          └─dbus.service @2.055s
            └─basic.target @2.020s
              └─sockets.target @2.020s
                └─systemd-journald.socket @2.019s
                  └─system.slice @2.019s
                    └─-.slice @2.019s
```

开头两行是图例：单元名后面 @ 之后的时间表示该单元变为活动状态或被启动的时刻，+ 之后的时间表示该单元自身启动所花的时长。树状结构从上到下是依赖关系，上层依赖下层。这里 graphical.target 在 4.512s 时到达，它依赖 multi-user.target；nginx.service 在 4.301s 就绪，自身启动耗时 211ms，它必须等 network-online.target；而 NetworkManager-wait-online.service 自身就花了 2.012s，是这条链上最耗时的一环，正是它拖慢了整条链。优化启动时间时，缩短这类关键链上耗时的单元才最有效。

**查看某个服务所在的关键链**

给 critical-chain 指定单元名，只显示通向它的依赖链。

```bash
systemd-analyze critical-chain nginx.service
```

输出（节选）：

```
The time after the unit is active or started is printed after the "@" character.
The time the unit takes to start is printed after the "+" character.

nginx.service @4.301s +211ms
└─network-online.target @4.300s
  └─NetworkManager-wait-online.service @2.287s +2.012s
    └─NetworkManager.service @2.180s +105ms
      └─dbus.service @2.055s
        └─basic.target @2.020s
```

输出聚焦于 nginx.service，从它开始向下追溯它的依赖，一直到 basic.target。可以看到 nginx 在 4.301s 就绪，自身耗时 211ms，而它的启动被 network-online.target 卡住，后者又依赖耗时很长的 NetworkManager-wait-online.service。这样就清楚了 nginx 为什么不能更早启动。

**生成启动过程的可视化图片**

plot 生成 SVG 图片，配合重定向保存到文件。

```bash
systemd-analyze plot > boot.svg
ls -lh boot.svg
```

输出：

```
-rw-r--r-- 1 user user 78K Jan 15 11:00 boot.svg
```

第一条命令把 SVG 内容写入 boot.svg，因此终端没有直接输出；第二条命令查看生成的文件，显示它大小为 78K，创建时间为 Jan 15 11:00。用浏览器或图片查看器打开 boot.svg，能看到以时间轴为横轴、各服务为纵轴的启动时间线图，每个服务占用一段横条，直观展示谁先谁后、谁占用的时间段最长。

**输出单元依赖关系图**

dot 以 DOT 语言输出依赖关系，交给 graphviz 渲染成图片。

```bash
systemd-analyze dot nginx.service | head -15
```

输出：

```
digraph systemd {
	"nginx.service" -> "system.slice" [color="green"];
	"nginx.service" -> "network-online.target" [color="grey66"];
	"nginx.service" -> "network.target" [color="grey66"];
	"nginx.service" -> "nginx.socket" [color="grey66"];
	"network-online.target" -> "network.target" [color="green"];
	"network-online.target" -> "NetworkManager-wait-online.service" [color="green"];
	"NetworkManager-wait-online.service" -> "NetworkManager.service" [color="green"];
}
```

每行形如「单元 A -> 单元 B」，表示 A 依赖 B。这里 nginx.service 依赖 system.slice、network-online.target 等，而 network-online.target 又依赖 NetworkManager-wait-online.service。不同颜色代表依赖的类型，例如绿色表示强依赖关系。把完整输出保存为文件后用 graphviz 的 dot 工具渲染，即可得到一张依赖关系图。

**校验单元文件是否正确**

部署自写的单元文件前，用 verify 提前发现配置错误。

```bash
systemd-analyze verify /etc/systemd/system/myapp.service
```

输出：

```
/etc/systemd/system/myapp.service:8: Unknown key name 'ExecStartt' in section 'Service', ignoring.
```

输出指出 myapp.service 文件第 8 行在 Service 段里有一个无法识别的键名 ExecStartt，systemd 会忽略它。这显然是 ExecStart 拼写错误，修正后再次执行 verify，若没有任何输出就表示文件校验通过。在让 systemd 重新加载并启动服务之前先做这一步，可以避免因配置错误导致服务起不来。

**测量固件加载器与内核阶段耗时**

calibrate 测量启动最早期的几个阶段，通常需要管理员权限。

```bash
sudo systemd-analyze calibrate
```

输出：

```
Firmware: 205ms
Loader: 180ms
Kernel: 1.960s
```

输出分别给出三个阶段的耗时：Firmware 是固件初始化用了 205ms，Loader 是引导加载器用了 180ms，Kernel 是内核阶段用了 1.960s。这些阶段发生在 systemd 接管之前，time 子命令往往无法细分，而 calibrate 借助额外的测量把这段时间拆开，帮助判断启动最初的耗时究竟花在了固件、引导程序还是内核上。该功能依赖硬件和系统支持，在不支持的机器上可能无法得到结果。
