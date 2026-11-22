# info

## 功能

阅读 GNU Info 格式的超文本文档

## 基本用法

```bash
info [选项] [手册名] [菜单项...]
```

info 用来阅读 GNU 项目提供的 Info 格式文档。直接在终端输入 info 而不带参数，会显示一个由系统里所有 Info 文件汇总而成的目录，类似一本书的总目录；输入 info 加上手册名，例如 info coreutils，则打开对应手册的顶层节点，再按回车或空格逐屏往下读。文档内部被组织成一个个节点，节点之间通过菜单和交叉引用相互连接，读者可以像浏览网页一样在不同节点间跳转，而不是一页页线性地翻。

屏幕顶部通常会有一行类似 `File: coreutils, Node: Top, Next: ..., Up: (dir)` 的状态栏，它说明当前正在看哪个文件的哪个节点，以及相邻的上下文节点。带星号开头的行是菜单项，在菜单项上按回车就能进入对应节点；文中形如 `*Note (emacs)Files::` 的文字是交叉引用，能直接跳到另一本手册的另一个节点。这种结构让长篇文档既可按顺序阅读，也能按主题快速定位。

info 的查找入口有两个。一是 --apropos 配合关键词，在所有手册的索引里搜索，适合"知道概念但不知道在哪本书"的场景。二是直接给出手册名再加菜单项路径，例如 info emacs buffers 会先打开 emacs 手册，再进入其中的 buffers 菜单项；也可以用 `info '(emacs)Files'` 这种交叉引用格式一次指定文件与节点。若手册不在默认搜索路径里，可以用 -f 直接指定 .info 文件，或用 -d 追加搜索目录。

当标准输出不是终端时，info 不会进入交互界面，而是把选定节点的内容打印出来，这使它能配合重定向把整本手册导出成文本文件。-o 选项正是为此设计，加上 --subnodes 还能递归输出菜单里的各个节点。阅读时的按键也与 man 不同，下面在选项部分一并说明。

## 常用选项

- `-a`, `--all`：让 info 读取所有名字匹配的手册，而不是只取第一个匹配项。例如同名手册存在多个版本时，加上 -a 可以一并处理。

- `-k 字符串`, `--apropos=字符串`：在所有手册的所有索引中查找字符串，列出命中的索引项及其所属手册与节点。例如 info -k buffer 会列出各本手册里与 buffer 相关的索引条目，适合按概念反查文档。

- `-f 文件`, `--file=文件`：指定要访问的 Info 文件，不再通过 dir 目录搜索。例如 info -f ./foo.info 直接打开当前目录下的 foo.info，常用于阅读尚未安装的文档。

- `-n 节点名`, `--node=节点名`：指定最先访问的 Info 文件中的节点，通常和手册名或使用 -f 一起给出。例如 info emacs -n Files 直接定位到 emacs 手册的 Files 节点。

- `-w`, `--where`, `--location`：打印 Info 文件在磁盘上的实际位置而不是显示内容，例如 info -w ls 会输出包含 ls 文档的那个 .info 文件路径。

- `-o 文件`, `--output=文件`：把选定节点的内容写到指定文件，而不是输出到标准输出。若标准输出不是终端，info 默认就只打印文本而不进入交互界面，这个选项让导出行为更明确。

- `--subnodes`：递归输出当前节点的各个菜单项，配合 -o 可以一次导出整本手册。例如 info --subnodes -o out.txt emacs 会把 emacs 手册及其子节点内容写进 out.txt。

- `-d 目录`, `--directory=目录`：把目录加入环境变量 INFOPATH 所代表的搜索路径，用于读取自定义位置安装的 Info 文件，例如 info -d /usr/local/share/info coreutils。

- `--index-search=字符串`：跳到索引项字符串所指的节点。与 -k 只列出结果不同，该选项直接打开命中的节点。

- `-O`, `--show-options`, `--usage`：直接进入手册中讲命令行选项的那个节点，例如 info --show-options emacs 省去自己找选项章节的步骤。

