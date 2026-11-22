# service

## 功能

管理系统服务的启动停止与状态查询

## 基本用法

```bash
service 服务名 动作
service [选项]
```

service 是管理后台服务的一个统一入口。你告诉它要操作哪个服务、执行什么动作，它就替你完成对应的管理工作。最常见的几个动作是 start、stop、restart 和 status，分别用来启动服务、停止服务、重启服务和查询服务状态。例如 `service nginx start` 会启动 nginx，`service nginx status` 则告诉你 nginx 现在是不是在运行。这种写法把服务名放在前、动作放在后，读起来很直观。

service 本身并不真正实现服务的启动逻辑，它更像一个转接层。它会根据当前系统采用的初始化机制，把你的请求交给背后真正干活的组件去执行。在采用 systemd 的系统上，service 收到请求后会把它转交给 systemctl，由 systemd 来完成实际的操作。这就是 `service nginx status` 的输出看起来和 `systemctl status nginx` 一模一样的原因：两者最终走的是同一套机制，显示的自然是同一份状态信息。理解这一点，就不会对 service 的命令却打印出带圆点的服务单元描述感到奇怪了。

service 能接受的动作不止那几个常用的。start 启动一个处于停止状态的服务；stop 把正在运行的服务停下来；restart 是先把服务停掉再启动一次，常用于让改动过的配置生效；reload 则更温和，它通知服务重新读取自己的配置文件，而不中断当前正在处理的连接，比 restart 更适合配置调整；force-reload 表示强制重新加载，具体行为取决于服务本身。还有 status 用来查询运行状态，是日常排查问题时用得最多的动作之一。

使用 service 通常需要管理员权限，因为启动和停止系统服务会影响整机。普通用户执行 start、stop、restart 这类动作一般会被拒绝，只有 status 通常允许任何人查看。因此实际操作中经常要写成 `sudo service nginx restart`。另外，服务名必须是系统认识的名字，如果拼错或该服务根本没有安装，service 会给出相应的错误提示，而不是静默地什么都不做。

```bash
sudo service nginx start
sudo service nginx restart
service nginx status
```

需要留意的是，service 支持的动作并不是每个服务都全部实现。有些服务不提供 reload，执行后会提示该操作不被支持；有些服务的状态信息非常简略，只包含一行进程号和运行状态。当 service 不能满足需求，或者你想获得更详细、更结构化的信息时，可以直接使用系统背后的那套管理工具，但对于日常最常见的启停和查状态，service 的写法简洁且通用。

## 常用选项

- `start`：启动指定的服务。如果服务当前是停止状态，执行后它会开始运行；如果已经在运行，多数情况下会提示已经启动或什么都不做。启动动作通常需要管理员权限。

- `stop`：停止指定的服务。系统会按照服务定义好的方式结束相关进程，服务提供的功能随之不可用。停止正在对外提供访问的服务前要确认影响范围。

- `restart`：重启指定的服务，相当于先执行 stop 再执行 start。修改了对服务启动方式或命令行参数的改动后，常用它让新设置生效，代价是服务会短暂中断。

- `reload`：让服务重新读取配置文件，而不必完全重启进程。对 nginx 这类支持平滑重载的服务来说，reload 能让新配置生效且不丢掉正在处理的请求，是比 restart 更稳妥的选择。

- `force-reload`：强制重新加载配置。它是 reload 的一种补充形式，不同服务对此的实现不同，有的等同于 reload，有的会退化为一次完整的重启。

- `status`：查询并打印服务的当前状态，包括是否在运行、进程号以及相关信息。这个动作一般不需要管理员权限，是排查服务是否正常时最先执行的动作。

- `--status-all`：列出系统中所有已知服务的运行状态，并用方括号标记出每个服务的启停情况。加号表示正在运行，减号表示已停止，问号表示状态无法确定。

- `-h` 或 `--help`：显示 service 命令自身的帮助信息，列出它接受的用法和可用选项，对记不清写法时很有用。

## 常用用法示例

**查看 nginx 服务的运行状态**

在采用 systemd 的系统上，service 会把请求转交给 systemctl，因此输出是标准的单元状态格式。

```bash
service nginx status
```

输出：

