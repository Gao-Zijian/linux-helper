# dpkg

## 功能

Debian 系统中底层安装与管理本地软件包的工具

## 基本用法

```bash
dpkg [选项] 动作 [参数...]
```

dpkg 是 Debian 软件包体系里最底层的管理工具，它直接对单个 .deb 文件以及本机的包数据库进行操作。和会从软件源自动下载、自动解决依赖的上层工具不同，dpkg 只认你明确交给它的包名或 .deb 文件，缺少依赖时它只会报错，不会自己去找来装上。因此它常被用来安装本地下载好的包、查询某个包的状态，或者在上层工具出问题时做底层的修复。

dpkg 的动作由一个选项参数指定，例如 -i 安装、-r 卸载、-P 清除、-l 列出、-s 查询状态、-L 列出包内文件、-S 反查文件属于哪个包。动作不同，后面的参数意义也不同：安装类动作跟的是 .deb 文件路径，查询类动作跟的是包名或文件名模式，还可以配合通配符一次性匹配多个包。

安装一个 .deb 包时，dpkg 会按步骤完成：先解出控制信息，依次执行旧包的 prerm、新包的 preinst 脚本，把新文件解包到系统（必要时备份旧文件），再执行旧包的 postrm，最后运行新包的 postinst 完成配置。卸载分两级，-r（remove）删除安装的文件但保留配置文件，-P（purge）则连同配置文件一起删除。当某个包处于"已解包但未配置"的中间状态时，--configure 可以把配置步骤补完，加 -a（--pending）则一次性配置所有处于这种待定状态的包。

查询是 dpkg 的另一大用途。-l 列出包并附带简短状态标记，-s 显示某个包在数据库中的完整记录，-L 列出某个包装到系统里的所有文件，-S 反过来告诉你某个文件属于哪个包，-c 列出 .deb 包内包含的文件而不安装，-V 校验已安装文件是否被改动。--print-architecture 显示本机架构（如 amd64），在混合架构环境下很有用。

理解 dpkg 输出的关键是包状态前面的两到三个字母标记。以 dpkg -l 为例，每个包前面的标记由几位组成：第一位表示"期望状态"（你希望拿它怎么办），第二位表示"当前状态"（它实际上处于什么状态），第三位若有值则是错误标记。常见组合中，ii 表示"期望安装、当前已安装"，也就是正常装好；rc 表示"期望删除、只剩配置文件"，即包已卸载但配置残留；iU 表示"期望安装、已解包但未配置"，属于尚未完成的中间状态。状态码中大写字母通常意味着有问题，需要留意。

dpkg 的操作会修改系统关键数据库，通常需要 root 权限。它内置锁机制防止并发修改；如果提示锁被占用，多半是有其他包管理进程正在运行，应等它结束而不是强行删锁。

## 常用选项

- `-i`，`--install` 软件包文件：安装指定的 .deb 文件。若配合 -R（--recursive），参数应为目录，dpkg 会递归处理其中的所有 .deb 文件。安装时会解包并配置软件包。

- `--unpack` 软件包文件：只解包,不立即配置软件包。用于需要分阶段处理的场景。

- `--configure` 包名\|-a\|--pending：配置已解包但尚未配置的包。当安装中途失败留下 iU 这样的状态时，用 dpkg --configure -a 可以把所有待配置的包一次性配置完。想重新配置已装好的包应使用 dpkg-reconfigure。

- `-r`，`--remove` 包名\|-a\|--pending：移除已安装的包，但保留配置文件和其他数据。执行顺序是 prerm、删除文件、postrm。

- `-P`，`--purge` 包名\|-a\|--pending：彻底清除包，包括配置文件。若包尚未移除，会先移除再清除。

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

dpkg 与 apt 的关系可以这样理解：dpkg 是地基，apt 是盖在上面的楼层。dpkg 只管单个本地包的安装、卸载、解包和数据库维护，不会自动下载、更不会自动解决依赖；apt（以及 apt-get、apt-cache）在它之上工作，负责从软件源下载包、计算依赖、组织好一整套操作，最后仍然调用 dpkg 去真正落盘执行。换句话说，apt update 刷新索引、apt install 算好依赖并下载，具体把文件装进系统这一步还是 dpkg 完成的。日常安装软件用 apt 省心；当你手里有一个现成的 .deb 文件、或者需要查询包状态、修复半装包时，就直接用 dpkg。理解了两者的分工，遇到依赖报错时也能判断该找 apt 还是找 dpkg 处理。

## 常用用法示例

**安装本地 .deb 软件包**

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
dpkg -l | grep '^ii'
```

输出只包含以 ii 开头的行，即正常安装的包。换成 grep '^rc' 则可找出那些已删除但留有配置残留的包，便于进一步清理。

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

等号左边是包名，右边是匹配到的文件路径。若文件由多个包共享，会列出多个包名。参数支持通配符，例如 dpkg -S '*/nginx.conf'。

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

若系统健康则没有输出；若有半装包，会列出有问题的包并提示建议的修复动作（通常是 sudo dpkg --configure -a 或先移除问题包）。它是排查系统包状态异常时的有力诊断工具。
