# apt

## 功能

Debian 及其衍生发行版统一的软件包管理命令行入口

## 基本用法

```bash
apt [选项] 子命令 [软件包...]
```

apt 是终端里管理软件包最常用的入口，它把查询、安装、升级、卸载、清理等工作都用同一种语法组织起来。你只需告诉它要做什么（子命令）以及针对哪个或哪些软件包，apt 就会自动完成剩下的事情。它的第一个参数总是子命令，例如 apt install nginx 表示安装，apt remove nginx 表示卸载，apt search 关键字表示搜索，把想操作的包名跟在子命令后面即可。

使用 apt 时有一个前提：本机必须已经有一份来自软件源的最新软件包索引，apt 才知道有哪些包可以安装、有哪些新版本可以升级。因此日常流程通常是先执行 apt update 刷新索引，再执行安装或升级动作。索引保存的是软件源的"目录信息"，并不包含软件包本身，真正的 .deb 文件会在安装时按需从网络下载并缓存到本地。

安装时 apt 会替你打理依赖关系：它先分析目标软件包需要哪些其他包，把缺少的一并列进安装清单，征询确认后下载、解压并逐一配置。升级分为两种，apt upgrade 只把已安装的包更新到新版本、不会删除任何包，也不会安装原本没有的新包，比较保守；apt full-upgrade 则在必要时允许移除旧包、安装新依赖来完成整体升级，能力更强但也需要更谨慎。卸载时 apt remove 只删除程序文件而保留配置文件，apt purge 则连配置文件一起清除。

查询方面，apt search 按关键字在包名和描述里搜索，apt show 显示某个包的详细信息，apt list 可以按已安装、可升级等条件列出包，apt policy 则显示包来自哪个源、候选版本是什么以及各来源的优先级。这些子命令都不改变系统状态，可以放心使用。

还有一类子命令用于维护系统整洁。apt autoremove 会清除那些当初作为依赖被自动安装、如今已无人需要的包；apt clean 删除本地缓存里所有已下载的 .deb 文件，apt autoclean 只删除那些已经过时、几乎不可能再装回来的旧缓存。

作为面向交互的入口，apt 默认会显示进度、颜色和较友好的提示，读起来更舒服，但这种输出格式不保证在不同版本间完全一致。因此写进脚本反复运行时，通常改用行为更稳定、专为非交互设计的 apt-get 与 apt-cache；apt 本身更适合人手在终端里直接操作。

## 常用选项

- `-y`，`--yes`，`--assume-yes`：对所有确认提示自动回答"是"，让命令无需人工干预地继续执行。写脚本批量安装时几乎必加，但要清楚自己在装什么。需要注意，即使加了 -y，遇到打破 hold 状态、安装未认证包、移除 essential 包这类严重情况，apt 仍会停下来拒绝执行。

- `--assume-no`：与 -y 相反，对所有提示自动回答"否"。适合在模拟或审查场景下安全地走完整个交互流程而不真正改动系统。

- `-s`，`--simulate`，`--dry-run`，`--just-print`，`--no-act`：只模拟执行并打印将会发生的操作，不真正下载、安装或删除任何东西。先在不确定影响范围时用 -s 预演一遍，是升级或批量卸载前的稳妥习惯。

- `-q`，`--quiet`：减少输出，让结果适合写入日志。可以叠加使用，-qq 表示更安静（最高两级）。级别 2 隐含 -y，所以 -qq 不会弹出确认提示，正式改动系统时要避免与未知操作混用。

- `--no-install-recommends`：安装时不把"推荐（Recommends）"级别的包当作依赖一并安装，只装真正必需的依赖。在磁盘空间紧张或需要精简环境时很有用，但某些功能可能因缺少推荐包而不可用。

- `--install-suggests`：反过来，把"建议（Suggests）"级别的包也纳入安装范围，默认是不装的。除非明确知道需要，一般不建议开启，否则会显著增加安装量。

