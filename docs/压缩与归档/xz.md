# xz

## 功能

用 XZ 格式压缩文件以获得很高的压缩比

## 基本用法

```bash
xz [选项] [文件...]
```

xz 用 LZMA2 算法压缩数据，把结果写成以 xz 为后缀的文件，通常能获得比前面那些工具更高的压缩比，代价是压缩过程更慢、占用内存更多。它默认在原地工作：对 example.txt 执行 xz example.txt，得到的是 example.txt.xz，原来的 example.txt 被删除。想保留原文件就加 -k，原文件和压缩副本会同时留下。一次给出多个文件时，xz 逐个压缩，彼此独立，而不是把它们打成一个包。

因为压缩比高但速度相对慢，xz 特别适合"压缩一次、长期存放或反复分发"的场景，比如发布软件源码、制作系统镜像、归档冷数据。对文本、日志、源代码这类内容效果尤其明显；对已经压缩过的图片或视频则帮助不大，甚至可能略微变大，这时 xz 通常保留原文件而不再生成更大的压缩件。是否采用它，需要在体积、压缩时间和内存开销之间权衡。

压缩级别用 -0 到 -9 指定，默认是 -6，数字越大压缩比越高，但压缩时间和内存占用也越多，特别是 -7 到 -9 对内存的要求明显上升，使用前需要考虑机器的实际配置。-e 可以在不改变解压内存需求的前提下尝试进一步提高压缩比，代价是压缩时多花一些 CPU 时间。若想利用多核处理器加快压缩，可以用 -T 指定线程数，-T0 会使用机器上的所有核心，这对大文件的压缩速度提升很可观。

-c 让压缩结果写到标准输出而不动原文件，配合管道或重定向可以自行决定去向；不指定文件名时 xz 从标准输入读取、把结果写到标准输出。解压用 -d 选项，或者直接用 unxz，两者等价。-l 或 --list 用来列出 xz 文件的信息，包括流数、块数、压缩后大小、解压后大小、压缩比、校验类型和文件名。-t 检查压缩文件的完整性，-v 输出详细过程。若目标文件已存在，xz 默认拒绝覆盖，加 -f 才强制覆盖。xz 只处理单个文件，不会像归档工具那样把整个目录收进一个包里，所以面对目录时通常先用 tar 把它打包，再用 xz 压缩生成的 tar 文件，这样既保留了目录结构又得到了高压缩比。

## 常用选项

- `-c`：把压缩或解压的结果写到标准输出，原文件保持不变。这是接入管道的关键选项，例如 `xz -c example.txt > backup.xz`，压缩数据不落地成默认文件，而是由你决定输出到哪里。

- `-d`：切换到解压模式，把 xz 文件还原成原始文件。`xz -d example.txt.xz` 执行后得到 example.txt，压缩文件被删除，效果等同于 unxz。

- `-k`：压缩或解压时保留输入文件，默认情况下原文件会被删除。加上它后原文件和结果文件同时存在，适合需要保留原始资料的备份场景。

- `-f`：强制覆盖已经存在的输出文件，也允许压缩或解压符号链接。不加它时若目标文件已存在，xz 会拒绝覆盖并跳过，加上后就直接覆盖。

- `-v`：输出详细的处理信息，例如 `example.txt: 144 B / 87 B = 1.655` 这样的比例报告。多用一个 -v（即 -vv）还能显示更多细节，便于观察进度。

- `-0` 到 `-9`：指定压缩预设级别，默认 -6。级别越高压缩比越好，但压缩时间和内存占用越大，其中 -7 到 -9 的内存需求显著上升，使用前要同时考虑压缩端和解压端的内存情况。

- `-T`：指定压缩时使用的线程数，默认值是 1。写成 -T0 表示使用机器上所有的处理器核心，能显著加快大文件的压缩；线程数受限于输入文件的块结构，小文件未必能充分利用多线程。

- `-e`：尝试用更多的 CPU 时间改善压缩比，即 --extreme。它不会增加解压时的内存需求，适合愿意用时间换体积的场景。

- `-l` 或 `--list`：列出 xz 文件的信息而不解压它，输出 Strms、Blocks、Compressed、Uncompressed、Ratio、Check 和 Filename 等列，分别给出流数、块数、压缩后大小、解压后大小、压缩比、校验类型和文件名。

- `-t`：测试压缩文件的完整性，`xz -t example.txt.xz` 成功时没有输出并返回 0，文件损坏时报错并返回非零状态。它只检查不改动文件。

