# whoami

## 功能

显示当前执行命令的用户名

## 基本用法

```bash
whoami [选项]
```

whoami 回答一个非常直接的问题：我现在是以谁的身份在操作。它查看当前进程的有效用户身份，把对应的用户名打印到标准输出，然后换行。当你在终端里连续切换过几次身份，或者在别人的机器上帮忙排查问题，一时不确定自己现在是普通用户还是管理员时，敲一下 whoami 就能立刻得到答案。它的输出只有一个单词，没有任何多余的修饰，非常适合直接嵌入脚本使用。

它不接受用户名作为参数，永远只报告当前进程自身的身份。无论你输入 whoami root 还是 whoami alice，它都只会打印当前用户是谁，后面的参数会被忽略或者报错。这一点和那些可以查询任意用户的命令不同，whoami 专注于"我是谁"这一件事。

它的典型价值体现在脚本里。通过命令替换把结果保存到变量，例如 current_user=$(whoami)，脚本就能知道当前运行者是谁，进而决定是否有权限执行某些操作、该把日志写到哪里、该读取哪个用户的配置。常见的写法还有用 [ "$(whoami)" = "root" ] 判断当前是否拥有管理员权限，或者在拼接路径时写成 /home/$(whoami) 来指向当前用户的主目录。

需要注意它报告的是有效用户身份，而不是最初登录时的身份。当你通过 sudo 临时提升权限执行 whoami 时，看到的结果是 root，因为此刻进程的有效身份已经变成了管理员。如果用户ID 因为某些原因无法对应到一个用户名，它也不会报错，而是直接打印出那个数字编号。

whoami 本身可用的选项极少，只有 --help 和 --version 两个，分别用来查看帮助信息和版本信息。日常使用中绝大多数时候都是不带任何选项直接调用。

## 常用选项

- `--help`：显示命令的帮助信息并退出。它会打印一行简短的用法说明，告诉用户这条命令打印的是与当前有效用户ID关联的用户名，并列出可用的选项。当忘记某个选项怎么写时，用它快速查阅最方便。

- `--version`：显示命令的版本信息并退出。输出包括程序名称、所属的 coreutils 版本、版权与许可证声明，以及作者信息。在排查某个行为是否与特定版本相关，或者确认系统环境时，可以用它查看当前安装的是哪个版本。

## 常用用法示例

**查看当前用户名**

最直接的用法，不带任何选项，打印当前正在操作的用户名。

```bash
whoami
```

输出（以普通用户 user 为例）：

```
user
```

只有一行，就是当前用户的登录名，末尾自动换行。

**在提升权限后确认身份**

通过 sudo 执行命令时，进程的身份会临时切换。用 whoami 可以直观看到这个变化。

```bash
whoami
sudo whoami
```

输出：

```
user
root
```

第一行是普通用户下的结果，第二行是 sudo 提升权限后的结果，变成了 root。这说明 sudo 让当前命令以管理员身份运行。

**把用户名保存到变量**

在脚本中常用命令替换把 whoami 的结果存进变量，方便后续判断和拼接。

```bash
current_user=$(whoami)
echo "当前登录用户是 $current_user"
```

输出：

```
当前登录用户是 user
```

$(whoami) 会先执行 whoami 并把输出替换进来，再交给 echo 打印，所以变量里存的是干净的用户名字符串。

**判断当前是否拥有管理员权限**

脚本里可以用它检查运行者身份，再决定是否继续。

```bash
if [ "$(whoami)" = "root" ]; then
  echo "拥有管理员权限，可以安装软件"
else
  echo "普通用户，部分操作会失败"
fi
```

输出（普通用户执行时）：

```
普通用户，部分操作会失败
```

把 whoami 的结果用双引号括起来再和 root 比较，可以避免用户名中含有特殊字符时出错。

**拼接当前用户的主目录路径**

用 whoami 的结果动态构造路径，比写死用户名更通用。

```bash
echo "/home/$(whoami)/Documents"
```

输出：

```
/home/user/Documents
```

这样无论脚本被谁运行，拼出来的都是对应自己的目录，而不用担心写错名字。

**切换到另一个用户后确认身份**

su 切换到其他用户后，可以用 whoami 验证切换是否成功。

```bash
su - alice -c "whoami"
```

输出：

```
alice
```

su 的 -c 参数让 whoami 在以 alice 身份启动的 shell 里执行，输出 alice 说明身份切换成功。

**验证与 id 命令的结果一致**

whoami 打印的内容与 id 的 -un 选项相同，可以对照确认。

```bash
whoami
id -un
```

输出：

```
user
user
```

两条命令输出一致，因为 whoami 本质上就是取当前有效用户ID对应的用户名。

**查看帮助信息**

用 --help 快速查看命令支持的选项和简要说明。

```bash
whoami --help
```

输出：

```
Usage: whoami [OPTION]...
Print the user name associated with the current effective user ID.
Same as id -un.

      --help     display this help and exit
      --version  output version information and exit

GNU coreutils online help: <https://www.gnu.org/software/coreutils/>
Report any translation bugs to <https://translationproject.org/team/>
```

其中 Usage 一行是用法格式，Same as id -un 说明它等价于 id -un，下面两行列出了可用的选项。

**查看版本信息**

用 --version 查看当前安装的版本和版权声明。

```bash
whoami --version
```

输出（版本号因系统而异）：

```
whoami (GNU coreutils) 9.1
Copyright (C) 2022 Free Software Foundation, Inc.
License GPLv3+: GNU GPL version 3 or later <https://gnu.org/licenses/gpl.html>.
This is free software: you are free to change and redistribute it.
There is NO WARRANTY, to the extent permitted by law.

Written by Marc Richard.
```

第一行是程序名和 coreutils 版本，中间是许可证与免责声明，最后一行是作者信息。

**在脚本中记录运行者身份**

把 whoami 的结果连同时间写进日志，便于事后追溯是谁执行了脚本。

```bash
echo "[$(date '+%F %T')] 脚本由 $(whoami) 执行" >> app.log
tail -n 1 app.log
```

输出：

```
[2024-01-15 10:30:00] 脚本由 user 执行
```

两个命令替换分别填入当前时间和用户名，追加写入日志文件后再用 tail 查看最后一行，就得到了一条带身份信息的执行记录。