- `-d`，`--download-only`：只把软件包下载到本地缓存，不解压也不安装。适合先把包备好、稍后再装，或者在没有网络的环境里提前准备安装源。

- `--reinstall`：重新安装已经安装且已是最新版本的软件包，常用于配置文件损坏、安装残缺想重新覆盖一遍的场景。apt 的 reinstall 等价于 apt install --reinstall。

- `-o`，`--option`：临时设置某个 apt 配置项，写法是 -o 配置项=值，例如 -o Dpkg::Options::=--force-confold 可以在升级时控制配置文件的处理方式。可多次使用以覆盖不同配置项；要长期生效则应写进 /etc/apt/apt.conf.d/ 下的配置文件。

- `-c`，`--config-file`：指定额外的配置文件，apt 会先读取默认配置再读取这里指定的文件。常用于临时换一套来源或策略做测试。

- `-t`，`--target-release`，`--default-release`：设定默认的目标发行版，例如 -t bookworm 让apt 优先从该版本取包，用于跨版本升级或只装某个发行版的包。

- `-a`，`--architecture`：指定要操作的架构，例如 amd64、i386，在多架构（multiarch）环境下安装特定架构的包时会用到。

- `-f`，`--fix-broken`：尝试修复系统中已经破损的依赖关系，通常和 install 或 remove 搭配。当某次安装中断留下半装包、导致后续操作都报错时，它往往是第一步的补救手段。

- `--allow-downgrades`：允许把已安装的包降到更低版本且不再提示。这是危险选项，可能破坏系统，只有在非常特殊的场景下才应使用。

- `--no-remove`：禁止任何卸载操作，一旦计算结果显示需要移除包，apt 立即中止而不询问。适合升级时不希望误删包的场景。

- `-v`，`--version`：显示 apt 自身的版本号后退出。

- `-h`，`--help`：显示简短的用法说明后退出。

关于 apt 与 apt-get 的分工：apt 面向人，输出更友好、默认带进度条和颜色，并把 install、remove、search、show、list、policy 等常用能力整合在一个命令里，适合在终端里直接敲；apt-get 是更底层的经典工具，输出稳定、行为向后兼容，被大量脚本和自动化流程依赖。两者操作的是同一套软件源、同一份索引和同一个本地缓存，做的事本质上一致，区别主要在交互体验和稳定性取向。对于日常手工操作，优先用 apt；对于写进脚本、需要长期稳定输出的任务，优先用 apt-get（查询类则用 apt-cache）。

## 常用用法示例

**刷新软件包索引**

安装或升级之前先更新索引，让 apt 知道软件源里最新的包信息。

```bash
sudo apt update
```

输出：

```
Hit:1 http://archive.ubuntu.com/ubuntu jammy InRelease
Hit:2 http://archive.ubuntu.com/ubuntu jammy-updates InRelease
Hit:3 http://archive.ubuntu.com/ubuntu jammy-security InRelease
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
All packages are up to date.
```

各段含义：Hit 表示本地已有的索引是最新的、无需重新下载（若是 Get 则表示正在下载新的索引）；Reading package lists 表示读取各来源的包列表；Building dependency tree 是构建依赖关系；最后的 All packages are up to date 说明没有可升级的包。如果看到若干包 upgradeable 的提示，说明有更新可用。

**安装一个软件包**

apt install 是最常用的安装动作，这里安装 nginx。

```bash
sudo apt install nginx
```

典型输出：

