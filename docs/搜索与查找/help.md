# help

## 功能

显示 bash 内建命令的帮助信息

## 基本用法

```bash
help [选项] [模式]
```

help 是 bash 自带的一个内建命令，专门用来查询 shell 内建命令和复合命令的用法。想知道 cd、echo、read 这类命令怎么用时，输入 help 加上命令名，例如 help echo，终端就会打印该命令的语法格式、功能说明、各选项含义和退出状态。由于帮助文本来自当前正在运行的 bash 本身，所以看到的内容与当前 shell 版本严格对应，不会因系统里安装的其他软件而改变。

不带任何参数直接输入 help，会列出当前 shell 中全部可用的内建命令和复合命令，每条只占一行，右边通常还带一句简短说明。这个清单在忘记命令名字时很有用，可以先扫一遍找到目标，再用 help 加名字查看细节。清单里的复合命令包括 if、for、while、case 这样的控制结构，以及方括号测试 `[`、双括号 `(( ))` 等语法形式，它们虽然不像普通命令，但同样能通过 help 查到说明。

模式参数支持几种匹配方式：如果模式中含有 shell 通配符，help 就按通配模式匹配并逐个显示帮助；如果模式恰好等于某个帮助主题的名字，就只显示这一个主题；否则按前缀匹配，把所有以该模式开头的主题都列出来。例如 help read 显示 read 的帮助，而 help 'r*' 会把所有以 r 开头的命令帮助一起显示。查询成功时退出状态为 0，没有任何主题匹配时返回非 0。

help 的输出分三种详略程度：默认给出完整说明，-d 只给一行简介，-s 只给语法梗概，-m 则排成类似手册页的格式。完整模式通常包含 NAME、SYNOPSIS、DESCRIPTION 以及选项列表和退出状态说明，读起来比冗长的系统手册更直接。

## 常用选项

- `-d`：对每个匹配的主题只显示一行简短描述。想快速了解一批命令各自的用途时很有用，例如 help -d 'read*' 会列出每个匹配命令的一句话说明。

- `-m`：以类似 man 手册页的格式显示帮助，输出会分出 NAME、SYNOPSIS、DESCRIPTION 等段落，适合习惯阅读手册页排版的人。注意这只是排版相似，内容仍来自 bash 内建的帮助文本。

- `-s`：只显示简短的用法梗概，也就是 SYNOPSIS 那一行语法格式。例如 help -s echo 只输出 echo 的参数形式，适合在写脚本时快速确认调用格式。

关于 `-t` 的澄清：当前 bash 的 help 内建命令只支持 -d、-m、-s 三个选项，并没有 -t 选项；部分资料里出现的 -t 属于误记，容易与 type 的 -t 选项混淆。实际可用选项请以 `help help` 或 bash 手册中 help 条目的说明为准。

help 与 man 的取值来源不同，因此适用的场合也不同。bash 内建命令直接由 shell 解释执行，多数并没有独立的 man 手册页，这时就该用 help 查询；而磁盘上的可执行程序通常有 man 手册，用 man 查询更合适。一个典型例子是 echo：help echo 看到的是 bash 内建版本，man echo 看到的通常是 coreutils 提供的外部程序版本，两者的选项行为可能并不完全一致。当不确定某个名字是内建命令还是可执行文件时，可以先用 type 判断，再选择相应的查询方式。

## 常用用法示例

**列出所有内建命令**

不带参数运行 help，得到当前 shell 的内建命令与复合命令清单。

```bash
help
```

输出片段（因 bash 版本而异）：

```
GNU bash, version 5.1.16(1)-release (x86_64-pc-linux-gnu)
These shell commands are defined internally.  Type `help' to see this list.
Type `help name' to find out more about the function `name'.
Use `info bash' to find out more about the shell in general.
Use `man -k' or `info' to find out more about commands not in this list.

