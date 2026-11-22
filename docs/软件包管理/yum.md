# yum

## 功能

基于软件仓库自动解决依赖并管理 RPM 软件包

## 基本用法

```bash
yum [选项] 命令 [包名...]
```

yum 是构建在 RPM 之上的包管理前端，它最大的价值在于自动处理依赖关系。用户只要给出想安装的包名，yum 就会到配置好的软件仓库里查找这个包以及它所需的一切依赖，算出一套完整的安装方案，然后连同依赖一起装好；卸载时也能按方案把不再需要的依赖一并清理。相比直接操作单个 rpm 文件，它把管理员从手工追踪依赖的繁琐里解放出来，是 RHEL、CentOS 等系统日常安装软件的主要方式。

yum 的软件来源由仓库配置决定，配置文件统一放在 /etc/yum.repos.d/ 目录下，以 .repo 为后缀。每个文件里可以定义多个仓库段，方括号中的是仓库 id，下面用 name 写描述、baseurl 或 mirrorlist 指出包的位置、enabled 表示是否启用、gpgcheck 表示是否校验签名、gpgkey 指向公钥地址。 yum 第一次使用某个仓库时会把仓库的元数据下载到本地缓存，之后查询和计算依赖都基于这份缓存，所以换源或修改配置后常用 yum makecache 重建缓存，缓存出现异常时用 yum clean all 清理。运行时用 --enablerepo 临时启用某个默认关闭的仓库，用 --disablerepo 临时关掉某个仓库，这两个开关只对当前这一次命令生效，不会改动配置文件。

yum 的每一项操作都是一次事务：它先把要安装、升级、卸载的包列成清单展示给用户，等待确认后才执行，执行过程记入 /var/log/yum.log，并给每次事务分配一个编号。凭着这些编号，yum history 能回看过去做过什么，yum history undo 可以把某次事务的操作反过来做，yum history redo 则再执行一遍，这就为误操作提供了回滚手段。

每次安装、卸载、升级都会等待用户输入 y 确认，在脚本或批量部署中显然不方便，这时用 -y 让 yum 自动回答"是"。包名支持通配符，所以 yum install 'php*' 可以一次安装一组匹配的包。查询类命令很多，list 看包、info 看详情、search 按关键字搜、provides 按文件或能力反查包名，熟练使用它们能在安装前把情况摸清楚。需要说明的是，在不少较新的系统上 yum 这个命令已与 dnf 指向同一个程序，两者的命令写法基本通用，但下面提到的仓库路径与事务历史概念在两代工具里都成立。

## 常用选项

- `install`：安装一个或多个包及其依赖，写法 yum install 包名。若包已安装则提示已安装并跳过，可加 -y 免确认。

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

- `groups`、`grouplist`、`groupinstall`、`groupupdate`、`groupremove`、`groupinfo`：包组相关命令，分别用于查看分组、安装整组、升级整组、卸载整组和查看组内明细。 yum groupinstall '开发工具' 可一次装齐编译所需的一整套软件。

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

- `-c`, `--config`：指定另一个 yum 配置文件，而非默认的 /etc/yum.conf。

## 常用用法示例

**安装指定的软件包**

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
yum list installed 'nginx*'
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
yum provides '*/bin/top'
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

Available Environment Groups 是整套环境，Installed Groups 是已安装的组，Available Groups 是尚未安装的组。安装时用 yum groupinstall 'Development Tools' 即可一次装齐该组内的软件包。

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

出现 Metadata Cache Created 表示缓存建立成功。更换仓库地址或新增仓库后执行它，可以避免查询时使用过期的元数据。