```
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
The following additional packages will be installed:
  nginx-common
Suggested packages:
  fcgiwrap nginx-doc
The following NEW packages will be installed:
  nginx nginx-common
0 upgraded, 2 newly installed, 0 to remove and 12 not upgraded.
Need to get 1,234 kB of archives.
After this operation, 3,456 kB of additional disk space will be used.
Do you want to continue? [Y/n] y
Get:1 http://archive.ubuntu.com/ubuntu jammy/main amd64 nginx-common all 1.18.0-6ubuntu14.4 [1,024 kB]
Get:2 http://archive.ubuntu.com/ubuntu jammy/main amd64 nginx amd64 1.18.0-6ubuntu14.4 [210 kB]
Fetched 1,234 kB in 1s (1,234 kB/s)
Selecting previously unselected package nginx-common.
(Reading database ... 123456 files and directories currently installed.)
Preparing to unpack .../nginx-common_1.18.0-6ubuntu14.4_all.deb ...
Unpacking nginx-common (1.18.0-6ubuntu14.4) ...
Selecting previously unselected package nginx.
Preparing to unpack .../nginx_1.18.0-6ubuntu14.4_amd64.deb ...
Unpacking nginx (1.18.0-6ubuntu14.4) ...
Setting up nginx-common (1.18.0-6ubuntu14.4) ...
Setting up nginx (1.18.0-6ubuntu14.4) ...
Processing triggers for systemd (249.11-0ubuntu3) ...
```

逐段解释：开头三行是读取软件包列表、构建依赖树、读取状态信息，是 apt 分析前的准备。The following additional packages will be installed 列出为满足依赖而额外装的包；Suggested packages 是可选的建议包，默认不装；The following NEW packages will be installed 汇总真正要新装的包。接下来一行统计升级/新装/卸载的数量，以及有多少包未升级；Need to get 是本次要下载的数据量，After this operation 是安装后额外占用的磁盘空间。Do you want to continue 是确认提示，输入 y 继续。Get 开头的行是逐个下载 .deb 包，Fetched 是下载汇总。随后 Selecting previously unselected package、Preparing to unpack、Unpacking 是解压阶段，把包里的文件释放到系统；Setting up 是设置阶段，运行包自带的配置脚本完成安装；最后的 Processing triggers 是处理被其他包登记 triggers 的收尾动作。

**免确认自动安装**

在脚本里用 -y 跳过确认提示，避免卡在交互问题上。

```bash
sudo apt install -y curl
```

输出中会直接跳过 Do you want to continue 的询问，进入下载与解压阶段。适合自动化部署，但执行前应确认命令无误。

**先模拟安装的后果**

用 -s 预演，看看会装什么、删什么，而不真的改动系统。

```bash
apt install -s nginx
```

输出：

```
Inst nginx (1.18.0-6ubuntu14.4 Ubuntu:22.04/jammy [amd64])
Inst nginx-common (1.18.0-6ubuntu14.4 Ubuntu:22.04/jammy [all])
Conf nginx-common (1.18.0-6ubuntu14.4 Ubuntu:22.04/jammy)
Conf nginx (1.18.0-6ubuntu14.4 Ubuntu:22.04/jammy)
```

其中 Inst 表示将会安装（install）某个包及版本，Conf 表示将会配置（configure）它，括号里依次是版本、来源和架构。没有任何写入发生，可以放心用来评估影响。

**只装必需依赖，不装推荐包**

用 --no-install-recommends 精简安装结果。

```bash
sudo apt install --no-install-recommends nginx
```

安装清单里将不再出现原来的 Suggested packages 被自动带入的情况，只保留 Depends 级别的必需依赖，适合容器或精简系统。

**安装指定版本的包**

在包名后加等号和版本号，可以精确安装某个版本。

```bash
sudo apt install nginx=1.18.0-6ubuntu14.4
```

指定不存在的版本会报错并列出可选版本；可用 apt policy nginx 先查看有哪些版本可选。指定较低版本属于降级，apt 默认会拒绝，需要额外的 --allow-downgrades 才行。

**卸载软件包（保留配置）**

remove 删除程序文件，但保留配置文件，万一装错还能较快恢复。

```bash
sudo apt remove nginx
```

输出里会出现 Remv 或 The following packages will be REMOVED 的提示。配置文件的残留意味着之后重新安装时可能沿用旧配置。

**彻底清除软件包及其配置**

purge 连配置文件一并删除，适合确定不再使用的包。

```bash
sudo apt purge nginx
```

对已经 remove 掉、只剩配置残留的包，再执行一次 purge 可以把残留清理干净。注意这不会删除用户家目录里该程序产生的数据。

