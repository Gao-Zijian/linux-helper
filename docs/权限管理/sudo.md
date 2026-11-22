# sudo

## 功能

以其他用户身份执行经过授权的命令

## 基本用法

```bash
sudo [-选项] [变量=值 ...] [命令 [参数 ...]]
```

sudo 让被授权的用户以 root 或其他用户的身份运行命令。最简单的用法是在命令前面加上 sudo，例如 sudo whoami，系统会提示输入当前用户自己的密码——注意不是 root 的密码。验证通过后，whoami 就以 root 身份运行并输出 root。这一点是它使用起来最省心的地方：普通用户不需要知道 root 密码，只要自己的账号在授权名单里，并且能记住自己的密码，就能完成必要的管理操作。如果不加命令直接运行 sudo，则通常会在验证后启动一个 root shell。

授权谁可以运行什么由安全策略决定，默认策略读取 /etc/sudoers 以及 /etc/sudoers.d 目录下的文件。策略可以精确到"某个用户只能在某台主机上以某个用户身份运行某条命令"，因此 sudo 的默认行为是执行完一条命令就返回，而不是像登录那样一直停留在高权限状态。每次提权都会被记录到系统日志中，便于事后审计。命令必须以绝对路径写进配置，这样能避免 PATH 被篡改后执行到同名恶意程序。

认证成功后会留下一个时间戳缓存，默认在同一终端上保持 5 分钟，期间再次使用 sudo 通常无需重复输入密码；超时后需要重新认证。这个缓存按终端区分，不同终端会话互不影响。用 sudo -v 可以只刷新缓存而不执行命令，用 sudo -k 让当前会话的缓存失效，用 sudo -K 则清除该用户所有终端的缓存。如果要在脚本里避免卡在密码提示上，可以加 -n 让它在需要密码时直接报错退出。

sudo 还提供一些改变执行环境的手段：-u 指定以哪个用户身份运行，-g 指定主组，-i 模拟目标用户的登录 shell 并读取其登录配置，-s 启动一个 shell，-E 尽量保留当前环境，-e 以安全方式编辑文件。需要留意重定向的陷阱：sudo echo 文字 > 文件 中，只有 echo 以 root 运行，重定向是由原来的 shell 完成的，因此依然可能因为权限不足而失败，这种情况应改用 sudo tee 文件或把整条命令交给 shell -c 执行。

## 常用选项

- `-A`，`--askpass`：借助外部图形化助手读取密码，助手路径取自 SUDO_ASKPASS 环境变量或 sudo.conf 配置。适合没有终端的图形环境。

- `-B`，`--bell`：在密码提示时同时让终端响铃。使用 askpass 时此选项无效。

- `-b`，`--background`：把命令放到后台执行。sudo 无法用 shell 的作业控制管理它，多数交互式命令在后台也会失败，因此只适合无需终端输入的长时间任务。

- `-C 数字`，`--close-from=数字`：关闭所有编号大于或等于给定值的文件描述符，小于 3 的值不允许使用。是否可用受策略限制，sudoers 中需要开启 closefrom_override。

- `-D 目录`，`--chdir=目录`：在指定目录中运行命令，而不是当前目录。策略可以拒绝这种做法。

- `-E`，`--preserve-env`：请求安全策略保留当前环境。策略可以拒绝；若只想保留部分变量，可用长写法 --preserve-env=变量列表，列表用逗号分隔，该长写法可以重复多次。

- `-e`，`--edit`：不运行命令而是编辑文件，以 sudoedit 名字调用时会自动启用。sudo 会先把文件复制到临时位置，用普通用户权限编辑，完成后再写回原文件，比直接 sudo 文本编辑器更安全，因为编辑器本身仍以普通用户运行。

- `-g 组`，`--group=组`：以指定主组运行命令，可写组名或数字 GID（用 # 前缀）。

- `-H`，`--set-home`：把 HOME 设置为目标用户在 passwd 中登记的家目录。在 env_reset 关闭或环境被特殊定制时用它确保 HOME 正确。

- `-h`，`--help`：显示简短帮助并退出。

- `-h 主机`，`--host=主机`：若策略插件支持远程命令，则在指定主机上执行；sudoers 插件不支持远程命令。它也可以和 -l 搭配查询远程主机的权限。

- `-i`，`--login`：以目标用户的登录 shell 执行命令，读取登录相关的资源文件，并构造类似真实登录的环境。等价于 sudo -u 用户 -H shell -l 的效果，常用于需要完整登录环境的维护任务。

- `-K`，`--remove-timestamp`：删除该用户所有已缓存的凭据，不管来自哪个终端或父进程。它不能和命令或其他选项一起使用。

- `-k`，`--reset-timestamp`：不带命令时让当前会话的缓存凭据失效；与需要认证的命令或选项一起使用时，忽略并跳过缓存而不更新它。按终端分别记录，通常不会影响其他终端会话。

- `-l`，`--list`：列出调用用户在当前主机上的权限；重复写 -l 且策略支持时会给出更详细的格式。后面跟命令时用于检查该命令是否被允许，允许则显示命令的完整路径，不允许则以状态 1 退出。

