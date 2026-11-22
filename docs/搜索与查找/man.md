# man

## 功能

显示系统参考手册中的联机帮助页

## 基本用法

```bash
man [选项] [章节] 名称
```

man 是查阅系统参考资料最常用的工具。遇到一个不熟悉的命令、系统调用或配置文件时，输入 man 加上它的名字，例如 man ls，终端就会调用分页程序把对应条目的手册页一屏一屏显示出来，看完按 q 退出。手册页按内容划分为九个章节：第 1 章是普通用户可执行的命令和 shell 命令，第 2 章是内核提供的系统调用，第 3 章是程序库里的库函数，第 4 章是设备文件等特殊文件，第 5 章是文件格式与约定，第 6 章是游戏，第 7 章是杂项主题，第 8 章是系统管理命令，第 9 章是内核例程。同一份资料有时会同时出现在多个章节中，此时可以在名字前写明章节号来精确指定，例如 man 2 open 只看 open 系统调用，man 5 passwd 看的是 /etc/passwd 的文件格式，而不是 passwd 命令本身。

一份典型的手册页有着固定的段落结构，开头 NAME 给出条目名称和一行简介，SYNOPSIS 用紧凑的语法行说明怎么调用，DESCRIPTION 展开讲述功能与行为，OPTIONS 逐个解释各个选项，EXAMPLES 提供实际用法示例，末尾的 SEE ALSO 列出相关的其他条目。熟悉这个结构后，查资料时就能直奔需要的段落，不必从头读到尾。

除了直接翻看某一页，man 还能反过来检索。加上 -k 会按关键词在所有条目的简短描述中搜索，加上 -f 则只按名字查找并显示一行简介。用 -w 可以只打印手册页源文件的存放位置而不显示内容，加 -a 则让 man 依次显示所有同名条目。搜索路径由 manpath 决定，环境变量 MANPATH 可以覆盖它，这些机制让管理员能够为自定义软件安装的手册页指定查找位置。

阅读界面的操作也值得提前了解。手册页通常交给 less 这样的分页程序显示，空格或 f 向前翻一页，b 向后翻一页，回车只下移一行，输入斜杠加关键词向前搜索、问号加关键词向后搜索，n 和 N 在匹配项之间来回跳转，g 和 G 分别跳到首行和末行，q 退出阅读界面，h 打开按键帮助。掌握这些按键后，再长的手册页也能高效浏览。

## 常用选项

- `-k`, `--apropos`：按关键词搜索所有手册页的简短描述，并显示命中的条目名与描述，作用相当于 apropos。例如 man -k printf 会列出描述里含 printf 的所有条目。关键词可以是字符串，也可配合 --regex 使用正则。

- `-f`, `--whatis`：按名字精确查找并显示每个匹配条目的简短描述，作用相当于 whatis。例如 man -f printf 会分别列出第 1 章和第 3 章的 printf 条目，适合先确认一个名字在哪些章节存在。

- `-w`, `--where`, `--path`, `--location`：不显示手册内容，只打印将要被格式化的 nroff 源文件路径。常和 -a 配合列出所有同名条目的路径，也常用于脚本里定位手册文件。

- `-a`, `--all`：默认情况下 man 找到最合适的一页就显示并退出，加上 -a 后会依次显示所有符合搜索条件的同名或匹配条目，看完一页按 h 类分页键继续到下一页。

- `-C 文件`, `--config-file=文件`：使用指定的用户配置文件代替默认的 ~/.manpath，用于临时切换一套 man 行为配置。

- `-M 路径`, `--manpath=路径`：指定手册页搜索路径，覆盖环境变量 MANPATH，并使 -m 选项失效。路径必须是按章节组织的手册层级根目录，例如 /usr/share/man。

- `-P 分页器`, `--pager=分页器`：指定输出所用的分页程序，默认通常是 less，不可用时退回 cat。该设置覆盖 MANPAGER，后者又覆盖 PAGER；在 -f 和 -k 模式下不使用分页器。

- `-S 列表`, `-s 列表`, `--sections=列表`：指定要搜索的章节及顺序，列表用冒号或逗号分隔，例如 man -S 3 printf 只查第 3 章。该选项覆盖 MANSECT，-s 是为兼容 System V 保留的写法。

