# file

## 功能

检测并报告文件的类型

## 基本用法

```bash
file [选项] 文件名...
```

file 用来回答"这个文件到底是什么"这个问题。它不靠文件名后缀来判断，而是读取文件开头的一小段字节，拿这些字节和一份内置的规则库做比对，从而得出文件的真实类型。这一点很重要：把一个程序改名成 note.txt，后缀看起来像文本，file 依然会认出它其实是可执行程序；反过来一个没有后缀的文件也不会因为"看不出名堂"就被误判。

它的输出格式很固定，每行由"文件名 + 冒号 + 空格 + 类型描述"组成，例如 `example.txt: ASCII text` 表示这是一个纯 ASCII 文本文件。一次给出多个文件名时，它会逐行输出每个文件的检测结果，而且会把冒号对齐，方便快速扫读。类型描述可能很简单，比如 ASCII text、empty、directory；也可能很长，比如可执行程序的描述会依次交代架构、位数、链接方式、解释器和是否被去除符号表等信息。

判断的依据来自 magic 文件，也叫魔力文件。它是一份按规则组织的文本文件，每条规则描述"如果文件开头某些字节符合某个模式，就把它解释成某种类型"。系统自带的规则库通常放在 `/usr/share/misc/magic` 或 `/usr/share/file/magic` 之类的位置，file 启动时把它编译成二进制的 magic.mgc 再使用。规则里既匹配字符串，也匹配特定位置的数值，所以能区分 PNG、JPEG、ELF、gzip 等成百上千种格式。你完全可以自己写一份规则用 -m 交给 file，让工具识别你所在行业特有的文件格式。

有几个细节值得注意。符号链接默认不会被跟随，file 会直接告诉你"这是一个指向某处的符号链接"，想看链接目标的实际类型要加 -L。设备文件、管道、套接字这类特殊文件不能像普通文件那样读取内容，因此需要用 -s 让 file 去查看它们本身的类型信息。压缩文件默认按压缩格式本身报告，加 -z 才会尝试读取压缩包内部的原始内容并判断里面装的是什么。当输出不便于带文件名前缀时，例如要作为其他命令的输入，可以用 -b 只保留类型描述。file 也能从标准输入读数据，把文件名写成单个减号即可，这样它就能接在管道后面使用。

## 常用选项

- `-b`：简短模式，只在输出里给出类型描述，不带文件名和冒号前缀，便于在脚本中直接拿判断结果。
- `-i`：以 MIME 类型格式输出，形如 `text/plain; charset=us-ascii`，由主类型、子类型和字符集三部分组成，常用于网页和邮件系统。
- `-L`：跟随符号链接，检测链接指向的目标文件的类型，而不是检测链接本身。
- `-s`：把参数当作特殊文件看待，读取块设备、字符设备或空文件本身的信息，而不是尝试读出内容。
- `-z`：尝试查看压缩文件内部，解压缩后再判断里面原始内容的类型，支持 gzip、bzip2 等常见压缩格式。
- `-f 列表文件`：从指定文件里逐行读取要检测的文件名，避免命令行参数过长，也便于批量处理。
- `-m magic文件`：使用指定的 magic 文件作为判断规则，而不是系统默认的规则库，可用于自定义格式识别。
- `-k`：在找到第一个匹配规则后继续检查其余规则，把多个都命中的描述一起输出，而不是遇到首个匹配就停下。
- `-c`：检查并打印 magic 文件的规则内容，常用于验证自己写的规则文件有没有语法错误，不检测任何实际文件。
- `-v`：显示版本信息，包括 file 命令版本和默认使用的 magic 文件位置，通常单独使用。
- `--extension`：不输出类型描述，改为输出该类型通常对应的文件扩展名列表，例如 text 类型会给出 txt 等建议后缀。
- `--mime-type`：只输出 MIME 类型中的主类型和子类型，省略 charset 字符集部分。
- `-0`：用 NUL 字符而不是换行分隔多条输出，适合与 find -print0、xargs -0 配合处理含空格的文件名。
- `--`：表示选项结束，其后的参数即使以减号开头也当作文件名处理。

## 常用用法示例

下面这些示例假设当前目录里有 example.txt、prog、image.png、script.sh、data.gz、list.txt 等文件，prog 是编译好的 64 位可执行程序，link 是指向 example.txt 的符号链接。

**检测一个普通文本文件**

给 file 一个文件名，它返回该文件的类型描述。

```bash
file example.txt
```

输出：

```
example.txt: ASCII text
```

冒号前面是文件名，后面的 ASCII text 表示内容是纯 ASCII 字符构成的文本，没有二进制数据。

**检测一个可执行程序**

对编译生成的二进制程序，file 会给出相当丰富的信息。

```bash
file prog
```

输出：

```
prog: ELF 64-bit LSB executable, x86-64, version 1 (SYSV), dynamically linked, interpreter /lib64/ld-linux-x86-64.so.2, for GNU/Linux 3.2.0, not stripped
```

