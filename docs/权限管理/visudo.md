# visudo

## 功能

安全地编辑并检查 sudoers 配置文件

## 基本用法

```bash
visudo [-选项] [-f] [sudoers 文件]
```

visudo 是专门用来编辑 /etc/sudoers 的工具。它不像普通文本编辑器那样直接改文件：先加锁防止两个人同时修改，用你选定的编辑器打开一个临时副本，在你保存退出后再对内容做语法检查，只有检查通过才会把结果安装成正式的 sudoers 文件。这样做非常关键，因为 sudo 完全依赖这个文件判断谁能提权，一旦写错一个字符，可能导致所有人都无法使用 sudo，把自己锁在系统外面。如果文件当前正被别人编辑，visudo 会提示稍后重试，而不是覆盖对方的改动。

直接用 root 权限运行 visudo 就会打开默认的 /etc/sudoers；想编辑 /etc/sudoers.d 目录下的片段文件，可以用 -f 指定路径，从 1.8.27 版起也可以省略 -f 直接写路径。编辑器取自 SUDO_EDITOR、VISUAL 或 EDITOR 环境变量，未设置时用 vi，因此习惯 nano 的用户可以临时指定 EDITOR 再运行。如果文件不存在，visudo 会创建它，除非编辑器退出时没有写入。

检查出问题后 visudo 不会保存，而是打印出错的行号并进入 What now? 提示：输入 e 回到编辑器并且光标定位到出错行，输入 x 放弃修改直接退出，输入 Q 则强行保存并退出。最后这个 Q 要极其谨慎，因为 visudo 认为有语法错误，sudo 也一定会认为有。除了语法，visudo 在检查模式下还会核对文件的属主和权限，避免配置虽然语法正确却因权限过宽而被 sudo 拒绝读取。

日常养成一个习惯会省去很多麻烦：修改配置前先用 visudo -c 检查现有文件，改完再用 visudo -c 复查一遍；自动化脚本里则可以用 visudo -c 的退出码判断配置是否合法，失败就中止发布。

## 常用选项

- `-c`，`--check`：只检查语法而不打开编辑器。它会检查现有 sudoers 文件及其包含的文件；若未指定文件路径，还会检查文件的属主和权限。检查通过退出状态为 0，发现问题为 1。除非同时用了 -q，否则会把检查结果打印到标准输出。

- `-f 文件`，`--file=文件`：指定要编辑或检查的 sudoers 文件，而不是默认的 /etc/sudoers。临时文件是在指定路径后加上 .tmp 后缀；仅在检查模式下，可以用 - 表示从标准输入读取内容。从 1.8.27 版起也可以不写 -f 而直接给出路径。

- `-h`，`--help`：显示简短帮助信息并退出。

- `-I`，`--no-includes`：默认会编辑主文件以及通过 @include、#include 引入的文件，本选项禁止编辑这些包含文件，除非其中已经存在语法错误。用 @includedir、#includedir 引入的目录文件永远不会被编辑，除非它们本身有语法错误。

- `-O`，`--owner`：强制使用默认的属主（用户和组）。编辑模式下会把文件属主改成默认值；检查模式（-c）下若属主不符会报错。未指定 sudoers 路径时该选项默认开启。

- `-P`，`--perms`：强制使用默认的权限模式。编辑模式下会把文件权限改成默认值；检查模式下若权限不符会报错。未指定 sudoers 路径时该选项默认开启。

- `-q`，`--quiet`：静默模式，不打印语法错误的细节。只有和 -c 搭配才有意义，常用于脚本中只靠退出码判断结果。

- `-s`，`--strict`：启用严格检查。若引用了未定义的别名，或者别名之间存在循环，visudo 会把它当作语法错误。由于全大写字母、数字和下划线组成的名字既可能是别名也可能是普通用户或主机名，严格模式有时会误判，需要结合实际配置权衡。

- `-V`，`--version`：打印 visudo 与 sudoers 语法的版本号并退出。排查不同版本间的语法差异时有用。

sudoers 的规则沿袭一套固定写法，每条授权占用一行，基本结构是"用户 主机=(可切换到的用户:组) 命令列表"。第一段指定用户，用户组用百分号开头表示，例如 %wheel 指 wheel 组的所有成员；第二段指定主机名，ALL 表示任意主机；括号里写代入身份，第一个是目标用户，冒号后是目标组，省略时通常使用默认目标用户；最后一段是可以运行的命令，多个命令用逗号分隔，命令必须写绝对路径，还可以带参数和通配符。NOPASSWD: 前缀表示运行这些命令时不需要输入密码，PASSWD: 则明确要求输入密码；命令前的 ! 表示禁止。别名机制用来压缩重复配置，名称必须用大写字母开头，包括 User_Alias（用户别名）、Host_Alias（主机别名）、Cmnd_Alias（命令别名）和 Runas_Alias（可切换身份别名），定义后就能像普通用户、主机、命令一样写在规则里。Defaults 行用于设置全局默认值，例如 env_reset、secure_path、timestamp_timeout、insults、requiretty 等，影响 sudo 的默认行为。

