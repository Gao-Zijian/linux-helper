# rpm

## 功能

管理系统中单个 RPM 软件包的安装查询升级校验与卸载

## 基本用法

```bash
rpm [选项] [包名或包文件...]
```

rpm 是直接操作 .rpm 软件包的底层工具，它把软件包里的文件解包安装到系统，同时把安装信息记录进位于 /var/lib/rpm 的本地数据库。之后对包的查询、校验和卸载，都是拿系统与这个数据库里记录的内容做比对。因为围绕的是单个包文件，它常被用来安装本地下载好的 rpm 文件，或用来确认某个文件究竟是哪个包装进来的。

rpm 的操作由模式选项决定：用 -q 进入查询模式，用 -V 进入校验模式，用 -i 安装新包，用 -U 升级（若未安装则顺带安装），用 -F 只升级已存在的旧包，用 -e 按包名卸载。除了查询和卸载跟的是包名，安装、升级、校验包文件跟的是 .rpm 文件路径，这个区别在使用时很容易搞混：rpm -q bash 查的是已安装的包，而 rpm -qpl nginx-1.20.1.rpm 查的是一个还没安装的包文件里包含哪些文件。

一个 rpm 包名通常由四段组成，形式为 名称-版本-发行版.架构.rpm，例如 nginx-1.20.1-14.el8.x86_64.rpm。名称是软件本身的名字，版本是上游发布的版本号，发行版由打包方添加并标明适配的系统（如 el8 表示 RHEL 8 系列），架构则说明包面向的硬件平台。常见架构里 x86_64 表示 64 位 Intel/AMD 处理器，aarch64 表示 64 位 ARM 处理器，i686 表示 32 位 x86，而 noarch 表示与架构无关，这类包通常是脚本、配置或纯文本文档，可以在任何平台上安装。下载包时要挑对架构，否则安装会被拒绝。

实际安装和升级时习惯把 -v 与 -h 一起用，写成 -ivh 或 -Uvh，前者输出详细过程，后者用一串 # 号打印解包进度，方便观察命令是否卡住。有个重要注意点：rpm 自身不做依赖关系解析，安装包时若缺少它依赖的其他包，命令会直接报错并列出缺失项，需要用户自行准备好这些依赖再重试；这一点在离线安装单个包时尤其要留心。此外，对配置文件的改动不会被卸载自动抹掉，rpm 往往会把它改名保留为 .rpmsave 或 .rpmnew，以免用户的个性化设置丢失。数据库如果怀疑损坏，可以用 --rebuilddb 依据已安装的包重新生成。

## 常用选项

- `-q`, `--query`：进入查询模式，后面跟包名查询该包是否已安装及其版本。这是使用频率最高的模式，可与其他查询选项组合，例如 -qi、-ql、-qa。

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

- `-K`, `--checksig`：校验指定 .rpm 文件的签名与摘要是否完好，可确认下载的包未被篡改。

## 常用用法示例

**查询某个包是否已安装**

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
rpm -qa | grep '^nginx'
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

成功时通常没有输出，耗时取决于已安装包的数量。执行前应备份 /var/lib/rpm，重建过程中不要中断，并保持有足够的磁盘空间。