- `-N`，`--no-update`：需要时仍会认证，但不更新缓存的凭据；与 -k 不同，已有的有效凭据会被使用。sudo -Nnv 常用来检测当前凭据是否有效或是否需要认证。

- `-n`，`--non-interactive`：完全不提示输入，需要密码时直接报错退出。非常适合脚本和自动化任务，避免卡在交互提示上。

- `-P`，`--preserve-groups`：保留调用者的组集合，而不是从目标用户的组重新初始化。

- `-p 提示`，`--prompt=提示`：自定义密码提示语，支持转义符 %H（完整主机名）、%h（短主机名）、%p（调用者用户名）、%U（目标用户）、%u（当前用户）和 %%（百分号本身）。

- `-R 目录`，`--chroot=目录`：在切换根目录后执行命令。该选项已废弃，未来版本会移除，新场景应直接使用 chroot 命令。

- `-S`，`--stdin`：把提示写到标准错误，从标准输入读取密码而不是从终端读取。便于把密码通过管道传入，但密码会出现在进程参数或脚本中，存在泄露风险，应谨慎使用。

- `-s`，`--shell`：运行 shell 而不是普通命令，shell 取自 SHELL 环境变量，未设置时取调用用户在 passwd 中登记的 shell。与 -i 不同，它不会构造完整的登录环境。

- `-T 超时`，`--command-timeout=超时`：为命令设置超时时间，策略可以限制该值或要求显式开启。

- `-U 用户`，`--other-user=用户`：与 -l 搭配，列出指定用户的权限而不是当前用户的。策略可能限制这种查询。

- `-u 用户`，`--user=用户`：以指定用户身份运行命令，默认是 root。用户可写名称，也可用带 # 前缀的数字 UID。

- `-V`，`--version`：显示 sudo 版本以及已配置插件的版本。

- `-v`，`--validate`：只更新缓存凭据，必要时要求认证，但不执行任何命令。默认可把 sudo 超时再延长 5 分钟。

- `--`：结束 sudo 选项解析，其后的选项都原样传给要执行的命令。当命令本身带有以减号开头的参数时必须用它分隔。

sudo 与 su 的定位不同：su 要求输入目标账号的密码并直接切换到该用户的 shell，切换后拥有该用户几乎全部权限；sudo 只需输入自己的密码，由 sudoers 精确规定谁能以谁的身份运行哪些命令，默认只执行一条命令并留下审计日志。sudoers 配置必须用 visudo 编辑，它会做语法检查，避免配错后无法提权。成功与失败的提权都会写入系统日志，Debian/Ubuntu 上常见于 /var/log/auth.log，RHEL 系常见于 /var/log/secure。默认情况下凭据缓存按终端保存 5 分钟，可用 sudo -v 刷新、sudo -k 失效当前终端、sudo -K 全部清除。

## 常用用法示例

**以 root 身份执行单条命令**

在命令前加 sudo，验证当前用户密码后命令以 root 运行。

```bash
sudo whoami
```

输出：

```
[sudo] password for alice:
root
```

第一行是密码提示，要求输入的是 alice 自己的密码；第二行 root 是 whoami 的结果，说明提权成功。

**用 sudo 执行需要管理员权限的操作**

安装软件包、修改系统配置这类操作依赖 root 权限。

```bash
sudo apt update
```

输出：

```
[sudo] password for alice:
Hit:1 http://archive.ubuntu.com/ubuntu jammy InRelease
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
All packages are up to date.
```

依次是密码提示、命中的软件源、读取和解析软件包列表的过程，最后一行表示没有可更新的包。如果时间戳缓存仍有效，第一行密码提示不会出现。

**列出当前用户的 sudo 权限**

sudo -l 显示本机上当前用户被授权可以运行的命令。

```bash
sudo -l
```

输出：

```
[sudo] password for alice:
User alice may run the following commands on ubuntu:
    (ALL : ALL) ALL
```

逐行解释：第一行是要求输入 alice 自己密码的提示；第二行说明下面列出的是用户 alice 在主机 ubuntu 上拥有的权限；第三行的三个 ALL 依次表示可以切换成任意用户、可以切换成任意组、可以运行任意命令，也就是完整管理员权限。若缓存有效或配置了 NOPASSWD，第一行不会出现。

**列出包含 NOPASSWD 的精细权限**

sudoers 可以为特定命令免除密码并限制可用命令范围。

```bash
sudo -l
```

输出：

```
User alice may run the following commands on ubuntu:
    (root) NOPASSWD: /usr/bin/systemctl restart nginx
    (ALL) /usr/bin/apt-get update, /usr/bin/apt-get upgrade
```

第一行说明用户和主机；第二行括号里的 root 表示只能切换到 root，NOPASSWD 表示运行后面这条命令时无需输入密码，命令写成绝对路径可防止 PATH 被利用；第三行括号里的 ALL 表示可以切换到任意用户，但只允许运行其后用逗号分隔的 apt-get update 和 apt-get upgrade 两条命令，且这两条仍需要密码。