- `-L 区域`, `--locale=区域`：临时覆盖 man 推断出的区域设置，例如 man -L zh_CN.UTF-8 ls 尝试显示中文手册。该设置直到真正开始搜索页面时才生效，帮助信息等仍用初始区域。

- `-T[设备]`, `--troff-device[=设备]`：改变 groff 的输出设备，常见值有 ps、pdf、dvi、utf8、X75 等，若设备不是 nroff 设备则隐含 -t。例如 man -Tpdf ls > ls.pdf 生成 PDF 文件。

- `-K`, `--global-apropos`：在所有手册页的全文里搜索关键词，比 -k 更彻底但也更慢，建议配合 -S 限定章节。搜索的是源文件文本，可能出现误报或漏报。

- `-l`, `--local-file`：进入本地文件模式，直接格式化并显示本地手册源文件而不搜索系统手册库，参数写成 - 时从标准输入读取。

- `-W`, `--where-cat`, `--location-cat`：只打印将要显示的预格式化 cat 文件路径，与 -a 配合可列出全部位置；若与 -w 同用则源文件与 cat 文件路径一并输出。

- `-m 系统[,...]`, `--systems=系统[,...]`：访问其他操作系统的手册页集合，要连带本机手册时需把 man 写进列表。该选项覆盖环境变量 SYSTEM。

- `-e 子扩展名`, `--extension=子扩展名`：只在具有指定子扩展名的手册页中搜索，例如 man -e tcl exit 可定位 exit(3tcl)。

- `-i`, `--ignore-case`：搜索手册页时忽略大小写，这是默认行为。

- `-I`, `--match-case`：搜索手册页时区分大小写，与 -i 相反。

- `--regex`：把页面参数当作正则表达式，显示名字或描述中匹配的页面；因为通常无法挑出最佳页面，该选项隐含 -a。

- `--wildcard`：用 shell 风格通配符匹配页面名或描述，匹配整个名字或描述中的词边界，同样隐含 -a。

- `--names-only`：与 --regex 或 --wildcard 配合时只匹配页面名称而不匹配描述，单独使用没有效果。

- `-d`, `--debug`：打印调试信息，用于排查 man 为什么没找到预期的手册页。

- `-D`, `--default`：通常作为第一个选项使用，把 man 的行为重置为默认值，清除 MANOPT 中已设置的选项，其后出现的选项照常生效。

- `-u`, `--update`：更新已安装手册页的数据库缓存，日常很少用到，通常更推荐直接运行 mandb。

- `-r 提示串`, `--prompt=提示串`：使用较新版本的 less 作为分页器时设置提示符，提示串中可用 $MAN_PN 代表当前手册页的名称与章节。

- `-7`, `--ascii`：在 7 位终端上查看纯 ASCII 手册页时，用 ASCII 字符替换部分 latin1 字符；使用 -t、-H、-T、-Z 时该选项被忽略。

- `-E 编码`, `--encoding=编码`：按指定的字符编码生成输出，为兼容起见编码也可以写成 ascii、latin1、utf8 等 nroff 设备名。

- `-p 字符串`, `--preprocessor=字符串`：指定在 nroff 或 troff 之前运行的预处理器序列，例如 eqn、pic、tbl 分别缩写为 e、p、t，该选项覆盖 MANROFFSEQ。

- `-t`, `--troff`：用 groff -mandoc 把手册页格式化后送到标准输出，而不是交给分页器浏览。

- `-H[浏览器]`, `--html[=浏览器]`：让 groff 生成 HTML 并调用网页浏览器显示，浏览器取自参数、BROWSER 变量或编译期默认值，该选项隐含 -t 且只适用于 GNU troff。

- `-X[分辨率]`, `--gxditview[=分辨率]`：用 gxditview 在图形窗口里显示 groff 输出，分辨率可写 75、100 等，默认 75。

- `-Z`, `--ditroff`：让 groff 运行 troff 并调用合适的后处理器生成目标设备输出，隐含 -t。

- `--no-hyphenation`, `--nh`：禁用 nroff 的自动断字，只有原文本身带连字符的词才会断开。

