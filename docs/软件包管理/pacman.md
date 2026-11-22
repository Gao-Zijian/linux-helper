# pacman

## 功能

Arch Linux 的软件包管理器

## 基本用法

```bash
pacman <操作> [选项] [包名...]
```

pacman 是 Arch Linux 及其衍生发行版的核心包管理工具，负责安装、升级、卸载和查询软件包。它需要 root 权限执行写操作，会自动从配置的远程仓库下载软件包并解析、安装所需的依赖。pacman 把本机已安装包的元数据记录在 /var/lib/pacman 这个本地数据库里，下载的软件包则缓存到 /var/cache/pacman/pkg，查询和清理主要围绕这两处展开。

它的命令结构很有特点：一个大写字母表示要做的"操作"，几个小写字母作为"选项"修饰这个操作。大写字母里 -S 表示同步（安装或从远程升级）、-R 表示删除、-Q 表示查询、-U 表示从本地文件安装、-D 表示操作数据库。小写字母紧贴着大写字母组合，就形成了常用写法：例如 -Syu 是"-S 加上 -y 加上 -u"，含义是先刷新仓库数据库、再升级所有过期包。理解这种"操作字母 + 修饰字母"的组合方式，就能看懂 pacman 的各种命令形态。

Arch 是滚动发行版，没有"大版本升级"的概念，系统通过持续的小更新保持最新。因此 pacman -Syu 是日常最重要的维护命令：它先同步远程仓库的数据库，再把本机所有有更新版本的包一次性升级。正因为更新是持续且全局的，执行完整升级前最好浏览 Arch 官网新闻，了解某些包可能需要的手动干预步骤，避免升级后出现配置不兼容。

查询类命令以 -Q 开头，只读取本地数据库、不改动系统。不带包名时 -Q 列出所有已安装的包，-Qi 查看某个包的详细元数据，-Ql 列出某个包安装到系统上的全部文件，-Qo 反过来查询某个文件属于哪个包。其中 -Qdt 专门用来找"孤儿包"——当初作为依赖被安装、如今已经没有任何已安装包需要它的包，配合 -Rns 可以把这些包连同其配置文件一起清理掉，是保持系统干净的常用手段。

有几个实践要点值得注意。安装和删除默认会弹出确认提示，脚本里可用 --noconfirm 跳过；--needed 能让重复安装变成空操作，避免重装已是最新版本的包。删除包时 -Rs 会顺带删除不再被需要的依赖，但会为配置文件留下 .pacsave 备份，加上 -n 变成 -Rns 就不留备份。磁盘空间紧张时，-Sc 清理已卸载包的缓存，-Scc 则清空整个下载缓存。

## 常用选项

pacman 的选项分为操作选项和修饰选项，下面按用途列出最常用的部分。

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

pacman 的写操作（-S、-R、-U）几乎都需要 root 权限，通常通过 sudo 执行；而查询类操作（-Q、-Ss、-Si 等）普通用户即可运行。组合多个小写修饰字母时顺序一般不影响结果，但要把它们写在一起跟在操作字母后面。

## 常用用法示例

**从远程仓库安装软件包**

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
sudo pacman -Rns $(pacman -Qdtq)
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
```
