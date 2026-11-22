# su

## 功能

切换当前用户身份并以目标用户执行命令

## 基本用法

```bash
su [选项] [-] [用户名 [参数...]]
```

su 让你临时变成另一个用户来做事。最常见的场景是普通用户需要执行一次管理员操作：输入 su 回车，系统提示输入 root 的密码，验证通过后你就进入 root 的 shell，命令提示符从 $ 变成 #，此后敲的每条命令都以 root 身份运行。注意这里要输入的是目标账号的密码——切换到 root 就输入 root 的密码，切换到 bob 就输入 bob 的密码，而不是你自己的密码。root 执行 su 切换到任何账号都不需要密码。事情做完以后输入 exit 或按 Ctrl+D，就退回原来的用户身份。

不带用户名时 su 默认切换到 root；指定用户名时就切换到该用户，用户名后面还可以跟上额外参数交给 shell 处理。关键区别在于那个短横线。单独写 su bob 时，系统只更换身份以及 HOME、SHELL（目标是普通用户时还包括 USER 和 LOGNAME），当前工作目录保持不变，PATH 等其他环境变量也基本维持原样，这种新旧混合的环境有时会带来麻烦，比如找不到目标用户自己的命令，或者脚本误把原用户的家目录当成当前用户的家目录。写成 su - bob 则模拟一次真正的登录：先清空绝大部分环境变量，再重新初始化 HOME、SHELL、USER、LOGNAME 和 PATH，同时把工作目录切换到 bob 的家目录，并把 shell 作为登录 shell 启动。因为这种环境干净且可预测，日常使用强烈建议总是带上 -，或者写成等价的 -l、--login。

如果只是想用另一个身份跑一条命令而不想进入交互式 shell，可以用 -c 把命令交给目标 shell 执行，执行完立刻回到原身份，这在脚本里尤其方便。若目标账号的登录 shell 不合适，可以用 -s 指定另一个 shell，比如系统账号默认 shell 是 /sbin/nologin 时用 -s /bin/bash 临时进去排查问题。反过来，如果你希望连 HOME、SHELL、USER 这些变量都原封不动地保留下来，可以用 -m 或 -p，这在调试环境变量引起的差异时很有用，但它和 --login 是互斥的，同时给出时 --login 优先。

无论哪种方式，su 都通过 PAM 完成认证、账户与会话管理，失败的登录尝试会被记录。它还支持把整个会话放进伪终端（-P），以及通过 -g、-G 指定主组和附加组（仅 root 可用）等更细的控制。对脚本而言，最稳妥的习惯是写成 su - 用户名 -c '命令' 这样的完整形式，明确指定登录环境并限定要执行的命令，避免把不确定的环境带进提权后的会话。

## 常用选项

- `-c 命令`，`--command 命令`：把后面的命令通过 shell 的 -c 选项交给目标用户的 shell 执行，而不是进入交互式 shell。执行完命令后立即返回原用户。它会在新会话中运行，适合脚本中一次性提权执行任务。

- `-f`，`--fast`：给 shell 传递 -f 选项，也就是"快速启动"，让 shell 跳过读取启动配置文件。是否真的有效取决于所用 shell 的实现。

- `-g 组`，`--group 组`：指定切换后的主组，可以写组名也可以写数字 GID。这个选项只有 root 能用。

- `-G 组`，`--supp-group 组`：指定一个附加组，可以重复多次。只有 root 能用；如果没用 -g 指定主组，第一个附加组还会被当作主组。

- `-`，`-l`，`--login`：启动一个模拟真实登录的登录 shell。它会清空除 TERM、COLORTERM、NO_COLOR 以及 --whitelist-environment 指定变量之外的环境变量，重新初始化 HOME、SHELL、USER、LOGNAME 和 PATH，切换到目标用户的家目录，并把 shell 的 argv[0] 设为 - 以表明登录身份。这是最推荐的使用方式，单独一个 - 是它的简写。