逐段解释：
- `ELF` 是可执行与可链接格式，是 Linux 下二进制程序的标准容器格式。
- `64-bit LSB` 表示 64 位、低位字节在前的小端序。
- `executable` 说明这是可直接运行的程序，若是共享库会显示 shared object。
- `x86-64` 是目标 CPU 架构。
- `version 1 (SYSV)` 是 ELF 规范版本与系统 ABI 标识。
- `dynamically linked` 表示运行时需要动态链接器加载共享库，静态链接会显示为 statically linked。
- `interpreter /lib64/ld-linux-x86-64.so.2` 指出负责加载动态库的程序路径。
- `for GNU/Linux 3.2.0` 是编译时针对的内核最低版本要求。
- `not stripped` 表示符号表还在，若被去除则显示 stripped，调试信息会减少。

**只取类型描述不带文件名**

-b 去掉文件名前缀，输出可以直接拿去判断或比较。

```bash
file -b example.txt
```

输出：

```
ASCII text
```

**查看文件的 MIME 类型**

-i 用 MIME 格式描述文件，由类型和字符集组成，网页服务器和邮件程序常用这种表示法。

```bash
file -i example.txt prog image.png script.sh
```

输出：

```
example.txt: text/plain; charset=us-ascii
prog: application/x-executable; charset=binary
image.png: image/png; charset=binary
script.sh: text/x-shellscript; charset=us-ascii
```

每行的 `类型/子类型` 是 MIME 主类型与子类型，分号后面的 charset 说明字符集。文本文件的 charset 是 us-ascii 或 utf-8，二进制文件统一标为 binary，表示不应按文本方式解读。

**一次检测多个文件**

把多个文件名交给 file，它会逐行给出结果并对齐冒号。

```bash
file example.txt image.png script.sh
```

输出：

```
example.txt: ASCII text
image.png:   PNG image data, 800 x 600, 8-bit/color RGB, non-interlaced
script.sh:   Bourne-Again shell script, ASCII text executable
```

image.png 的描述进一步给出了像素尺寸、色彩深度和是否隔行扫描；script.sh 虽然也是文本，但因为首行有解释器声明，file 认出它是可执行的 shell 脚本。

**跟随符号链接查看目标类型**

默认 file 只报告链接本身，加 -L 才去看目标。

```bash
file link
file -L link
```

输出：

```
link: symbolic link to example.txt
link: ASCII text
```

第一行说明 link 是一个指向 example.txt 的符号链接，第二行是跟随到目标后读出的真实类型。

**检测设备文件等特殊情况**

-s 让 file 直接描述特殊文件本身，而不是尝试从里面读取字节。

```bash
file -s /dev/sda1
```

输出：

```
/dev/sda1: Linux rev 1.0 ext4 filesystem data, UUID=8f3c2a1e-4b62-4d0a-9f11-2c7e5d0b6a44, (needs journal recovery) (extents) (large files) (huge files)
```

这里识别出这是一个 ext4 文件系统分区，给出了 UUID 和若干特性标记。不加 -s 去读块设备往往会得到一堆无意义的字节描述，甚至需要特殊权限。

**探测压缩文件内部的真实内容**

-z 先解开压缩再判断，能看到压缩包里装的是什么。

```bash
file data.gz
file -z data.gz
```

输出：

```
data.gz: gzip compressed data, was "report.txt", last modified: Thu Jan 15 10:30:00 2026, from Unix, original size 20480
data.gz: ASCII text (gzip compressed data, was "report.txt", last modified: Thu Jan 15 10:30:00 2026, from Unix, original size 20480)
```

第一条只认出这是 gzip 数据，并附带原始文件名、压缩时间和解压后大小；第二条通过 -z 进一步看出解压后是 ASCII 文本。

**从列表文件批量读取文件名**

要检测的文件很多时，把名字逐行写进一个列表文件，再用 -f 读入，避免命令行参数过长。

```bash
cat list.txt
file -f list.txt
```

输出：

```
example.txt
image.png
example.txt: ASCII text
image.png:   PNG image data, 800 x 600, 8-bit/color RGB, non-interlaced
```

cat 显示列表文件里有两行文件名，随后 file 按这两行依次给出检测结果。

**使用自己编写的 magic 规则**

-m 让 file 按你提供的规则文件判断，下面先写一个最简单的规则再调用它。

```bash
printf '0\tstring\tMYMAGIC\t自定义文件格式\n' > mymagic
printf 'MYMAGIChello' > sample.dat
file -m mymagic sample.dat
```

输出：

```
sample.dat: 自定义文件格式
```

规则行由四列组成，依次是偏移位置、数据类型、要匹配的字节串和匹配后的描述。这里表示从文件第 0 字节开始匹配字符串 MYMAGIC，命中就报告自定义文件格式。

**列出所有命中的规则**

-k 不把第一个匹配当终点，而是继续往下找并把多个描述都列出来。

```bash
file magic.bin
file -k magic.bin
```

输出：

```
magic.bin: PDF document, version 1.4
magic.bin: PDF document, version 1.4
magic.bin: ASCII text
```

这个文件的开头符合 PDF 规则，但整体内容又都是可打印字符，所以 -k 额外报告了 ASCII text。

**从标准输入接收数据**

把文件名写成单个减号，file 就从管道读数据，此时输出里的文件名显示为 `-`。

```bash
cat image.png | file -
```

输出：

```
-: PNG image data, 800 x 600, 8-bit/color RGB, non-interlaced
```

这种方式适合在一个管道中间插入类型检测，而不必先把数据写成临时文件。