**检查某条命令是否被允许**

在 -l 后给出完整命令，sudo 会判断它是否在授权范围内。

```bash
sudo -l /usr/bin/systemctl restart nginx
```

输出：

```
User alice may run the following commands on ubuntu:
    (root) NOPASSWD: /usr/bin/systemctl restart nginx
```

匹配到规则时会显示对应的授权行；若不允许，则提示 Sorry, user alice is not allowed to execute ... as root on ubuntu. 并以状态 1 退出。

**以指定用户身份运行命令**

用 -u 把目标用户从默认的 root 换成其他人。

```bash
sudo -u bob whoami
```

输出：

```
[sudo] password for alice:
bob
```

输入的仍是 alice 的密码，而 whoami 输出 bob，说明命令以 bob 身份运行。

**指定运行命令的主组**

用 -g 指定主组，必须同时有可用的用户身份。

```bash
sudo -u bob -g staff id
```

输出：

```
[sudo] password for alice:
uid=1001(bob) gid=50(staff) groups=50(staff)
```

gid=50(staff) 说明主组已按 -g 的指定变为 staff。

**以登录 shell 获得 root 环境**

-i 构造类似真实登录的 root 环境，工作目录和 HOME 都会变成 root 的。

```bash
sudo -i
whoami
pwd
echo $HOME
```

输出：

```
[sudo] password for alice:
root
/root
/root
```

三行输出依次是身份、工作目录和家目录，都与 root 登录一致；退出时用 exit 返回原用户。

**启动一个 root shell**

-s 启动 shell 但不构造完整登录环境，适合临时执行多条命令。

```bash
sudo -s
whoami
echo $SHELL
```

输出：

```
[sudo] password for alice:
root
/bin/bash
```

SHELL 显示的是当前 shell 路径；-s 与 -i 的区别在于 -i 会读取登录配置并重置更多环境变量。

**刷新凭据缓存**

-v 只验证密码并刷新时间戳，不执行任何命令。

```bash
sudo -v
```

输出：

```
[sudo] password for alice:
```

验证通过后没有更多输出，缓存有效期默认延长 5 分钟。

**让当前会话的凭据失效**

-k 清除当前终端的缓存，下次使用 sudo 需要重新输入密码。

```bash
sudo -k
```

该命令没有输出。随后的 sudo 会再次提示输入密码；其他终端的缓存不受影响。

**彻底清除所有缓存凭据**

-K 删除该用户在所有终端上的缓存。

```bash
sudo -K
```

该命令没有输出，也不能和具体命令一起使用。执行后任何终端上的下一次 sudo 都需要重新认证。

**在非交互脚本中禁止提示**

-n 让 sudo 在需要密码时直接失败，避免脚本卡住。

```bash
sudo -n true
```

输出：

```
sudo: a password is required
```

如果此前已经通过认证且缓存有效，则会成功执行且没有输出。

**把命令放到后台执行**

-b 让耗时命令在后台运行，sudo 立即返回。

```bash
sudo -b sleep 60
echo $?
```

输出：

```
0
```

0 表示 sudo 已成功把任务放到后台，而不是说任务已经结束；shell 的作业控制无法管理这种后台任务，交互式命令也不适合这样运行。

**从标准输入读取密码**

-S 把密码从管道传给 sudo，便于自动化但不安全。

```bash
echo 'alice_password' | sudo -S whoami
```

输出：

```
root
```

密码以明文出现在命令或脚本中，可能被历史记录和其他用户看到，生产环境应优先使用 -n 配合 NOPASSWD 配置，或使用凭据管理器。

**自定义密码提示语**

用 -p 让提示更明确，支持调用者和目标用户的占位符。

```bash
sudo -p '请输入 %u 的密码: ' whoami
```

输出：

```
请输入 alice 的密码:
root
```

%u 被展开成当前用户 alice；若写成 %U 则显示目标用户，默认是 root。

**安全地编辑系统文件**

-e 通过临时副本编辑文件，编辑时仍使用普通用户权限。

```bash
sudo -e /etc/hosts
```

命令没有直接输出，而是打开一个编辑器。保存后 sudo 把修改后的临时文件写回 /etc/hosts；把命令改名为 sudoedit 调用时效果相同。相比 sudo vim /etc/hosts，这种方式不会让整个编辑器进程以 root 运行，风险更小。

**保留当前环境执行程序**

-E 请求保留环境变量，但能否保留取决于 sudoers 策略。

```bash
sudo -E env | grep MYVAR
```

输出：

```
MYVAR=hello
```

若策略禁止保留环境，会提示 sudo: sorry, you are not allowed to preserve the environment；只保留个别变量时可改用 --preserve-env=MYVAR 这种更克制的写法。

**用 -- 分隔命令自身的选项**

当要执行的命令带有以减号开头的参数时，用 -- 告诉 sudo 后面都是命令参数。

```bash
sudo -- whoami
```

输出：

```
root
```

没有 -- 时，sudo 会尝试把 -w 之类开头的参数当成自己的选项解析，从而报出无法识别选项的错误。
