# systemctl

## 功能

控制系统管理器与服务并查询其运行状态

## 基本用法

```bash
systemctl [选项] [动作] [单元名...]
systemctl [动作]
```

systemctl 是 systemd 初始化系统的主管理命令，通过它可以控制和查询系统的绝大多数运行状态。它操作的对象叫做单元，单元由一个个配置文件来描述，这些文件被称为单元文件，存放在系统的特定目录里。服务是最常见的一类单元，文件名以 .service 结尾；除此之外还有以 .target 结尾的目标单元、以 .socket 结尾的套接字单元、以 .mount 结尾的挂载单元等。单元文件描述了该资源应该如何启动、依赖哪些其他资源、属于哪个分类，systemd 依照这些描述来管理整个系统。

使用 systemctl 时，通常是动作加上单元名，例如 `systemctl start nginx.service`。如果省略单元名，不少动作会以当前系统为对象，例如 `systemctl` 单独执行会列出已加载的单元。单元名在日常使用中常常可以简写，输入 nginx 系统会自动补成 nginx.service，但写全名更精确，也能避免同名不同类单元的混淆。

有两个动作特别容易混淆，值得讲清楚，那就是 start 和 enable。start 是让服务在本次系统运行中立即启动起来，它的效果只对当前这次开机有效，重启之后就失效了。enable 则是设置开机自启动，它并不立刻启动服务，而是在系统的启动配置里建立相应的关联，使得下次开机时服务会被自动拉起。两者彼此独立：一个服务可以被 enable 但此刻并没有 start，也可以被 start 了却没有 enable，重启后就不会自动运行。对应的 stop 是立即停止本次运行的服务，disable 是取消开机自启，同样是立即生效与长期设置的区别。

目标单元 target 用来把一批单元组织在一起，代表系统的一种整体状态。可以把 target 理解成一组相关服务的集合，切换到某个 target 就相当于把所有属于它的单元一并带起来。像 multi-user.target 代表多用户命令行状态，graphical.target 代表带图形界面的状态。查看系统默认进入哪个 target，用 `systemctl get-default`；修改则用 `systemctl set-default`。正因为有 target，systemd 里不再需要传统运行级别那一套编号来组织启动状态。

修改了单元文件之后，systemd 并不会自动察觉磁盘上的变化，这时需要执行 daemon-reload，让它重新扫描并加载配置，之后新的设置才会生效。还有 mask 这个动作，它比 disable 更彻底：disable 只是取消开机自启，服务仍然可以被手动 start；而 mask 会把服务的单元屏蔽掉，使它无法被启动，无论是自动还是手动都不行，常用于确实不希望某个服务以任何方式运行的情况，对应的解除动作是 unmask。启停、屏蔽这类会改变系统状态的动作需要管理员权限，而 status、is-active、list-units 这类查询动作普通用户也能执行。

```bash
sudo systemctl start nginx.service
sudo systemctl enable nginx.service
systemctl status nginx.service
```

当需要对服务本身做细粒度的调整，比如让 nginx 重新读取配置而不中断连接，用 reload；需要彻底重启进程时用 restart。查询某个服务是否在运行用 is-active，是否设置了开机自启用 is-enabled，这两个动作以退出码和简短文字给出结果，很适合放在脚本里做判断。

## 常用选项

- `start`：立即启动指定的单元。它只对当前这次系统运行生效，不会改变开机自启设置。若单元已经在运行，多数情况下不会有额外动作。

- `stop`：立即停止指定的单元。同样只影响当前运行状态，取消的是本次运行中的进程，不改动开机自启的配置。

- `restart`：先停止再启动单元，使改动过的启动参数或单元文件生效。执行期间服务会有短暂中断，适合必须重启进程才能让新设置起作用的场景。

- `reload`：通知单元重新加载配置文件，不重启进程。对支持该动作的服务而言，它能平滑应用新配置且不中断正在处理的请求，比 restart 更温和。