- `-v 变量=值`, `--variable 变量=值`：给 Info 的内部变量赋值，用于调整例如每页行数一类的显示行为，普通查询很少用到。

- `--dribble=文件名`：把用户在交互界面敲击的按键记录下来，便于录制教学演示或回放操作，日常使用不必开启。

- `--restore=文件名`：从指定文件读取初始按键序列，与 --dribble 配对使用，可用于自动化演示。

- `-R`, `--raw-escapes`：按默认行为把文档里的 ANSI 转义序列原样输出；`--no-raw-escapes` 则把这些序列当作普通文本显示。

- `-h`, `--help`：打印帮助信息并退出；`--version` 显示版本信息。

- `--vi-keys`：改用类似 vi 和 less 的按键绑定，习惯 vi 操作方式的用户可以用它替换默认的 Emacs 风格按键。

关于选项的一点澄清：GNU info 并没有 `-e` 选项，容易与 -n 混淆的是 -O/--show-options；而"递归输出各节点"的功能由 --subnodes 提供，并不存在名为 `--nodes` 的选项。部分第三方资料里出现的 -e 或 --nodes 属于误记，实际使用时以 `info --help` 的输出为准。

info 与 man 的分工不同：man 页是分章节、按页显示的平面文档，侧重命令和调用接口的简明说明；Info 文档是带节点、菜单和交叉引用的超文本，GNU 项目的完整手册往往只提供 Info 版本。查某个命令的选项用法通常先看 man，需要系统深入地学习某个 GNU 工具时再看对应的 Info 手册。

交互界面的基本按键如下：空格或 PageDown 前进一屏，b 或 PageUp 后退一屏，n 跳到下一个节点、p 跳到上一个节点，u 返回上层节点，l 回到最近一次访问的节点，在 `/` 后输入关键词并回车向前搜索，q 退出 Info，? 或 h 打开按键帮助。把光标移到带星号的菜单项上按回车即可进入子节点，这也是浏览 Info 文档最常用的动作。

## 常用用法示例

**查看 Info 的总目录**

不带任何参数运行 info，会看到所有已安装手册的汇总目录。

```bash
info
```

终端显示界面，典型片段如下：

```
File: dir,          Node: Top,        Up: (dir)

The GNU Info Directory
**********************

This is the directory of all Info files installed on this system.

Menu:
* Abook: (abook)Top.             address book program
* Coreutils: (coreutils)Top.     GNU core utilities
* Emacs: (emacs)Top.             the extensible, customizable editor
* Glibc: (libc)Top.              GNU C Library
```

逐字段解释：状态行 `File: dir, Node: Top, Up: (dir)` 表示当前位于 dir 目录文件的 Top 节点，上层节点仍是 dir；`Menu:` 之后每一条以 `*` 开头的行都是一个菜单项，星号后面的 `Coreutils:` 是菜单标题，括号里的 `(coreutils)Top.` 是交叉引用，指明它指向 coreutils 文件的 Top 节点，最后的文字是该手册的一句话说明。把光标移到某一项上按回车即可进入。

**打开一本手册的顶层节点**

给出手册名即可打开对应文档。

```bash
info coreutils
```

典型片段如下：

```
File: coreutils.info,  Node: Top,  Next: Introduction,  Up: (dir)

Coreutils
*********

This manual documents the GNU core utilities.

Menu:
* Introduction::       Introduction
* Common options::     Common options
* Output of entire files::  Output of entire files
* Input of entire files::   Input of entire files
* Working with files:: Working with files
```

`File: coreutils.info` 说明当前文件，Node 为 Top，Next 指向 Introduction 节点，Up 指回总目录；标题下方的 `Menu:` 列出各章菜单项，其中 `Introduction::` 这种写法表示同一文件内的交叉引用，双冒号是 Info 交叉引用的语法标记。

**沿菜单进入下一级节点**