```
● nginx.service - A high performance web server and a reverse proxy server
   Loaded: loaded (/lib/systemd/system/nginx.service; enabled; vendor preset: enabled)
   Active: active (running) since Mon 2024-01-15 10:00:00 CST; 1h ago
 Main PID: 1234 (nginx)
    Tasks: 3 (limit: 4915)
   Memory: 5.2M
   CGroup: /system.slice/nginx.service
           ├─1234 nginx: master process /usr/sbin/nginx
           └─1235 nginx: worker process
```

第一行开头的圆点加服务单元名 nginx.service，后面是服务的描述文字。Loaded 行说明单元已被加载，括号里依次是单元文件的位置、是否开机自启（enabled）、以及厂商预设（vendor preset: enabled）。Active 行说明服务当前处于 active（running）运行状态，以及从何时开始运行、已经运行了多久。Main PID 是主进程号及其名称。Tasks 是服务包含的进程或线程数量及其上限。Memory 是占用的内存。CGroup 列出了该服务所属的控制组以及下属进程，这里能看到一个主进程和一个工作进程。

**启动一个停止中的服务**

用 start 动作把 nginx 拉起来，需要管理员权限。

```bash
sudo service nginx start
```

输出：

```
（无输出）
```

启动成功时 service 通常不打印任何内容，静默返回提示符。可以接着用 `service nginx status` 确认服务已经进入运行态。

**停止正在运行的服务**

stop 动作会结束服务进程，使其停止对外提供服务。

```bash
sudo service nginx stop
```

输出：

```
（无输出）
```

命令成功时同样没有输出。此后访问该服务提供的端口会失败，操作前请确认没有用户正在依赖它。

**重启服务让配置生效**

改过服务的启动参数后，用 restart 重新拉起进程。

```bash
sudo service nginx restart
```

输出：

```
（无输出）
```

restart 会先停后起，成功时无输出。与 reload 相比它会中断现有连接，适合必须重读启动参数的改动。

**重新加载配置而不中断服务**

只是改了配置文件内容时，reload 更合适。

```bash
sudo service nginx reload
```

输出：

```
（无输出）
```

成功时无输出，nginx 会平滑地载入新配置，正在处理的请求不会被打断。如果配置文件有语法错误，reload 会失败并给出提示。

**列出所有服务的状态**

用 --status-all 一次性查看系统里所有服务的启停情况。

```bash
service --status-all
```

输出（节选）：

```
 [ + ]  apache2
 [ - ]  cron
 [ + ]  dbus
 [ + ]  nginx
 [ - ]  rsync
 [ ? ]  ufw
```

方括号里的加号表示服务正在运行，减号表示已停止，问号表示无法判断状态。从输出可以看到 apache2 和 nginx 在运行，cron 与 rsync 已停止，ufw 的状态无法确定。

**查看 service 自身的帮助**

记不清可用动作时，用 --help 查看用法说明。

```bash
service --help
```

输出（节选）：

```
Usage: service < option > | --status-all | [ service_name [ command | --full-restart ] ]
```

这行用法提示说明了 service 的基本调用形式：可以跟一个选项，或使用 --status-all，或跟服务名再加具体命令。

**操作一个不存在的服务**

服务名拼错或服务未安装时会得到明确的错误提示。

```bash
service nonexistent status
```

输出：

```
unrecognized service
```

unrecognized service 表示系统不认识这个名字，需要检查服务名是否拼写正确，或确认该服务是否已经安装。

**查看支持简略状态输出的服务**

并非所有服务都显示完整的单元信息，有些只给出一行运行状态。

```bash
service cron status
```

输出：

```
● cron.service - Regular background program processing daemon
   Loaded: loaded (/lib/systemd/system/cron.service; enabled; vendor preset: enabled)
   Active: active (running) since Mon 2024-01-15 09:00:00 CST; 2h ago
 Main PID: 678 (cron)
    Tasks: 1 (limit: 4915)
   Memory: 1.1M
   CGroup: /system.slice/cron.service
           └─678 /usr/sbin/cron -f
```

这是 cron 定时任务服务的状态，结构与 nginx 相同。Main PID 为 678，只有一个任务，内存占用约 1.1M，CGroup 里只有一条主进程记录，说明它没有派生额外的工作进程。
