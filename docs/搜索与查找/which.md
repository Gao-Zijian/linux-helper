# which

## 功能

在 PATH 中查找并返回可执行文件的完整路径

## 基本用法

```bash
which [选项] [--] 命令名...
```

which 回答的是一个很具体的问题：当你在终端里敲下某个命令名时，系统到底会去执行哪个文件。它沿着环境变量 PATH 里列出的目录，从左到右依次查找，一旦发现一个同名且拥有执行权限的文件，就把这个文件的完整路径打印出来，然后停止搜索。所以它默认只给出第一个匹配结果，也就是真正会被执行的那一个。

这里有一个关键边界要分清楚：which 只找可执行文件，它不认识 shell 内建命令、别名和函数。像 cd、pwd 这类内建命令，或者你自己定义的别名和函数，which 通常是找不到结果的，因为它们根本不是 PATH 目录里的可执行文件。想知道一个名字究竟是内建命令、别名、函数，还是外部程序，应该改用 type 命令，例如 type -a python 能列出这个名字在所有类别中的定义。正因为在"这个命令是什么"这件事上 type 更全面、更可靠，在脚本里判断命令是否存在也常推荐用 command -v 而不是 which。

典型场景有几个：确认某个软件装没装、装在哪里；当系统上同时存在多个版本时，弄清当前默认调用的是哪一个；排查为什么执行的是意料之外的程序，这往往是 PATH 里目录顺序导致的。which 的退出码也能传达信息，找到返回 0，全部没找到返回非零，因此它可以很自然地用在条件判断里。

使用时要注意几点。PATH 中目录的先后顺序直接决定结果，靠前目录里的同名程序会"遮蔽"后面的版本，所以不同用户、交互式 shell 与脚本里因为 PATH 不同，which 的结果也可能不一样。加上 -a 可以把所有匹配的可执行文件都列出来，便于发现重复安装。如果 PATH 里含有以点开头的相对目录，出于安全考虑通常应跳过，避免误执行当前目录下的同名程序。最后，哪些选项可用取决于你系统上 which 的具体实现：GNU which 支持下面列出的大部分长选项，而 -s 与 -p 这两个短选项主要出现在 BSD、macOS 的 which 以及 zsh 内建的 which 中，GNU 版本并不提供，用之前最好先确认。

## 常用选项

- `-a`、`--all`：打印 PATH 中所有匹配的可执行文件，而不只是第一个。多个版本并存时，用它可以看到完整清单，并据此判断默认执行的是哪一个。

- `-s`：静默模式，不输出路径，只用退出码表示是否找到，找到返回 0，否则返回非零。这个短选项出现在 BSD、macOS 的 which 以及 zsh 内建的 which 中，GNU which 并不提供；在脚本里只想判断存在性时，用 command -v 通常更稳妥。

- `-p`：在 zsh 的 which（即 whence）中，表示强制进行 PATH 搜索，即使目标其实是别名、函数或内建命令，也尝试打印出对应的可执行文件路径。GNU which 没有这个短选项，不要混用两套实现的选项写法。

- `--skip-alias`：忽略 --read-alias 的作用，即使 which 本身被设置成了带 --read-alias 的别名或函数，也只搜索普通的磁盘可执行文件。当你明确想找二进制而不想让别名定义混进结果时很有用。

- `-i`、`--read-alias`：从标准输入读取别名定义，把匹配的别名报告出来。它通常配合一个把 alias 输出通过管道喂给 which 的别名使用，例如 alias which='alias | which -i'，这样查询时也能看到别名。

- `--read-functions`：从标准输入读取 shell 函数定义并报告匹配的函数，常配合形如 which() { declare -f | which --read-functions "$@"; } 的函数使用，让 which 也能显示函数。

- `--skip-functions`：忽略 --read-functions 的作用，强制只搜索普通可执行文件，用法意图与 --skip-alias 类似。

- `--skip-dot`：跳过 PATH 中以点开头的目录，例如相对路径 . 或 .local/bin。这能避免误把当前工作目录下的同名程序当成目标，是重要的安全选项。

- `--skip-tilde`：跳过 PATH 中以波浪号开头的目录，以及位于用户家目录中的可执行文件。

- `--show-dot`：当匹配的程序来自以点开头的目录时，打印成 ./程序名 而不是展开后的完整路径，让输出更直观地提示这是个相对路径。

- `--show-tilde`：当目录恰好是用户家目录时，用波浪号代替输出完整的家目录路径，让结果更简洁。以 root 身份调用时该选项会被忽略。

- `--tty-only`：如果当前标准输入不是终端，就停止处理其右侧的选项。它主要用于让交互式场景下友好的别名设置在脚本、管道中自动失效，从而得到干净的完整路径输出。

- `-v`、`-V`、`--version`：打印 which 的版本信息后成功退出。

- `--help`：显示用法说明后成功退出。

## 常用用法示例

**查找一个命令的完整路径**

默认找出 PATH 中第一个匹配的可执行文件。

```bash
which ls
```

输出：

```
/usr/bin/ls
```

这行路径就是当前执行 ls 时实际调用的程序。它来自 PATH 中靠前的目录，若 PATH 顺序变化，结果也可能跟着变。

**列出某个命令的所有版本**

-a 把 PATH 里所有同名的可执行文件都列出来。

```bash
which -a python
```

输出：

```
/usr/bin/python
/usr/local/bin/python
```

逐行解释：两行都是名为 python 的可执行文件，按它们在 PATH 中出现的先后顺序排列。第一行 /usr/bin/python 位于靠前的目录，因此是默认会被执行的那个；第二行 /usr/local/bin/python 是另一份安装，只有当 /usr/local/bin 排在 /usr/bin 前面，或前者被改名移走时才会被用到。多版本并存时，理解这个顺序就能解释"为什么跑的不是我想要的版本"。