- `--no-justification`, `--nj`：取消两端对齐，只保留左对齐，形成右边参差的文本。

- `--warnings[=警告名]`, `--no-subpages`, `-c`, `--catman`, `-R`, `--recode`：分别用于启用 groff 警告、禁止把 `git diff` 这类成对参数解释为 `git-diff`、供 catman 程序内部使用、以及按指定编码转换源文件而不做常规格式化，普通用户极少用到。

- `-?`, `--help`：打印帮助信息并退出；`--usage` 打印简短用法信息；`-V`, `--version` 显示版本信息。

MANPATH 是决定手册页搜索路径的环境变量，若已设置，man 就以它的值作为搜索路径；未设置时 man 依据 PATH 等推导出一个合适的路径。命令 manpath 可以直接打印当前生效的手册页搜索路径，方便确认某条手册是否会被找到。`-M` 会覆盖 MANPATH，而 `~/.manpath` 或系统配置里的 SECTION 指令则可以改变默认章节搜索顺序，默认的顺序是 1 n l 8 3 0 2 3type 5 4 9 6 7，并不只是简单的 1 到 9。

阅读手册页时，分页程序（通常是 less）的常用按键如下：空格或 f 向前翻一页，b 向后翻一页，回车或下箭头向下移动一行，上箭头向上移动一行，`/关键词` 从当前位置向前搜索，`?关键词` 向后搜索，n 跳到下一个匹配处、N 跳到上一个匹配处，g 跳到首行、G 跳到末行，q 退出阅读界面，h 显示分页器自带的按键帮助。部分终端里左右箭头还可以横向滚动过长的行。

## 常用用法示例

**查看某个命令的手册页**

man 最基础的用法，打开 ls 命令的手册页阅读。

```bash
man ls
```

终端进入分页界面，典型片段如下：

```
LS(1)                            User Commands                           LS(1)

NAME
       ls - list directory contents

SYNOPSIS
       ls [OPTION]... [FILE]...

DESCRIPTION
       List information about the FILEs (the current directory by default).
       Sort entries alphabetically if none of -cftuvSUX nor --sort is specified.

OPTIONS
       -a, --all
              do not ignore entries starting with .

       -l     use a long listing format

SEE ALSO
       http://www.gnu.org/software/coreutils/manual/
```

逐字段解释：首行 `LS(1)` 中的 LS 是条目名，括号里的 1 表示该条目位于第 1 章，右侧的 `User Commands` 是章节标题；`NAME` 段给出名字和一行简介 `list directory contents`；`SYNOPSIS` 用 `[OPTION]...` 表示可跟多个选项、`[FILE]...` 表示可跟多个文件；`DESCRIPTION` 说明默认列出当前目录且默认按字母排序；`OPTIONS` 中 `-a` 用于显示以点开头的隐藏项，`-l` 使用长格式；`SEE ALSO` 给出进一步阅读的在线文档地址。

**查看指定章节的手册页**

同一个名字可能属于不同章节，把章节号写在名字前可精确指定。

```bash
man 2 open
```

典型片段如下：

```
OPEN(2)                  Linux Programmer's Manual                  OPEN(2)

NAME
       open, openat, creat - open and possibly create a file

SYNOPSIS
       #include <fcntl.h>

       int open(const char *pathname, int flags);
       int open(const char *pathname, int flags, mode_t mode);

DESCRIPTION
       Given a pathname for a file, open() returns a file descriptor, a small,
       nonnegative integer used in subsequent system calls read(2), write(2),
       lseek(2), fcntl(2), etc.
```

`OPEN(2)` 表明这是第 2 章的系统调用条目，`Linux Programmer's Manual` 是章节标题；`NAME` 行列出相关函数 open、openat、creat；`SYNOPSIS` 中的 `#include <fcntl.h>` 说明需要包含的头文件，两个函数原型表示 open 有带 mode 参数和不带 mode 参数两种形式；`DESCRIPTION` 说明成功时返回文件描述符，并提示后续系统调用会用到它。

**按关键词搜索手册描述**

不记得命令叫什么时，可以按功能关键词检索。

```bash
man -k "list directory contents"
```

输出（因系统而异）：

