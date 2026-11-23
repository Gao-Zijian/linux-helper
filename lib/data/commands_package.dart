import '../models/command.dart';

final List<LinuxCommand> packageCommands = [
  LinuxCommand(
    name: 'apt-cache',
    category: CategoryId.package,
    function: '查询 APT 软件包缓存中的元数据信息',
    basicUsage: '''```bash
apt-cache [选项] 子命令 [参数...]
```

apt-cache 是专门用来"查资料"的工具，它从本机缓存的软件源索引里读取信息，回答"有哪些包""某个包什么版本""它依赖谁、谁又依赖它"这类问题。它只做查询，绝不改动系统状态，也不会真的下载或安装软件包。第一个参数是要执行的子命令，例如 apt-cache search 关键字、apt-cache show 包名、apt-cache policy 包名，不同的子命令完成不同的查询。

它依赖的索引来自 apt update（或 apt-get update）下载的结果，存放在 /var/lib/apt/lists 等位置。因为 apt-cache 只读本地缓存，所以即使当前没有网络也能查询；代价是如果很久没更新索引，查到的版本信息可能是旧的。绝大多数子命令在发现缓存缺失或过期时会自动重建缓存，你也可以用 gencaches 显式地重建一次。

查询的场景大致分几类。search 按关键字在包名和描述里做全文搜索，适合"我记得它大概叫××"的时候；show 显示某个包的完整记录，包括版本、依赖、大小、描述等；policy 显示版本选择策略，告诉你当前装的是什么、候选版本是谁、每个来源的优先级是多少，排查版本选择问题时特别顺手。depends 与 rdepends 分别列出正向依赖和反向依赖：前者是"这个包需要谁"，后者是"谁需要这个包"。madison 用表格列出某个包的所有可用版本，stats 给出整个缓存的统计数字。

这些子命令既能单独使用，也能借助选项调整行为，例如给 search 加 --names-only 只搜名字、给 depends 加 --recurse 递归展开依赖、给 show 加 --no-all-versions 只看候选版本。输出通常是纯文本，便于直接阅读，也方便用管道交给 grep、awk 等工具进一步筛选。''',
    options: '''- `-p`，`--pkg-cache`：指定主包缓存文件的存放位置。主缓存是所有查询操作的核心，一般无需改动，只在把缓存放到特殊路径时才用。

- `-s`，`--src-cache`：指定源码缓存文件的存放位置。源码缓存只在重建缓存时使用，用来避免重复解析远端包信息。

- `-q`，`--quiet`：安静模式，省略进度提示、让输出更适合记录到日志。可叠加到 -qq，也可用 -q=# 指定安静级别。

- `-i`，`--important`：只显示重要的依赖关系，供 unmet 和 depends 使用。开启后只打印 Depends 和 Pre-Depends，过滤掉建议、推荐等次要关系。

- `--no-pre-depends`，`--no-depends`，`--no-recommends`，`--no-suggests`，`--no-conflicts`，`--no-breaks`，`--no-replaces`，`--no-enhances`：默认情况下 depends 和 rdepends 会列出所有类型的依赖，这组选项分别用来省略某一指定类型的依赖关系，让输出更聚焦。

- `--implicit`：让 depends 和 rdepends 除了显式的依赖外，也显示根据数据隐含推导出的依赖关系，例如某条 Conflicts 隐含了与其他架构同名包的冲突。

- `-f`，`--full`：在 search 时显示完整的包记录（等同于 show 的输出），而不是默认的包名加简短描述。

- `-a`，`--all-versions`：显示所有可用版本的完整记录，这是 show 的默认行为。用 --no-all-versions 关闭后，show 只显示会被选中的候选版本。

- `-g`，`--generate`：自动重建包缓存，这是默认行为；用 --no-generate 可以关闭，强制直接使用现有缓存。

- `-n`，`--names-only`：让 search 只匹配包名和提供的虚拟包名，不去搜索冗长的描述字段。结果更精确，速度也更快。

- `--all-names`：让 pkgnames 输出所有名字，包括虚拟包和缺失的依赖，默认情况下这些会被省略。

- `--recurse`：让 depends 和 rdepends 递归展开，把牵连到的所有包都列出来（每个只列一次），适合查看完整的依赖树。

- `--installed`：把 depends 和 rdepends 的结果限制在当前已安装的包范围内，便于判断依赖关系是否已在本地满足。

- `--with-source` 文件名：把指定的文件当作额外的元数据来源，可重复多次。支持 .deb、.dsc、Sources、Packages 等文件，适合查询本地打包好的包而不必先放进仓库。

- `-c`，`--config-file`：指定额外的配置文件，程序先读取默认配置再读取该文件。

- `-o`，`--option`：临时设置任意配置项，写法是 -o 配置项=值，可多次使用。

- `--no-color`，`--color`：关闭或开启颜色输出。在支持的终端上默认开启，也可用 NO_COLOR 或 APT_NO_COLOR 环境变量禁用。

- `-v`，`--version`：显示 apt-cache 自身的版本号后退出。

- `-h`，`--help`：显示简短的用法说明后退出。''',
    examples: '''**重建软件包缓存**

缓存缺失或怀疑过期时，显式重建一次。

```bash
sudo apt-cache gencaches
```

此命令没有输出，执行完成后缓存即为最新。多数查询子命令在需要时会自动调用它，一般无需手动执行。

**按关键字搜索软件包**

search 在包名和描述里做不区分大小写的正则匹配。

```bash
apt-cache search "web server"
```

输出：

```
nginx - high performance web server
apache2 - Apache HTTP Server
lighttpd - fast and lightweight web server
```

每行左边是包名，中间以短横线分隔，右边是简短描述。多个关键字作为多个参数时会被"与"在一起匹配。

**只按包名搜索**

加 -n 跳过描述字段，只匹配包名，结果更精准。

```bash
apt-cache search --names-only nginx
```

输出：

```
nginx - high performance web server
nginx-common - small, high performance, free and open source web server
```

适合明确知道包名片段、只想找同名系列包的场景。

**查看软件包的详细信息**

show 显示包的完整记录，安装或移除前先看清细节。

```bash
apt-cache show nginx
```

输出（节选，可能包含多个版本，每个版本一段，用空行隔开）：

```
Package: nginx
Version: 1.18.0-6ubuntu14.4
Architecture: amd64
Priority: optional
Section: web
Origin: Ubuntu
Maintainer: Ubuntu Developers <ubuntu-devel-discuss@lists.ubuntu.com>
Installed-Size: 38
Depends: nginx-common (= 1.18.0-6ubuntu14.4)
Filename: pool/main/n/nginx/nginx_1.18.0-6ubuntu14.4_amd64.deb
Size: 210086
Description: high performance web server
 nginx is a small, high performance, free and open source web server.
Homepage: http://nginx.org/
```

逐字段解释：Package 是包名；Version 是该记录对应的版本；Architecture 是适用架构；Priority 是优先级（如 required、important、optional），影响安装时的默认取舍；Section 是软件分类；Origin 表示来源发行版；Maintainer 是维护者；Installed-Size 是安装后估算占用的磁盘空间（单位 KiB）；Depends 是运行时必须满足的依赖；Filename 是该包在仓库中的相对路径；Size 是下载的 .deb 文件字节数；Description 是描述，其下以空格开头的多行是详细说明；Homepage 是项目主页。若一个包有多个版本，show 会依次输出多段这样的记录。

**只看候选版本的记录**

加 --no-all-versions 后，show 只输出会被选中的候选版本那一段，避免多版本信息干扰。

```bash
apt-cache show --no-all-versions nginx
```

输出只包含一段记录，即 policy 中 Candidate 指向的那个版本。

**查看版本选择策略**

policy 是排查"为什么装的是这个版本"的利器。

```bash
apt-cache policy nginx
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
     1.16.1-1ubuntu1 500
        500 http://archive.ubuntu.com/ubuntu focal/main amd64 Packages
```

逐字段解释：Installed 是当前已安装的版本，若未安装显示为 (none)；Candidate 是 apt 默认会选中的候选版本，通常取优先级最高且不被 pin 限制的那个。Version table 是版本表，每行列出一个可用版本，行首的 *** 标记当前实际生效（已安装且为候选）的版本，紧跟的数字是该版本的优先级；下面缩进的行说明这个版本来自哪些源以及各来源的优先级，500 通常表示常规仓库，100 表示本机 /var/lib/dpkg/status 里已安装记录的状态，数值越高越优先。不带参数时，policy 会列出每个软件源的默认优先级。

**查看正向依赖**

depends 列出包运行时需要哪些其他包，以及每个依赖可由哪些包满足。

```bash
apt-cache depends nginx
```

输出：

```
nginx
  Depends: nginx-common
  Suggests: nginx-doc
  Conflicts: nginx-core
```

每项前面的类型（Depends、Suggests、Conflicts 等）说明关系强弱，冒号后是目标包名。加 -i 只保留重要依赖，加 --recurse 可递归展开到依赖的依赖。

**查看反向依赖**

rdepends 列出哪些包依赖指定的包，判断"卸载它会不会连累别的软件"时很有用。

```bash
apt-cache rdepends nginx
```

输出：

```
nginx
Reverse Depends:
  nginx-extras
  nginx-full
```

列出的是那些把 nginx 作为依赖的包。卸载 nginx 前看清这个列表，可以避免破坏其他软件。

**只看已安装包的反向依赖**

加 --installed 把结果限制在本机已安装的包，排除仓库里那些没装的包。

```bash
apt-cache rdepends --installed nginx
```

输出中只会保留确实装在本机、且依赖 nginx 的包，更贴近"卸载会不会出问题"的实际判断。

**查看所有可用版本表格**

madison 以表格形式列出某包的所有可用版本及来源。

```bash
apt-cache madison nginx
```

输出：

```
      nginx | 1.18.0-6ubuntu14.4 | http://archive.ubuntu.com/ubuntu jammy/main amd64 Packages
      nginx |     1.16.1-1ubuntu1 | http://archive.ubuntu.com/ubuntu focal/main amd64 Packages
```

三列依次是包名、版本、来源仓库。它默认只显示本机架构已获取索引的版本，适合快速比对不同发行版提供的版本。

**显示缓存统计信息**

stats 给出整个缓存的汇总数字，用来了解缓存规模和健康状况。

```bash
apt-cache stats
```

输出：

```
Total package names: 123456
Total package structures: 234567
  Normal packages: 110000
  Pure virtual packages: 500
  Single virtual packages: 1000
  Mixed virtual packages: 200
  Missing: 50
Total distinct versions: 200000
Total distinct descriptions: 150000
Total dependencies: 1800000
```

其中 Total package names 是缓存里的包名总数；Normal packages 是常规包；Pure virtual packages 是只被提供、没有实体包的虚拟名；Single virtual packages 是只有一个包提供的虚拟名；Mixed virtual packages 是既是真实包又被其他包提供的名字；Missing 是在依赖关系里被引用却没有任何包提供的名字，数量异常可能说明源没配全；Total distinct versions 和 Total dependencies 分别是不同版本数与依赖关系总数。

**查看包的版本与依赖详情**

showpkg 显示每个版本的依赖和被依赖情况，信息比 depends 更细致。

```bash
apt-cache showpkg nginx
```

输出（节选）：

```
Package: nginx
Versions:
1.18.0-6ubuntu14.4 (/var/lib/apt/lists/archive.ubuntu.com_ubuntu_dists_jammy_main_binary-amd64_Packages)
Reverse Depends:
  nginx-extras,nginx
Dependencies:
1.18.0-6ubuntu14.4 - nginx-common (= 1.18.0-6ubuntu14.4)
Provides:
1.18.0-6ubuntu14.4 -
```

Versions 列出可用版本，Reverse Depends 列出反向依赖，Dependencies 列出该版本的正向依赖，Provides 列出该包提供的虚拟功能。输出中括号里的长串是来源索引文件的位置。

**查看源码包信息**

showsrc 显示匹配的源码包记录。

```bash
apt-cache showsrc nginx
```

输出（节选）：

```
Package: nginx
Binary: nginx, nginx-common, nginx-core
Version: 1.18.0-6ubuntu14.4
Maintainer: Ubuntu Developers <ubuntu-devel-discuss@lists.ubuntu.com>
Build-Depends: debhelper (>= 12), libpcre3-dev, zlib1g-dev
Directory: pool/main/n/nginx
```

Binary 列出由该源码包构建出的二进制包，Build-Depends 是构建它所需的依赖，Directory 是源码在仓库中的目录。使用前需确认 sources.list 里已启用 deb-src 源，否则查不到源码记录。

**列出所有已知包名**

pkgnames 极快地列出 apt 认识的所有包名，可加前缀过滤，常用于补全脚本。

```bash
apt-cache pkgnames ssh
```

输出：

```
ssh
ssh-askpass
sshfs
sshguard
sshtunnel
```

每行一个包名。注意这里列出的包不一定都能下载或安装，虚拟包也会被包含在内；加 --all-names 可以把虚拟包和缺失依赖的名字也一并列出来。

**检查未满足的依赖关系**

unmet 列出缓存中所有未能被满足的依赖。

```bash
apt-cache unmet
```

输出形如：

```
Package libfoo1 has an unmet dependency on libbar2 (>= 2.0)
Package baz depends on missing package qux
```

每条指出哪个包依赖了谁、为什么没被满足。如果数量很多，往往意味着软件源没有配置完整或索引过期，先执行 apt update 再重新检查。

**用管道筛选查询结果**

apt-cache 的输出是纯文本，可以方便地交给其他命令处理。

```bash
apt-cache search --names-only \u0027^python3-\u0027 | head -n 10
```

这里用正则 \u0027^python3-\u0027 匹配以 python3- 开头的包名，再用 head 只取前 10 行。把 search 的结果配合 grep、awk、sort 等工具，可以构造出更灵活的查询。''',
  ),
  LinuxCommand(
    name: 'apt-get',
    category: CategoryId.package,
    function: 'Debian 系统经典底层的软件包管理命令',
    basicUsage: '''```bash
apt-get [选项] 子命令 [软件包...]
```

apt-get 是 Debian 系发行版里历史最悠久、最底层的软件包管理命令，几乎所有基于 APT 的工具最终都靠它来完成实际的安装与卸载工作。它的用法是把要执行的动作作为子命令放在前面，后面跟上操作对象，例如 apt-get install nginx 安装、apt-get remove nginx 卸载、apt-get update 更新索引。它的第一个参数必须是子命令，除非只是查看帮助或版本。

理解 apt-get 先要理解"软件源"和"索引"。系统从哪里下载软件包，由 /etc/apt/sources.list 文件以及 /etc/apt/sources.list.d/ 目录下的 .list、.sources 文件决定，这些文件里写着仓库的地址和发行版代号。apt-get update 的作用就是访问这些地址，把仓库里的软件包清单（索引）下载到本地 /var/lib/apt/lists 目录。索引只是一份目录，记录有哪些包、什么版本、依赖关系如何，并不包含软件包本身。所以 update 与 upgrade 是两回事：update 是"更新菜谱"，只刷新本地索引；upgrade 是"照着菜谱做菜"，根据已有索引把已安装的包升级到新版本。升级之前若不先 update，apt-get 看到的就是旧索引，自然查不到新版本。

安装与升级的分工也值得说清。install 针对明确指定的包，可安装新包也可升级已有包，并自动装上它依赖的其他包；upgrade 则把系统里所有已安装的包升级到索引中的新版，但它态度保守——绝不删除已安装的包，也不安装原本没有的新包，若某包的升级必须移除别的包，它就会跳过并报 hold back；dist-upgrade 更进一步，具备智能冲突解决能力，为了完成整体升级可以移除旧包、安装新依赖，功能强但也要更谨慎。remove 删除包但保留配置文件，purge 则连配置文件一并删除。autoremove 清理那些当初作为依赖自动安装、现在已无人需要的包。

安装时 apt-get 先从软件源下载 .deb 包到 /var/cache/apt/archives 缓存目录，再调用 dpkg 逐个解压和配置。缓存会随时间堆积，clean 清空所有已下载的包文件，autoclean 只清理那些已经过时、几乎不会再用的旧缓存。build-dep 子命令则专门安装构建某个源码包所需的编译依赖，是打包和源码编译场景的常用入口。

当依赖被破坏（例如某次安装中途失败留下半装包）时，apt-get -f install 是标准的修复手段，它会自动补齐缺失的依赖或清理损坏的包。还有一个常见现象是"锁文件冲突"：apt-get 运行期间会占用 /var/lib/dpkg/lock、/var/lib/apt/lists/lock 等锁文件，防止两个进程同时修改包数据库。如果提示 "Could not get lock"，通常意味着另一个 apt、apt-get、dpkg 或图形化的软件中心正在运行，应当等它结束，而不是粗暴删除锁文件；只有确认没有相关进程时，才考虑手动清理陈旧的锁。

相比面向交互的 apt，apt-get 的输出格式稳定、行为向后兼容，历来被大量脚本和自动化运维流程依赖。手工操作时用 apt 更舒服，写脚本时优先用 apt-get，需要查询信息时则用 apt-cache。''',
    options: '''- `-y`，`--yes`，`--assume-yes`：对所有提示自动回答"是"，无需人工确认即可继续。自动化脚本中的常客。但遇到改变 hold 状态、安装未认证包、移除 essential 包等严重情况，apt-get 仍会中止。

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

- `-h`，`--help`：显示简短的用法说明后退出。''',
    examples: '''**更新软件包索引**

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

下载内容包括 .dsc、.debian.tar 和.orig.tar 等源码文件，可用 source=版本 指定版本。同样需要 sources.list 中启用 deb-src 源。''',
  ),
  LinuxCommand(
    name: 'apt',
    category: CategoryId.package,
    function: 'Debian 及其衍生发行版统一的软件包管理命令行入口',
    basicUsage: '''```bash
apt [选项] 子命令 [软件包...]
```

apt 是终端里管理软件包最常用的入口，它把查询、安装、升级、卸载、清理等工作都用同一种语法组织起来。你只需告诉它要做什么（子命令）以及针对哪个或哪些软件包，apt 就会自动完成剩下的事情。它的第一个参数总是子命令，例如 apt install nginx 表示安装，apt remove nginx 表示卸载，apt search 关键字表示搜索，把想操作的包名跟在子命令后面即可。

使用 apt 时有一个前提：本机必须已经有一份来自软件源的最新软件包索引，apt 才知道有哪些包可以安装、有哪些新版本可以升级。因此日常流程通常是先执行 apt update 刷新索引，再执行安装或升级动作。索引保存的是软件源的"目录信息"，并不包含软件包本身，真正的 .deb 文件会在安装时按需从网络下载并缓存到本地。

安装时 apt 会替你打理依赖关系：它先分析目标软件包需要哪些其他包，把缺少的一并列进安装清单，征询确认后下载、解压并逐一配置。升级分为两种，apt upgrade 只把已安装的包更新到新版本、不会删除任何包，也不会安装原本没有的新包，比较保守；apt full-upgrade 则在必要时允许移除旧包、安装新依赖来完成整体升级，能力更强但也需要更谨慎。卸载时 apt remove 只删除程序文件而保留配置文件，apt purge 则连配置文件一起清除。

查询方面，apt search 按关键字在包名和描述里搜索，apt show 显示某个包的详细信息，apt list 可以按已安装、可升级等条件列出包，apt policy 则显示包来自哪个源、候选版本是什么以及各来源的优先级。这些子命令都不改变系统状态，可以放心使用。

还有一类子命令用于维护系统整洁。apt autoremove 会清除那些当初作为依赖被自动安装、如今已无人需要的包；apt clean 删除本地缓存里所有已下载的 .deb 文件，apt autoclean 只删除那些已经过时、几乎不可能再装回来的旧缓存。

作为面向交互的入口，apt 默认会显示进度、颜色和较友好的提示，读起来更舒服，但这种输出格式不保证在不同版本间完全一致。因此写进脚本反复运行时，通常改用行为更稳定、专为非交互设计的 apt-get 与 apt-cache；apt 本身更适合人手在终端里直接操作。''',
    options: '''- `-y`，`--yes`，`--assume-yes`：对所有确认提示自动回答"是"，让命令无需人工干预地继续执行。写脚本批量安装时几乎必加，但要清楚自己在装什么。需要注意，即使加了 -y，遇到打破 hold 状态、安装未认证包、移除 essential 包这类严重情况，apt 仍会停下来拒绝执行。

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

关于 apt 与 apt-get 的分工：apt 面向人，输出更友好、默认带进度条和颜色，并把 install、remove、search、show、list、policy 等常用能力整合在一个命令里，适合在终端里直接敲；apt-get 是更底层的经典工具，输出稳定、行为向后兼容，被大量脚本和自动化流程依赖。两者操作的是同一套软件源、同一份索引和同一个本地缓存，做的事本质上一致，区别主要在交互体验和稳定性取向。对于日常手工操作，优先用 apt；对于写进脚本、需要长期稳定输出的任务，优先用 apt-get（查询类则用 apt-cache）。''',
    examples: '''**刷新软件包索引**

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

clean 释放空间最彻底，autoclean 更温和，保留仍可能用到的包文件。两者都不影响已安装的软件。''',
  ),
  LinuxCommand(
    name: 'cmake',
    category: CategoryId.package,
    function: '根据构建配置文件生成跨平台构建系统并管理项目构建',
    basicUsage: '''```bash
cmake -S 源码目录 -B 构建目录 [选项]
cmake --build 构建目录 [选项]
```

cmake 通过一个名为 CMakeLists.txt 的配置文件来描述项目该怎么构建，然后根据当前平台生成对应的构建文件——在 Linux 上通常生成 Makefile，在 Windows 上可以生成 Visual Studio 工程，而配置文件本身不用改。这样同一份 CMakeLists.txt 就能在不同系统上构建同一个项目，这正是它"跨平台"的含义。你不需要手写平台相关的编译命令，只需告诉 cmake 项目有哪些目标、用到哪些源文件、需要链接什么库。

cmake 的典型流程分两步。第一步是配置：用 `cmake -S . -B build` 读取当前目录的 CMakeLists.txt，检查编译器和依赖，在 build 目录里生成构建系统。`-S` 指源码根目录，也就是放着顶层 CMakeLists.txt 的地方；`-B` 指构建目录，用来存放所有生成的文件和编译产物。把构建产物单独放进 build 目录（称为"外部构建"），可以保持源码目录干净，也方便同时维护多套不同配置的构建。第二步是构建：用 `cmake --build build` 调用刚才生成的构建系统去真正编译链接。这个写法不依赖底层生成器是 Makefile 还是别的工具，因此同样跨平台。

CMakeLists.txt 里是一系列命令。每个项目通常先用 `cmake_minimum_required` 声明所需的 cmake 最低版本，再用 `project` 给出项目名和语言，然后用 `add_executable` 或 `add_library` 定义要构建的目标并列出源文件。想设置编译标准、链接库等，可以用 `set` 和 `target_link_libraries`。构建时还能通过 `-D 变量=值` 传入参数，比如用 `-DCMAKE_BUILD_TYPE=Release` 选择发布构建。配置完成后若修改了 CMakeLists.txt，重新执行配置命令即可，cmake 会保留已有的缓存设置，只更新变化的部分。''',
    options: '''- `cmake_minimum_required(VERSION 3.10)`：声明项目所需的 cmake 最低版本，通常写在 CMakeLists.txt 的第一行。版本过低时 cmake 会报错，避免用到旧版本不支持的命令。

- `project(名称 [LANGUAGES C CXX])`：定义项目名称，并可指定启用的语言，默认启用 C 和 CXX（C++）。它还会设置一系列与项目相关的变量，是几乎每个 CMakeLists.txt 都有的命令。

- `add_executable(目标名 源文件...)`：定义一个可执行目标，并列出构成它的源文件。目标名就是最终生成的可执行文件名，源文件可以是 .c、.cpp 等多种类型。

- `set(变量 值)`：设置变量。最典型的用法是 `set(CMAKE_CXX_STANDARD 17)` 指定 C++ 标准，或配合 `CMAKE_CXX_STANDARD_REQUIRED ON` 要求严格满足该标准。

- `target_link_libraries(目标名 [PRIVATE|PUBLIC|INTERFACE] 库...)`：为指定目标链接库。库可以是系统库名、cmake 目标，或通过 `find_package` 引入的导入目标；关键字决定链接属性的传播方式，简单场景用 PRIVATE 即可。

- `-S 源码目录`：指定包含顶层 CMakeLists.txt 的源码根目录。`.` 表示当前目录。

- `-B 构建目录`：指定用于存放配置结果和构建产物的目录。该目录若不存在，cmake 会自动创建。

- `--build 构建目录`：执行构建，调用配置阶段生成的底层构建系统完成编译链接。可以配合 `--target` 构建特定目标、`--parallel` 并行构建。

- `-D 变量=值`：定义或覆盖 cmake 缓存变量，例如 `-DCMAKE_BUILD_TYPE=Release` 选择发布构建、`-DUSE_FEATURE=ON` 打开某个自定义开关。它可以多次使用，用来在不改 CMakeLists.txt 的情况下调整配置。

- `-G 生成器名称`：指定要生成的构建系统类型，例如 `-G "Ninja"` 或 `-G "Unix Makefiles"`。不指定时使用平台默认生成器，这是体现跨平台能力的一个选项。''',
    examples: '''**最小的 CMakeLists.txt**

一个能编译单个 C++ 源文件的最小配置，后续示例都基于它。

CMakeLists.txt 内容：

```
cmake_minimum_required(VERSION 3.10)
project(Hello)
add_executable(hello main.cpp)
```

把这三行保存为项目根目录下的 CMakeLists.txt，声明了最低版本、项目名，以及一个由 main.cpp 构成的可执行目标 hello。注意文件名大小写要写对，cmake 默认只认 CMakeLists.txt。

**配置并构建项目**

用两步命令完成从配置到生成可执行文件的过程。

```bash
cmake -S . -B build
cmake --build build
```

输出（因 cmake 版本和环境而异，节选）：

```
-- The C compiler identification is GNU 11.4.0
-- The CXX compiler identification is GNU 11.4.0
-- Detecting C compiler ABI info - done
-- Configuring done (0.0s)
-- Generating done (0.0s)
-- Build files have been written to: /path/to/proj/build
[ 50%] Building CXX object CMakeFiles/hello.dir/main.cpp.o
[100%] Linking CXX executable hello
[100%] Built target hello
```

第一段是配置阶段的输出，确认编译器并在 build 目录生成构建文件；第二段是构建阶段，显示编译和链接的进度。生成的可执行文件 hello 位于 build 目录下，可用 `./build/hello` 运行。

**指定 C++ 标准**

用 set 让项目按指定的 C++ 标准编译。

在 add_executable 之前加入：

```
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
```

这样编译器会按 C++17 标准编译。第二行要求严格满足该标准，若编译器不支持则直接报错，而不是悄悄回退到更低标准。代码用到 auto、lambda、结构化绑定等较新特性时，显式指定标准很有必要。

**指定构建类型**

用 -D 传入 CMAKE_BUILD_TYPE 选择 Debug 或 Release 构建。

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build
```

输出（节选）：

```
-- Configuring done (0.0s)
-- Generating done (0.0s)
-- Build files have been written to: /path/to/proj/build
[100%] Building CXX object CMakeFiles/hello.dir/main.cpp.o
[100%] Linking CXX executable hello
[100%] Built target hello
```

Debug 构建不带优化并包含调试信息，适合开发调试；Release 构建开启优化，适合发布。构建类型会改变实际传给编译器的选项，想切换时重新执行带 `-DCMAKE_BUILD_TYPE` 的配置命令即可。

**编译多个源文件**

在 add_executable 里列出多个源文件即可。

```
add_executable(app main.cpp foo.cpp bar.cpp)
```

cmake 会把这三个源文件都编译并链接成目标 app。源文件较多的项目还可以使用 `target_sources` 分批添加，或用变量把它们汇总后再传给 add_executable，避免命令过长。

**为目标链接库**

用 target_link_libraries 为目标链接系统库或导入目标。

```
find_package(Threads REQUIRED)
target_link_libraries(hello PRIVATE Threads::Threads)
```

这里通过 find_package 找到线程库，再链接到 hello 目标。cmake 会替你处理不同平台上链接线程库所需的差异，不必手写 -lpthread 之类的平台相关参数。链接你自己定义的库目标时写法相同，把库目标名放在库列表的位置即可。

**指定生成器**

用 -G 明确选择要生成的构建系统类型。

```bash
cmake -S . -B build -G "Ninja"
cmake --build build
```

输出（节选）：

```
-- The CXX compiler identification is GNU 11.4.0
-- Configuring done (0.0s)
-- Generating done (0.0s)
-- Build files have been written to: /path/to/proj/build
[2/2] Linking CXX executable hello
```

`-G "Ninja"` 让 cmake 生成 Ninja 构建文件，构建阶段的输出风格也随之不同（如 `[2/2]` 进度）。在别的平台上可以换成 "Unix Makefiles" 或 Visual Studio 的生成器名称，而 CMakeLists.txt 一个字都不用改，这正是跨平台构建的体现。''',
  ),
  LinuxCommand(
    name: 'dnf',
    category: CategoryId.package,
    function: '新一代 RPM 包管理器自动解析依赖并管理软件包',
    basicUsage: '''```bash
dnf [选项] 命令 [包名...]
```

dnf 是 yum 的继任者，全称 Dandified Yum，从 Fedora 以及 RHEL 8、Rocky Linux、AlmaLinux 等系统开始成为默认的包管理器。它保留了 yum 那种"给出包名、自动找齐依赖、成批安装"的使用方式，底层改用 libdnf 与 hawkey 完成依赖计算和查询，因此解析速度更快、占用内存更少，对依赖关系复杂的场景处理也更可靠。在不少新发行版上，输入 yum 实际上会转到 dnf，两者的常用命令写法大体一致。

dnf 的全局配置放在 /etc/dnf/dnf.conf，其中 [main] 段控制全局行为，例如 gpgcheck、installonly_limit、best、clean_requirements_on_remove 等；软件仓库的配置仍沿用 /etc/yum.repos.d/ 目录下的 .repo 文件，这与 yum 时代相同。dnf 会在元数据过期时自动刷新，所以没有单独的"先更新索引"步骤，但缓存出错时用 clean all 清理、再让它在下次操作时重建即可；需要强制刷新时可加 --refresh。临时使用某个仓库用 --enablerepo，临时跳过某个仓库用 --disablerepo，两者只影响当前这一次命令。

dnf 把每一次安装、升级、卸载都当作事务处理：先计算出完整的变更清单，展示给用户确认，然后一次性执行，并把结果记入事务历史。history 命令能列出、查看、撤销和重做这些事务，undo 可把某次误操作的影响反过来，rollback 则把系统恢复到某个事务之前的状态。这一机制让批量变更有了回退余地，是日常运维里非常值得养成的使用习惯。

DNF5 是用 C++ 重写的新版本，从 Fedora 41 起作为默认版本，命令层面做了一些调整，使用时要注意区分。最明显的是包组写法从旧的 dnf groupinstall 改为 dnf group install；启用或禁用仓库从 dnf config-manager --set-enabled 改为 dnf config-manager setopt 仓库id.enabled=1；原本属于插件的 repoquery 被并入了核心命令；模块化相关命令在逐步退场。常用操作如 install、remove、upgrade、list、search、info、provides、history 等在两代之间行为基本一致，但遇到写法不通时先确认系统用的是 DNF4 还是 DNF5，可用 dnf --version 查看。''',
    options: '''- `install`：安装一个或多个包及其依赖，写法 dnf install 包名。直接跟本地 .rpm 文件路径也能安装并解析依赖，旧的 localinstall 写法已不建议再使用。

- `remove`：卸载一个或多个包，写法 dnf remove 包名。默认会连带删除仅因依赖它而安装的包，若要保留这些依赖可加 --noautoremove。

- `erase`：remove 的同义命令，作用完全相同。

- `update`：升级指定的包或全部包，写法 dnf update [包名]。在多数系统上它与 upgrade 是同一个命令的旧名称。

- `upgrade`：升级包到仓库中的新版本，不跟包名时升级整个系统，是当前更常用的写法。升级涉及内核、核心库后通常需要重启才能完全生效。

- `upgrade-minimal`：只升级那些能修复可能影响当前系统问题的更新，在需要尽快修复安全漏洞又要减少变更面时很有用。

- `distro-sync`：把已安装的包与当前仓库中的版本对齐，必要时包含降级。用于系统从旧仓库切换到新仓库后消除版本漂移，执行前应先看清将要变更的包清单。

- `check-update`：列出所有有新版可用的包而不做改动，存在可用更新时返回码为 100，适合脚本中判断是否要升级。

- `list`：列出包，写法 dnf list [installed|available|upgrades]。installed 看已安装，available 看仓库可装，upgrades 看可升级，支持 glob 通配与 --showduplicates 显示仓库里的多个版本。

- `search`：按关键字在包名和摘要中搜索，写法 dnf search 关键字。记不清准确包名时先用它找候选。

- `info`：显示包的版本、发行号、架构、大小、来源仓库、许可证和描述等信息，写法 dnf info 包名。

- `provides`、`whatprovides`：查询某个文件或能力由哪个包提供，写法 dnf provides 路径或特性。对尚未安装的包也能查出结果，是定位"哪个包提供某命令"的首选方式。

- `repolist`：列出仓库，写法 dnf repolist [all|enabled|disabled]，显示仓库 id、名称和包数量。加 -v 还会显示 baseurl、过期时间等细节。

- `repoinfo`：显示某个仓库的详细信息，如 mirrorlist、gpgkey、元数据过期时间等。

- `group`：管理包组，写法 dnf group list、dnf group install 组名、dnf group remove 组名、dnf group info 组名。DNF5 用 dnf group install 取代了旧的 dnf groupinstall 形式。

- `history`：查看或操作事务历史，写法 dnf history [list|info|undo|redo|rollback]。list 列出事务编号，info 看某次详情，undo 撤销某次事务，redo 重做，rollback 回滚到指定事务之前的状态。

- `clean`：清理缓存，写法 dnf clean [all|metadata|packages|expire-cache|rpmdb|plugins]。all 清空全部缓存，缓存损坏导致取包失败时先清它。

- `makecache`：预先下载仓库元数据到本地缓存，换源后执行一次可减少后续命令的等待。

- `autoremove`：删除当初作为依赖安装、如今已无人需要的包，用于回收磁盘空间。执行前应看清清单，避免误删手动要用却未被正确标记为手装的包。

- `reinstall`：重新安装当前版本的包，可修复被损坏或误删的受管文件。

- `download`：只下载包而不安装，默认保存到当前目录，也可用 --destdir 指定位置，便于离线分发。

- `--refresh`：执行前把仓库元数据标记为过期，强制重新下载。怀疑本地元数据太旧导致找不到新版本时使用，代价是多花一点下载时间。

- `--best`、`-b`：强制事务选用最佳版本的候选包，即使这会牵连更多变更。默认开启时行为接近；配合 --nobest 可放宽限制，允许退而求其次以让依赖解析成功。

- `--setopt`：临时设置任意配置项或仓库选项，写法 --setopt=选项=值，例如 --setopt=installonly_limit=5。DNF5 中启用或禁用仓库也改用它的语法，如 --setopt=仓库id.enabled=1。

- `--enablerepo`：临时启用指定 id 的仓库，接受逗号分隔的多个 id 或通配符，可重复指定。只对当前命令生效，不修改配置文件。

- `--disablerepo`：临时禁用指定 id 的仓库，规则与 --enablerepo 相同。它与 --repo 互斥，排查某个仓库引起的冲突时很方便。

- `-y`, `--assumeyes`：对所有提问自动回答"是"，适用于脚本与批量部署。与之相对 --assumeno 自动回答"否"。

- `-q`, `--quiet`：静默模式，只输出必要信息，便于在脚本里提取结果。

- `-v`, `--verbose`：输出更详细的过程信息，排查安装失败时打开它。

- `--allowerasing`：允许在解决依赖时删除已安装的包来化解冲突。它会放宽默认限制，执行前务必看清将被删除的包。

- `--skip-broken`：跳过因依赖问题无法处理的包，继续完成其余操作，而不是整体失败。

- `--nogpgcheck`：跳过 GPG 签名校验，只应作为密钥缺失时的临时手段，长期使用应先正确配置并导入公钥。

- `--downloadonly`：只下载包不安装，结果放入缓存目录，常与 --destdir 配合指定保存路径。

- `-c`, `--config`：指定替代的配置文件，而非默认的 /etc/dnf/dnf.conf。''',
    examples: '''**安装指定的软件包**

dnf install 会列出完整变更方案，确认后下载并安装。

```bash
dnf install nginx
```

输出：

```
Last metadata expiration check: 0:15:32 ago on Mon 22 Nov 2026 09:00:00 AM CST.
Dependencies resolved.
================================================================================
 Package             Architecture  Version               Repository      Size
================================================================================
Installing:
 nginx               x86_64        1:1.20.1-14.el9       appstream       77 k
Installing dependencies:
 nginx-filesystem    noarch        1:1.20.1-14.el9       appstream       23 k
 nginx-core          x86_64        1:1.20.1-14.el9       appstream      1.0 M

Transaction Summary
================================================================================
Install  3 Packages

Total download size: 1.1 M
Installed size: 3.2 M
Is this ok [y/N]: y
Downloading Packages:
(1/3): nginx-filesystem-1.20.1-14.el9.noarch.rpm    58 kB/s |  23 kB     00:00
(2/3): nginx-1.20.1-14.el9.x86_64.rpm              190 kB/s |  77 kB     00:00
(3/3): nginx-core-1.20.1-14.el9.x86_64.rpm         2.1 MB/s | 1.0 MB     00:00
--------------------------------------------------------------------------------
Total                                               2.3 MB/s | 1.1 MB     00:00
Running transaction check
Running transaction test
Transaction test succeeded.
Running transaction
  Installing : nginx-filesystem-1:1.20.1-14.el9.noarch                    1/3
  Installing : nginx-core-1:1.20.1-14.el9.x86_64                          2/3
  Installing : nginx-1:1.20.1-14.el9.x86_64                               3/3
  Verifying  : nginx-filesystem-1:1.20.1-14.el9.noarch                    1/3
  Verifying  : nginx-core-1:1.20.1-14.el9.x86_64                          2/3
  Verifying  : nginx-1:1.20.1-14.el9.x86_64                               3/3

Installed:
  nginx-1:1.20.1-14.el9.x86_64
  nginx-core-1:1.20.1-14.el9.x86_64
  nginx-filesystem-1:1.20.1-14.el9.noarch

Complete!
```

开头的 Last metadata expiration check 说明本次用的是多久以前刷新的元数据；Dependencies resolved 表示依赖已经算清。表格中 Package 是包名，Architecture 是架构，Version 里的 1: 是版本 epoch，Repository 是来源仓库，Size 是下载大小；Installing 是要安装的包，Installing dependencies 是被连带装上的依赖。Transaction Summary 汇总变更数量与下载、安装占用空间，Is this ok 等待确认。接下来 Downloading Packages 显示各包的下载速度与耗时，Running transaction check/test 是事务的检查与预演，Installing 与 Verifying 依次安装并校验每个包。最后的 Installed 段列出成功装上的包，Complete! 表示全部完成。

**列出已配置的软件仓库**

repolist 显示当前启用的仓库，是确认软件来源的第一步。

```bash
dnf repolist
```

输出：

```
repo id                          repo name                                        status
appstream                        Rocky Linux 9 - AppStream                        6,671
baseos                           Rocky Linux 9 - BaseOS                           2,185
extras                           Rocky Linux 9 - Extras                             514
```

repo id 是仓库的唯一标识，用在 --enablerepo、--disablerepo 等选项中；repo name 是仓库描述；status 是该仓库当前可用包的数量。加 all 可以连未启用的仓库一起显示， disabled 只显示被禁用的，加 -v 则输出 baseurl、过期时间等更详细的信息。

**卸载软件包**

dnf remove 会列出将被删除的包及其依赖，确认后执行。

```bash
dnf remove nginx
```

输出节选：

```
Dependencies resolved.
================================================================================
 Package             Architecture  Version               Repository      Size
================================================================================
Removing:
 nginx               x86_64        1:1.20.1-14.el9       @appstream     1.1 M
Removing dependent packages:
 nginx-core          x86_64        1:1.20.1-14.el9       @appstream     3.2 M
 nginx-filesystem    noarch        1:1.20.1-14.el9       @appstream      0.0

Transaction Summary
================================================================================
Remove  3 Packages

Freed space: 4.3 M
Is this ok [y/N]: y
...
Complete!
```

Remove 段列出指定卸载的包，Removing dependent packages 列出因失去依赖而一并移除的包，Freed space 是预计释放的空间。若希望保留这些依赖，可加 --noautoremove，随后再用 mark 命令把需要的包标记为用户手装。

**升级所有软件包**

upgrade 在不跟包名时升级系统中有新版的全部包。

```bash
dnf upgrade -y
```

输出节选：

```
Last metadata expiration check: 0:35:10 ago on Mon 22 Nov 2026 08:40:22 AM CST.
Dependencies resolved.
================================================================================
 Package       Architecture  Version                  Repository        Size
================================================================================
Upgrading:
 glibc         x86_64        2.34-60.el9_3            baseos           2.1 M
 glibc-common  x86_64        2.34-60.el9_3            baseos           1.3 M
 openssl       x86_64        1:3.0.7-6.el9_3          baseos           1.1 M

Transaction Summary
================================================================================
Upgrade  3 Packages

Total download size: 4.5 M
...
Complete!
```

Upgrading 段是要升级的包，Version 中显示将升级到的目标版本。-y 免去了逐次确认，适合在维护窗口里批量打补丁；升级内核或核心库之后通常需要重启。

**强制刷新元数据后升级**

--refresh 让 dnf 先丢弃本地元数据、重新下载，再执行后续动作。

```bash
dnf --refresh upgrade nginx
```

输出开头：

```
Repository extras is listed more than once in the configuration
CentOS Stream 9 - BaseOS                         3.1 MB/s | 2.7 MB     00:00
CentOS Stream 9 - AppStream                      4.5 MB/s | 8.1 MB     00:01
Last metadata expiration check: 0:00:03 ago on Mon 22 Nov 2026 09:30:00 AM CST.
Dependencies resolved.
...
```

先看到各仓库元数据的下载进度，随后的 Last metadata expiration check 只有几秒，说明刷新已生效。当刚发布的新版本查不到、怀疑本地缓存太旧时用它最直接，代价是每次都会多花下载时间。

**只检查可用更新**

check-update 只列出可升级的包，不对系统做任何改动。

```bash
dnf check-update
```

输出节选：

```
Last metadata expiration check: 0:05:12 ago on Mon 22 Nov 2026 09:00:00 AM CST.

glibc.x86_64                    2.34-60.el9_3                   baseos
kernel.x86_64                   5.14.0-362.24.1.el9_3           baseos
openssl.x86_64                  1:3.0.7-6.el9_3                 baseos
```

每行是可升级的包、目标版本和来源仓库；没有可用更新时这些行为空。命令在存在更新时返回码为 100，脚本里可据此判断是否触发升级流程。

**把系统同步到仓库当前版本**

distro-sync 让已安装的包与仓库中的版本完全对齐，必要时包含降级。

```bash
dnf distro-sync
```

输出节选：

```
Dependencies resolved.
================================================================================
 Package        Architecture  Version                 Repository      Size
================================================================================
Downgrading:
 somepkg        x86_64        1.2-1.el9               baseos          500 k
Upgrading:
 otherpkg       x86_64        2.5-3.el9               appstream       320 k

Transaction Summary
================================================================================
Downgrade  1 Package
Upgrade    1 Package
...
Is this ok [y/N]:
```

可以看到它同时产生 Downgrading 和 Upgrading 两类动作。仓库内容发生大变动或系统从旧源切到新源后，用它消除版本漂移；由于包含降级，执行前必须仔细核对清单。

**列出软件包**

list 可按安装状态筛选包。

```bash
dnf list installed \u0027nginx*\u0027
```

输出：

```
Installed Packages
nginx.x86_64                1:1.20.1-14.el9                 @appstream
nginx-core.x86_64           1:1.20.1-14.el9                 @appstream
nginx-filesystem.noarch     1:1.20.1-14.el9                 @appstream
```

三列依次是包名与架构、版本发行号、来源仓库，来源前带 @ 表示已经安装。把 installed 换成 available 可看仓库里可装但未装的包，换成 upgrades 则只看可升级的包。

**按关键字搜索包**

search 在包名和摘要信息中做模糊匹配。

```bash
dnf search nginx
```

输出节选：

```
============================= Name & Summary Matched: nginx =============================
nginx.x86_64 : A high performance web server and reverse proxy server
nginx-filesystem.noarch : The basic directory layout for the Nginx server
nginx-mod-http-geoip.x86_64 : Nginx HTTP geoip module
```

Name & Summary Matched 表示按名称或摘要匹配，每条给出包名和一句话说明。想进一步看某个包的完整描述，接一条 dnf info 包名 即可。

**查看包的详细信息**

info 给出包的完整元数据。

```bash
dnf info nginx
```

输出：

```
Available Packages
Name         : nginx
Version      : 1.20.1
Release      : 14.el9
Architecture : x86_64
Size         : 77 k
Source       : nginx-1.20.1-14.el9.src.rpm
Repository   : appstream
Summary      : A high performance web server and reverse proxy server
URL          : https://nginx.org
License      : BSD
Description  : nginx is a web server and a reverse proxy server for HTTP, SMTP,
             : POP3 and IMAP protocols.
```

Name、Version、Release、Architecture 标识包的身份；Size 是下载大小；Source 是对应的源码包；Repository 指出来自哪个仓库；Summary 是一句话概述，Description 是详细说明，License 与 URL 给出许可证和项目主页。

**按文件反查所属包**

provides 能查出文件或能力由哪个包提供，目标包不必已安装。

```bash
dnf provides \u0027*/bin/htpasswd\u0027
```

输出节选：

```
Last metadata expiration check: 0:12:41 ago on Mon 22 Nov 2026 09:00:00 AM CST.
httpd-tools-2.4.62-1.el9.x86_64 : Tools for use with the Apache HTTP Server
Repo        : appstream
Matched from:
Filename    : /usr/bin/htpasswd
```

Matched from 下方的 Filename 指出匹配到的路径，据此知道 htpasswd 命令来自 httpd-tools 包。whatprovides 是它的同义写法。

**清理不再需要的依赖**

autoremove 删除当初作为依赖装进来、如今已无人需要的包。

```bash
dnf autoremove
```

输出节选：

```
Dependencies resolved.
================================================================================
 Package        Architecture  Version            Repository      Size
================================================================================
Removing:
 libfoo         x86_64        1.0-3.el9          @appstream      210 k

Transaction Summary
================================================================================
Remove  1 Package

Freed space: 210 k
Is this ok [y/N]:
```

Removing 段列出将被清理的包，确认后释放相应空间。执行前应核对清单，防止某个实际在用的包因标记不当而被误删。

**管理包组**

group 命令把一组相关软件作为整体安装或卸载。

```bash
dnf group list
```

输出：

```
Available Groups:
   Console Internet Tools
   Development Tools
   Graphical Administration Tools
   Legacy UNIX Compatibility
   Scientific Support
Installed Groups:
   Core
```

Available Groups 是可安装但尚未安装的组，Installed Groups 是已安装的组。安装用 dnf group install \u0027Development Tools\u0027，查看组内包含哪些包用 dnf group info \u0027Development Tools\u0027。注意 DNF5 采用这种带空格的新写法，旧的 dnf groupinstall 不再可用。

**查看事务历史**

history 为每次变更分配编号并记录详情。

```bash
dnf history list
```

输出：

```
ID     | Command line             | Date and time    | Action(s)      | Altered
-------------------------------------------------------------------------------
     8 | install nginx            | 2026-11-22 09:30 | Install        |    3
     7 | upgrade                  | 2026-11-22 08:40 | Upgrade        |    3 EE
     6 | remove httpd             | 2026-11-20 15:12 | Remove         |    2
     5 | install -y vim           | 2026-11-18 10:05 | Install        |    1
```

ID 是事务编号，Command line 是当时执行的命令，Date and time 是时间，Action(s) 是动作类型，Altered 是变更包数；结尾的 EE 表示有脚本报错等异常，需要留意。想看某次事务具体改了什么，用 dnf history info 编号。

**撤销某次事务**

history undo 把指定编号的事务反向执行，是误操作后的补救办法。

```bash
dnf history undo 8
```

输出节选：

```
Undoing transaction 8, from Sun Nov 22 09:30:00 2026
    Install nginx-1:1.20.1-14.el9.x86_64
    Install nginx-core-1:1.20.1-14.el9.x86_64
    Install nginx-filesystem-1:1.20.1-14.el9.noarch
Dependencies resolved.
...
Remove  3 Packages
Is this ok [y/N]:
```

它把事务 8 中安装的包卸载，从而撤销那次安装。redo 会重做该事务，rollback 会把编号之后的所有事务一并撤销。执行回滚前先用 dnf history info 看清细节，并注意配置文件的改动通常不在回滚范围内。

**清理缓存数据**

clean 按类型清理本地缓存，all 表示全部清理。

```bash
dnf clean all
```

输出：

```
18 files removed
```

输出是删除的文件数量，没有更多提示。元数据损坏、下载校验失败或仓库切换后出现取包异常时，先执行它再重试往往能解决问题；代价是下次操作会重新下载元数据。

**临时启用或禁用仓库**

--enablerepo 与 --disablerepo 只对当前命令生效，不会写入配置。

```bash
dnf --enablerepo=epel --disablerepo=updates install htop
```

输出节选：

```
EPEL Repository                                  3.2 MB/s | 1.3 MB     00:00
Dependencies resolved.
================================================================================
 Package      Architecture  Version          Repository      Size
================================================================================
Installing:
 htop         x86_64        3.2.2-1.el9      epel            120 k
...
Is this ok [y/N]:
```

这里临时打开 epel、关掉 updates，再从 epel 安装 htop。两个选项都支持逗号分隔多个仓库 id 或通配符，并可重复书写，适合只从指定仓库取包的场合。

**选用最佳版本候选**

--best 要求事务尽量选最佳版本的包，即使会带来更多变更。

```bash
dnf --best upgrade openssl
```

输出节选：

```
Dependencies resolved.
================================================================================
 Package     Architecture  Version                Repository      Size
================================================================================
Upgrading:
 openssl     x86_64        1:3.0.7-6.el9_3        baseos         1.1 M
Upgrading:
 openssl-libs x86_64       1:3.0.7-6.el9_3        baseos         1.5 M

Transaction Summary
================================================================================
Upgrade  2 Packages
...
```

可以看到为满足最佳版本的依赖关系，openssl-libs 被一并升级。默认配置通常已经启用 best；当依赖解析因版本限制失败时，可尝试 --nobest 放宽约束，让 dnf 退而选择次优但可安装的组合。

**临时覆盖配置项**

--setopt 在不改动配置文件的前提下覆盖某项设置。

```bash
dnf --setopt=installonly_limit=5 install kernel
```

输出节选：

```
Dependencies resolved.
================================================================================
 Package    Architecture  Version                 Repository   Size
================================================================================
Installing:
 kernel     x86_64        5.14.0-362.30.1.el9_3   baseos       1.2 M

Transaction Summary
================================================================================
Install  1 Package
...
```

这里把 installonly_limit 临时改为 5，表示允许保留更多旧内核。DNF5 中启用或禁用仓库也走这个选项，例如 --setopt=epel.enabled=1。临时覆盖只作用于当前命令，想永久生效应修改 /etc/dnf/dnf.conf 或对应的 .repo 文件。''',
  ),
  LinuxCommand(
    name: 'dpkg',
    category: CategoryId.package,
    function: 'Debian 系统中底层安装与管理本地软件包的工具',
    basicUsage: '''```bash
dpkg [选项] 动作 [参数...]
```

dpkg 是 Debian 软件包体系里最底层的管理工具，它直接对单个 .deb 文件以及本机的包数据库进行操作。和会从软件源自动下载、自动解决依赖的上层工具不同，dpkg 只认你明确交给它的包名或 .deb 文件，缺少依赖时它只会报错，不会自己去找来装上。因此它常被用来安装本地下载好的包、查询某个包的状态，或者在上层工具出问题时做底层的修复。

dpkg 的动作由一个选项参数指定，例如 -i 安装、-r 卸载、-P 清除、-l 列出、-s 查询状态、-L 列出包内文件、-S 反查文件属于哪个包。动作不同，后面的参数意义也不同：安装类动作跟的是 .deb 文件路径，查询类动作跟的是包名或文件名模式，还可以配合通配符一次性匹配多个包。

安装一个 .deb 包时，dpkg 会按步骤完成：先解出控制信息，依次执行旧包的 prerm、新包的 preinst 脚本，把新文件解包到系统（必要时备份旧文件），再执行旧包的 postrm，最后运行新包的 postinst 完成配置。卸载分两级，-r（remove）删除安装的文件但保留配置文件，-P（purge）则连同配置文件一起删除。当某个包处于"已解包但未配置"的中间状态时，--configure 可以把配置步骤补完，加 -a（--pending）则一次性配置所有处于这种待定状态的包。

查询是 dpkg 的另一大用途。-l 列出包并附带简短状态标记，-s 显示某个包在数据库中的完整记录，-L 列出某个包装到系统里的所有文件，-S 反过来告诉你某个文件属于哪个包，-c 列出 .deb 包内包含的文件而不安装，-V 校验已安装文件是否被改动。--print-architecture 显示本机架构（如 amd64），在混合架构环境下很有用。

理解 dpkg 输出的关键是包状态前面的两到三个字母标记。以 dpkg -l 为例，每个包前面的标记由几位组成：第一位表示"期望状态"（你希望拿它怎么办），第二位表示"当前状态"（它实际上处于什么状态），第三位若有值则是错误标记。常见组合中，ii 表示"期望安装、当前已安装"，也就是正常装好；rc 表示"期望删除、只剩配置文件"，即包已卸载但配置残留；iU 表示"期望安装、已解包但未配置"，属于尚未完成的中间状态。状态码中大写字母通常意味着有问题，需要留意。

dpkg 的操作会修改系统关键数据库，通常需要 root 权限。它内置锁机制防止并发修改；如果提示锁被占用，多半是有其他包管理进程正在运行，应等它结束而不是强行删锁。''',
    options: '''- `-i`，`--install` 软件包文件：安装指定的 .deb 文件。若配合 -R（--recursive），参数应为目录，dpkg 会递归处理其中的所有 .deb 文件。安装时会解包并配置软件包。

- `--unpack` 软件包文件：只解包,不立即配置软件包。用于需要分阶段处理的场景。

- `--configure` 包名\\|-a\\|--pending：配置已解包但尚未配置的包。当安装中途失败留下 iU 这样的状态时，用 dpkg --configure -a 可以把所有待配置的包一次性配置完。想重新配置已装好的包应使用 dpkg-reconfigure。

- `-r`，`--remove` 包名\\|-a\\|--pending：移除已安装的包，但保留配置文件和其他数据。执行顺序是 prerm、删除文件、postrm。

- `-P`，`--purge` 包名\\|-a\\|--pending：彻底清除包，包括配置文件。若包尚未移除，会先移除再清除。

- `-l`，`--list` [模式]：列出匹配模式的包及其状态。支持通配符，模式最好用引号包住以免被 shell 先行展开。不带参数时列出数据库中除已清除外的所有包。

- `-s`，`--status` 包名：报告指定包在状态数据库中的完整记录，包括状态、版本、依赖、描述等字段。

- `-L`，`--listfiles` 包名：列出由该包安装到系统中的文件清单。

- `-S`，`--search` 文件名模式：在已安装包中查找哪个包提供了匹配的文件，是"这个文件是谁装的"这类问题的答案。

- `-c`，`--contents` 软件包文件：列出 .deb 包内包含的文件，不实际安装。

- `-x`，`--extract` 软件包文件 目录：把 .deb 包内的文件解包到指定目录，不安装、不配置。 -X（--vextract）类似，但会同时显示解出的文件名。

- `-V`，`--verify` [包名]：校验已安装包的文件与数据库中记录的元数据是否一致，主要检查 md5sum，用于发现文件是否被意外改动。它不是安全加固意义上的验证。

- `-C`，`--audit`：检查包数据库的一致性和完整性，找出部分安装、控制信息缺失或错误等问题，并给出修复建议。

- `-b`，`--build` 目录 [归档文件]：由目录内容构建一个 .deb 包，是 dpkg-deb 的前端功能。

- `-I`，`--info` 软件包文件：显示 .deb 包的控制信息（如包名、版本、依赖），不安装。

- `-f`，`--field` 软件包文件 [字段...]：显示 .deb 包 control 文件中指定字段的内容。

- `--print-architecture`：打印 dpkg 安装包所使用的架构，例如 amd64、arm64。

- `--print-foreign-architectures`：逐行列出系统允许安装的额外（foreign）架构。

- `--add-architecture` 架构：添加一个允许安装包的目标架构；--remove-architecture 则移除一个额外架构（本机自身架构不能移除）。

- `--compare-versions` 版本1 操作符 版本2：比较两个版本号，条件成立返回 0，否则返回 1。支持 lt、le、eq、ne、ge、gt 等操作符，常用于脚本中判断版本新旧。

- `--get-selections`：输出所有包的选择状态（install、hold、deinstall、purge），常与 --set-selections 配合做批量状态迁移。

- `--set-selections`：从标准输入读取"包名 状态"格式的内容并设置选择状态，用于批量标记包的安装/删除意图。

- `-R`，`--recursive`：递归处理指定目录及其子目录中的 .deb 文件，需与 -i、-A、--unpack 等动作搭配。

- `-G`，`--refuse-downgrade`：若同包已有更新版本安装，则不安装较旧的版本，避免降级。

- `-E`，`--skip-same-version`：若相同版本和架构的包已经安装，则跳过不再重复安装。

- `-O`，`--selected-only`：只处理那些被选择安装的包。

- `-B`，`--auto-deconfigure`：移除某包时，自动对依赖它的已安装包执行反配置。

- `--no-act`，`--dry-run`，`--simulate`：只模拟、不实际改动系统。注意要写在动作参数之前。用于预演 impact。

- `--ignore-depends=` 包名：忽略对指定包的依赖检查，仅专家在特殊情况下使用。

- `--force-` 某行为 / `--no-force-` 某行为：强制或拒绝某些默认被禁止的行为（如 depends、conflicts、overwrite 等）。功能强大但危险，误用可能破坏整个系统。

- `--admindir=` 目录：指定 dpkg 管理数据库所在目录，默认是 /var/lib/dpkg。

- `--root=` 目录：设定根目录，同时调整安装目录和管理数据库的位置，常用于在另一套文件系统上操作。

- `--log=` 文件：把状态变化写入指定日志文件，默认写到 /var/log/dpkg.log。

- `-D`，`--debug=` 位掩码：开启调试输出，不同数值位对应进度、脚本调用、依赖、触发器等不同信息。

- `-v`，`--version`：显示 dpkg 自身的版本号后退出。

- `-h`，`--help`：显示简短的用法说明后退出。

dpkg 与 apt 的关系可以这样理解：dpkg 是地基，apt 是盖在上面的楼层。dpkg 只管单个本地包的安装、卸载、解包和数据库维护，不会自动下载、更不会自动解决依赖；apt（以及 apt-get、apt-cache）在它之上工作，负责从软件源下载包、计算依赖、组织好一整套操作，最后仍然调用 dpkg 去真正落盘执行。换句话说，apt update 刷新索引、apt install 算好依赖并下载，具体把文件装进系统这一步还是 dpkg 完成的。日常安装软件用 apt 省心；当你手里有一个现成的 .deb 文件、或者需要查询包状态、修复半装包时，就直接用 dpkg。理解了两者的分工，遇到依赖报错时也能判断该找 apt 还是找 dpkg 处理。''',
    examples: '''**安装本地 .deb 软件包**

当你从网上下载了一个 .deb 文件时，用 dpkg -i 直接安装它。

```bash
sudo dpkg -i nginx_1.18.0-6ubuntu14.4_amd64.deb
```

输出：

```
Selecting previously unselected package nginx.
(Reading database ... 123456 files and directories currently installed.)
Preparing to unpack nginx_1.18.0-6ubuntu14.4_amd64.deb ...
Unpacking nginx (1.18.0-6ubuntu14.4) ...
Setting up nginx (1.18.0-6ubuntu14.4) ...
```

Selecting 是选中待装的包，Reading database 是读取当前系统已装文件的数据库，Preparing to unpack 与 Unpacking 是解包阶段，Setting up 是运行脚本完成配置。注意 dpkg -i 不会自动安装缺失的依赖，若报依赖错误，可随后执行 sudo apt-get -f install 来补齐。

**卸载软件包（保留配置）**

用 -r 移除包，但保留配置文件，方便日后恢复。

```bash
sudo dpkg -r nginx
```

输出：

```
(Reading database ... 123456 files and directories currently installed.)
Removing nginx (1.18.0-6ubuntu14.4) ...
```

Removing 表示正在删除包的文件。执行后用 dpkg -l nginx 查看，会看到状态变成 rc（已删除、配置残留）。

**彻底清除软件包及配置**

用 -P 连配置文件一起删除，不留残余。

```bash
sudo dpkg -P nginx
```

输出中会显示 Removing 与 Purging 配置的过程。清除后包状态变为 pn（未安装、期望清除）或从列表中消失。

**配置未完成安装的包**

安装被中断、包处于已解包未配置状态时，用 --configure 补完配置。

```bash
sudo dpkg --configure nginx
```

若想一次性配置所有处于待定状态的包，用 --configure -a：

```bash
sudo dpkg --configure -a
```

这在系统更新中途断电、留下大量 iU、iF 状态包时是标准的修复命令。

**列出所有软件包及其状态**

dpkg -l 是查看包状态最常用的方式。

```bash
dpkg -l
```

输出（节选）：

```
Desired=Unknown/Install/Remove/Purge/Hold
| Status=Not/Inst/Conf-files/Unpacked/halF-conf/Half-inst/trig-aWait/Trig-pend
|/ Err?=(none)/Reinst-required (Status,Err: uppercase=bad)
||/ Name           Version        Architecture Description
+++-==============-==============-============-===================================
ii  nginx          1.18.0-6u...   amd64        high performance web server
rc  telnet         0.17-24        amd64        basic telnet client
iU  halfpkg        1.0-1          amd64        a half configured package
```

开头几行是图例，解释每个状态字母的含义。每行前面的标记由几列组成：第一位是期望状态（u 未知、i 安装、h 保持、r 删除、p 清除），第二位是当前状态（n 未安装、c 仅剩配置、H 半安装、U 已解包、F 半配置、W 等待触发器、t 触发器待处理、i 已安装），第三位是错误标记（空表示无、R 表示需要重装）。据此可以解读：ii 表示已正常安装；rc 表示已删除但配置文件还在；iU 表示期望安装、已解包但还没配置，属于需要修复的中间状态。标记中出现大写字母通常意味着包有问题。Name、Version、Architecture、Description 分别是包名、版本、架构和简短描述。

**只列出已安装的包**

结合 grep 过滤出状态为 ii 的包。

```bash
dpkg -l | grep \u0027^ii\u0027
```

输出只包含以 ii 开头的行，即正常安装的包。换成 grep \u0027^rc\u0027 则可找出那些已删除但留有配置残留的包，便于进一步清理。

**查看某个包的详细状态**

dpkg -s 显示包在数据库中的完整记录。

```bash
dpkg -s nginx
```

输出：

```
Package: nginx
Status: install ok installed
Priority: optional
Section: web
Installed-Size: 38
Maintainer: Ubuntu Developers <ubuntu-devel-discuss@lists.ubuntu.com>
Architecture: amd64
Version: 1.18.0-6ubuntu14.4
Depends: nginx-common (= 1.18.0-6ubuntu14.4)
Description: high performance web server
```

逐字段解释：Package 是包名；Status 是包状态，三个词依次表示期望状态（install）、错误标记（ok）、当前状态（installed），合起来就是"已正常安装"；Priority 是优先级；Section 是分类；Installed-Size 是安装占用空间（单位 KiB）；Maintainer 是维护者；Architecture 是架构；Version 是当前安装的版本；Depends 是依赖；Description 是功能描述。若包未安装，此命令会提示找不到，可用 dpkg -l 包名 查看其残留状态。

**列出某个包安装的所有文件**

dpkg -L 告诉你一个包把文件都放到了哪里。

```bash
dpkg -L nginx
```

输出（节选）：

```
/.
/etc
/etc/nginx
/etc/nginx/nginx.conf
/usr/sbin/nginx
/usr/share/doc/nginx
```

每行是一个文件或目录路径。想确认某个配置文件属于哪个包、或卸载后哪里还留着该包的文件时，这条命令很有用。

**查询某个文件属于哪个包**

dpkg -S 是 -L 的反向查询，由文件路径找回所属的包。

```bash
dpkg -S /etc/nginx/nginx.conf
```

输出：

```
nginx: /etc/nginx/nginx.conf
```

等号左边是包名，右边是匹配到的文件路径。若文件由多个包共享，会列出多个包名。参数支持通配符，例如 dpkg -S \u0027*/nginx.conf\u0027。

**列出 .deb 包内的内容**

dpkg -c 在不安装的情况下查看一个 .deb 文件里包含哪些文件。

```bash
dpkg -c nginx_1.18.0-6ubuntu14.4_amd64.deb
```

输出（节选）：

```
drwxr-xr-x root/root         0 2023-10-10 12:00 ./etc/nginx/
-rw-r--r-- root/root      1071 2023-10-10 12:00 ./etc/nginx/nginx.conf
-rwxr-xr-x root/root   1234567 2023-10-10 12:00 ./usr/sbin/nginx
```

每行是一个文件条目，包含权限、所有者/组、大小、日期和路径。安装前用它检查包里到底会释放哪些文件，可以避免装到不想要的内容。

**解压 .deb 包到指定目录**

dpkg -x 把包里的文件解到某个目录，不安装也不配置。

```bash
mkdir -p /tmp/nginx-pkg && dpkg -x nginx_1.18.0-6ubuntu14.4_amd64.deb /tmp/nginx-pkg
```

之后到 /tmp/nginx-pkg 下即可看到解出的文件树，按原有路径结构存放。适合查看包内容、提取单个文件而不真正安装。若还想连同控制信息一起提取，可用 dpkg -e 单独解出控制文件。

**校验已安装包的文件完整性**

dpkg -V 检查已安装包的文件是否与数据库记录一致。

```bash
sudo dpkg -V nginx
```

若文件都完好则没有输出；若有文件被改动，会按格式列出，例如：

```
??5?????? c /etc/nginx/nginx.conf
```

各列对应校验项（如校验和、大小、权限等），出现字符表示该检查失败，最后的 c 表示这是配置文件。配置文件被用户修改属于正常现象，系统文件的意外变化才需要警惕。

**查看本机架构**

--print-architecture 显示 dpkg 安装软件包时使用的架构。

```bash
dpkg --print-architecture
```

输出：

```
amd64
```

常见结果还有 arm64、i386 等。安装多架构包或编写适配脚本时，先确认本机架构很重要；--print-foreign-architectures 可列出系统允许的其他架构。

**比较两个版本号**

--compare-versions 供脚本判断版本新旧，条件成立时退出码为 0。

```bash
dpkg --compare-versions "1.2" "gt" "1.1" && echo "1.2 更新"
```

输出：

```
1.2 更新
```

这里用 gt（大于）比较，1.2 大于 1.1 成立，因此执行后面的 echo。可用操作符有 lt、le、eq、ne、ge、gt 等，在 shell 脚本中常配合 if 判断。

**模拟安装不实际改动**

--no-act 预演一次安装，看看会做什么而不真正执行。

```bash
sudo dpkg --no-act -i nginx_1.18.0-6ubuntu14.4_amd64.deb
```

输出会显示 Selecting、Preparing to unpack、Unpacking、Setting up 等本来会执行的步骤，但不写入系统。注意该选项要写在 -i 等动作之前才生效。

**检查包数据库中的问题**

-C（--audit）扫描数据库，找出部分安装或信息不完整的包。

```bash
sudo dpkg -C
```

若系统健康则没有输出；若有半装包，会列出有问题的包并提示建议的修复动作（通常是 sudo dpkg --configure -a 或先移除问题包）。它是排查系统包状态异常时的有力诊断工具。''',
  ),
  LinuxCommand(
    name: 'g++',
    category: CategoryId.package,
    function: '把 C++ 源代码编译链接成可执行文件或目标文件',
    basicUsage: '''```bash
g++ [选项] 源文件... [选项]
```

g++ 是 GCC 家族里专门面向 C++ 的编译器前端，用法和 gcc 几乎一模一样：把源文件交给它，默认就在当前目录生成 a.out，运行 `./a.out` 即可。它同样会走完预处理、编译、汇编、链接四个阶段，同样支持 `-c`、`-E`、`-S`、`-o` 这些控制流程的选项，所以熟悉 gcc 之后上手 g++ 几乎没有额外成本。

它和 gcc 最关键的区别有两点。第一点是默认按哪种语言编译：g++ 把所有交给它的源文件都当作 C++ 处理，即使文件后缀是 .c 也按 C++ 的语法规则来编译；而 gcc 是根据后缀判断语言的，.c 当 C、.cpp 当 C++。正因为如此，写 C++ 程序时直接用 g++ 最省心，不必依赖后缀。第二点是链接行为：g++ 在链接时会自动把 C++ 标准库 libstdc++ 链接进来，程序里用到的 iostream、string、容器等设施可以直接工作；用 gcc 编译 C++ 程序则不会自动链接，需要手动补上 `-lstdc++`。这两点合起来，就是"编译 C++ 就用 g++"的原因。

日常开发中，g++ 的选项体系和 gcc 完全通用：控制输出的 `-o`、`-c`、`-E`、`-S`，控制优化与调试的 `-O` 系列和 `-g`，控制警告的 `-Wall`、`-Wextra`，指定路径的 `-I`、`-L`、`-l`，定义宏的 `-D`，以及查看版本的 `--version`。唯一需要注意差异的是 `-std=` 后面跟的 C++ 标准名，例如 `-std=c++11`、`-std=c++17`，要写 c++ 而不是 c。编译成功时同样没有输出，有问题才打印错误或警告。当项目里既有 C 又有 C++ 代码时，通常让 gcc 负责 C 文件、g++ 负责 C++ 文件，最后用 g++ 来统一链接，这样 C++ 标准库才会被正确带上。''',
    options: '''- `-o 文件名`：指定输出文件的名字。不加时可执行文件默认叫 a.out，加上 `-o app` 就生成名为 app 的文件；也可以和输出控制类选项配合指定其他中间文件的名字。

- `-c`：只编译和汇编，不链接，为每个源文件生成 .o 目标文件。多文件项目里常配合分步骤编译使用。

- `-E`：只做预处理，把展开头文件、替换宏之后的结果送到标准输出。想确认包含路径或宏展开是否正确时用得上。

- `-S`：只编译到汇编，生成 .s 文件而不汇编、不链接。想查看 C++ 代码对应的汇编实现时使用。

- `-O0`、`-O1`、`-O2`、`-O3`：优化级别，含义与 gcc 相同。`-O0` 不优化（默认），`-O2` 是发布时常用的平衡点，`-O3` 更激进，另有以减小体积为目标的 `-Os`。

- `-g`：生成调试信息供 gdb 使用，常和 `-O0` 或 `-O2` 一起用，便于定位问题。

- `-Wall`、`-Wextra`：开启常用警告和额外警告，能在编译期发现许多潜在错误，建议日常都打开。

- `-I 目录`：添加头文件搜索路径，用于包含不在系统默认位置的头文件。

- `-L 目录`：添加库文件搜索路径，配合 `-l` 使用，指明第三方库所在的目录。

- `-l 库名`：链接指定库。注意 C++ 标准库 libstdc++ 由 g++ 自动链接，一般不用手动写 `-lstdc++`；只有链接其他库（如 `-lpthread`）时才需要显式指定。

- `-D 宏[=值]`：在编译前定义预处理宏，用来控制条件编译或功能开关。

- `-std=标准`：指定 C++ 语言标准，例如 `-std=c++11`、`-std=c++14`、`-std=c++17`、`-std=c++20`。当代码用到较新特性、默认标准不够时需要显式指定。

- `--version`：显示 g++ 的版本号等基本信息。''',
    examples: '''**编译并运行单个 C++ 文件**

把 hello.cpp 编译成默认的 a.out 再运行。

```bash
g++ hello.cpp
./a.out
```

输出：

```
Hello from C++
```

编译时用 g++ 而非 gcc，即便源文件叫 .c，g++ 也会按 C++ 语法来编译，并自动链接 iostream 等标准库设施。

**指定输出文件名**

用 `-o` 给生成的可执行文件起名。

```bash
g++ hello.cpp -o hello
./hello
```

输出：

```
Hello from C++
```

`-o` 后面紧跟输出文件名，可以带路径，但目标目录需事先存在。

**编译多个源文件**

把多个 .cpp 文件一次性编译链接成一个程序。

```bash
g++ main.cpp foo.cpp bar.cpp -o app
```

执行成功无输出，得到可执行文件 app。由于 g++ 默认按 C++ 处理所有输入文件，无论后缀是 .cpp 还是 .c 都没问题；大项目里同样可以先 `g++ -c` 分别生成 .o，最后再统一链接。

**指定 C++ 标准**

用 `-std=` 让编译器采用指定的语言标准。

```bash
g++ modern.cpp -o modern -std=c++17
```

编译成功无输出。代码若用到了 C++11 及之后的特性（如 auto、lambda、结构化绑定），而编译器默认标准较旧，就必须用 `-std=c++17` 这样的选项显式开启，否则会报语法错误。

**链接外部库**

用 `-l` 链接 pthread 等第三方库，C++ 标准库则由 g++ 自动带上。

```bash
g++ thread_demo.cpp -o thread_demo -lpthread
```

编译成功无输出。这里不需要写 `-lstdc++`，g++ 已经自动链接了标准库；如需链接自定义库，用 `-L 目录` 指定位置再 `-l 库名`。

**开启警告与调试信息**

用 `-Wall -Wextra` 做代码检查，用 `-g` 保留调试信息。

```bash
g++ -Wall -Wextra -g hello.cpp -o hello
```

编译成功无输出，可执行文件已带上调试符号，可用 gdb 单步调试。若源码里有未初始化变量、类型不匹配等问题，`-Wall` 会给出警告，便于在上线前发现隐患。

**指定优化级别**

用 `-O2` 进行优化，兼顾运行速度和体积。

```bash
g++ -O2 hello.cpp -o hello_opt
```

编译成功无输出。调试阶段通常用默认的 `-O0` 便于断点跟踪，发布阶段改用 `-O2`；`-O3` 优化更强但可能增大体积。

**与 gcc 混用时由 g++ 负责链接**

项目里 C 文件用 gcc 编译、C++ 文件用 g++ 编译，最后统一用 g++ 链接，并用 extern "C" 处理跨语言函数。

```bash
gcc -c util.c -o util.o
g++ main.cpp util.o -o app
```

其中 main.cpp 要这样声明来自 C 文件的函数：

```cpp
extern "C" int add(int a, int b);
```

这里有两处要点：最终链接必须由 g++ 完成，才能自动带上 C++ 标准库（若用 gcc 来链接，会报找不到 C++ 标准库符号的错误）；C 函数要用 `extern "C"` 声明，关闭 C++ 的名字改编，否则链接时找不到对应的符号。简单原则就是：只要最终产物里含 C++ 代码，就用 g++ 做最后一步链接。''',
  ),
  LinuxCommand(
    name: 'gcc',
    category: CategoryId.package,
    function: '把 C 语言源代码编译链接成可执行文件或目标文件',
    basicUsage: '''```bash
gcc [选项] 源文件... [选项]
```

gcc 是把 C 源代码变成可运行程序的编译器。最简单的用法是 `gcc hello.c`，它把源文件读进去，默认在当前目录生成一个叫 a.out 的可执行文件，输入 `./a.out` 就能看到运行结果。整个过程中间不需要你介入，适合快速验证一小段代码。

虽然一条命令看起来只是"编译"，gcc 内部其实按顺序走了四个阶段。第一阶段是预处理，把 `#include` 指定的头文件展开、把 `#define` 定义的宏替换掉、处理 `#if` 之类的条件编译指令，得到纯粹的 C 代码。第二阶段是编译，把预处理后的 C 代码翻译成汇编语言。第三阶段是汇编，把汇编代码转成机器指令，产出一个 .o 目标文件。第四阶段是链接，把一个或多个目标文件连同用到的库组合在一起，解析函数调用的地址、补上库里的实现，最终生成可执行文件。默认这四步一气呵成，而 `-E`、`-S`、`-c` 分别让流程停在预处理、编译、汇编之后，方便分阶段排查问题或先生成目标文件留待以后链接。

在稍大的项目里，通常把这个流程拆开来做。先用 `-c` 把每个源文件分别编成 .o 目标文件，最后再把这些目标文件一起链接成程序。这样做的好处是改动某个源文件时，只需重新编译那一个文件，其余的可以直接复用，既省时间也便于管理。

gcc 的选项大致分为几类：控制输出的 `-o`、`-c`、`-E`、`-S`，控制优化与调试的 `-O` 系列和 `-g`，控制警告的 `-Wall`、`-Wextra`，指定头文件和库搜索路径的 `-I`、`-L`、`-l`，定义宏的 `-D`，以及指定语言标准的 `-std=`。编译顺利时 gcc 不会打印任何内容，只有出现错误或警告才在终端给出提示，所以"没消息"通常就是好消息。想确认当前版本可以用 `--version`。''',
    options: '''- `-o 文件名`：指定输出文件的名字。不加时可执行文件默认叫 a.out，加上 `-o hello` 就生成名为 hello 的文件。它也可以和 `-c`、`-E`、`-S` 配合，指定目标文件、预处理结果或汇编文件的输出名。

- `-c`：只做编译和汇编，不进行链接，为每个源文件生成一个 .o 目标文件。这是分步骤编译的基础，常用于大型项目里先分别编译、最后统一链接的场景。

- `-E`：只做预处理，把展开头文件、替换宏之后的结果送到标准输出，并不生成可执行文件。想查看某个头文件是否被正确包含、宏展开成什么样时很好用，通常配合 `-o` 把结果存到 .i 文件。

- `-S`：只编译到汇编阶段，生成 .s 汇编文件而不进行汇编和链接。想观察编译器把 C 代码翻译成了怎样的汇编指令时用得上。

- `-O0`、`-O1`、`-O2`、`-O3`：控制优化级别。`-O0` 关闭优化，是默认行为，编译快、便于调试；`-O1` 做基础优化；`-O2` 在速度和体积间取得较好平衡，是发布时最常用的档位；`-O3` 优化更激进，可能带来性能提升也可能增大体积。另有 `-Os` 以减小生成文件体积为目标。

- `-g`：在生成的可执行文件中加入调试信息，记录变量名、行号等，供 gdb 等调试器使用。它通常和优化选项一起用，方便在发布版本上定位问题。

- `-Wall`：开启一组常用的编译警告，例如未初始化的变量、类型不匹配、可疑的写法等。它不会让编译失败，但能提前发现很多潜在 bug，是日常编译强烈建议开启的选项。

- `-Wextra`：在 `-Wall` 的基础上开启更多额外的警告，检查更严格。和 `-Wall` 一起用可以得到更全面的代码检查。

- `-I 目录`：把指定目录加入头文件的搜索路径。当头文件放在非标准位置、用尖括号或引号包含找不到时，用 `-I` 告诉编译器去哪里找。

- `-L 目录`：把指定目录加入库文件的搜索路径。链接第三方库时，如果库文件不在系统默认路径，用 `-L` 指定它的位置。

- `-l 库名`：链接时加载指定的库。库名要去掉 lib 前缀和 .so 或 .a 后缀，例如 `-lm` 表示链接数学库 libm，`-lpthread` 表示链接线程库。它通常放在源文件或目标文件之后。

- `-D 宏[=值]`：在编译前定义一个预处理宏，相当于在代码里写 `#define`。不写值时宏默认为 1，写成 `-DDEBUG=2` 则指定值。常用来控制条件编译或切换功能开关。

- `-std=标准`：指定遵循的 C 语言标准，例如 `-std=c99`、`-std=c11`、`-std=c17`。当代码用到了较新标准的特性、而编译器默认标准较旧时，需要显式指定。

- `--version`：显示 gcc 的版本号和简要信息，用于确认环境里的编译器版本。''',
    examples: '''**编译并运行单个源文件**

最基本的用法，把 hello.c 编译成默认的 a.out 再运行它。

```bash
gcc hello.c
./a.out
```

输出：

```
Hello, World
```

注意编译成功时 gcc 本身不输出任何内容，只有运行 `./a.out` 才打印这行字；a.out 生成在当前目录。

**指定输出文件名**

用 `-o` 给可执行文件起一个有意义的名字，而不是默认的 a.out。

```bash
gcc hello.c -o hello
./hello
```

输出：

```
Hello, World
```

`-o` 后面紧跟的就是输出文件名，可以带路径，例如 `-o bin/hello`，但目标目录要事先存在。

**只编译不链接**

用 `-c` 生成目标文件，暂不产生可执行文件。

```bash
gcc -c hello.c
ls hello.o
```

输出：

```
hello.o
```

这里得到的是 hello.o，它已经是机器指令但还不能直接运行，需要等链接阶段把它和库组合起来。分模块编译时会对每个源文件各生成一个 .o。

**只做预处理**

用 `-E` 查看头文件展开和宏替换后的结果。

```bash
gcc -E hello.c -o hello.i
head -5 hello.i
```

输出（节选，具体内容因环境和源文件而异）：

```
# 0 "hello.c"
# 0 "<built-in>"
# 0 "<command-line>"
# 1 "hello.c"
```

预处理结果里以 `#` 开头的是行号标记，用来标明各段代码原本来自哪个文件。原本的 `#include` 已被替换成头文件的实际内容，宏也完成了展开。加 `-o` 是把结果存入文件，否则会直接打印到终端。

**编译多个源文件**

把多个 .c 文件一起编译链接成一个程序。

```bash
gcc main.c foo.c bar.c -o app
```

执行成功后没有输出，生成可执行文件 app。更常见的分步写法是先 `gcc -c main.c foo.c bar.c` 分别得到各自的 .o，再用 `gcc main.o foo.o bar.o -o app` 统一链接，这样改动单个文件时只需重编它。

**链接外部库**

用 `-l` 链接数学库，程序里调用了 sqrt 这类数学函数。

```bash
gcc calc.c -o calc -lm
```

编译成功无输出。`-lm` 告诉链接器加载 libm 数学库；如果库文件放在自定义目录，还要加上 `-L 路径` 指明位置，例如 `-L./lib -lfoo` 表示链接 ./lib 下的 libfoo。注意 `-l` 选项要写在源文件之后，链接器按顺序解析依赖。

**开启警告与调试信息**

用 `-Wall -Wextra` 尽量发现问题，用 `-g` 保留调试信息。假设 warn.c 里有个未初始化的变量：

```bash
gcc -Wall -Wextra -g warn.c -o warn
```

输出类似（格式随 gcc 版本变化）：

```
warn.c: In function \u0027main\u0027:
warn.c:2:9: warning: \u0027x\u0027 is used uninitialized [-Wuninitialized]
    2 |     int x;
      |         ^
```

警告不会阻止编译，可执行文件照样生成，但它提示了潜在的错误逻辑。生产构建中建议始终开启 `-Wall`，调试阶段再加上 `-g`，便于用 gdb 单步排查。

**指定优化级别**

用 `-O2` 让编译器在速度和体积之间做平衡优化。

```bash
gcc -O2 hello.c -o hello_opt
```

编译成功无输出，得到的是优化后的 hello_opt。开发调试时用默认 `-O0`（不优化），既能加快编译也方便断点调试；发布时用 `-O2` 是常见的选择；追求极致性能可试 `-O3`，但要注意它偶尔会增大体积或改变浮点运算行为。''',
  ),
  LinuxCommand(
    name: 'make',
    category: CategoryId.package,
    function: '根据 Makefile 的规则自动构建和更新目标文件',
    basicUsage: '''```bash
make [选项] [目标...]
```

make 是一个根据描述文件自动决定"该重新生成什么"的构建工具。它在当前目录寻找名为 Makefile（或 makefile、GNUmakefile）的文件，读取里面写好的规则，然后判断哪些产物过期了，只重新构建那些需要更新的部分。最常见的场景就是编译项目：改动了一个源文件后执行 `make`，它只重新编译受影响的文件并链接，而不是把所有东西从头做一遍。

Makefile 的核心是一条条规则，写法是"目标: 依赖"，下一行用一个 Tab 缩进写出要执行的命令。目标通常是最终要生成的文件（如可执行文件或 .o），依赖是生成它所需要的源文件或其他目标，命令则解释如何由依赖得到目标。比如 `hello: hello.c` 表示 hello 依赖 hello.c，下面缩进行写 `gcc hello.c -o hello`。注意命令行必须以 Tab 开头，用空格代替会报错，这是刚接触 make 时最容易踩的坑。

make 决定是否重建的关键是比较时间戳。它会检查每个目标是否比它的所有依赖都新：如果目标不存在，或者某个依赖的修改时间比目标还晚，就认定目标过期，执行对应命令把它更新；如果目标比所有依赖都新，就认为"已是最新"而跳过。正是这个机制让增量构建成为可能——没改动的部分不会重新编译。执行 make 时，它会先把要运行的命令原样打印到终端再交给 shell 执行，所以你在屏幕上看到的命令行就是它实际做的事。

默认情况下，make 构建 Makefile 里的第一个目标；也可以通过参数显式指定要构建哪个目标，例如 `make clean` 执行清理。还可以通过变量让规则更易维护，用 `\$@` 代表当前目标、`\$^` 代表所有依赖、`\$<` 代表第一个依赖。大型项目里常用 `make -j` 并行跑多个任务来加快构建，用 `make -n` 先看它打算做什么而不真正执行。写 Makefile 时把"不生成真实文件"的动作（如 clean）声明为伪目标，能避免目录里恰好有同名文件时被误判为已最新。''',
    options: '''- `-f 文件`：指定要读取的 Makefile 文件名，代替默认的 GNUmakefile、makefile、Makefile。当规则写在自定义文件（如 Makefile.linux）里时用 `-f Makefile.linux` 指明。

- `-n`：空运行，只把本该执行的命令打印出来，并不真正执行。适合先确认 make 的计划是否正确，例如 `make -n` 看看会重编哪些文件。

- `-B`：强制重建所有目标，不管时间戳是否最新。当你想绕过时间戳判断、完整重新生成一遍所有产物时使用。

- `-j [N]`：并行执行，允许 N 个命令同时运行。写 `make -j4` 表示最多 4 个任务并行，能显著缩短多文件项目的构建时间；不写数字时通常不限制并发数。并行构建要求 Makefile 里的依赖关系写正确，否则可能出现竞争。

- `-s`：静默模式，执行时不打印命令本身，只显示命令产生的输出。想让构建过程更干净时用。

- `-k`：出错后继续。某个目标构建失败时，make 默认会停下；加上 `-k` 后它会跳过依赖该目标的部分，继续构建其他无关目标，便于一次收集多个错误。''',
    examples: '''**最简单的 Makefile**

只有一个目标，把 hello.c 编译成 hello。

Makefile 内容：

```
hello: hello.c
	gcc hello.c -o hello
```

执行 `make` 输出：

```
gcc hello.c -o hello
```

注意命令行必须以一个 Tab 开头，不能用空格。make 先把命令打印出来再执行，编译成功本身没有其他输出。再次执行 `make` 时，由于 hello 比 hello.c 新，会提示 `make: \u0027hello\u0027 is up to date.` 而不再编译。

**多个目标与默认目标**

用一个 all 目标把多个产物组织起来。

Makefile 内容：

```
all: prog1 prog2

prog1: prog1.c
	gcc prog1.c -o prog1

prog2: prog2.c
	gcc prog2.c -o prog2
```

执行 `make` 输出：

```
gcc prog1.c -o prog1
gcc prog2.c -o prog2
```

make 默认构建第一个目标 all，而 all 依赖 prog1 和 prog2，于是两者依次被构建。把 all 放在文件第一行作为默认目标是常见约定。也可以用 `make prog2` 只构建其中一个。

**使用变量与自动变量**

用变量集中管理编译器和选项，用自动变量简化命令。

Makefile 内容：

```
CC = gcc
CFLAGS = -Wall -O2

app: main.o foo.o
	\$(CC) \$(CFLAGS) \$^ -o \$@

%.o: %.c
	\$(CC) \$(CFLAGS) -c \$< -o \$@
```

执行 `make` 输出：

```
gcc -Wall -O2 -c main.c -o main.o
gcc -Wall -O2 -c foo.c -o foo.o
gcc -Wall -O2 main.o foo.o -o app
```

这里 `\$(CC)` 和 `\$(CFLAGS)` 是变量引用；`\$@` 代表当前目标，`\$^` 代表所有依赖，`\$<` 代表第一个依赖。`%.o: %.c` 是模式规则，表示任意 .o 都由同名 .c 生成。这样新增源文件时不必重复写编译命令。

**伪目标 clean**

用 .PHONY 声明清理目标，避免被同名文件干扰。

Makefile 内容：

```
.PHONY: clean
clean:
	rm -f *.o app
```

执行 `make clean` 输出：

```
rm -f *.o app
```

`.PHONY: clean` 告诉 make 的 clean 是个伪目标，不对应真实文件。这样即使当前目录里恰好有叫 clean 的文件，make 也不会认为"它已存在且最新"而跳过，而是照常执行删除命令。清理、测试这类不产文件的动作通常都这样声明。

**并行编译**

用 -j 同时构建多个目标，加快编译速度。

```bash
make -j4
```

输出（命令顺序可能因并行而交错）：

```
gcc -Wall -O2 -c main.c -o main.o
gcc -Wall -O2 -c foo.c -o foo.o
gcc -Wall -O2 -c bar.c -o bar.o
gcc -Wall -O2 main.o foo.o bar.o -o app
```

`-j4` 表示最多 4 个任务并行。注意并行时命令输出顺序不再是严格的书写顺序，这是正常现象。享受并行加速的前提是 Makefile 里的依赖关系写完整、写正确，否则某个目标可能在它依赖的产物还没生成时就开始构建。

**空跑查看执行计划**

用 -n 让 make 只打印命令不执行。

```bash
make -n
```

输出：

```
gcc -Wall -O2 -c main.c -o main.o
gcc -Wall -O2 -c foo.c -o foo.o
gcc -Wall -O2 main.o foo.o -o app
```

这些命令只是被打印出来，文件并没有真正改动。在真正构建前用它确认 make 会做什么，尤其是改动过 Makefile 之后，能避免误删或误编文件。

**强制重建所有目标**

用 -B 忽略时间戳，全部重新生成。

```bash
make -B
```

输出会再次出现所有构建命令：

```
gcc -Wall -O2 -c main.c -o main.o
gcc -Wall -O2 -c foo.c -o foo.o
gcc -Wall -O2 main.o foo.o -o app
```

即使目标文件比依赖新，也会被重新构建。当你怀疑时间戳异常、或者想彻底刷新一遍构建产物时使用它。

**出错后继续构建其他目标**

用 -k 在一个目标失败时继续其他无关任务。

```bash
make -k
```

输出类似（具体报错因编译器和 make 版本而异）：

```
gcc -c bad.c -o bad.o
bad.c: In function \u0027main\u0027:
bad.c:2:1: error: expected \u0027;\u0027 before \u0027}\u0027 token
make: *** [<builtin>: bad.o] Error 1
gcc -c good.c -o good.o
```

bad.o 构建失败后，make 没有立即停止，而是继续构建了不依赖它的 good.o。这样一次运行就能暴露多处问题，而不是修一个错才能看到下一个。''',
  ),
  LinuxCommand(
    name: 'pacman',
    category: CategoryId.package,
    function: 'Arch Linux 的软件包管理器',
    basicUsage: '''```bash
pacman <操作> [选项] [包名...]
```

pacman 是 Arch Linux 及其衍生发行版的核心包管理工具，负责安装、升级、卸载和查询软件包。它需要 root 权限执行写操作，会自动从配置的远程仓库下载软件包并解析、安装所需的依赖。pacman 把本机已安装包的元数据记录在 /var/lib/pacman 这个本地数据库里，下载的软件包则缓存到 /var/cache/pacman/pkg，查询和清理主要围绕这两处展开。

它的命令结构很有特点：一个大写字母表示要做的"操作"，几个小写字母作为"选项"修饰这个操作。大写字母里 -S 表示同步（安装或从远程升级）、-R 表示删除、-Q 表示查询、-U 表示从本地文件安装、-D 表示操作数据库。小写字母紧贴着大写字母组合，就形成了常用写法：例如 -Syu 是"-S 加上 -y 加上 -u"，含义是先刷新仓库数据库、再升级所有过期包。理解这种"操作字母 + 修饰字母"的组合方式，就能看懂 pacman 的各种命令形态。

Arch 是滚动发行版，没有"大版本升级"的概念，系统通过持续的小更新保持最新。因此 pacman -Syu 是日常最重要的维护命令：它先同步远程仓库的数据库，再把本机所有有更新版本的包一次性升级。正因为更新是持续且全局的，执行完整升级前最好浏览 Arch 官网新闻，了解某些包可能需要的手动干预步骤，避免升级后出现配置不兼容。

查询类命令以 -Q 开头，只读取本地数据库、不改动系统。不带包名时 -Q 列出所有已安装的包，-Qi 查看某个包的详细元数据，-Ql 列出某个包安装到系统上的全部文件，-Qo 反过来查询某个文件属于哪个包。其中 -Qdt 专门用来找"孤儿包"——当初作为依赖被安装、如今已经没有任何已安装包需要它的包，配合 -Rns 可以把这些包连同其配置文件一起清理掉，是保持系统干净的常用手段。

有几个实践要点值得注意。安装和删除默认会弹出确认提示，脚本里可用 --noconfirm 跳过；--needed 能让重复安装变成空操作，避免重装已是最新版本的包。删除包时 -Rs 会顺带删除不再被需要的依赖，但会为配置文件留下 .pacsave 备份，加上 -n 变成 -Rns 就不留备份。磁盘空间紧张时，-Sc 清理已卸载包的缓存，-Scc 则清空整个下载缓存。''',
    options: '''pacman 的选项分为操作选项和修饰选项，下面按用途列出最常用的部分。

- `-S, --sync`：同步操作，从远程仓库安装包及其依赖。单独使用 pacman -S 包名 会下载并安装指定包；带上 -y 刷新数据库、带上 -u 升级系统；包名可以写成"仓库/包名"来指定来源，也可以带版本约束如 `bash>=3.2`（此时要加引号避免 shell 把 `>` 当重定向）。

- `-y, --refresh`：从 pacman.conf 配置的服务器下载最新的仓库数据库（repo.db）。通常和 -S 组合成 -Sy 或 -Syu，在升级或安装前先更新索引，避免装到旧版本。连用两次 -yy 会强制刷新所有数据库，即使它们看起来是最新的。

- `-u, --sysupgrade`：升级所有已过期（有新版本）的已安装包。它属于 -S 的修饰选项，和 -y 组合成 -Syu 就是完整的系统升级；执行前会列出待升级包并请求确认。连用两次 -uu 允许把包降级到仓库中的旧版本。

- `--needed`：若目标包已经安装且是最新版本，则不重新安装，直接跳过。适合写进自动化脚本，让"安装一批包"的操作可重复执行而不会反复重装。

- `-s, --search`：在远程同步数据库（-Ss）或本地已安装包（-Qs）中按正则表达式搜索包名和描述。多个搜索词之间是"与"关系，只有描述同时匹配所有词的包才会返回。

- `-i, --info`：显示包的详细信息。-Si 查看远程仓库中某个包的说明，-Qi 查看本地已安装包的元数据；连写两次 -ii 还能显示包的 backup 文件及其修改状态。

- `-l, --list`：列出指定仓库中的全部软件包（-Sl），或列出某个已安装包拥有的所有文件（-Ql）。可指定多个仓库或多个包名。

- `-g, --groups`：显示指定包组包含的包成员（-Sg），不带组名时列出所有包组；配合 -Qg 可查看本地已安装包所属的组。

- `-c, --clean`：清理缓存。-Sc 删除那些已经不在系统中的包的缓存文件；-Scc 清空整个包缓存目录（包括下载的数据库），释放磁盘空间，执行时会要求二次确认。注意 -Rc 中的 -c 是另一含义，见下面的 --cascade。

- `-q, --quiet`：精简输出，便于脚本处理。它让搜索只输出包名、owns 只输出包名、list 只输出文件路径、普通查询只输出包名而不带版本号。

- `-Q, --query`：查询本地包数据库。不带其他选项时列出所有已安装包及版本；可搭配 -i、-l、-o、-t、-u、-s、-g 等细化为不同查询。

- `-t, --unrequired`：只显示当前没有任何已安装包需要、也没有被可选依赖需要的包。与 -Qd（只看作为依赖安装的包）组合成 -Qdt，就能列出孤儿包；再加 -q 变成 -Qdtq，只输出包名，常用于喂给 -Rns 批量清理。

- `-o, --owns <文件>`：查询指定文件由哪个已安装包提供。路径可以是相对路径或绝对路径，可一次查询多个文件。

- `-R, --remove`：从系统删除指定的包。它会删除属于该包的文件并更新数据库，多数配置文件会被保存为 .pacsave（除非用 -n）。可以指定包组，组内所有包都会被删除。

- `-s, --recursive`：删除目标包时，连带删除那些仅因该包而安装、且不被其他已安装包需要的依赖（-Rs）。这是递归删除，连用两次 -ss 会跳过"是否显式安装"的判断，连用户显式装过的依赖也删。

- `-n, --nosave`：删除时不保存配置文件的 .pacsave 备份。和 -Rs 组合成 -Rns 后，删除包及其孤立依赖时不留下备份文件，是清理孤儿包时的常见搭配。

- `-c, --cascade`：级联删除，在删除目标包的同时删除所有依赖该包的其他包，且递归进行。这个选项影响范围很大，手册特别提醒要谨慎使用。

- `-U, --upgrade`：从本地包文件或 URL 安装或升级包（如 .pkg.tar.zst），必要时从仓库安装依赖。这是一个"先删除再添加"的过程，常用于安装 AUR 或手动下载的本地包。

- `-D, --database`：操作包数据库，可修改已安装包在数据库中的属性（如安装原因 --asdeps/--asexplicit），也可检查数据库内部一致性（--check）。

- `-d, --nodeps`：跳过依赖版本检查，包名检查仍保留。连用两次 -dd 会跳过全部依赖检查。强行跳过依赖可能导致系统不一致，除非清楚后果否则不要使用。

- `--asdeps`：把包安装为"非显式"包，即标记为"作为依赖安装"。这样它以后更容易被 -Rns 之类的清理当作孤儿包处理。

- `--asexplicit`：把包安装为"显式"包，标记为"用户主动安装"，从而避免被递归删除当成依赖清理掉。也可用于把已有的依赖包改成显式安装。

- `--noconfirm`：跳过所有"是否继续"的确认提示。方便脚本无人值守运行，但日常手动操作时不建议使用，以免误删或误升级。

- `--noprogressbar`：下载文件时不显示进度条。当脚本调用 pacman 并捕获其输出时很有用，能避免进度条的控制字符污染输出。

- `-b, --dbpath <路径>`：指定另一个数据库位置，默认是 /var/lib/pacman。注意这里必须写绝对路径，且不会自动加上 --root 指定的根路径。

- `--cachedir <目录>`：指定另一个包缓存位置，默认是 /var/cache/pacman/pkg。可以指定多个目录，pacman 按传入顺序尝试使用。

- `-r, --root <路径>`：指定另一个安装根目录，默认是 /。不要用它把软件装到 /usr/local 代替 /usr，它也不适合操作挂载的客体系统（那种情况用 --sysroot）。

- `--config <文件>`：指定另一个配置文件，默认是 /etc/pacman.conf。

- `-v, --verbose`：输出更多信息，例如 Root、配置文件、数据库路径、缓存目录等路径设置。

pacman 的写操作（-S、-R、-U）几乎都需要 root 权限，通常通过 sudo 执行；而查询类操作（-Q、-Ss、-Si 等）普通用户即可运行。组合多个小写修饰字母时顺序一般不影响结果，但要把它们写在一起跟在操作字母后面。''',
    examples: '''**从远程仓库安装软件包**

安装 gpm，pacman 会自动下载它并装好所有依赖。

```bash
sudo pacman -S gpm
```

**升级整个系统**

先刷新仓库数据库，再升级所有有过期的包。这是 Arch 日常维护的核心命令。

```bash
sudo pacman -Syu
```

典型输出：

```
:: Synchronizing package databases...
 core                     153.0 KiB   912 KiB/s 00:00 [######################] 100%
 extra                      7.4 MiB  3.10 MiB/s 00:02 [######################] 100%
 multilib                  148.0 KiB   733 KiB/s 00:00 [######################] 100%

:: Starting full system upgrade...
resolving dependencies...
looking for conflicting packages...

Packages (3) glibc-2.40-2  openssl-3.3.1-1  linux-6.10.7.arch1-1

Total Download Size:   112.42 MiB
Total Installed Size:  434.77 MiB
Net Upgrade Size:        1.86 MiB

:: Proceed with installation? [Y/n] y

(3/3) checking keys in keyring                     [######################] 100%
(3/3) checking package integrity                   [######################] 100%
(3/3) loading package files                        [######################] 100%
(3/3) checking for file conflicts                  [######################] 100%
(3/3) checking available disk space                [######################] 100%

:: Processing package changes...
(1/3) upgrading glibc                              [######################] 100%
(2/3) upgrading openssl                            [######################] 100%
(3/3) upgrading linux                              [######################] 100%

:: Running post-transaction hooks...
(1/3) Arming ConditionNeedsUpdate...
(2/3) Updating linux initcpios...
(3/3) Refreshing PackageKit...
```

输出逐段含义：`Synchronizing package databases` 表示正在从 core、extra、multilib 三个仓库下载最新的数据库，右侧显示大小、速度、耗时和进度条；`Starting full system upgrade` 之后进入升级流程，`resolving dependencies` 是解析依赖关系，`looking for conflicting packages` 是检查包冲突；`Packages (3) ...` 列出本次要升级的 3 个包及其"包名-版本-发布号"；三行 Total/Net Size 分别是需下载总量、安装后占用总量和净增大小；`Proceed with installation? [Y/n]` 请求确认，直接回车即默认为 Y；随后是校验密钥、校验完整性、加载文件、检查文件冲突和磁盘空间等准备步骤；`Processing package changes` 段才是真正逐个升级包；最后的 `post-transaction hooks` 是升级后触发的钩子，例如重建 initramfs。若无任何包需要升级，末尾通常显示 `there is nothing to do`。具体包名与大小因系统而异。

**只刷新仓库数据库**

仅同步数据库而不安装或升级任何包，常用于更新索引后再查询。

```bash
sudo pacman -Sy
```

**在远程仓库中搜索软件包**

按正则在包名和描述里搜索，这里查找名字或描述含 firefox 的包。

```bash
pacman -Ss firefox
```

输出类似：

```
extra/firefox-128.0-1
    Standalone web browser from mozilla.org
community/firefox-esr-115.13.0-1
    Standalone web browser from mozilla.org - ESR
```

每行第一列是"仓库/包名-版本-发布号"，下一行缩进的是该包的简短描述。

**查看远程仓库中某个包的信息**

安装前先了解包的版本、依赖和描述。

```bash
pacman -Si firefox
```

输出类似：

```
Repository      : extra
Name            : firefox
Version         : 128.0-1
Description     : Standalone web browser from mozilla.org
Architecture    : x86_64
URL             : https://www.mozilla.org/firefox/
Licenses        : MPL-2.0
Groups          : None
Provides        : None
Depends On      : gtk3  libx11  ...
Download Size   : 73.41 MiB
Installed Size  : 231.07 MiB
Packager        : Jan Alexander Steffens (heftig) <heftig@archlinux.org>
Build Date      : Sat 20 Jul 2024 09:21:33 AM UTC
Validated By    : Signature
```

**列出某个仓库中的全部软件包**

列出 extra 仓库里的所有包，输出会很长，通常配合分页或管道使用。

```bash
pacman -Sl extra | less
```

每行形如 `extra firefox 128.0-1`，依次是仓库名、包名和版本。

**删除软件包**

删除 gpm，配置文件默认会保留为 .pacsave。

```bash
sudo pacman -R gpm
```

**删除软件包及其不再需要的依赖**

删除 gpm，同时递归删除那些只因它而安装、已无人使用的依赖，但保留配置备份。

```bash
sudo pacman -Rs gpm
```

**删除软件包和依赖且不留下配置备份**

-Rns 是最常用的清理组合：删除包及其孤立依赖，并且不生成 .pacsave 备份文件。

```bash
sudo pacman -Rns gpm
```

**列出已安装的软件包**

查询本地数据库，列出所有已安装包及版本。

```bash
pacman -Q
```

输出类似：

```
bash 5.2.037-1
coreutils 9.4-3
glibc 2.40-2
linux 6.10.7.arch1-1
openssl 3.3.1-1
```

每行是"包名 版本-发布号"。

**查看本地已安装包的详细信息**

Qi 给出某个包在本地的完整元数据，适合排查依赖和查看安装信息。

```bash
pacman -Qi bash
```

典型输出：

```
Name            : bash
Version         : 5.2.037-1
Description     : The GNU Bourne Again shell
Architecture    : x86_64
URL             : https://www.gnu.org/software/bash
Licenses        : GPL-3.0-or-later
Groups          : None
Provides        : sh
Depends On      : bash-libs  glibc  ncurses  readline
Optional Deps   : None
Required By     : base  filesystem  pacman  sudo  systemd
Installed Size  : 7.31 MiB
Packager        : Levente Polyak <anthraxx@archlinux.org>
Install Date    : Tue 13 Aug 2024 08:42:17 AM UTC
```

字段逐行解释：Name 是包名；Version 是已安装的版本与发布号；Description 是包的简短说明；Architecture 是目标架构（如 x86_64）；URL 是项目主页；Licenses 是软件包采用的许可证；Groups 是它所属的包组，没有则显示 None；Provides 表示它提供的虚拟包或别名（bash 提供 sh）；Depends On 是它运行所依赖的其他包；Optional Deps 是可选依赖，装或不装都不影响基本功能；Required By 列出当前依赖它的包，删除前可据此判断影响范围；Installed Size 是安装后占用的磁盘空间；Packager 是打包者及邮箱；Install Date 是本机安装时间。不同版本还可能额外显示 Build Date、Install Reason 和 Validated By 等字段。

**列出某个包安装的文件**

查看 nano 在系统上安装了哪些文件。

```bash
pacman -Ql nano
```

输出类似：

```
nano /usr/bin/nano
nano /usr/share/man/man1/nano.1.gz
nano /usr/share/nano/
```

每行是"包名 文件路径"。

**查询某个文件属于哪个包**

反查 /usr/bin/nano 是由哪个包提供的。

```bash
pacman -Qo /usr/bin/nano
```

输出类似：

```
/usr/bin/nano is owned by nano 8.2-1
```

若加 -q 则只输出包名 `nano`，便于脚本使用。

**列出孤儿包**

找出当初作为依赖安装、现在已无人需要的包，这是 -Qd（依赖包）与 -Qt（不被需要）的组合。

```bash
pacman -Qdt
```

输出类似：

```
libayatana-appindicator 0.5.92-1
```

加 -q 可只输出包名：`pacman -Qdtq`。

**一键清理孤儿包**

把 -Qdtq 查出的包名交给 -Rns 删除，是常用的系统清理流水线。

```bash
sudo pacman -Rns \$(pacman -Qdtq)
```

注意执行前最好先单独运行 `pacman -Qdt` 看一遍列表，确认没有想保留的包。

**清理已卸载包的缓存**

删除那些已经不在系统中的软件包缓存文件，保留仍在使用的包缓存。

```bash
sudo pacman -Sc
```

**清空全部下载缓存**

清空 /var/cache/pacman/pkg 下的所有包和数据库缓存，释放空间最多，需二次确认。

```bash
sudo pacman -Scc
```

**从本地包文件安装**

安装一个手动下载的 .pkg.tar.zst 本地包，依赖会尝试从仓库补齐。

```bash
sudo pacman -U ./example-1.0-1-x86_64.pkg.tar.zst
```

**在脚本中幂等地安装一批包**

--needed 让已是最新版的包直接跳过，--noconfirm 免去年夜的交互确认，适合自动化环境。

```bash
sudo pacman -S --needed --noconfirm base-devel git
```

**安装时不显示下载进度条**

捕获 pacman 输出给脚本处理时，用 --noprogressbar 避免进度条控制字符混入。

```bash
sudo pacman -S --noprogressbar --noconfirm curl
```''',
  ),
  LinuxCommand(
    name: 'pip',
    category: CategoryId.package,
    function: 'Python 软件包的安装与管理工具',
    basicUsage: '''```bash
pip <命令> [选项] [包名...]
```

pip 是 Python 的包管理工具，负责从 Python Package Index（PyPI）或其镜像源下载软件包及其依赖，并安装到当前的 Python 环境中。它既能按包名安装最新版本，也能指定精确版本（如 `requests==2.32.3`）、从本地 wheel 文件或源码目录安装，还能列出、卸载和检查已安装的包。日常开发中，绝大多数第三方 Python 库都是通过 pip 获取的。

pip 只负责 Python 层面的包，且总是作用于某个具体的 Python 解释器环境——装进哪个环境，就只有那个解释器能用。它与管理整个操作系统的包管理器职责不同：后者管理系统的底层组件和软件，pip 则专注于 Python 库，因此不应用 pip 去安装系统级软件，两者各司其职、互不替代。为了避免同名依赖在不同项目间相互干扰，最稳妥的做法是先用 python -m venv 为每个项目创建独立的虚拟环境，激活后再用 pip 安装依赖，这样每个项目都有自己隔离的 site-packages，依赖版本互不冲突。若没有虚拟环境，也可用 --user 把包装到当前用户目录，避免改动系统 Python。

把一个项目所需的依赖集中写进 requirements.txt，是 pip 最常见的协作方式。文件内容通常是每行一个包及版本约束，例如 `requests==2.32.3`、`Flask>=3.0`、`numpy<2`；用 pip install -r requirements.txt 可一次性安装全部依赖，用 pip freeze > requirements.txt 则能把当前环境的包导出成同样格式的清单，从而实现环境的可复现。若某个包已有旧版本，默认安装不会替换它，除非显式加 -U（--upgrade）要求升级。

默认情况下 pip 从 https://pypi.org/simple 查找包，网络较慢时可加 -i 换成国内镜像源来加速，遇到需要代理的网络环境可用 --proxy 指定代理地址。缓存机制会把下载过的包保存起来复用，若怀疑缓存导致问题可用 --no-cache-dir 禁用；想把包安装到指定目录而不是当前环境的 site-packages，可以用 -t；需要尝试安装预发布版本时加 --pre，因为 pip 默认只考虑稳定版。此外，pipx 是专门用于在隔离环境中安装和运行 Python 命令行应用的配套工具，它让 black、poetry、httpie 这类 CLI 程序各自拥有独立环境，避免污染全局 Python，与 pip 用于安装库依赖的定位形成互补。

常用的 pip 命令包括 install（安装）、uninstall（卸载）、list（列出）、show（查看元数据）、freeze（导出清单）、check（检查依赖冲突）、download（只下载不安装）、wheel（构建 wheel）、search（搜索）和 cache（管理缓存）。下面逐一介绍。''',
    options: '''pip 的选项以子命令的形式组织，下面按用途列出常用子命令及关键参数。

- `pip install <包名>`：安装包。可以按包名、版本约束、`包名==版本`、本地 wheel 文件路径、源码目录或 requirements 文件安装，pip 会自动解析并安装依赖。除非指定 -U，否则不会替换已安装的版本。

- `-U, --upgrade`：把指定的包升级到最新可用版本。依赖是否跟着升级由 --upgrade-strategy 控制，默认只在依赖不满足要求时才升级（only-if-needed）。

- `-r, --requirement <文件>`：从指定的 requirements 文件安装全部依赖，可多次使用以合并多个清单。文件通常是 requirements.txt 格式，每行一个包及版本约束。

- `--user`：把包装到当前平台的 Python 用户安装目录（通常是 ~/.local，Windows 上通常是 %APPDATA%\\Python），而不是系统 site-packages。在虚拟环境里通常不需要它，因为依赖本就装在当前环境。

- `-i, --index-url <URL>`：指定 PyPI 的基础索引地址，默认是 `https://pypi.org/simple`。换用镜像源可加速下载，URL 需指向符合 PEP 503 的仓库；也可用 `--extra-index-url` 在默认索引之外追加一个源。

- `--no-cache-dir`：禁用本地缓存，每次都重新从索引下载。适用于排查因缓存陈旧导致的问题，或在磁盘空间紧张时避免写入缓存。

- `-t, --target <目录>`：把包安装到指定目录，而不是当前环境的 site-packages。默认不覆盖目录中已有的文件，想替换需配合 -U。常用于把依赖打包进项目目录。

- `--proxy <URL>`：指定网络代理地址，形式如 `http://user:pass@proxy.host:port`。在需要通过代理访问外网的环境中，让 pip 的下载请求走代理。

- `--pre`：包含预发布版本和开发版本。默认 pip 只查找稳定版，加上它才会考虑 alpha、beta、rc 等版本；若版本约束本身写了预发布版（如 `>=0.0.dev0`），pip 也会自动放宽。

- `pip uninstall <包名>`：卸载已安装的包，通常带 -y 跳过确认提示。可一次卸载多个包。

- `pip list`：列出当前环境已安装的包及版本。常用参数有 `--outdated`（只列出有新版本的包）、`--format=columns/freezer/json`（切换输出格式）。

- `pip show <包名>`：显示某个已安装包的元数据，如名称、版本、摘要、主页、作者、许可证、安装位置及依赖关系。

- `pip freeze`：以 `包名==版本` 格式输出当前环境的全部包，常用于生成 requirements.txt，也便于版本锁定。

- `pip check`：检查当前环境中已安装包之间的依赖是否兼容，发现缺失或不匹配的依赖时会列出问题。

- `pip download <包名>`：把包及其依赖下载到本地而不安装，常用于离线部署。用 -d 指定保存目录，用 `--no-deps` 可只下载指定包本身。

- `pip wheel <包名或目录>`：为包及其依赖构建 wheel 文件，用 -w 指定输出目录，便于搭建本地 wheelhouse 供离线安装。

- `pip search <关键词>`：按关键词搜索索引中的包。需要说明的是，PyPI 已停用旧版搜索接口，因此该命令在默认源上通常会报错，实践中多改用 PyPI 网站或具体索引提供的搜索。

- `pip cache`：查看和管理 pip 的下载缓存。常用子命令有 `dir`（显示缓存目录）、`list`（列出缓存内容）、`info`（查看缓存统计）、`remove <包名>`（删除指定包的缓存）、`purge`（清空全部缓存）。

- `--no-deps`：安装时不安装依赖，只装指定的包本身。用于依赖已由其他方式满足、或需要精确控制依赖的场景。

- `-e, --editable <路径或URL>`：以可编辑模式安装本地项目或 VCS 仓库，代码改动会立即生效，无需重复安装，适合开发自己的包。

- `-c, --constraint <文件>`：用约束文件限制依赖版本，文件写法类似 requirements.txt，但只约束版本、不触发安装。

- `--upgrade-strategy <策略>`：控制升级时依赖的处理方式，取 `only-if-needed`（默认，仅在依赖不满足时升级）或 `eager`（即使已满足也升级到最新）。

- `--force-reinstall`：即使包已是最新版本也强制重新安装。

- `--no-index`：忽略包索引，只从 `--find-links` 指定的本地目录或 URL 查找包，配合 `-f/--find-links` 可用于完全离线的安装。

- `--prefer-binary`：在同版本可用时优先选择 wheel 等二进制包，而不是需要本地编译的源码包，能减少编译失败。

- `--break-system-packages`：允许 pip 修改被标记为"外部管理"（EXTERNALLY-MANAGED）的 Python 安装。强行使用可能破坏系统 Python，除非清楚后果否则不要加。

常用的排布方式是先写 `python -m pip` 再接子命令（Windows 上常用 `py -m pip`），这样能明确用的是哪个 Python 解释器的 pip，避免多版本 Python 环境中装错位置；直接使用 `pip` 命令在多数环境下等价。''',
    examples: '''**安装一个包**

从 PyPI 下载并安装 requests 及其依赖。

```bash
pip install requests
```

**安装指定版本的包**

用版本约束精确锁定版本，避免升级带来不兼容。

```bash
pip install "requests==2.32.3"
```

**升级已安装的包**

用 -U 把 requests 升级到最新版本，默认会保留已装版本不变的行为被此选项覆盖。

```bash
pip install -U requests
```

**从 requirements 文件批量安装**

一次性安装清单里列出的所有依赖，是部署项目环境的标准做法。

```bash
pip install -r requirements.txt
```

**导出当前环境的依赖清单**

把已安装包写成 `包名==版本` 的形式，便于提交到版本库或在别处复现。

```bash
pip freeze > requirements.txt
```

生成的文件类似：

```
certifi==2024.7.4
charset-normalizer==3.3.2
idna==3.8
requests==2.32.3
urllib3==2.2.2
```

**列出已安装的包**

查看当前环境中所有包的名称和版本。

```bash
pip list
```

典型输出：

```
Package            Version
------------------ -------
certifi            2024.7.4
charset-normalizer 3.3.2
idna               3.8
pip                24.2
requests           2.32.3
setuptools         72.1.0
urllib3            2.2.2
```

第一行是表头：Package 列是包名，Version 列是已安装的版本号。下面每行对应一个包，例如 `requests 2.32.3` 表示当前环境装的是 2.32.3 版的 requests；列宽会按最长包名自动对齐。这是当前 Python 环境的快照，切换虚拟环境后结果会不同。

**只列出有新版本的包**

快速查看哪些包可以升级。

```bash
pip list --outdated
```

输出类似：

```
Package  Version  Latest   Type
-------- -------  -------  ----
requests 2.31.0   2.32.3   wheel
```

Version 是当前版本，Latest 是可升级到的最新版本，Type 表示分发类型（wheel 或 sdist）。

**查看某个包的详细信息**

显示 requests 的元数据和依赖关系。

```bash
pip show requests
```

典型输出：

```
Name: requests
Version: 2.32.3
Summary: Python HTTP for Humans.
Home-page: https://requests.readthedocs.io
Author: Kenneth Reitz
License: Apache-2.0
Location: /path/to/venv/lib/python3.12/site-packages
Requires: certifi, charset-normalizer, idna, urllib3
Required-by: some-project
```

字段逐行解释：Name 是包名；Version 是已安装的版本；Summary 是包的简短描述；Home-page 是项目主页地址；Author 是作者；License 是所采用的开源许可证；Location 是包实际安装到的目录，由此可看出它属于哪个 Python 环境或虚拟环境；Requires 是该包运行所依赖的其他包列表；Required-by 是当前环境中哪些包依赖它，为空则说明没有别的包依赖它。

**检查依赖冲突**

检查已安装包之间是否有版本不兼容或缺失依赖。

```bash
pip check
```

若环境健康，输出 `No broken requirements found.`；否则会列出类似 `some-project 1.0 has requirement requests<2.32, but you have requests 2.32.3.` 的冲突信息。

**只下载包而不安装**

为离线环境准备安装包，把 requests 及其依赖下载到本地目录。

```bash
pip download requests -d ./packages
```

**为项目构建 wheel**

把当前目录的项目及其依赖构建成 wheel，存入本地 wheelhouse。

```bash
pip wheel . -w ./wheelhouse
```

**搜索包**

按关键词在索引中搜索（在 PyPI 上该接口已停用，通常会报错）。

```bash
pip search http
```

在仍支持搜索的私有索引上会返回类似：

```
requests (2.32.3) - Python HTTP for Humans.
httpx (0.27.0) - The next generation HTTP client.
```

**查看缓存目录**

显示 pip 下载缓存所在的路径，便于手动检查或清理。

```bash
pip cache dir
```

输出类似 `/root/.cache/pip`。

**列出缓存内容**

查看缓存里都存了哪些包。

```bash
pip cache list
```

**清空全部缓存**

删除所有下载缓存以释放空间或排除缓存干扰。

```bash
pip cache purge
```

**安装到用户目录**

不改动系统 Python，把包装到当前用户目录。

```bash
pip install --user requests
```

**使用镜像源加速**

把默认 PyPI 换成国内镜像，下载更快更稳定。

```bash
pip install -i https://pypi.tuna.tsinghua.edu.cn/simple requests
```

**安装时禁用缓存**

绕过本地缓存，重新从索引拉取最新版本。

```bash
pip install --no-cache-dir requests
```

**安装到指定目录**

把包及依赖安装到 ./libs 目录，而不是当前环境的 site-packages。

```bash
pip install -t ./libs requests
```

**通过代理安装**

让下载请求走指定的 HTTP 代理。

```bash
pip install --proxy http://user:pass@proxy.host:8080 requests
```

**安装预发布版本**

允许安装 alpha、beta、rc 等预发布版本（默认只看稳定版）。

```bash
pip install --pre some-package
```

**在虚拟环境中安装依赖**

先创建并激活虚拟环境，再安装依赖，使项目彼此隔离。

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

激活后终端提示符通常会出现 `(.venv)` 前缀，此时用 pip 安装的包只会进入该虚拟环境，退出后用 `deactivate` 即可回到原环境。

**用 pipx 安装命令行工具**

对 black 这类独立 CLI 程序，用 pipx 装到隔离环境，避免污染全局 Python。

```bash
pipx install black
pipx run cowsay hello
```

`pipx install` 会把工具装进独立虚拟环境并链接其命令，`pipx run` 则可临时运行一次而不安装。''',
  ),
  LinuxCommand(
    name: 'rpm',
    category: CategoryId.package,
    function: '管理系统中单个 RPM 软件包的安装查询升级校验与卸载',
    basicUsage: '''```bash
rpm [选项] [包名或包文件...]
```

rpm 是直接操作 .rpm 软件包的底层工具，它把软件包里的文件解包安装到系统，同时把安装信息记录进位于 /var/lib/rpm 的本地数据库。之后对包的查询、校验和卸载，都是拿系统与这个数据库里记录的内容做比对。因为围绕的是单个包文件，它常被用来安装本地下载好的 rpm 文件，或用来确认某个文件究竟是哪个包装进来的。

rpm 的操作由模式选项决定：用 -q 进入查询模式，用 -V 进入校验模式，用 -i 安装新包，用 -U 升级（若未安装则顺带安装），用 -F 只升级已存在的旧包，用 -e 按包名卸载。除了查询和卸载跟的是包名，安装、升级、校验包文件跟的是 .rpm 文件路径，这个区别在使用时很容易搞混：rpm -q bash 查的是已安装的包，而 rpm -qpl nginx-1.20.1.rpm 查的是一个还没安装的包文件里包含哪些文件。

一个 rpm 包名通常由四段组成，形式为 名称-版本-发行版.架构.rpm，例如 nginx-1.20.1-14.el8.x86_64.rpm。名称是软件本身的名字，版本是上游发布的版本号，发行版由打包方添加并标明适配的系统（如 el8 表示 RHEL 8 系列），架构则说明包面向的硬件平台。常见架构里 x86_64 表示 64 位 Intel/AMD 处理器，aarch64 表示 64 位 ARM 处理器，i686 表示 32 位 x86，而 noarch 表示与架构无关，这类包通常是脚本、配置或纯文本文档，可以在任何平台上安装。下载包时要挑对架构，否则安装会被拒绝。

实际安装和升级时习惯把 -v 与 -h 一起用，写成 -ivh 或 -Uvh，前者输出详细过程，后者用一串 # 号打印解包进度，方便观察命令是否卡住。有个重要注意点：rpm 自身不做依赖关系解析，安装包时若缺少它依赖的其他包，命令会直接报错并列出缺失项，需要用户自行准备好这些依赖再重试；这一点在离线安装单个包时尤其要留心。此外，对配置文件的改动不会被卸载自动抹掉，rpm 往往会把它改名保留为 .rpmsave 或 .rpmnew，以免用户的个性化设置丢失。数据库如果怀疑损坏，可以用 --rebuilddb 依据已安装的包重新生成。''',
    options: '''- `-q`, `--query`：进入查询模式，后面跟包名查询该包是否已安装及其版本。这是使用频率最高的模式，可与其他查询选项组合，例如 -qi、-ql、-qa。

- `-a`, `--all`：配合 -q 使用，列出系统中所有已安装的包，常写成 rpm -qa。输出是包名加版本发行号架构的一行文字，因数量很多，通常接 grep、wc 等命令过滤或统计。

- `-i`, `--info`：配合 -q 使用，显示包的详细信息，包括名称、版本、发行号、架构、安装日期、大小、许可证、摘要等。注意它在安装模式下单独出现时表示 --install，含义由是否处于查询模式决定。

- `-l`, `--list`：配合 -q 使用，列出包安装到系统里的全部文件路径，写成 rpm -ql 包名。想知道某个软件都装了哪些东西时用它。

- `-f`, `--file`：配合 -q 使用，查询某个已存在的文件属于哪个已安装包，写成 rpm -qf 文件路径。参数是文件的完整路径，不支持在包文件尚未安装时查询。

- `-c`, `--configfiles`：配合 -q 使用，只列出包中的配置文件路径，隐含了列出文件的动作。进行修改前先定位配置文件位置时很方便。

- `-d`, `--docfiles`：配合 -q 使用，只列出包中的文档文件路径，同样隐含列出文件的动作，便于查找手册、说明文件。

- `-R`, `--requires`：配合 -q 使用，列出包运行所依赖的能力或其他包，写成 rpm -qR 包名，可用于排查缺哪些依赖。

- `--provides`：配合 -q 使用，列出包对外提供的能力，例如它提供的虚拟名称或共享库，常与 --whatprovides 配合定位提供方。

- `-p`, `--package`：配合 -q 使用，查询一个尚未安装的 .rpm 文件本身，例如 rpm -qpi 包文件 查看其信息、rpm -qpl 包文件 查看其文件清单。与直接跟包名查询已安装包相区分。

- `--qf`, `--queryformat`：配合 -q 使用，用类似 printf 的格式自定义输出，通过 %{TAG} 引用包头字段，例如 %{NAME}、%{VERSION}。可用 rpm --querytags 列出全部可用字段名，适合脚本里提取单一值。

- `--querytags`：打印 rpm 认识的所有包头字段名，供 --queryformat 引用时查阅。

- `-V`, `--verify`：进入校验模式，把已安装文件的大小、权限、摘要、属主、修改时间等与数据库中的记录逐项比对，有差异的字段会以特定字符显示。未安装某个包时它会报错，可用 -p 校验本地包文件。

- `-i`, `--install`：进入安装模式，后跟一个或多个 .rpm 文件路径。若同版本包已安装会报已安装错误，需要 --replacepkgs 覆盖；常见写法是 -ivh。

- `-U`, `--upgrade`：进入升级模式，安装新版本并在成功后移除该包的旧版本；若该包尚未安装则直接安装。内核包通常不用它升级，以免覆盖可共存的多版本内核。

- `-F`, `--freshen`：与 -U 类似但只升级系统中已经安装了旧版本的包，对于未安装的包直接忽略，适合批量刷新已有软件。

- `--oldpackage`：允许用版本号更旧的包替换现有包，也就是降级。它通常跟在 -U 之后使用，因为单纯 -U 不接受更旧的包；内核降级需格外谨慎。

- `-e`, `--erase`：进入卸载模式，按包名（不是文件名）删除包，写成 rpm -e 包名。若其他已安装包依赖它，默认会拒绝卸载。

- `--allmatches`：配合 -e 使用，当系统中存在同一包的多个版本时全部卸载；默认在匹配到多个版本时会报错要求明确指定。

- `-v`, `--verbose`：输出详细信息，显示正在安装或处理的包名等过程内容。与 -h 组合成 -vh 时效果更直观。

- `-h`, `--hash`：安装或升级时每解包一部分就打印一个 # 号，共五十个，用来显示进度。它常和 -v 一起写成 -vh，单独使用意义不大。

- `--nodeps`：跳过依赖关系检查，可用于安装、升级、卸载和校验。强行安装或卸载会留下无法满足依赖的系统状态，只在明确知道后果时才使用。

- `--force`：强制操作，等价于同时指定 --replacepkgs、--replacefiles 和 --oldpackage，用来覆盖已安装的包、被其他包占用的文件，或降级到旧版本。它会绕过多项安全检查，应谨慎使用。

- `--replacepkgs`：即使包已经安装也继续安装一遍，可用于修复被破坏的安装，但不保证覆盖用户修改过的配置文件。

- `--replacefiles`：即使要写入的文件属于其他已安装包也继续安装，用于解决文件冲突，但可能造成两个包争用同一文件。

- `--noscripts`：不执行包内附着的安装或卸载脚本（%pre、%post、%preun、%postun 等）。某些包依赖这些脚本完成注册、生成缓存等初始化，跳过可能导致软件不能正常工作。

- `--test`：只做检查不真正执行，模拟安装、升级或卸载并报告可能的冲突与依赖问题，是操作前的安全预演手段。

- `--excludedocs`：安装时不复制被标记为文档的文件，可节省磁盘空间，常用于容器或精简系统。

- `--justdb`：只更新 RPM 数据库而不改动实际文件，用于修复数据库记录与实际不一致的特殊情况。

- `--rebuilddb`：重建本地 RPM 数据库，读取当前已安装的包信息重新生成索引。当数据库损坏导致查询报错时使用，执行前最好先备份 /var/lib/rpm。

- `--import`：导入用于验签的 GPG 公钥，导入后安装经过签名的包时 rpm 会自动校验其来源与完整性。

- `-K`, `--checksig`：校验指定 .rpm 文件的签名与摘要是否完好，可确认下载的包未被篡改。''',
    examples: '''**查询某个包是否已安装**

用 -q 加包名查询，已安装时输出包的完整名称，未安装时给出提示。

```bash
rpm -q bash
```

输出：

```
bash-5.1.8-6.el9.x86_64
```

若未安装则输出 "package bash is not installed"。注意这里给的是包名而非文件名。

**列出所有已安装的包**

rpm -qa 把数据库里的包全部打印出来，通常配合 grep 做筛选。

```bash
rpm -qa | grep \u0027^nginx\u0027
```

输出：

```
nginx-1.20.1-14.el8.x86_64
nginx-filesystem-1.20.1-14.el8.noarch
```

每行依次是名称-版本-发行号.架构，这里筛出了名称以 nginx 开头的两个包。

**查看包的详细信息**

用 -qi 查看某个已安装包的完整元数据，是排查版本问题最常用的手段。

```bash
rpm -qi bash
```

输出：

```
Name        : bash
Version     : 5.1.8
Release     : 6.el9
Architecture: x86_64
Install Date: Wed 15 Mar 2023 10:23:45 AM CST
Group       : Unspecified
Size        : 7257963
License     : GPLv3+
Signature   : RSA/SHA256, Tue 04 Apr 2023 03:15:20 AM CST, Key ID 199e2f91fd431d51
Source RPM  : bash-5.1.8-6.el9.src.rpm
Build Date  : Mon 27 Mar 2023 09:42:11 AM CST
Build Host  : x86-64-02.build.eng.bos.redhat.com
Packager    : Red Hat, Inc. <http://bugzilla.redhat.com/bugzilla>
Vendor      : Red Hat, Inc.
URL         : https://www.gnu.org/software/bash
Summary     : The GNU Bourne Again shell
Description :
The GNU Bourne Again shell (Bash) is a shell or command language
interpreter that is compatible with the Bourne shell (sh).
```

主要字段含义如下。Name 是包名；Version 是上游版本号；Release 是打包方定义的发行号；Architecture 是目标架构，x86_64 表示 64 位 x86 平台；Install Date 是安装到系统的时间；Size 是包内文件展开后占用的总字节数；License 是软件遵循的许可证；Summary 是一句话的功能摘要。此外 Source RPM 指明构建它的源码包名，Signature 显示签名类型与所用密钥，Description 则是较详细的说明。

**列出包安装的全部文件**

用 -ql 查看某个包把文件放到了哪里。

```bash
rpm -ql nginx | head -n 8
```

输出：

```
/etc/nginx/nginx.conf
/etc/nginx/conf.d
/etc/nginx/conf.d/default.conf
/usr/lib/systemd/system/nginx.service
/usr/sbin/nginx
/usr/share/doc/nginx/README
/usr/share/man/man8/nginx.8.gz
/var/log/nginx
```

每行是一个绝对路径，可据此确认配置文件、可执行文件和日志目录的位置。

**查询某个文件属于哪个包**

用 -qf 后跟文件的完整路径，反向定位文件的归属。

```bash
rpm -qf /usr/sbin/nginx
```

输出：

```
nginx-1.20.1-14.el8.x86_64
```

参数是已存在文件的完整路径；若该文件不属于任何 rpm 包，会提示它不被任何包拥有。

**列出包的配置文件**

用 -qc 只查看包里的配置文件，便于修改前定位目标。

```bash
rpm -qc nginx
```

输出：

```
/etc/nginx/nginx.conf
/etc/nginx/conf.d/default.conf
/etc/logrotate.d/nginx
```

**列出包的文档文件**

用 -qd 列出包附带的文档与手册页。

```bash
rpm -qd bash | head -n 5
```

输出：

```
/usr/share/doc/bash/COPYING
/usr/share/doc/bash/README
/usr/share/info/bash.info.gz
/usr/share/man/man1/bash.1.gz
/usr/share/man/man1/bashbug.1.gz
```

**查询尚未安装的包文件**

加 -p 后跟 .rpm 文件路径，可以对本地包文件做查询。

```bash
rpm -qpi ./nginx-1.20.1-14.el8.x86_64.rpm
```

输出：

```
Name        : nginx
Version     : 1.20.1
Release     : 14.el8
Architecture: x86_64
Install Date: (not installed)
Size        : 1504398
License     : BSD
Summary     : A high performance web server
```

注意 Install Date 显示为 not installed，说明查的是文件本身而非系统中已安装的包。把 i 换成 l 即用 -qpl 可列出这个包内的文件清单。

**查看包的依赖关系**

用 -qR 列出包运行所需的依赖，安装前可据此判断缺什么。

```bash
rpm -qR nginx
```

输出：

```
config(nginx) = 1.20.1-14.el8
libc.so.6()(64bit)
libcrypt.so.1()(64bit)
libpcre2-8.so.0()(64bit)
libssl.so.1.1()(64bit)
systemd
```

既包含具体版本的配置依赖，也包含共享库和 systemctl 服务名等形式的能力依赖。

**安装本地包文件**

用 -ivh 安装下载好的 rpm 文件，-v 与 -h 让进度可见。

```bash
rpm -ivh ./nginx-1.20.1-14.el8.x86_64.rpm
```

输出：

```
Verifying...                          ################################# [100%]
Preparing...                          ################################# [100%]
Updating / installing...
   1:nginx-1.20.1-14.el8              ################################# [100%]
```

第一行的 Verifying 是校验包签名与摘要，Preparing 是准备安装环境，最后一行显示包名与安装进度。若缺少依赖，命令会中止并列出 "error: Failed dependencies" 及缺失项。

**升级包**

用 -Uvh 升级，包不存在时会自动安装。

```bash
rpm -Uvh ./nginx-1.22.1-2.el8.x86_64.rpm
```

输出：

```
Verifying...                          ################################# [100%]
Preparing...                          ################################# [100%]
Updating / installing...
   1:nginx-1.22.1-2.el8               ################################# [100%]
Cleaning up / removing...
   2:nginx-1.20.1-14.el8              ################################# [100%]
```

Updating 是新版本写入，Cleaning up 是移除被替换的旧版本。若只想升级已经安装的包而不安装新包，改用 -Fvh。

**降级包**

默认 -U 不接受更旧的包，要加 --oldpackage 才允许降级。

```bash
rpm -Uvh --oldpackage ./nginx-1.20.1-14.el8.x86_64.rpm
```

输出格式与升级相同，但会用旧版本替换当前的新版本。降级可能影响依赖该包的其他软件，操作前应评估兼容性。

**卸载包**

用 -e 加包名卸载，注意不是文件名。

```bash
rpm -e nginx
```

成功时没有任何输出。若其他包依赖它，会报依赖错误并中止；确认要强行移除可加 --nodeps，但那会留下断掉依赖关系的系统状态。

**校验已安装的包**

用 -V 检查文件是否被改动，无差异时没有输出。

```bash
rpm -V nginx
```

若配置文件被修改，会输出类似：

```
S.5....T.  c /etc/nginx/nginx.conf
```

前面九位依次对应大小、模式、摘要、设备号、链接、属主、属组、修改时间、能力等检查项，点号表示该项通过，出现字母则说明该项变化：S 表示大小不同、M 表示权限或类型不同、5 表示摘要不同、U 表示属主改变、G 表示属组改变、T 表示修改时间改变。末尾的 c 标记该文件是配置文件，最后是被检查的路径。

**忽略依赖并安装脚本检查**

--nodeps 跳过依赖检查，--test 只预演不真正写入，两者组合可安全地查看潜在冲突。

```bash
rpm -ivh --test --nodeps ./some-package-1.0-1.noarch.rpm
```

输出：

```
Verifying...                          ################################# [100%]
Preparing...                          ################################# [100%]
```

结束后系统里并没有安装该包。--nodeps 在有十足把握时才用于真实安装；而 --noscripts 可在真实安装时跳过包内脚本，适用于脚本执行会出错的场景。

**强制覆盖安装**

--force 可覆盖已安装的包及其冲突文件，用于修复严重损坏的安装。

```bash
rpm -ivh --force ./nginx-1.20.1-14.el8.x86_64.rpm
```

输出与普通安装类似，但会绕过"已安装"、"文件冲突"等检查。它会同时启用 --replacepkgs、--replacefiles 和 --oldpackage，跳过多项安全检查，务必确认这是预期行为后再执行。

**重建 RPM 数据库**

当查询出现数据库相关错误时，用 --rebuilddb 依据已安装包重建索引。

```bash
rpm --rebuilddb
```

成功时通常没有输出，耗时取决于已安装包的数量。执行前应备份 /var/lib/rpm，重建过程中不要中断，并保持有足够的磁盘空间。''',
  ),
  LinuxCommand(
    name: 'snap',
    category: CategoryId.package,
    function: '跨发行版的应用软件包管理器',
    basicUsage: '''```bash
snap <子命令> [选项] [包名...]
```

snap 是一种跨 Linux 发行版的软件打包与分发方式，它把应用连同运行所需的依赖一起打包成一个 snap 文件，由后台守护进程 snapd 负责安装、更新和运行。由于自带依赖，同一个 snap 可以在 Ubuntu、Debian、Fedora 等许多发行版上运行，而不必关心底层系统装了哪些库。安装 snap 通常需要 root 权限，查询类操作则普通用户就能执行，可执行文件被放到 /snap/bin 并加入 PATH，因此装好后往往可以直接在终端输入应用名启动。

snap 的一个核心特性是沙箱隔离。默认情况下，snap 中的应用运行在与系统隔离的环境里，借助 AppArmor、seccomp 和命名空间等内核机制限制其权限，只能访问被认定安全的最小资源集合。如果应用需要访问网络、摄像头、声卡或用户主目录等系统资源，必须通过接口（interface）显式授权，由 snapd 把应用的"插头"（plug）和系统的"插槽"（slot）连接起来。这种设计让应用难以越界影响系统或其他程序。

隔离的严格程度由 confinement（约束级别）决定，常见有三种。strict 是默认级别，snap 完全隔离，访问任何系统资源都需要通过接口；classic 让应用像传统软件包一样自由访问系统资源，发布到商店需要人工审核，安装时必须显式加 --classic；devmode 是给打包者开发调试用的模式，snap 以严格隔离运行但拥有对系统资源的完全访问并输出调试信息，它不能发布到 stable 渠道、不会出现在搜索结果里、也不会自动更新。此外还有 --jailmode，可以强制把包按 strict 方式安装，即使打包者声明了 classic 或 devmode。

渠道（channel）决定了安装和更新时追踪哪个版本流。snap 通常有 stable、candidate、beta、edge 四条渠道，稳定性依次降低、新特性依次增多：stable 是普通用户默认使用的稳定版，edge 则最接近开发前沿。渠道归属于一个 track（如默认的 latest），完整写法形如 latest/stable。安装时用 --channel 指定来源，装好后也可以用 snap switch 改变追踪的渠道。发布哪个版本到哪条渠道完全由发布者决定。

更新与回滚是 snap 的另一大特色。snapd 默认每天自动检查四次更新，发现有新修订版就会在后台自动刷新，因此大多数情况下无需手动升级；用 snap refresh 可以立即检查并安装更新，用 snap refresh --hold 还能临时暂停自动更新。每次更新都会保留旧的修订版，一旦新版本出问题，可以用 snap revert 回退到上一个修订版（或用 --revision 指定某个修订版），配置数据也会一并回退；被回退掉的版本会出现在 snap list --all 的输出里，Notes 列标记为 disabled。snap 操作具有原子性：要么完整成功，要么干净地回滚到操作前的状态。

日常常用的子命令包括 install（安装）、remove（卸载）、list（列出已安装）、find（搜索商店）、info（查看详情）、refresh（更新）、revert（回滚）、enable 与 disable（启停）、connections 与 interface（接口）、alias（命令别名）、logs（日志）以及 version（版本信息）。下面逐一介绍。''',
    options: '''snap 的选项以子命令形式呈现，下面按用途列出常用子命令及关键参数。

- `snap install <包名>`：从 Snap Store 安装应用。可一次指定多个包名；首次安装时会自动装好所需的 snap 依赖（如核心平台 snap）。包名可写实例名（如 vlc_my），也可用本地 .snap 文件路径安装。

- `snap remove <包名>`：卸载已安装的 snap，删除该修订版及其私有数据。卸载是可回滚的原子操作，执行时通常需要 root 权限。

- `snap list`：列出所有已安装的 snap。加 `--all` 会把每个 snap 的所有修订版都列出来，包括被回滚后标记为 disabled 的旧版本；加包名可只看指定的 snap。

- `snap find [关键词]`：在 Snap Store 中搜索应用。不带关键词时返回推荐列表，可用 `--section=` 限定分类（如 games、utilities），输出中的 ✓ 表示发布者已通过验证。

- `snap info <包名>`：显示某个 snap 的详细信息，包括描述、发布者、安装大小，以及各渠道（stable/candidate/beta/edge）当前的版本、发布日期、修订号和大小；加 `--verbose` 还能看到 confinement 等更多字段。

- `snap refresh [包名]`：检查并应用更新。不带包名时更新所有 snap；带包名时只更新指定 snap。常用参数有 `--list`（只列出有可用更新的包）、`--channel`（换到指定渠道并刷新）、`--revision`（刷新到指定修订版）、`--hold=<时长>`（暂停自动更新，单位 s/m/h，或 forever）、`--unhold`（取消暂停）。

- `snap revert <包名>`：把 snap 回退到上一个修订版，配置数据一并回退。可用 `--revision <编号>` 指定回退到某个历史修订版。注意用户数据目录中的内容通常不随之回退。

- `snap enable <包名>` / `snap disable <包名>`：启用或禁用一个已安装的 snap。禁用后其命令不可用、服务停止，但未卸载，可随时重新启用。

- `snap connections [包名]`：列出 snap 的接口连接情况，显示每个插件（plug）连接到哪个插槽（slot）以及是否为手动连接（manual）。不带包名时列出系统全部连接。

- `snap interface <接口名>` / `snap interfaces`：查看某个接口或全部接口的说明及已连接的 plug 和 slot。连接与断开接口分别用 `snap connect <snap>:<plug> <slot>` 和 `snap disconnect <snap>:<plug>`。

- `snap alias <包.应用> <别名>` / `snap aliases`：为 snap 提供的命令创建别名，便于用更短的名字调用；`snap unalias <别名>` 删除别名。

- `snap logs [包名]`：查看 snap 服务的日志。对排查后台服务故障很有用，可加 `-n <行数>` 限制输出行数，或 `-f` 持续跟踪。

- `snap version`：显示 snap 客户端、snapd 守护进程、内核和发行版等版本信息，常用于确认环境。

- `snap run <包名>`：显式运行 snap 中的应用。多数情况下直接输入应用名即可，但当命令与系统已有命令冲突或需要精确指定时，用 snap run 更可靠。

- `snap switch --channel=<渠道> <包名>`：改变某个 snap 追踪的渠道，但不立即下载新版本，需随后执行 snap refresh 才会切换过去。

- `--classic`：安装时启用 classic 约束，让应用像传统包一样自由访问系统资源。仅对发布者声明支持 classic 且通过审核的 snap 有效。

- `--devmode`：安装时启用开发模式，以严格隔离运行但赋予完全的系统访问并输出调试信息。是给打包者测试用的，不能发布到 stable 渠道，也不会自动更新。

- `--jailmode`：安装时强制使用严格隔离，即使该 snap 声明的是 classic 或 devmode。适合希望把应用关进沙箱的场景。

- `--channel=<渠道>`：安装或刷新时指定要使用的渠道，如 `--channel=edge vlc`，完整形式可写 `--channel=latest/beta`。

- `--revision=<编号>`：安装、刷新或回滚时指定具体的修订号（Rev），用于精确锁定或回退到某个版本。

- `--verbose`：输出更详细的信息，常用于 snap info 和 snap list，以显示 confinement、开发模式等额外字段。

- `--all`：用于 snap list，列出每个 snap 的所有历史修订版，包括已禁用（disabled）的版本。

snap 的子命令大多接受包名作为参数，参数顺序一般不影响结果；对系统状态的修改（install、remove、refresh、revert、enable、disable、connect 等）需要 root 权限。''',
    examples: '''**安装一个 snap 应用**

从 Snap Store 安装 VLC，依赖会自动装好。

```bash
sudo snap install vlc
```

**安装 classic 约束的应用**

某些需要自由访问系统的应用（如代码编辑器）必须显式加 --classic，否则会拒绝安装。

```bash
sudo snap install --classic code
```

**从指定渠道安装**

安装 edge 渠道的版本以体验最新特性，稳定性低于默认的 stable。

```bash
sudo snap install --channel=edge vlc
```

**安装本地 snap 文件并使用开发模式**

调试自己打包的 snap 时，用 --devmode 放宽权限并输出调试信息。

```bash
sudo snap install --devmode ./my-app_1.0_amd64.snap
```

**卸载一个 snap**

删除 VLC 及其数据。

```bash
sudo snap remove vlc
```

**列出已安装的 snap**

查看系统里所有 snap 的版本、修订号和追踪渠道。

```bash
snap list
```

典型输出：

```
Name    Version    Rev    Tracking       Publisher    Notes
core22  20231123   1033   latest/stable  canonical✓   base
firefox 120.0.1-1  3504   latest/stable  mozilla✓     -
snapd   2.60.4     20290  latest/stable  canonical✓   snapd
vlc     3.0.19     3721   latest/stable  videolan✓    -
```

字段逐行解释：Name 是 snap 的名称；Version 是所安装版本的应用版本号，由开发者自行命名；Rev 是修订号（revision），由商店在上传时自动分配，每次发布都是唯一且递增的编号，即使版本号相同也能靠它区分不同构建；Tracking 是追踪的渠道（完整形式含 track，如 latest/stable）；Publisher 是发布者名称，带 ✓ 表示已通过身份验证的可信发布者；Notes 是备注，常见的有 base（该 snap 是其他 snap 依赖的基础平台）、snapd（snapd 自身）、classic（以 classic 约束安装）、held（更新被暂停）或 disabled（被回滚禁用的旧版本），普通应用通常显示 `-`。

**列出所有修订版**

加上 --all 可以看到被回滚后禁用的旧版本。

```bash
snap list --all vlc
```

输出类似：

```
Name  Version  Rev  Tracking       Publisher   Notes
vlc   3.0.5-1  768  latest/stable  videolan✓   disabled
vlc   3.0.19   3721 latest/stable  videolan✓   -
```

**在商店中搜索应用**

按名称或描述搜索，✓ 表示发布者已验证。

```bash
snap find "media player"
```

输出类似：

```
Name  Version  Developer   Notes  Summary
vlc   3.0.4    videolan✓   -      The ultimate media player.
```

**查看 snap 的详细信息**

了解 VLC 的发布者、描述以及各渠道的版本情况。

```bash
snap info vlc
```

典型输出：

```
name:      vlc
summary:   The ultimate media player
publisher: VideoLAN✓
license:   GPL-2.0+
description: |
  VLC is the ultimate media player and media framework.
commands:
  - vlc
channels:
  latest/stable:    3.0.19                       2023-10-13  (3721)  336MB  -
  latest/candidate: 3.0.19                       2023-10-02  (3721)  336MB  -
  latest/beta:      3.0.20-27-g795b1bc62b        2023-12-13  (3862)  336MB  -
  latest/edge:      4.0.0-dev-26928-g9bc7ded0f0  2023-12-13  (3863)  692MB  -
installed:          3.0.19                                   (3721)  336MB  -
```

channels 段解释：每条渠道依次给出渠道名、该渠道当前版本号、发布日期、修订号（括号内）、下载大小和备注；stable 是默认稳定渠道，candidate 是候选发布，beta 和 edge 更前沿但可能不稳定；installed 行显示本机实际安装的版本、修订号和大小，可与 stable 行对照判断是否为最新。

**手动检查并更新**

立即检查指定 snap 的追踪渠道是否有新版本并刷新。

```bash
sudo snap refresh vlc
```

若已是最新，输出 `All snaps up to date.`；否则显示类似 `vlc 3.0.20 from VideoLAN✓ refreshed`。

**只列出可更新的 snap**

不实际更新，仅查看哪些 snap 有新版本可用。

```bash
snap refresh --list
```

**临时暂停自动更新**

把 VLC 的自动更新暂停 24 小时，单位可用 s、m、h，省略时长则无限期暂停。

```bash
sudo snap refresh --hold=24h vlc
```

输出类似：

```
General refreshes of "vlc" held until 2023-10-26T14:10:53+01:00
```

**取消暂停自动更新**

恢复 VLC 的正常自动更新。

```bash
sudo snap refresh --unhold vlc
```

**回退到上一个版本**

新版本有问题时，回退到更新前的修订版，配置数据也会一并回退。

```bash
sudo snap revert vlc
```

输出类似 `vlc reverted to 3.0.5-1`；也可加 `--revision 768` 指定回退到某个历史修订版。注意用户数据目录里的内容通常不会跟着回退。

**禁用一个 snap**

临时停用而不卸载，其命令和服务都会停止。

```bash
sudo snap disable vlc
```

**重新启用一个 snap**

把已禁用的 snap 恢复可用。

```bash
sudo snap enable vlc
```

**查看接口连接情况**

列出 VLC 的插件连接到了哪些系统插槽，manual 表示手动连接。

```bash
snap connections vlc
```

输出类似：

```
Interface  Plug              Slot    Notes
network    vlc:network       :network  -
home       vlc:home          :home     -
```

**手动连接接口**

当应用需要访问某资源却未自动连接时，手动把 plug 接到 slot。

```bash
sudo snap connect vlc:camera :camera
```

**查看接口说明**

查看 network 接口的作用及当前连接情况。

```bash
snap interface network
```

**创建命令别名**

为 snap 内的应用创建短别名，方便调用。

```bash
sudo snap alias vlc.vlc myplayer
snap aliases
```

`snap aliases` 输出类似：

```
Command   Alias      Notes
vlc.vlc   myplayer   manual
```

**查看 snap 服务日志**

排查后台服务问题时查看日志，用 -n 限制行数。

```bash
sudo snap logs vlc -n 20
```

**查看 snap 版本信息**

确认客户端、守护进程和内核版本。

```bash
snap version
```

输出类似：

```
snap    2.60.4
snapd   2.60.4
series  16
kernel  6.5.0-25-generic
```

**切换追踪渠道**

把 VLC 切换到 beta 渠道追踪，随后执行 snap refresh 才会真正下载切换。

```bash
sudo snap switch --channel=beta vlc
sudo snap refresh vlc
```

**显式运行 snap 中的应用**

当命令名与系统已有命令冲突时，用 snap run 精确启动。

```bash
snap run vlc
```''',
  ),
  LinuxCommand(
    name: 'yum',
    category: CategoryId.package,
    function: '基于软件仓库自动解决依赖并管理 RPM 软件包',
    basicUsage: '''```bash
yum [选项] 命令 [包名...]
```

yum 是构建在 RPM 之上的包管理前端，它最大的价值在于自动处理依赖关系。用户只要给出想安装的包名，yum 就会到配置好的软件仓库里查找这个包以及它所需的一切依赖，算出一套完整的安装方案，然后连同依赖一起装好；卸载时也能按方案把不再需要的依赖一并清理。相比直接操作单个 rpm 文件，它把管理员从手工追踪依赖的繁琐里解放出来，是 RHEL、CentOS 等系统日常安装软件的主要方式。

yum 的软件来源由仓库配置决定，配置文件统一放在 /etc/yum.repos.d/ 目录下，以 .repo 为后缀。每个文件里可以定义多个仓库段，方括号中的是仓库 id，下面用 name 写描述、baseurl 或 mirrorlist 指出包的位置、enabled 表示是否启用、gpgcheck 表示是否校验签名、gpgkey 指向公钥地址。 yum 第一次使用某个仓库时会把仓库的元数据下载到本地缓存，之后查询和计算依赖都基于这份缓存，所以换源或修改配置后常用 yum makecache 重建缓存，缓存出现异常时用 yum clean all 清理。运行时用 --enablerepo 临时启用某个默认关闭的仓库，用 --disablerepo 临时关掉某个仓库，这两个开关只对当前这一次命令生效，不会改动配置文件。

yum 的每一项操作都是一次事务：它先把要安装、升级、卸载的包列成清单展示给用户，等待确认后才执行，执行过程记入 /var/log/yum.log，并给每次事务分配一个编号。凭着这些编号，yum history 能回看过去做过什么，yum history undo 可以把某次事务的操作反过来做，yum history redo 则再执行一遍，这就为误操作提供了回滚手段。

每次安装、卸载、升级都会等待用户输入 y 确认，在脚本或批量部署中显然不方便，这时用 -y 让 yum 自动回答"是"。包名支持通配符，所以 yum install \u0027php*\u0027 可以一次安装一组匹配的包。查询类命令很多，list 看包、info 看详情、search 按关键字搜、provides 按文件或能力反查包名，熟练使用它们能在安装前把情况摸清楚。需要说明的是，在不少较新的系统上 yum 这个命令已与 dnf 指向同一个程序，两者的命令写法基本通用，但下面提到的仓库路径与事务历史概念在两代工具里都成立。''',
    options: '''- `install`：安装一个或多个包及其依赖，写法 yum install 包名。若包已安装则提示已安装并跳过，可加 -y 免确认。

- `remove`、`erase`：卸载一个或多个包，写法 yum remove 包名或 yum erase 包名。默认会同时移除那些仅因依赖它而被装上的包，删除前务必看清清单。

- `reinstall`：重新安装已安装的包，用于修复被误删或损坏的文件。要求该包在仓库中仍然存在且版本可获取。

- `update`：升级指定的包或全部包，写法 yum update [包名]。不跟包名时升级系统里所有有新版可用的软件包，是打补丁的常用命令。

- `upgrade`：与 update 作用相近，在多数配置下两者等价，同样用于把包升级到仓库中的新版本。

- `downgrade`：把包降级到仓库中仍可获取的较早版本，写法 yum downgrade 包名。老版本是否可用取决于仓库是否保留旧包。

- `check-update`：只列出有新版可用、值得升级的包，不做任何实际改动。常用于脚本中判断是否需要更新，存在可用更新时返回码为 100。

- `list`：列出包，写法 yum list [all|installed|available|updates]。installed 只看已安装，available 只看仓库可装，updates 只看可升级，支持 glob 通配。

- `search`：按关键字在包名和摘要信息中搜索，写法 yum search 关键字。记不清准确包名时用它先找候选。

- `info`：显示包的详细信息，写法 yum info 包名，包含版本、发行号、大小、仓库来源、许可证和描述，不跟包名时列出全部包的信息。

- `provides`、`whatprovides`：查询某个文件或能力由哪个包提供，写法 yum provides 文件路径或特性名。即使目标包尚未安装也能查出结果，是"这个命令该装哪个包"类问题的首选工具。

- `clean`：清理本地缓存，写法 yum clean [packages|metadata|expire-cache|rpmdb|plugins|all]。all 清空全部缓存，缓存占满磁盘或元数据过期报错时常用。

- `makecache`：把仓库元数据下载并缓存到本地，让后续查询更快。新加仓库或修改配置后执行一次很有必要。

- `repolist`：列出当前启用或已配置的仓库，写法 yum repolist [all|enabled|disabled]，显示仓库 id、名称和包数量。

- `deplist`：列出某个包的依赖关系以及能提供这些依赖的包，用于安装失败时分析依赖从何而来。

- `groups`、`grouplist`、`groupinstall`、`groupupdate`、`groupremove`、`groupinfo`：包组相关命令，分别用于查看分组、安装整组、升级整组、卸载整组和查看组内明细。 yum groupinstall \u0027开发工具\u0027 可一次装齐编译所需的一整套软件。

- `history`：查看或操作事务历史，写法 yum history [list|info|undo|redo|rollback]。list 列出事务编号，info 看某次事务详情，undo 撤销某次事务，redo 重做，rollback 回滚到指定事务之后的状态。

- `localinstall`：从本地 rpm 文件或 HTTP/FTP 地址安装包，写法 yum localinstall 文件.rpm。它同样会通过仓库解析依赖，在新版本里通常直接用 yum install 加文件路径即可。

- `history undo`：专门用来回滚的操作，写法 yum history undo 编号。它把指定事务中安装的包卸载、卸载的包重装，从而撤销那次变更。

- `-y`, `--assumeyes`：对所有交互式提问自动回答"是"，批量部署和脚本中必备。与之相对 --assumeno 自动回答"否"。

- `-q`, `--quiet`：静默模式，只输出必要信息，适合在脚本里取结果时减少干扰。

- `-v`, `--verbose`：输出更详细的过程信息，安装失败想看清楚每一步时打开它。

- `--enablerepo`：临时启用指定 id 的仓库，可用逗号分隔多个或用通配符，可重复指定。只对本次命令生效，不会写入配置。

- `--disablerepo`：临时禁用指定 id 的仓库，规则与 --enablerepo 相同。排查某个仓库引起的冲突时很有用。

- `--nogpgcheck`：跳过 GPG 签名校验，用于仓库密钥缺失或自签名包的临时安装。跳过校验降低了来源可信度，长期使用应先正确导入公钥。

- `--noplugins`：禁用所有已安装的 yum 插件，用于排除插件导致的异常。

- `--skip-broken`：当某些包因依赖问题无法满足时跳过它们继续处理其余包，而不是整体失败。

- `--setopt`：临时设置任意配置项或仓库选项，写法 --setopt=选项=值，用于不改动配置文件的情况下覆盖某个参数。

- `--downloadonly`：只下载包而不安装，下载结果被放进缓存目录，便于离线分发。常与 --downloaddir 配合指定保存位置。

- `-c`, `--config`：指定另一个 yum 配置文件，而非默认的 /etc/yum.conf。''',
    examples: '''**安装指定的软件包**

yum install 会自动解析依赖并列出方案，等待确认后执行。

```bash
yum install httpd
```

输出：

```
Loaded plugins: fastestmirror, langpacks
Loading mirror speeds from cached hostfile
 * base: mirrors.aliyun.com
 * extras: mirrors.aliyun.com
 * updates: mirrors.aliyun.com
Resolving Dependencies
--> Running transaction check
---> Package httpd.x86_64 0:2.4.6-97.el7.centos will be installed
--> Processing Dependency: httpd-tools = 2.4.6-97.el7.centos for package: httpd-2.4.6-97.el7.centos.x86_64
--> Running transaction check
---> Package httpd-tools.x86_64 0:2.4.6-97.el7.centos will be installed
--> Finished Dependency Resolution

Dependencies Resolved

================================================================================
 Package         Arch       Version                     Repository        Size
================================================================================
Installing:
 httpd           x86_64     2.4.6-97.el7.centos         updates         2.7 M
Installing for dependencies:
 httpd-tools     x86_64     2.4.6-97.el7.centos         updates          89 k

Transaction Summary
================================================================================
Install  1 Package (+1 Dependent package)

Total download size: 2.8 M
Installed size: 9.6 M
Is this ok [y/d/N]:
```

开头是加载插件和从缓存的镜像站点信息中挑速度较快的镜像；接着 Resolving Dependencies 到 Finished Dependency Resolution 是依赖解析过程，能看到httpd 需要 httpd-tools，于是把它也纳入计划。Dependencies Resolved 下面的表格是最终方案，Package 是包名，Arch 是架构，Version 是版本，Repository 指出从哪个仓库取包，Size 是下载大小，Installing 是要装的包，Installing for dependencies 是被连带装上的依赖。Transaction Summary 汇总本次动作和总下载量、安装后占用空间。最后的 Is this ok 等待用户输入 y 确认；输入 n 放弃，输入 d 只下载不安装。确认后 yum 会依次下载并安装，最后出现 Complete! 表示完成。

**列出软件包**

yum list 分门别类地列出包，是查询时最常用的命令。

```bash
yum list bash httpd
```

输出：

```
Loaded plugins: fastestmirror, langpacks
Loading mirror speeds from cached hostfile
 * base: mirrors.aliyun.com
 * extras: mirrors.aliyun.com
 * updates: mirrors.aliyun.com
Installed Packages
bash.x86_64                    4.2.46-34.el7                   @anaconda
Available Packages
httpd.x86_64                   2.4.6-97.el7.centos             updates
```

第一段仍是插件与镜像信息，可不必关注。Installed Packages 段列出已安装的包，三列依次是 包名.架构、版本发行号、来源仓库；来源里带 @ 符号（这里是 @anaconda）表示本机已安装，而不是一个可下载的仓库。Available Packages 段列出仓库中可安装但尚未安装的包，最后一列是它所在的仓库 id。整条命令没有带 installed、available 等限定词时，yum 会同时显示这两类结果。

**只列出已安装的包**

加 installed 限定词可把结果限定在本机已安装的包上。

```bash
yum list installed \u0027nginx*\u0027
```

输出：

```
Loaded plugins: fastestmirror, langpacks
Installed Packages
nginx.x86_64                   1:1.20.1-14.el7                 @epel
nginx-filesystem.noarch        1:1.20.1-14.el7                 @epel
```

包名中的冒号前数字是版本 epoch，用于在版本号规则变化时保证比较正确；末尾的 @epel 表明这两个包来自 epel 仓库。

**卸载软件包**

yum remove 按包名卸载，并展示将要移除的包清单供确认。

```bash
yum remove httpd
```

输出节选：

```
Resolving Dependencies
--> Running transaction check
---> Package httpd.x86_64 0:2.4.6-97.el7.centos will be erased
--> Finished Dependency Resolution
Dependencies Resolved

================================================================================
 Package         Arch       Version                     Repository        Size
================================================================================
Removing:
 httpd           x86_64     2.4.6-97.el7.centos         @updates        9.6 M

Transaction Summary
================================================================================
Remove  1 Package

Installed size: 9.6 M
Is this ok [y/N]:
```

表格里 Removing 段列出将被删除的包，Size 是它占用磁盘的大小。确认后 yum 执行卸载。erase 是 remove 的同义命令，效果完全一样。卸载前务必看清是否连带删除了还要用的依赖包。

**重新安装软件包**

reinstall 用仓库里的包覆盖当前安装，可找回被误删的文件。

```bash
yum reinstall -y httpd
```

输出末尾：

```
Reinstalling:
 httpd           x86_64     2.4.6-97.el7.centos         updates         2.7 M

Transaction Summary
================================================================================
Reinstall  1 Package
...
Complete!
```

-y 让 yum 跳过确认直接执行。reinstall 不会改变版本，只是把同一版本重装一遍，因此可恢复丢失或被改乱的受管文件，但用户自己修改过的配置文件通常会被保留。

**升级所有软件包**

yum update 不跟包名时升级系统中有新版可用的全部包。

```bash
yum update -y
```

输出节选：

```
Resolving Dependencies
--> Running transaction check
---> Package glibc.x86_64 0:2.17-317.el7 will be updated
---> Package glibc.x86_64 0:2.17-325.el7_9 will be an update
--> Finished Dependency Resolution
...
Upgrade  3 Packages

Total download size: 12 M
...
Complete!
```

will be updated 指的是将被替换的旧版本，will be an update 指将要装上的新版本。升级涉及核心库时可能需要重启相关服务或整个系统才能生效。

**检查可用更新**

check-update 只列出可升级的包，不改动系统，适合纳入定时巡检。

```bash
yum check-update
```

输出节选：

```
Loaded plugins: fastestmirror, langpacks
Loading mirror speeds from cached hostfile

glibc.x86_64                   2.17-325.el7_9                  updates
kernel.x86_64                  3.10.0-1160.90.1.el7            updates
openssl.x86_64                 1:1.0.2k-25.el7_9               updates
```

每行是可升级的包、可升级到的版本和所在仓库。若没有可用更新则没有这类行输出；存在更新时命令返回码为 100，脚本里可据此判断是否需要升级。

**按关键字搜索包**

记不清准确包名时用 search 在名称和摘要里模糊查找。

```bash
yum search nginx
```

输出节选：

```
============================= N/S matched: nginx ==============================
nginx.x86_64 : A high performance web server and reverse proxy server
nginx-filesystem.noarch : The basic directory layout for the Nginx server
nginx-mod-http-geoip.x86_64 : Nginx HTTP geoip module
```

N/S matched 表示按名称或摘要匹配，每条给出包名和一句话说明，据此可以挑选要装的具体包。

**查看包的详细信息**

info 给出比 list 更全面的说明。

```bash
yum info httpd
```

输出：

```
Loaded plugins: fastestmirror, langpacks
Installed Packages
Name        : httpd
Arch        : x86_64
Version     : 2.4.6
Release     : 97.el7.centos
Size        : 9.6 M
Repo        : installed
From repo   : updates
Summary     : Apache HTTP Server
License     : ASL 2.0
URL         : http://httpd.apache.org/
Description : The Apache HTTP Server is a powerful, efficient, and extensible web server.
```

Name、Arch、Version、Release 标识包的身份；Size 是安装后占用空间；Repo 为 installed 表示本机已安装，From repo 说明当初从哪个仓库取得；Summary 是简短说明，Description 是详细描述，License 与 URL 给出许可证和项目主页。

**按文件反查所属包**

provides 能查出某个文件或能力由哪个包提供，即便该包还没装。

```bash
yum provides \u0027*/bin/top\u0027
```

输出节选：

```
procps-ng-3.3.10-28.el7.x86_64 : System and process monitoring utilities
Repo        : base
Matched from:
Filename    : /usr/bin/top
```

Matched from 下给出匹配到的文件路径，说明 top 命令由 procps-ng 包提供。安装后可用 rpm -qf 对已存在的文件做同样的反查。whatprovides 是 provides 的同义写法。

**清理本地缓存**

缓存异常或占空间时用 clean 清理，all 清空全部内容。

```bash
yum clean all
```

输出：

```
Loaded plugins: fastestmirror, langpacks
Cleaning repos: base extras updates
Cleaning up everything
Maybe you want: rm -rf /var/cache/yum, to also free up space taken by orphaned data from disabled or removed repos
```

Cleaning repos 列出被处理的仓库，最后一行是可选建议，提示还可手动删除残留目录。清理后下次操作会重新下载元数据，因此头一次执行会稍慢。

**列出软件仓库**

repolist 显示当前生效的仓库及其包数量。

```bash
yum repolist
```

输出：

```
Loaded plugins: fastestmirror, langpacks
Loading mirror speeds from cached hostfile
 * base: mirrors.aliyun.com
 * extras: mirrors.aliyun.com
 * updates: mirrors.aliyun.com
repo id              repo name                                     status
base/7/x86_64        CentOS-7 - Base                               10,072
extras/7/x86_64      CentOS-7 - Extras                                518
updates/7/x86_64     CentOS-7 - Updates                             4,932
repolist: 15,522
```

repo id 是仓库标识，repo name 是描述，status 是该仓库中可用包的数量，最后 repolist 是合计。加 all 可连禁用的仓库一起显示，disabled 只显示被禁用的。

**临时启用或禁用仓库**

--enablerepo 和 --disablerepo 只对当前命令生效，不改动配置文件。

```bash
yum --enablerepo=epel --disablerepo=updates install htop
```

输出：

```
Loaded plugins: fastestmirror, langpacks
epel                                                                 5,215/5,215
---> Package htop.x86_64 0:2.2.0-1.el7 will be installed
...
Install  1 Package
Is this ok [y/N]:
```

这里临时打开 epel 仓库、关掉 updates 仓库，再从 epel 中安装 htop。两个选项都支持逗号分隔多个 id 或通配符，也可重复书写，适合只从特定仓库取包的场景。

**管理包组**

grouplist 列出可安装的包组，groupinstall 一次安装整组软件。

```bash
yum grouplist | head -n 12
```

输出：

```
Loaded plugins: fastestmirror, langpacks
Available Environment Groups:
   Minimal Install
   Infrastructure Server
   File and Print Server
   Basic Web Server
   Virtualization Host
Installed Groups:
   Development Tools
Available Groups:
   Compatibility Libraries
   Console Internet Tools
```

Available Environment Groups 是整套环境，Installed Groups 是已安装的组，Available Groups 是尚未安装的组。安装时用 yum groupinstall \u0027Development Tools\u0027 即可一次装齐该组内的软件包。

**查看事务历史**

history 为每次变更分配编号，便于回看和回滚。

```bash
yum history list
```

输出：

```
Loaded plugins: fastestmirror, langpacks
ID     | Login user               | Date and time    | Action(s)      | Altered
-------------------------------------------------------------------------------
     5 | root <root>              | 2026-11-20 09:12 | Install        |    2
     4 | root <root>              | 2026-11-18 14:33 | Update         |   13
     3 | root <root>              | 2026-11-15 10:05 | Install        |    1
     2 | root <root>              | 2026-11-10 16:47 | Erase          |    1
     1 | root <root>              | 2026-11-01 11:20 | Install        |   87
history list
```

ID 是事务编号，Date and time 是执行时间，Action(s) 是动作类型，Altered 是受影响包的数量。编号 1 通常是系统初始化时的安装，改动包数最多。

**回滚某次事务**

yum history undo 把指定编号的操作反向执行，是误操作后的补救手段。

```bash
yum history undo 5
```

输出节选：

```
Undoing transaction 5, from Thu Nov 20 09:12:41 2026
    Install httpd-2.4.6-97.el7.centos.x86_64
    Install httpd-tools-2.4.6-97.el7.centos.x86_64
Resolving Dependencies
...
Erase  2 Packages
Is this ok [y/N]:
```

它把事务 5 中安装的包卸载掉，相当于撤销那次安装。yum history redo 5 则是重做该事务，yum history rollback 5 会撤销编号 5 之后的所有事务。执行回滚前先用 yum history info 5 看清该事务的具体内容，避免误伤后续变更。

**从本地 rpm 文件安装**

localinstall 安装本地包，同时借助仓库解析依赖。

```bash
yum localinstall ./nginx-1.20.1-14.el7.x86_64.rpm
```

输出：

```
Resolving Dependencies
--> Running transaction check
---> Package nginx.x86_64 1:1.20.1-14.el7 will be installed
--> Finished Dependency Resolution
...
Installing:
 nginx           x86_64     1:1.20.1-14.el7              /nginx-1.20.1-14.el7.x86_64.rpm
...
Is this ok [y/N]:
```

注意来源列显示为本地文件路径而非仓库 id。依赖若本地缺失，yum 仍会尝试从已配置仓库补齐，这正是它优于直接用 rpm -i 的地方。新版本里直接写 yum install 加文件路径也能达到相同效果。

**构建元数据缓存**

makecache 预先下载仓库元数据，让后续查询更快。

```bash
yum makecache
```

输出：

```
Loaded plugins: fastestmirror, langpacks
Loading mirror speeds from cached hostfile
 * base: mirrors.aliyun.com
 * extras: mirrors.aliyun.com
 * updates: mirrors.aliyun.com
Metadata Cache Created
```

出现 Metadata Cache Created 表示缓存建立成功。更换仓库地址或新增仓库后执行它，可以避免查询时使用过期的元数据。''',
  ),
];