可以在命令行直接给出菜单项路径，省去手工跳转。

```bash
info emacs buffers
```

info 先打开 emacs 手册的顶层节点，再在其中查找名为 buffers 的菜单项并显示它。若菜单项名字有歧义，info 会给出可选项提示，此时按提示输入数字或完整名字即可。

**在所有索引中按关键词搜索**

知道概念却不知道在哪本手册时用 -k 反查。

```bash
info -k buffer
```

输出（因已安装手册而异）：

```
"buffer" (emacs)
"buffer" (libc)
"Buffers" (coreutils)
```

每一行是一个索引命中项，引号里是索引词条，括号里是它所在的手册文件名，词条是该手册中对应节点的标题。出现的手册越多，说明这个概念在 GNU 工具里越常用，挑一本相关的进入即可。

**直接打开本地 Info 文件**

文档不在搜索路径中时，用 -f 指定文件。

```bash
info -f ./mypackage.info
```

info 直接读取当前目录下的 mypackage.info 并显示其顶层节点，不会去 INFOPATH 中搜索同名文件，适合阅读软件包刚编译出来、尚未安装的文档。

**直接跳到指定节点**

用 -n 或交叉引用格式指定起始节点。

```bash
info emacs -n Files
info '(emacs)Files'
```

两条命令作用相同，都直接打开 emacs 手册的 Files 节点。第一种用 -n 指定节点名，第二种用括号加节点名的交叉引用写法，后者在 shell 里需要加引号以免括号被解释。

**按索引项直接跳转**

--index-search 会直接打开索引命中的节点。

```bash
info --index-search printf libc
```

info 在 libc 手册的索引里查找 printf，找到后直接显示对应节点，而不是像 -k 那样只列出清单。

**查看 Info 文件的实际存放位置**

用 -w 定位某条文档所在的文件。

```bash
info -w ls
```

输出（因系统而异）：

```
/usr/share/info/coreutils.info.gz
```

输出是 Info 文件的完整路径，说明 ls 的文档其实收在 coreutils 手册里，且以 gzip 压缩形式存放；info 读取时会自动解压。

**把节点内容导出到文件**

非交互地打印指定手册的内容。

```bash
info -o emacs.txt emacs
head -n 15 emacs.txt
```

-o 把 emacs 手册顶层节点的内容写入 emacs.txt，head 取回前 15 行查看。输出片段可能如下：

```
File: emacs.info,  Node: Top,  Next: Introduction,  Up: (dir)

Emacs
*****

This is the Emacs manual.

Menu:
* Introduction::        Introduction
* Invoking Emacs::      Invoking Emacs
```

可见导出的文本保留了状态行、标题和菜单，方便离线阅读或再用文本工具处理。

**递归导出整本手册**

加上 --subnodes 把各级菜单节点一起写出。

```bash
info --subnodes -o coreutils.txt coreutils
```

该命令把 coreutils 手册的顶层节点以及菜单中引用的各子节点内容依次写入 coreutils.txt，得到一个接近全文的文本副本；文件会比较大，适合需要全文检索时生成。

**跳到命令行选项章节**

用 --show-options 直达选项说明节点。

```bash
info --show-options emacs
```

info 直接定位到 emacs 手册中讲解命令行选项的节点，省去从顶层菜单逐级寻找的步骤。

**追加自定义 Info 搜索路径**

用 -d 把额外目录加入搜索范围。

```bash
info -d /usr/local/share/info mypackage
```

info 在 /usr/local/share/info 下查找 mypackage 的手册，该目录相当于临时追加到 INFOPATH 中，适合读取用户自己安装而未被系统索引收录的文档。

**改用 vi 风格按键**

习惯 vi 或 less 操作方式的用户可以切换键位。

```bash
info --vi-keys coreutils
```

界面内容不变，但前进、后退等按键改为 vi 风格，与默认 Emacs 风格不同，进入界面后按 ? 可查看当前键位对应的帮助。