## 常用用法示例

**以安全方式编辑默认配置文件**

直接运行 visudo 就会编辑 /etc/sudoers，并自动完成加锁和语法检查。

```bash
sudo visudo
```

命令没有直接输出，而是打开一个编辑器。保存退出后若语法正确则修改生效；若有错误，会打印出错行号并进入 What now? 提示。

**只检查语法不进入编辑器**

用 -c 快速验证当前配置是否合法。

```bash
sudo visudo -c
```

输出：

```
/etc/sudoers: parsed OK
/etc/sudoers.d/admins: parsed OK
```

每一行对应一个被检查的文件，parsed OK 表示该文件语法正确。若文件有错误，相应行会显示 syntax error 及行号，并以状态 1 退出。

**在脚本中静默检查配置**

-c 配合 -q 不输出细节，只靠退出码判断。

```bash
sudo visudo -cq; echo $?
```

输出：

```
0
```

0 表示语法检查通过；若有错误则输出 1。这种写法适合放在自动化部署脚本里作为发布前的校验步骤。

**查看语法出错时的提示**

故意写错一行后执行检查，可以看到 visudo 如何报告问题。

```bash
sudo visudo -c
```

输出：

```
>>> /etc/sudoers: syntax error near line 12 <<<
What now?
```

第一行指出错误位于第 12 行附近。在 What now? 后可以输入 e 重新编辑并跳到出错行，输入 x 放弃修改退出，输入 Q 强行保存。除非你非常确定自己在做什么，否则不要输入 Q，因为 sudo 也会把这份配置判为非法。

**编辑指定的 sudoers 文件**

管理 /etc/sudoers.d 下的片段文件时用 -f 指定路径。

```bash
sudo visudo -f /etc/sudoers.d/admins
```

命令没有直接输出，会打开编辑器编辑该文件，临时文件为 /etc/sudoers.d/admins.tmp，保存时同样会做加锁和语法检查。

**检查指定的 sudoers 文件**

把 -c 和 -f 组合起来可以只校验某个片段文件。

```bash
sudo visudo -cf /etc/sudoers.d/admins
```

输出：

```
/etc/sudoers.d/admins: parsed OK
```

指定文件路径时，检查模式不会附带校验文件属主和权限；不指定路径时才会一并检查。

**从标准输入检查配置**

检查模式下用 -f - 让 visudo 读取标准输入，适合检查尚未落盘的内容。

```bash
visudo -cf - < /tmp/sudoers.test
```

输出：

```
parsed OK
```

表示从 /tmp/sudoers.test 读入的内容语法正确。注意这种检查只看输入流，不会检查真实文件的权限。

**用严格模式发现别名问题**

-s 会把未定义别名和循环别名当作错误处理。

```bash
sudo visudo -cs
```

输出：

```
>>> /etc/sudoers: Warning: Undefined Cmnd_Alias 'WEBCMD' near line 18 <<<
```

严格模式下这类原本只是警告的问题会变成错误，阻止保存。如果配置里用全大写的普通用户名，严格模式也可能误报，需要留意。

**查看 visudo 版本**

-V 显示程序与语法版本，便于确认不同系统上的语法兼容情况。

```bash
visudo -V
```

输出：

```
Visudo version 1.9.15
Sudoers policy plugin version 1.9.15
Sudoers grammar version 47
```

具体版本号随系统安装的版本而异。语法版本号决定支持哪些高级写法，跨版本迁移配置时应先确认。

**查看帮助信息**

-h 给出简短的选项摘要。

```bash
visudo -h
```

输出为选项列表，例如 -c 检查、-f 指定文件、-q 静默、-s 严格、-V 版本等，与手册页中的说明一致。

**一段典型的 sudoers 配置逐行解释**

下面是一份常见的完整配置，每行右侧的解释说明了它的作用。

```text
Defaults        env_reset
Defaults        secure_path="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
Defaults        timestamp_timeout=5

root            ALL=(ALL:ALL) ALL

%wheel          ALL=(ALL) ALL
%sudo           ALL=(ALL:ALL) NOPASSWD: ALL

alice           ALL=(root) /usr/bin/systemctl restart nginx, /usr/bin/apt-get update

User_Alias      ADMINS = alice, bob
Host_Alias      SERVERS = web01, web02
Cmnd_Alias      WEBCMD = /usr/bin/systemctl restart nginx, /usr/bin/systemctl reload nginx
Runas_Alias     OP = root, www-data

ADMINS          SERVERS=(OP) WEBCMD
```