- `status`：显示单元的完整状态，包括是否加载、是否处于活动状态、主进程号、内存占用、控制组以及最近的日志。这是排查服务问题时信息最全面的动作。

- `enable`：设置单元开机自启，通常通过在启动配置的相应目录里建立符号链接实现。它不启动当前运行中的服务，只影响下次及以后的开机。

- `disable`：取消单元的开机自启，删除之前建立的启动关联。它不停止当前正在运行的服务，只是让以后开机不再自动启动。

- `daemon-reload`：重新扫描并加载单元文件。修改了单元文件的内容之后必须执行它，systemd 才会知晓磁盘上的改动，常与 restart 配合使用。

- `list-units`：列出当前已加载的单元及其状态，可以按类型、状态等条件过滤。不带参数时主要显示处于活动状态的单元，是查看系统整体运行情况的常用手段。

- `is-active`：查询单元当前是否处于活动状态，输出 active 或 inactive 等简短结果并返回相应退出码，便于在脚本中判断服务是否在运行。

- `is-enabled`：查询单元是否设置了开机自启，输出 enabled、disabled、masked 等结果及退出码，用于确认服务的自启设置。

- `mask`：屏蔽单元，使其完全无法被启动，无论是手动还是自动。它通过把单元链接到空设备实现，比 disable 更彻底，用于确实要禁用某个服务的情况。

- `unmask`：解除对单元的屏蔽，恢复其可被启动的状态。执行之后服务可以再次被手动启动或设置开机自启。

- `get-default`：显示系统默认启动的 target，例如 graphical.target 或 multi-user.target，反映开机后系统默认进入的运行状态。

## 常用用法示例

**查看 nginx 服务的完整状态**

这是排查服务时最常用也信息最丰富的动作，下面给出完整输出并逐字段说明。