**同时查找多个命令**

which 接受多个名字，每个结果独立输出。

```bash
which gcc make git
```

输出：

```
/usr/bin/gcc
/usr/bin/make
/usr/bin/git
```

每个名字对应一行路径。只要其中有一个没找到，which 的退出码就是非零，但找到的那些仍会照常打印。

**命令不存在时的表现**

找不到可执行文件时没有输出，退出码非零。

```bash
which nonexistent_command_xyz
echo $?
```

输出：

```
1
```

第一行 which 没有任何输出，因为 PATH 中没有这个名字；紧接着的 echo $? 打印上一条命令的退出码 1，据此可以在脚本里判断命令是否可用。

**确认当前默认执行的是哪个版本**

结合 PATH 一起看，可以解释多版本的选择逻辑。

```bash
echo "$PATH"
which -a java
```

输出：

```
/usr/local/bin:/usr/bin:/bin
/usr/local/bin/java
/usr/bin/java
```

PATH 里 /usr/local/bin 排在 /usr/bin 前面，因此 which 先列出 /usr/local/bin/java，它也是默认执行的版本。调整 PATH 中目录的先后，就能改变实际调用的程序。

**跳过别名只看真实可执行文件**

当 which 被配置成会读取别名的别名时，--skip-alias 让它回归纯文件搜索。

```bash
which --skip-alias ls
```

输出：

```
/usr/bin/ls
```

即使环境里定义了别名，这里也只返回磁盘上的可执行文件，别名定义不会混进结果。

**从标准输入读取别名定义**

-i 配合管道可以让 which 同时报告别名。

```bash
alias | which -i ll
```

输出：

```
alias ll='ls -alF'
```

这里 which 从 alias 的输出里找到 ll 这个别名并原样报告其定义。它依赖别名通过管道传入，单独的 which -i 不会自动读取当前 shell 的别名。

**静默判断命令是否存在**

在 BSD、macOS 或 zsh 中，-s 只返回退出码不打印路径。

```bash
which -s python && echo "已安装"
```

输出：

```
已安装
```

-s 不产生路径输出，找到时返回 0，于是 && 后面的 echo 得以执行。注意 GNU which 没有 -s，在那种系统上应改用 command -v python >/dev/null 达到同样目的。

**强制进行路径搜索**

在 zsh 中，-p 即使面对别名或函数也尝试给出可执行文件路径。

```bash
which -p ll
```

输出：

```
/usr/bin/ls
```

这里 ll 本身是个别名，但在 -p 作用下，zsh 的 which 会继续找出别名内容里实际用到的可执行程序。GNU which 不支持 -p，这一写法仅在相应实现中有效。

**跳过以点开头的 PATH 目录**

--skip-dot 避免误用当前目录下的同名程序。

```bash
which --skip-dot ls
```

输出：

```
/usr/bin/ls
```

假设当前目录里有一个叫 ls 的可执行文件且 PATH 含 "."，不加 --skip-dot 时它可能排在最前而被优先命中；加上之后这类目录被跳过，结果更可信。

**跳过家目录下的可执行文件**

--skip-tilde 忽略位于用户家目录里的程序。

```bash
which --skip-tilde mytool
```

输出：

```
/usr/local/bin/mytool
```

即使家目录下另有一个 mytool，它也会被跳过，只保留系统目录中的那一份。

**用波浪号简写家目录路径**

--show-tilde 把匹配到的家目录显示成 ~。

```bash
which --show-tilde q2
```

输出：

```
~/bin/q2
```

未加该选项时会显示成 /home/alice/bin/q2 这样的完整路径。以 root 运行时这个选项不生效。

**用点号简写相对目录**

--show-dot 让来自点目录的结果显示为相对形式。

```bash
which --show-dot mytool
```

输出：

```
./mytool
```

它提示这个程序是从 PATH 中的点目录找到的，而不是某个绝对路径目录，便于识别潜在的安全隐患。

**在非终端环境下关闭交互选项**

--tty-only 让写在它右侧的选项只在终端中生效。

```bash
alias which='which --tty-only --show-dot --show-tilde'
which -a python
```

输出：

```
/usr/bin/python
/usr/local/bin/python
```

当 which 在管道或脚本里运行、标准输入不是终端时，--tty-only 右侧的 --show-dot、--show-tilde 不再处理，于是输出干净的完整路径，便于程序解析。

**查内建命令时的局限**

which 找不到 shell 内建命令，这时该用 type。

```bash
which cd
type cd
```

输出：

```
cd is a shell builtin
```

第一行 which cd 没有任何输出，因为 cd 不是 PATH 里的可执行文件；第二行 type cd 明确指出它是 shell 内建命令。这个对比正好说明了两者的分工。

**用 type 查看一个名字的全部身份**

type -a 能同时列出别名、函数、内建命令和外部文件，比 which 全面。

```bash
type -a python
```

输出：

```
python is /usr/bin/python
python is /usr/local/bin/python
```

这里列出的两个可执行文件路径与 which -a python 的结果一致，但 type 还能显示 which 无法识别的别名、函数和内建命令，因此判断"某个名字到底是什么"时应优先用它。

**在脚本中判断并获取路径**

which 的退出码可直接用于条件判断。

```bash
if command -v git >/dev/null; then
    echo "git 可用，路径是 $(which git)"
else
    echo "git 不可用"
fi
```

输出：

```
git 可用，路径是 /usr/bin/git
```

先用 command -v 静默判断存在性，确认后再用 which 取路径。这样既利用了 which 给出完整路径的长处，又避免了它在某些环境下找不到命令时的干扰输出。