- `-q`：抑制警告信息，让命令在脚本里安静运行；写两次即 -qq 可进一步抑制错误信息。

## 常用用法示例

**压缩单个文件**

最基本的用法，压缩后原文件被删除，只留下 xz 文件。

```bash
ls -l example.txt
xz example.txt
ls -l example.txt*
```

输出：

```
-rw-r--r-- 1 root root 456 Jan 15 10:30 example.txt
-rw-r--r-- 1 root root 144 Jan 15 10:30 example.txt.xz
```

第一条 ls 显示压缩前为 456 字节，压缩后原文件消失，只剩 example.txt.xz，体积降到 144 字节。

**压缩时保留原文件**

加上 -k 后原文件和压缩副本会同时保留。

```bash
xz -k example.txt
ls -l example.txt*
```

输出：

```
-rw-r--r-- 1 root root 456 Jan 15 10:30 example.txt
-rw-r--r-- 1 root root 144 Jan 15 10:30 example.txt.xz
```

与上一例不同，这里 example.txt 仍然存在，同时又多出了压缩副本。

**压缩并显示压缩比例**

-v 会在压缩时打印压缩前后大小和比值。

```bash
xz -k -v example.txt
```

输出：

```
example.txt: 144 B / 87 B = 1.655
```

这一行给出压缩后大小、原始大小和倍数，含义是压缩结果约为原数据的 1.655 倍，说明小文件受头部开销影响反而变大了。

**列出压缩文件的信息**

-l 只读取文件头，不解开内容就能看到压缩比和校验类型等元数据。

```bash
xz -l example.txt.xz
```

输出：

```
Strms  Blocks   Compressed Uncompressed  Ratio  Check   Filename
    1       1        144 B         87 B  1.655  CRC64   example.txt.xz
```

各列依次是流数、块数、压缩后大小、解压后大小、压缩比、校验算法和文件名，这里校验类型是 CRC64。

**解压文件**

-d 让 xz 进入解压模式，还原出原文件并删除压缩件。

```bash
xz -d example.txt.xz
cat example.txt
```

输出：

```
Hello World
This is a test file for compression.
Linux command documentation examples.
```

解压后得到 example.txt，xz 文件随之消失，cat 显示了还原后的内容。

**把解压结果写到标准输出**

-c 让解压数据流向标准输出，配合重定向可以换个名字保存。

```bash
xz -cd example.txt.xz > restored.txt
cat restored.txt
```

输出：

```
Hello World
This is a test file for compression.
Linux command documentation examples.
```

内容被解压到 restored.txt，原来的 example.txt.xz 保持不变。

**校验压缩文件的完整性**

-t 只做检查不改动文件，常用来确认备份在传输中有没有损坏。

```bash
xz -t example.txt.xz
echo "退出状态：$?"
```

输出：

```
退出状态：0
```

xz -t 成功时没有输出，退出状态 0 说明校验通过，文件完好无损。

**使用多线程压缩大文件**

-T0 让 xz 使用所有处理器核心，能明显加快大文件的压缩速度。

```bash
xz -k -v -T0 big.log
ls -l big.log big.log.xz
```

输出：

```
big.log: 420 B / 1802 B = 0.233
-rw-r--r-- 1 root root 1802 Jan 15 10:35 big.log
-rw-r--r-- 1 root root  420 Jan 15 10:35 big.log.xz
```

-v 报告了压缩比例，ls 显示 big.log 从 1802 字节压缩到 420 字节，多线程让这个过程比单线程更快。

**用最高压缩级别**

-9 提供最好的压缩比，但压缩时间和内存占用也最高。

```bash
xz -k -9 archive.tar
ls -l archive.tar archive.tar.xz
```

输出：

```
-rw-r--r-- 1 root root 10240 Jan 15 10:36 archive.tar
-rw-r--r-- 1 root root  2844 Jan 15 10:36 archive.tar.xz
```

高级别下 archive.tar.xz 明显小于原文件，适合一次压缩、长期保存的资料。

**通过管道压缩标准输入**

不指定文件名时 xz 从标准输入读取，适合接在其他命令后面。

```bash
tar cf - logs/ | xz -c > logs.tar.xz
xz -l logs.tar.xz
```

输出：

```
Strms  Blocks   Compressed Uncompressed  Ratio  Check   Filename
    1       1       2.1 KiB     20 KiB  0.105  CRC64   logs.tar.xz
```

tar 把目录打包成数据流交给 xz 压缩，最终生成一个归档压缩文件，这是备份目录时的常见组合。