```bash
systemctl status nginx.service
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

各字段含义如下。第一行以圆点和单元名开头，圆点这里是状态标记，后面是服务描述「A high performance web server and a reverse proxy server」。

Loaded 行说明单元已被 systemd 加载进内存。括号里第一段是单元文件路径 /lib/systemd/system/nginx.service；第二段 enabled 表示已设置开机自启；第三段 vendor preset: enabled 表示发行版厂商对这类服务的预设是开机自启，用来对比管理员的设置和默认预期。

Active 行说明单元处于活动状态，且状态细分为 running 表示进程正在运行。since 后面是进入该状态的时刻 Mon 2024-01-15 10:00:00 CST，分号后的 1h ago 表示从那时到现在已经过去约一小时。

Main PID 是服务的主进程号 1234，括号里的 nginx 是该进程的名称。主进程是 systemd 直接管理的核心进程，它退出通常意味着整个服务结束。

Tasks 行表示该单元当前包含 3 个任务，也就是进程或线程的总数，limit: 4915 是系统允许的上限。状态异常时任务数突然增长往往值得关注。

Memory 行显示该单元占用的内存约 5.2M。

CGroup 行指出单元所属的控制组路径 /system.slice/nginx.service，systemd 通过控制组来归集和管理服务的所有进程。下面缩进的两行带树状符号，列出了控制组里的具体进程：├─1234 是主进程，执行 nginx: master process /usr/sbin/nginx，即 nginx 的主进程并给出可执行文件路径；└─1235 是编号 1235 的工作进程 nginx: worker process，负责实际处理请求。这种树状结构直观展示了主进程与工作进程的父子关系。

**启动一个服务**

用 start 让 nginx 在本次运行中立即开始工作。

```bash
sudo systemctl start nginx.service
```

输出：

```
（无输出）
```

启动成功时 systemctl 不打印任何内容，命令静默返回提示符。可用 `systemctl is-active nginx` 或 `systemctl status nginx` 确认结果。

**停止一个服务**

stop 会结束服务进程，使其停止对外提供服务。

```bash
sudo systemctl stop nginx.service
```

输出：

```
（无输出）
```

成功时无输出。此后该服务对应的端口不再响应，停止前请确认影响范围。

**重启服务让新配置生效**

修改了服务的启动参数后，用 restart 重新拉起进程。

```bash
sudo systemctl restart nginx.service
```

输出：

```
（无输出）
```

成功时无输出，服务会短暂中断。若只是改了配置文件内容且服务支持热重载，更宜用 reload。

**设置服务开机自启**

enable 建立开机启动关联，但不会立即启动服务。

```bash
sudo systemctl enable nginx.service
```

输出：

```
Created symlink /etc/systemd/system/multi-user.target.wants/nginx.service → /lib/systemd/system/nginx.service.
```

输出说明在 multi-user.target.wants 目录下创建了一个指向单元文件的符号链接，正是这个链接让 nginx 在下次开机进入多用户状态时被自动启动。注意 enable 并没有启动当前运行中的 nginx。

**取消服务的开机自启**

disable 删除开机启动关联，但不影响当前运行。

```bash
sudo systemctl disable nginx.service
```

输出：

```
Removed /etc/systemd/system/multi-user.target.wants/nginx.service.
```

输出表明之前的符号链接已被移除，以后开机 nginx 不会再自动启动。如果它此刻仍在运行，disable 不会把它停掉，需要额外执行 stop。

**查询服务是否在运行**

is-active 给出简短的状态判断，常用于脚本。

```bash
systemctl is-active nginx.service
```

输出：

```
active
```

输出 active 表示服务正在运行，命令同时返回退出码 0。如果服务没在运行，则会输出 inactive 并返回非零退出码。

**查询服务是否设置了开机自启**

is-enabled 用来确认自启设置，不关心当前是否在运行。

```bash
systemctl is-enabled nginx.service
```

输出：

```
enabled
```

输出 enabled 表示已设置开机自启。其他可能的结果还有 disabled 表示未设置自启，masked 表示被屏蔽，static 表示单元无法被启用。

**列出已加载的单元**

list-units 展示系统中当前加载的单元及其状态。

```bash
systemctl list-units --type=service --state=running
```

输出（节选）：

```
  UNIT             LOAD   ACTIVE SUB     DESCRIPTION
  cron.service     loaded active running Regular background program processing daemon
  dbus.service     loaded active running D-Bus System Message Bus
  nginx.service    loaded active running A high performance web server and a reverse proxy server
  ssh.service      loaded active running OpenBSD Secure Shell server

LOAD   = Reflects whether the unit definition was properly loaded.
ACTIVE = The high-level unit activation state, i.e. generalization of SUB.
SUB    = The low-level unit activation state, values depend on unit type.
```

表头各列含义为：UNIT 是单元名，LOAD 表示单元定义是否被正确加载，ACTIVE 是单元的高层激活状态，SUB 是更细的低层状态，DESCRIPTION 是单元描述。这里列出的服务都处于 loaded 且 active、running 的状态。表下的说明是对 LOAD、ACTIVE、SUB 三列的解释。

**修改单元文件后重新加载配置**

改过单元文件的内容后，需要让 systemd 重新读取。

```bash
sudo systemctl daemon-reload
sudo systemctl restart nginx.service
```

输出：

```
（无输出）
```

daemon-reload 成功时没有输出，它只负责重新扫描并加载单元文件，不会重启任何服务，因此通常要紧接着用 restart 让改动真正作用到运行中的进程。

**屏蔽一个服务使其无法启动**

mask 比 disable 更彻底，适用于确实要禁用的服务。

```bash
sudo systemctl mask nginx.service
```

输出：

```
Created symlink /etc/systemd/system/nginx.service → /dev/null.
```

输出表明 nginx.service 被链接到了空设备 /dev/null，这样无论手动还是自动都无法启动它。需要恢复时用 `sudo systemctl unmask nginx.service` 解除屏蔽。