- `-m`，`-p`，`--preserve-environment`：保留整个环境，不重新设置 HOME、SHELL、USER 和 LOGNAME。适合需要原样继承当前环境的调试场景。指定 --login 时该选项被忽略。

- `-P`，`--pty`：为会话创建一个伪终端，使切换后的会话与原终端隔离，缓解共享终端可能带来的终端注入风险，也便于把整个会话放到后台。当标准输入不是终端（比如管道）时，伪终端的回显会被关闭以免输出混乱。

- `-s shell`，`--shell shell`：用指定的 shell 代替目标用户在 passwd 中登记的登录 shell。shell 的选取按优先级依次为 --shell 指定的值、使用 --preserve-environment 时环境变量 SHELL 的值、目标用户 passwd 条目中的 shell、最后兜底的 /bin/sh。如果目标用户的 shell 是受限 shell（不在 /etc/shells 中），非 root 调用者指定的 --shell 和 SHELL 变量都会被忽略。

- `--session-command=命令`：与 -c 类似但不创建新会话。手册明确不推荐使用，因为共享终端会带来安全风险。

- `-T`，`--no-pty`：不创建伪终端，与 -P 作用相反。

- `-w 列表`，`--whitelist-environment 列表`：使用 --login 清空环境时，保留列表中用逗号分隔的环境变量不被清除。对 HOME、SHELL、USER、LOGNAME 和 PATH 无效，这几个变量总会被重新初始化。

- `-h`，`--help`：显示帮助信息并退出。

- `-V`，`--version`：显示版本信息并退出。

- `--`：选项结束标记，其后的参数不再按选项解析，一律当作用户名或传给 shell 的参数。当用户名以减号开头、或需要把带减号的参数原样传递时，用它消除歧义。

关于密码有一条必须记住的规则：切换到 root 需要输入 root 的密码，普通用户切换到另一个普通用户需要输入那个用户的密码，只有 root 切换到其他用户时才免密。退出切换后的 shell 用 exit 命令或直接按 Ctrl+D。su 通常返回所执行命令的退出状态；若命令被信号终止，则返回信号编号加 128；su 自身出错时返回 1，命令无法执行返回 126，命令找不到返回 127。

## 常用用法示例

**切换到 root 并进入交互式 shell**

不带用户名和选项时默认切换到 root，会提示输入 root 的密码。

```bash
su
```

输出：

```
Password:
[root@host alice]#
```

正在输入密码时屏幕不会显示任何字符，这是正常现象。提示符由 $ 变为 # 表示已获得 root 权限。

**以登录方式切换到 root**

带上 - 会模拟一次完整的登录，工作目录和环境变量都按 root 重新初始化。

```bash
su -
```

输出：

```
Password:
[root@host ~]#
```

提示符末尾从 alice 所在的目录变成 ~，说明工作目录已切到 root 的家目录 /root。

**对比带 - 与不带 - 的环境差异**

先在原用户下记录身份、目录和家目录，再分别用两种方式切换到 bob 观察变化。

```bash
whoami; pwd; echo $HOME
su bob
whoami; pwd; echo $HOME
exit
su - bob
whoami; pwd; echo $HOME
exit
```

输出（输入 bob 密码后）：

```
alice
/home/alice
/home/alice
Password:
bob
/home/alice
/home/bob
Password:
bob
/home/bob
/home/bob
```

逐行看这个结果：切换前是 alice，工作目录和家目录都是 /home/alice；执行 su bob 后 whoami 变成 bob，但 pwd 仍是 /home/alice，说明不带 - 不会切换工作目录，而 HOME 已改成 /home/bob，说明 su 会重设 HOME；执行 su - bob 后 pwd 变成了 /home/bob，说明登录模式会切换到目标用户的家目录，HOME 仍是 /home/bob。两次切换都要求输入 bob 的密码，因为发起者是普通用户 alice。

**切换到指定普通用户**

切换到另一个普通用户时需要输入该用户的密码。

```bash
su bob
```

输出：

```
Password:
[bob@host alice]$
```

