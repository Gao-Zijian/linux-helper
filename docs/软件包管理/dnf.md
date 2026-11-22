# dnf

## 功能

新一代 RPM 包管理器自动解析依赖并管理软件包

## 基本用法

```bash
dnf [选项] 命令 [包名...]
```

dnf 是 yum 的继任者，全称 Dandified Yum，从 Fedora 以及 RHEL 8、Rocky Linux、AlmaLinux 等系统开始成为默认的包管理器。它保留了 yum 那种"给出包名、自动找齐依赖、成批安装"的使用方式，底层改用 libdnf 与 hawkey 完成依赖计算和查询，因此解析速度更快、占用内存更少，对依赖关系复杂的场景处理也更可靠。在不少新发行版上，输入 yum 实际上会转到 dnf，两者的常用命令写法大体一致。

dnf 的全局配置放在 /etc/dnf/dnf.conf，其中 [main] 段控制全局行为，例如 gpgcheck、installonly_limit、best、clean_requirements_on_remove 等；软件仓库的配置仍沿用 /etc/yum.repos.d/ 目录下的 .repo 文件，这与 yum 时代相同。dnf 会在元数据过期时自动刷新，所以没有单独的"先更新索引"步骤，但缓存出错时用 clean all 清理、再让它在下次操作时重建即可；需要强制刷新时可加 --refresh。临时使用某个仓库用 --enablerepo，临时跳过某个仓库用 --disablerepo，两者只影响当前这一次命令。

dnf 把每一次安装、升级、卸载都当作事务处理：先计算出完整的变更清单，展示给用户确认，然后一次性执行，并把结果记入事务历史。history 命令能列出、查看、撤销和重做这些事务，undo 可把某次误操作的影响反过来，rollback 则把系统恢复到某个事务之前的状态。这一机制让批量变更有了回退余地，是日常运维里非常值得养成的使用习惯。

DNF5 是用 C++ 重写的新版本，从 Fedora 41 起作为默认版本，命令层面做了一些调整，使用时要注意区分。最明显的是包组写法从旧的 dnf groupinstall 改为 dnf group install；启用或禁用仓库从 dnf config-manager --set-enabled 改为 dnf config-manager setopt 仓库id.enabled=1；原本属于插件的 repoquery 被并入了核心命令；模块化相关命令在逐步退场。常用操作如 install、remove、upgrade、list、search、info、provides、history 等在两代之间行为基本一致，但遇到写法不通时先确认系统用的是 DNF4 还是 DNF5，可用 dnf --version 查看。

## 常用选项

- `install`：安装一个或多个包及其依赖，写法 dnf install 包名。直接跟本地 .rpm 文件路径也能安装并解析依赖，旧的 localinstall 写法已不建议再使用。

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

- `-c`, `--config`：指定替代的配置文件，而非默认的 /etc/dnf/dnf.conf。

## 常用用法示例

**安装指定的软件包**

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
dnf list installed 'nginx*'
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
dnf provides '*/bin/htpasswd'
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

Available Groups 是可安装但尚未安装的组，Installed Groups 是已安装的组。安装用 dnf group install 'Development Tools'，查看组内包含哪些包用 dnf group info 'Development Tools'。注意 DNF5 采用这种带空格的新写法，旧的 dnf groupinstall 不再可用。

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

这里把 installonly_limit 临时改为 5，表示允许保留更多旧内核。DNF5 中启用或禁用仓库也走这个选项，例如 --setopt=epel.enabled=1。临时覆盖只作用于当前命令，想永久生效应修改 /etc/dnf/dnf.conf 或对应的 .repo 文件。