逐行解释：第一行 Defaults env_reset 开启环境重置，sudo 会清理环境变量并按目标用户重设 HOME、USER 等，避免用户通过环境变量影响提权后的命令。第二行 secure_path 定义 sudo 执行命令时使用的 PATH，只信任列出的系统目录，防止用户在自己的 PATH 中放同名恶意程序。第三行 timestamp_timeout=5 设定凭据缓存 5 分钟，超时后需重新输入密码，设为 0 表示每次都输入，负数表示永不过期。空行只起分隔作用，没有实际意义。第五行 root ALL=(ALL:ALL) ALL 是默认就有的规则，表示 root 在任意主机上可切换到任意用户和任意组并运行任意命令。第七行 %wheel ALL=(ALL) ALL 中的百分号表示组，wheel 组成员可在任意主机上以任意用户运行任意命令。第八行 %sudo ALL=(ALL:ALL) NOPASSWD: ALL 让 sudo 组成员免密运行任意命令，NOPASSWD 极大地方便使用也相应降低了安全性，应只授予可信用户。第十行 alice ALL=(root) /usr/bin/systemctl restart nginx, /usr/bin/apt-get update 把 alice 限制为只能以 root 运行这两条命令，路径写成绝对路径、多个命令用逗号分隔，未写 NOPASSWD 所以仍需密码。第十二到十五行定义四类别名：User_Alias 把 alice 和 bob 归为 ADMINS，Host_Alias 把两台主机归为 SERVERS，Cmnd_Alias 把重启和重载 nginx 的命令归为 WEBCMD，Runas_Alias 把 root 和 www-data 归为 OP；别名必须以大写字母开头。最后一行 ADMINS SERVERS=(OP) WEBCMD 使用这些别名表达一条完整规则：ADMINS 中的用户在 SERVERS 主机上可以切换到 OP 中的身份运行 WEBCMD 中包含的命令，等价于写好几条重复规则但更易维护。

**为特定命令配置免密执行**

给运维账号开放免密的受限命令时，写法如下。

```text
deploy ALL=(root) NOPASSWD: /usr/bin/systemctl restart app, /usr/bin/systemctl status app
```

这一行的意思是：用户 deploy 在任意主机上可以切换到 root，无需密码即可运行 restart app 和 status app 这两条 systemctl 子命令；由于命令路径和参数都写死，deploy 无法借这条规则执行其他操作。若写成 NOPASSWD: ALL 就等于给了完整的免密 root 权限，风险高得多。

**用别名简化多主机多用户的配置**

当多台主机上有多个管理员需要相同权限时，别名能显著减少重复。

```text
User_Alias ADMINS = alice, bob, carol
Host_Alias WEB = web01, web02, web03
Cmnd_Alias RESTART = /usr/bin/systemctl restart nginx

ADMINS WEB=(root) RESTART
```

第一行定义用户别名 ADMINS 包含三人，第二行定义主机别名 WEB 包含三台机器，第三行定义命令别名 RESTART 指向一条具体命令，最后一行用这三个别名写出了原九行规则才能表达的权限，新增成员或主机时只需改对应的别名定义。

**用 Defaults 调整全局行为**

Defaults 行控制 sudo 的整体运行方式。

```text
Defaults !insults
Defaults insults
Defaults requiretty
Defaults timestamp_timeout=0
```

第一行中的感叹号表示取反，即关闭 insults；第二行重新开启 insults，让输错密码时 sudo 说出调侃话语；第三行 requiretty 要求必须从终端运行 sudo，可抵御部分通过管道传递输入的攻击；第四行把凭据缓存设为 0，每次使用 sudo 都必须输入密码，安全性更高但更繁琐。具体支持哪些 Defaults 项取决于所安装的 sudo 版本。

**先检查再编辑的安全流程**

在自动化脚本中把检查与编辑串联，避免带着错误配置继续操作。

```bash
sudo visudo -c && sudo visudo -f /etc/sudoers.d/admins
```

先检查现有配置，只有语法正确（退出码为 0）才会继续打开编辑；若检查失败，后面的命令不会执行。

**编辑时遇到文件被锁定的提示**

visudo 通过锁文件防止并发修改，另一个人正在编辑时会看到如下信息。

```bash
sudo visudo
```

输出：

```
visudo: /etc/sudoers busy, try again later.
```

这表示已有其他进程在编辑该文件。应当等对方保存退出后再试，不要强行删除锁文件或覆盖编辑，以免两个人的改动互相覆盖。