提示符中的用户名变成 bob，但目录部分仍显示 alice，再次印证不带 - 时工作目录不变。

**用 -l 以登录方式切换到指定用户**

-l 与单独的 - 完全等价，只是写成单词形式更易读。

```bash
su -l bob
```

输出：

```
Password:
[bob@host ~]$
```

目录显示为 ~，表示已经进入 bob 的家目录 /home/bob。

**用 --login 以登录方式切换到指定用户**

--login 是 -l 的长写法，适合在脚本中使用以便自解释。

```bash
su --login bob
```

输出：

```
Password:
[bob@host ~]$
```

效果与 su - bob、su -l bob 相同。

**以另一个身份执行单条命令**

用 -c 让目标用户执行一条命令，执行完立即回到原身份，不会停留在新 shell 中。

```bash
su - root -c 'whoami'
```

输出：

```
Password:
root
```

末尾的 root 是 whoami 的输出，说明命令确实以 root 身份运行；命令结束后提示符保持在原来的 alice 会话中。

**以登录环境执行多条命令**

把多条命令用分号串起来交给 -c，它们都在同一个目标 shell 中执行。

```bash
su - bob -c 'whoami; pwd; echo $HOME'
```

输出：

```
Password:
bob
/home/bob
/home/bob
```

三行依次是身份、工作目录和家目录，全部符合登录模式的预期。

**切换时指定要使用的 shell**

某些系统账号的登录 shell 被设为 /sbin/nologin，用 -s 可以临时指定 /bin/bash 进去检查。

```bash
su -s /bin/bash - www-data
```

输出：

```
www-data@host:/$
```

当 www-data 本身不允许登录时，只有 root 才能用 -s 覆盖其默认 shell，普通用户这样指定会被忽略。

**保留当前环境切换用户**

用 -m 或 -p 让 HOME、SHELL、USER 等变量维持原值，便于对比环境差异。

```bash
su -m bob
```

输出：

```
[bob@host alice]$
```

此时 USER 等变量仍是 alice 的值，可能导致某些程序判断出错，因此只建议用于排查问题，不要用于日常操作；若同时写了 --login，本选项会被忽略。

**用 -- 结束选项解析**

当用户名或后续参数以减号开头时，用 -- 告诉 su 后面不再是选项。

```bash
su -- bob
```

输出：

```
Password:
[bob@host alice]$
```

这里 bob 被当作用户名处理；即使名字以减号开头也不会被误认成选项。

**root 免密切换到普通用户**

root 切换到任何账号都不需要输入密码，常用于服务维护。

```bash
su - bob
```

输出：

```
[bob@host ~]$
```

注意整个过程中没有 Password: 提示，这与普通用户切换时形成对比。

**用 here document 向 su 传递多条命令**

把命令写进 here document 通过标准输入交给 su，适合在非交互脚本中批量执行。

```bash
su - root <<'EOF'
whoami
pwd
EOF
```

输出：

```
Password:
root
/root
```

密码验证后，两行命令依次执行；如果是 root 在调用则同样不会出现密码提示。

**退出切换后的 shell**

用 exit 结束当前身份并返回上一层用户，按 Ctrl+D 效果相同。

```bash
su - root
exit
whoami
```

输出：

```
Password:
[root@host ~]# exit
logout
alice
```

最后的 alice 说明已经回到原用户；每切换一层就需要退出一次，多层切换时要逐层 exit。

**查看 su 自身的版本**

用 -V 确认当前系统所用 su 的版本，排查选项差异时有用。

```bash
su -V
```

输出：

```
su from util-linux 2.38.1
```

不同版本的选项支持略有差异，例如伪终端相关的 -P、-T 只在较新版本中提供。

**用 -h 查看可用选项**

忘记选项写法时可以用 -h 快速查阅。

```bash
su -h
```

输出为一段选项摘要，列出 -c、-l、-m、-p、-s、-g、-G、-P、-w 等选项的简要说明，与手册页内容一致。
