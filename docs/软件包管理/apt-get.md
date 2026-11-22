# apt-get

## 功能

Debian 系统经典底层的软件包管理命令

## 基本用法

```bash
apt-get [选项] 子命令 [软件包...]
```

apt-get 是 Debian 系发行版里历史最悠久、最底层的软件包管理命令，几乎所有基于 APT 的工具最终都靠它来完成实际的安装与卸载工作。它的用法是把要执行的动作作为子命令放在前面，后面跟上操作对象，例如 apt-get install nginx 安装、apt-get remove nginx 卸载、apt-get update 更新索引。它的第一个参数必须是子命令，除非只是查看帮助或版本。

理解 apt-get 先要理解"软件源"和"索引"。系统从哪里下载软件包，由 /etc/apt/sources.list 文件以及 /etc/apt/sources.list.d/ 目录下的 .list、.sources 文件决定，这些文件里写着仓库的地址和发行版代号。apt-get update 的作用就是访问这些地址，把仓库里的软件包清单（索引）下载到本地 /var/lib/apt/lists 目录。索引只是一份目录，记录有哪些包、什么版本、依赖关系如何，并不包含软件包本身。所以 update 与 upgrade 是两回事：update 是"更新菜谱"，只刷新本地索引；upgrade 是"照着菜谱做菜"，根据已有索引把已安装的包升级到新版本。升级之前若不先 update，apt-get 看到的就是旧索引，自然查不到新版本。

安装与升级的分工也值得说清。install 针对明确指定的包，可安装新包也可升级已有包，并自动装上它依赖的其他包；upgrade 则把系统里所有已安装的包升级到索引中的新版，但它态度保守——绝不删除已安装的包，也不安装原本没有的新包，若某包的升级必须移除别的包，它就会跳过并报 hold back；dist-upgrade 更进一步，具备智能冲突解决能力，为了完成整体升级可以移除旧包、安装新依赖，功能强但也要更谨慎。remove 删除包但保留配置文件，purge 则连配置文件一并删除。autoremove 清理那些当初作为依赖自动安装、现在已无人需要的包。

安装时 apt-get 先从软件源下载 .deb 包到 /var/cache/apt/archives 缓存目录，再调用 dpkg 逐个解压和配置。缓存会随时间堆积，clean 清空所有已下载的包文件，autoclean 只清理那些已经过时、几乎不会再用的旧缓存。build-dep 子命令则专门安装构建某个源码包所需的编译依赖，是打包和源码编译场景的常用入口。

当依赖被破坏（例如某次安装中途失败留下半装包）时，apt-get -f install 是标准的修复手段，它会自动补齐缺失的依赖或清理损坏的包。还有一个常见现象是"锁文件冲突"：apt-get 运行期间会占用 /var/lib/dpkg/lock、/var/lib/apt/lists/lock 等锁文件，防止两个进程同时修改包数据库。如果提示 "Could not get lock"，通常意味着另一个 apt、apt-get、dpkg 或图形化的软件中心正在运行，应当等它结束，而不是粗暴删除锁文件；只有确认没有相关进程时，才考虑手动清理陈旧的锁。

相比面向交互的 apt，apt-get 的输出格式稳定、行为向后兼容，历来被大量脚本和自动化运维流程依赖。手工操作时用 apt 更舒服，写脚本时优先用 apt-get，需要查询信息时则用 apt-cache。

## 常用选项

- `-y`，`--yes`，`--assume-yes`：对所有提示自动回答"是"，无需人工确认即可继续。自动化脚本中的常客。但遇到改变 hold 状态、安装未认证包、移除 essential 包等严重情况，apt-get 仍会中止。

- `--assume-no`：与 -y 相反，对所有提示自动回答"否"，可用于安全地走完整个流程而不做改动。

- `-s`，`--simulate`，`--dry-run`，`--just-print`，`--recon`，`--no-act`：模拟执行，只打印计划做的动作而不真正改动系统。输出里 Inst 表示安装、Remv 表示移除、Conf 表示配置，方括号标出有问题的破损包。升级或批量卸载前用它预演一遍很稳妥。

- `-q`，`--quiet`，`-qq`：安静模式，省略进度提示以便记录日志。多个 q 更安静，最高两级；级别 2 隐含 -y，所以 -qq 不会弹出确认，正式改动系统时需格外小心。

- `-d`，`--download-only`：只下载 .deb 包到缓存，不解压也不安装。适合先备好安装包、稍后再装的场景。

- `-f`，`--fix-broken`：尝试修复系统中破损的依赖关系，常与 install 或 remove 搭配使用。当依赖结构严重损坏时，可能需要先手动用 dpkg --remove 清掉问题包。

- `-m`，`--ignore-missing`，`--fix-missing`：忽略缺失或校验失败的包，把它们暂缓处理而不是让整个操作失败。命令行指定的包下载失败时会被静默跳过。