```
ls            (1)  - list directory contents
dir           (1)  - list directory contents
vdir          (1)  - list directory contents
```

每行分三段：最左是条目名，中间括号里是章节号，连字符之后是该条目的简短描述。三条结果说明 ls、dir、vdir 都在第 1 章且描述相同，可按习惯选用。

**按名字查询简短描述**

只想知道某条目的章节和一句话简介时用 -f。

```bash
man -f printf
```

输出：

```
printf (1)               - format and print data
printf (3)               - formatted output conversion
```

两行说明 printf 同时存在于第 1 章（shell 或命令行工具，格式化并打印数据）和第 3 章（C 库函数，格式化输出转换）；这正是需要写 `man 3 printf` 才能看到库函数版本的原因。

**只查看手册文件的存放位置**

排查 man 找不到手册的问题时，先确认文件是否被搜索到。

```bash
man -w ls
```

输出：

```
/usr/share/man/man1/ls.1.gz
```

该路径表示 ls 的手册源文件位于 man1 章节目录，并以 gzip 压缩存放；man 读取时会自动解压并格式化。

**列出所有同名条目的文件位置**

配合 -a 可以一次列出多个章节的手册文件。

```bash
man -wa printf
```

输出：

```
/usr/share/man/man1/printf.1.gz
/usr/share/man/man3/printf.3.gz
```

两行分别对应第 1 章和第 3 章的 printf 手册，说明系统同时安装了命令版和库函数版的手册源文件。

**依次显示所有同名手册页**

用 -a 让 man 不只在第一处停下，而是把每个条目都显示一遍。

```bash
man -a printf
```

执行后先显示第 1 章的 printf 手册，按 q 退出当前分页器后会自动接着显示第 3 章的 printf 手册，直到所有匹配条目浏览完毕。

**指定分页器直接输出结果**

不希望进入交互式分页界面时，可以把分页器指定为 cat。

```bash
man -P cat 5 passwd | head -n 20
```

该命令让 man 把第 5 章的 passwd 文件格式手册直接输出到管道，再交给 head 取前 20 行，适合在脚本里提取手册内容而不需要人工翻页。

**限定搜索的章节**

只在指定章节里查找，避免串到同名条目。

```bash
man -S 3 printf
```

输出的是 C 库函数 printf 的手册内容，SYNOPSIS 部分会出现 `#include <stdio.h>` 和 `int printf(const char *format, ...);` 这样的函数原型，而不是命令行工具的用法说明。

**使用自定义手册搜索路径**

为自行编译安装的软件指定手册目录。

```bash
man -M /usr/local/share/man mytool
```

man 只在 /usr/local/share/man 下按章节层级查找 mytool，不再沿用默认的 MANPATH，因此能避免误命中系统自带的同名手册。

**临时切换手册语言**

在装有中文手册的系统上尝试以指定语言显示。

```bash
man -L zh_CN.UTF-8 ls
```

若系统安装了对应的中文翻译，手册内容会以中文显示；若没有翻译文件，man 通常回退到英文原文。语言是否生效还取决于系统是否安装了相应语言包。

**把手册页导出为 PDF**

借助 groff 的 troff 设备直接生成排版文件。

```bash
man -Tpdf ls > ls.pdf
```

-T 隐含了 -t，使 man 不经分页器而把 groff 的 PDF 输出写入标准输出，重定向后得到 ls.pdf。类似的还可以用 `-Tps` 生成 PostScript 文件。

**查看当前的手册搜索路径**

manpath 命令打印 man 实际使用的搜索路径。

```bash
manpath
```

输出（因系统而异）：

```
/usr/local/share/man:/usr/share/man:/usr/share/man/zh_CN
```

输出是用冒号分隔的目录列表，man 会依次在这些目录下按 man1、man2 等章节子目录查找手册；若设置了 MANPATH，这里显示的就是该变量的值。

**阅读本地手册源文件**

对不在搜索路径中的手册文件，可以直接格式化查看。

```bash
man -l ./mypage.1
```

-l 把 ./mypage.1 当作本地 nroff 源文件直接格式化并显示，而不会去 manpath 里搜索，适合作者校对尚未安装的手册页。