**升级所有可升级的包**

upgrade 把已安装的包更新到新版本，但不删除包，也不安装新包。

```bash
sudo apt upgrade
```

输出会列出 The following packages will be upgraded 以及涉及的版本变化。若某包的升级需要移除别的包，upgrade 会跳过它并提示被 hold back，这是它保守的地方。

**完整升级系统**

full-upgrade 允许为满足依赖而移除旧包、安装新包，适合发行版大版本升级。

```bash
sudo apt full-upgrade
```

它比 upgrade 激进，升级前务必用 -s 模拟一次，确认将要移除的包中没有你需要的软件。

**自动清理不再需要的依赖包**

autoremove 清掉当初作为依赖装入、现在已无人使用的包。

```bash
sudo apt autoremove
```

输出会列出 The following packages will be REMOVED。移除前看清列表，若有你后来喜欢上、其实是被当依赖装进来的程序，可用 apt-mark manual 包名把它标记为手动安装，避免被自动清走。

**搜索软件包**

search 在包名和描述里按关键字查找，关键字支持正则表达式。

```bash
apt search "web server"
```

输出形如：

```
nginx/jammy,jammy 1.18.0-6ubuntu14.4 amd64
  high performance web server

apache2/jammy,jammy 2.4.52-1ubuntu4 amd64
  Apache HTTP Server
```

每条结果第一行是包名/来源代号、版本和架构，第二行是简短描述。多个关键字会被组合起来一起匹配。

**查看软件包详情**

show 显示某个包的版本、依赖、大小、描述等信息，安装前先看一眼很有帮助。

```bash
apt show nginx
```

输出：

```
Package: nginx
Version: 1.18.0-6ubuntu14.4
Priority: optional
Section: web
Origin: Ubuntu
Maintainer: Ubuntu Developers <ubuntu-devel-discuss@lists.ubuntu.com>
Installed-Size: 38 kB
Depends: nginx-common (= 1.18.0-6ubuntu14.4)
Homepage: http://nginx.org/
Description: high performance web server
```

Package 是包名，Version 是可用的版本，Priority 表示优先级，Section 是所属分类，Maintainer 是维护者，Installed-Size 是安装后占用空间，Depends 是运行时依赖，Homepage 是主页，Description 是功能描述。

**列出符合条件软件包**

list 可以按状态过滤，例如只看已安装的包或可升级的包。

```bash
apt list --installed
apt list --upgradeable
```

输出：

```
nginx/jammy,now 1.18.0-6ubuntu14.4 amd64 [installed]
curl/jammy,now 7.81.0-1ubuntu1.10 amd64 [installed]
```

每行是包名/来源、已安装版本、架构，[installed] 标记表示已安装。--upgradeable 则列出当前版本和候选版本不同的包。

**查看软件包的版本策略**

policy 显示某个包来自哪些源、候选版本是谁、各来源优先级如何，排查"为什么装的是这个版本"时非常有用。

```bash
apt policy nginx
```

输出：

```
nginx:
  Installed: 1.18.0-6ubuntu14.4
  Candidate: 1.18.0-6ubuntu14.4
  Version table:
 *** 1.18.0-6ubuntu14.4 500
        500 http://archive.ubuntu.com/ubuntu jammy/main amd64 Packages
        100 /var/lib/dpkg/status
```

Installed 是当前已安装的候选，Candidate 是 apt 打算安装或升级到的候选版本；Version table 列出所有可用版本及其优先级，*** 标记当前生效的版本，每行下面的数字是对应来源的优先级（500 来自常规仓库，100 表示本机 dpkg 状态）。

**清理本地缓存的软件包文件**

clean 删除 /var/cache/apt/archives 下所有已下载的 .deb 缓存，autoclean 只删除过时的旧版本缓存。

```bash
sudo apt clean
sudo apt autoclean
```

clean 释放空间最彻底，autoclean 更温和，保留仍可能用到的包文件。两者都不影响已安装的软件。