A star (*) next to a name means that the command is disabled.

 job_spec [&]                       history [-c] [-d offset] [n] or hist
 (( expression ))                   if COMMANDS; then COMMANDS; [ elif COMMANDS
 . filename [arguments]             kill [-s sigspec | -n signum | -sigspec]
 :                                  let arg [arg ...]
 [ arg... ]                         local [-a] [-i] [-l] [-n] [-r] [-t] [-u]
 [[ expression ]]                   logout [n]
 alias [-p] [name[=value] ... ]     mapfile [-d delim] [-n count] [-O origin]
```

开头几行是使用提示，说明 help 加名字可查看具体命令、info bash 可查整个 shell。之后的清单每行分两栏，左栏是命令的语法形式，右栏是简短说明；`(( expression ))`、`[ arg... ]`、`[[ expression ]]` 等是语法结构而非普通命令；名字前带星号表示该命令被禁用。

**查看某条内建命令的完整帮助**

最常用的用法，help 加命令名。

```bash
help echo
```

输出：

```
echo: echo [-neE] [arg ...]
    Write arguments to the standard output.
    Display the ARGs, separated by a single space character and followed by a
    newline, on the standard output.

    Options:
      -n  do not append a newline
      -e  enable interpretation of the following backslash escapes
      -E  explicitly suppress interpretation of backslash escapes

    `echo' interprets the following backslash-escaped characters:
      \a  alert (bell)
      \b  backspace
      \c  suppress further output
      \n  new line
      \t  horizontal tab

    Exit Status:
    The return status is zero if successful, non-zero otherwise.
```

第一行是语法梗概，表明可接 -n、-e、-E 选项和任意多个参数；`Write arguments to the standard output.` 是功能说明；Options 段逐项解释三个选项；接着列出 echo 认识的反斜杠转义序列；Exit Status 段说明成功返回 0、失败返回非 0。

**只显示一行简短描述**

用 -d 快速了解命令用途。

```bash
help -d echo
```

输出：

```
echo - Write arguments to the standard output
```

格式是"命令名 - 一句话描述"，适合一次查多条命令时快速浏览，例如 `help -d read printf cd` 会依次给出三行简介。

**只显示语法梗概**

用 -s 拿到最短的调用格式。

```bash
help -s echo
```

输出：

```
echo: echo [-neE] [arg ...]
```

冒号前是主题名，冒号后是语法格式；方括号表示可选项，省略号表示可重复多个参数。写脚本时若只想确认参数顺序，这个输出最省事。

**以手册页格式显示**

用 -m 得到分段落的排版。

```bash
help -m echo
```

输出片段：

```
NAME
    echo - Write arguments to the standard output.

SYNOPSIS
    echo [-neE] [arg ...]

DESCRIPTION
    Write arguments to the standard output.
    Display the ARGs, separated by a single space character and followed by a
    newline, on the standard output.
    ...
```

NAME 段给出名称与简介，SYNOPSIS 段给出语法，DESCRIPTION 段展开说明；排版与 man 页一致，但内容来自 bash 内建帮助而非系统手册文件。

**查看目录切换命令**

cd 是典型的内建命令，没有常用 man 页，只能靠 help 查询。

```bash
help cd
```

输出片段：

```
cd: cd [-L|[-P [-e]] [-@]] [dir]
    Change the current directory.
    If dir is not supplied, the value of the HOME shell variable is the default.

    Options:
      -L  force symbolic links to be followed
      -P  use the physical directory structure without following symbolic links
```

首行语法指出 -L 与 -P 等选项互斥，dir 可省略；说明部分指出不带参数时切回 HOME；Options 段解释 -L 按逻辑路径处理符号链接、-P 按物理路径处理。

**查看 help 命令自身的帮助**

help 也能查询自己。

```bash
help help
```

输出：

```
help: help [-dms] [pattern ...]
    Display information about builtin commands.

    Displays brief summaries of builtin commands.  If PATTERN is
    specified, gives detailed help on all commands matching PATTERN,
    otherwise the list of help topics is printed.

    Options:
      -d  output short description for each topic
      -m  display usage in pseudo-manpage format
      -s  output only a short usage synopsis for each topic matching PATTERN
```

从语法行可以确认帮助命令只接受 -d、-m、-s 三个选项，这也印证了 -t 并不存在。

**查看测试命令**

条件测试既可以用 test 也可以写成方括号形式。

```bash
help test
help '['
```

`help test` 会列出文件测试、字符串比较和数值比较等各类运算符；`help '['` 给出的语法行是 `[ arg... ]`，并说明它与 test 等价但要求最后一个参数为 `]`。方括号需要加引号，以免被 shell 当成通配符。

**查看复合命令的帮助**

bash 的控制结构同样属于帮助主题。

```bash
help for
```

输出片段：

```
for: for NAME [in WORDS ... ] ; do COMMANDS; done
    Execute commands for each member in a list.

    The `for' loop executes a sequence of commands for each member in a
    list of items.  If `in WORDS ...;' is not present, then `in "$@"' is
    assumed.
```

首行给出 for 循环的完整语法，说明部分解释它会依次对列表中的每个元素执行命令，省略 in 部分时默认遍历位置参数。

**用通配符批量查看简介**

模式中含通配符时会匹配多个主题。

```bash
help -d 'read*'
```

输出：

```
read - Read a line from the standard input and split it into fields.
readarray - Read lines into arrays.
readonly - Mark variables and function names to be read-only.
```

每行是一个以 read 开头的主题及其一句话说明，可见 -d 与通配符结合能快速摸清一组相关命令的分工。

**用前缀匹配查找命令**

模式不完全匹配时 help 会按前缀查找。

```bash
help comp
```

会列出所有以 comp 开头的帮助主题，例如 compgen、complete、compopt 的简要说明，适合只记得命令开头几个字母的场合。

**查询不存在的帮助主题**

没有匹配项时 help 会报错并返回非 0。

```bash
help nosuchcmd
```

输出：

```
bash: help: no help topics match `nosuchcmd'.  Try `help help' or `man -k nosuchcmd' or `info nosuchcmd'.
```

提示信息不仅说明没有匹配，还建议改查 help help、man -k 或 info，便于进一步定位。

**区分子建命令与外部命令的手册**

同一个名字在两种查询途径下内容可能不同。

```bash
help echo
man echo
```

help echo 显示 bash 内建版本，语法行是 `echo [-neE] [arg ...]`；man echo 显示 coreutils 外部程序版本，通常带有 `--help`、`--version` 等 GNU 风格长选项。先看 type echo 的结果可以确认当前 shell 实际用的是哪一个。