- `--no-download`：禁用下载，最好与 --ignore-missing 搭配，强制 apt-get 只使用缓存中已有的 .deb 文件，适合离线安装。

- `--no-install-recommends`：不把"推荐（Recommends）"级别的包当作依赖一并安装，只装必需的依赖，用于精简安装结果。

- `--install-suggests`：把"建议（Suggests）"级别的包也纳入安装，默认不装，一般无需开启。

- `--reinstall`：重新安装已经安装且已是最新版本的包，用于配置文件损坏或安装残缺时重新覆盖。等价于 reinstall 子命令。

- `--purge`：把卸载动作改为彻底清除（连配置文件一起删）。remove --purge 等价于 purge 子命令，清单中将被清除的包旁会带一个星号标记。

- `--no-remove`：禁止移除任何包，一旦计算结果显示需要卸载，apt-get 立即中止。用于升级时防止误删。

- `--only-upgrade`：与 install 搭配，只升级已安装的包，绝不安装新包。

- `--no-upgrade`：与 install 搭配，若命令行中的包已安装则不升级它。

- `--allow-downgrades`：允许降级到更低版本且不再提示。危险选项，可能破坏系统，除非特殊场景否则不要使用。

- `--allow-remove-essential`：允许移除 essential（系统关键）包且不提示。危险选项，可能导致系统无法启动。

- `--allow-change-held-packages`：允许修改被标记为 hold（锁定版本）的包且不提示。危险选项，误用会破坏系统。

- `--force-yes`：强制对所有潜在危险操作回答"是"。已废弃且危险，应由上面几个 allow-* 选项替代。

- `-t`，`--target-release`，`--default-release`：设定默认目标发行版，例如 -t bookworm，让 apt-get 优先从该版本取包，用于跨版本升级。

- `-a`，`--host-architecture`：设置目标架构，影响 source --compile 的构建目标和交叉构建依赖的满足方式。

- `-o`，`--option`：临时设置任意配置项，写法是 -o 配置项=值，可多次使用。例如 -o Dpkg::Options::=--force-confold 可以在升级时保留旧配置文件。

- `-c`，`--config-file`：指定额外的配置文件，先读默认配置再读该文件。

- `--print-uris`：不真正下载文件，而是打印每个包对应的下载 URI、目标文件名、大小和 MD5，便于外部工具接管下载。

- `-U`，`--update`：在执行 install、remove、upgrade 等动作之前先运行一次 update，相当于 apt-get update && apt-get install 的语法糖，但各阶段分别获取锁，update 成功不代表后续一定能拿到锁。

- `-v`，`--version`：显示 apt-get 自身的版本号后退出。

- `-h`，`--help`：显示简短的用法说明后退出。

## 常用用法示例

**更新软件包索引**

每次安装或升级前先刷新本地索引，让 apt-get 知道仓库里的最新版本。

```bash
sudo apt-get update
```

输出：

```
Hit:1 http://archive.ubuntu.com/ubuntu jammy InRelease
Hit:2 http://archive.ubuntu.com/ubuntu jammy-updates InRelease
Get:3 http://archive.ubuntu.com/ubuntu jammy-security InRelease [129 kB]
Fetched 129 kB in 1s (129 kB/s)
Reading package lists... Done
```

各段含义：Hit 表示本地索引是最新的、无需下载；Get 表示正在下载新的索引文件（后面的 [129 kB] 是大小）；Fetched 是本次下载汇总；Reading package lists... Done 表示索引读取完成。若某源报 ERR 或失败，通常是网络或源地址出了问题，升级前应先把这些错误解决掉。

**安装软件包**

install 按包名安装，并自动处理依赖。

```bash
sudo apt-get install nginx
```

典型输出：

```
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
The following additional packages will be installed:
  nginx-common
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
```

逐段解释：前三行是读取包列表、构建依赖树、读取状态；additional packages 是因依赖而额外安装的包，NEW packages 是汇总的新装包；接下来的统计行给出升级/新装/卸载数量及未升级数；Need to get 和 After this operation 分别是下载量与占用空间；Do you want to continue 是确认提示；Get 行是逐个下载 .deb，Fetched 是汇总；Selecting、Preparing to unpack、Unpacking 是解压阶段；Setting up 是设置阶段，运行包脚本完成安装。

**免确认安装**

用 -y 跳过交互确认，适合脚本化部署。

```bash
sudo apt-get install -y curl
```

命令会直接跳过确认提示进入下载安装阶段。执行前应确认包名正确，避免自动化流程装错软件。

**模拟安装过程**

用 -s 预演，确认将要发生的动作而不真正执行。

```bash
apt-get install -s nginx
```

输出：

