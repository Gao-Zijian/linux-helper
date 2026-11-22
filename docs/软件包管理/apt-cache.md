# apt-cache

## 功能

查询 APT 软件包缓存中的元数据信息

## 基本用法

```bash
apt-cache [选项] 子命令 [参数...]
```

apt-cache 是专门用来"查资料"的工具，它从本机缓存的软件源索引里读取信息，回答"有哪些包""某个包什么版本""它依赖谁、谁又依赖它"这类问题。它只做查询，绝不改动系统状态，也不会真的下载或安装软件包。第一个参数是要执行的子命令，例如 apt-cache search 关键字、apt-cache show 包名、apt-cache policy 包名，不同的子命令完成不同的查询。

它依赖的索引来自 apt update（或 apt-get update）下载的结果，存放在 /var/lib/apt/lists 等位置。因为 apt-cache 只读本地缓存，所以即使当前没有网络也能查询；代价是如果很久没更新索引，查到的版本信息可能是旧的。绝大多数子命令在发现缓存缺失或过期时会自动重建缓存，你也可以用 gencaches 显式地重建一次。

查询的场景大致分几类。search 按关键字在包名和描述里做全文搜索，适合"我记得它大概叫××"的时候；show 显示某个包的完整记录，包括版本、依赖、大小、描述等；policy 显示版本选择策略，告诉你当前装的是什么、候选版本是谁、每个来源的优先级是多少，排查版本选择问题时特别顺手。depends 与 rdepends 分别列出正向依赖和反向依赖：前者是"这个包需要谁"，后者是"谁需要这个包"。madison 用表格列出某个包的所有可用版本，stats 给出整个缓存的统计数字。

这些子命令既能单独使用，也能借助选项调整行为，例如给 search 加 --names-only 只搜名字、给 depends 加 --recurse 递归展开依赖、给 show 加 --no-all-versions 只看候选版本。输出通常是纯文本，便于直接阅读，也方便用管道交给 grep、awk 等工具进一步筛选。

## 常用选项

- `-p`，`--pkg-cache`：指定主包缓存文件的存放位置。主缓存是所有查询操作的核心，一般无需改动，只在把缓存放到特殊路径时才用。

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

- `-h`，`--help`：显示简短的用法说明后退出。

## 常用用法示例

**重建软件包缓存**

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
apt-cache search --names-only '^python3-' | head -n 10
```

这里用正则 '^python3-' 匹配以 python3- 开头的包名，再用 head 只取前 10 行。把 search 的结果配合 grep、awk、sort 等工具，可以构造出更灵活的查询。