```
Inst nginx-common (1.18.0-6ubuntu14.4 Ubuntu:22.04/jammy [all])
Inst nginx (1.18.0-6ubuntu14.4 Ubuntu:22.04/jammy [amd64])
Conf nginx-common (1.18.0-6ubuntu14.4 Ubuntu:22.04/jammy)
Conf nginx (1.18.0-6ubuntu14.4 Ubuntu:22.04/jammy)
```

Inst 表示将会安装、Conf 表示将会配置，括号里依次是版本、来源和架构。整个过程没有任何实际写入。

**卸载软件包（保留配置）**

remove 删除程序文件，但保留配置文件以便日后恢复。

```bash
sudo apt-get remove nginx
```

输出里会出现 Remv 或 The following packages will be REMOVED 的提示。残留的配置文件意味着重装时可能沿用旧配置。

**彻底清除软件包及配置**

purge 连配置文件一起删除，适合确定不再使用的包。

```bash
sudo apt-get purge nginx
```

对已经 remove、只剩配置残留的包再执行一次 purge，可以把残留清干净。注意这不会删除用户家目录里该程序产生的数据。

**升级已安装的软件包**

upgrade 把所有已安装的包升级到索引中的新版，但保守地不删包、不装新包。

```bash
sudo apt-get upgrade
```

输出：

```
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
Calculating upgrade... Done
The following packages will be upgraded:
  libc6 libssl3 openssl
3 upgraded, 0 newly installed, 0 to remove and 2 not upgraded.
Need to get 5,678 kB of archives.
After this operation, 0 B of additional disk space will be used.
Do you want to continue? [Y/n]
```

Calculating upgrade 是计算升级方案；The following packages will be upgraded 列出要升级的包；统计行给出数量；Need to get 是要下载的数据量。若看到 "The following packages have been kept back"，说明这些包的升级需要新增或删除包，被 upgrade 保守地跳过了，此时可考虑 --with-new-pkgs 或 dist-upgrade。

**完整升级系统**

dist-upgrade 允许为满足依赖而移除旧包、安装新包，适合大版本升级。

```bash
sudo apt-get dist-upgrade
```

它比 upgrade 激进，会列出将被 REMOVED 的包。升级前强烈建议先加 -s 模拟，确认要删除的包里没有你需要的软件。

**自动移除无用依赖**

autoremove 清掉当初作为依赖装入、如今已无人使用的包。

```bash
sudo apt-get autoremove
```

输出会列出 The following packages will be REMOVED。移除前看清列表，若有你后来常用的程序被当依赖装进来，可用 apt-mark manual 包名把它标记为手动安装，避免被清走。

**清理全部下载缓存**

clean 删除 /var/cache/apt/archives 下所有已下载的 .deb 文件，释放磁盘空间。

```bash
sudo apt-get clean
```

此命令通常没有输出。它只清缓存，不影响任何已安装的软件；下次安装时若需要会重新下载。

**清理过时的缓存**

autoclean 只删除那些已不在仓库中、几乎不可能再装回来的旧版本包文件，比 clean 温和。

```bash
sudo apt-get autoclean
```

输出会列出被删除的旧包文件。日常维护用它即可，既能回收空间又保留可能还用得上的包文件。

**修复破损的依赖关系**

当安装中断留下坏包、导致后续操作报错时，用 -f install 自动补齐依赖或清理损坏包。

```bash
sudo apt-get -f install
```

它会计算修复方案并列出生效动作，确认后执行。依赖结构严重损坏时，可能需要先用 dpkg --remove 手动移除问题包再回来修复。

**重新安装某个包**

--reinstall 把已安装的包重新覆盖安装一遍，常用于配置或文件损坏时恢复。

```bash
sudo apt-get install --reinstall nginx
```

包会被重新下载、解压并配置，原有的用户配置文件一般会保留，但包内自带的文件会被恢复为仓库版本。

**安装源码包的构建依赖**

build-dep 安装编译指定源码包所需的依赖，打包和源码编译前的准备步骤。

```bash
sudo apt-get build-dep nginx
```

它依据仓库里的 build 依赖清单安装编译器、开发库等。前提是 sources.list 中已启用 deb-src 源码源，否则会提示找不到源码包。

**只下载不安装**

-d 把 .deb 包下载到缓存供稍后使用，不解压也不安装。

```bash
sudo apt-get download nginx
sudo apt-get -d install nginx
```

download 子命令把包下载到当前目录；-d install 则把包及依赖下载到缓存目录但不安装。适合先离线备包、之后再装的场景。

**下载源码包**

source 子命令把源码相关文件下载到当前目录，不安装也不登记到包数据库。

```bash
sudo apt-get source nginx
```

下载内容包括 .dsc、.debian.tar 和.orig.tar 等源码文件，可用 source=版本 指定版本。同样需要 sources.list 中启用 deb-src 源。
