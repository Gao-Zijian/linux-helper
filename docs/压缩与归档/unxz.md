# unxz

## 功能

把 XZ 格式压缩的文件还原成压缩前的原始数据

## 基本用法

```bash
unxz [选项] [文件...]
```

unxz 专门用来解开以 xz 为后缀的压缩文件。它默认在原地工作：给出一个 example.txt.xz，解压后就得到 example.txt，而那个 xz 文件会被删除。这和 xz -d 的行为完全等价，换句话说，写 unxz example.txt.xz 和写 xz -d example.txt.xz 得到的效果一模一样，只是前者把"解压"这个意图直接写在命令名里，读起来更清楚。

解压时原文件名会自动恢复，因为 XZ 格式本身记录了这些信息。若还原出的文件与现有文件同名，unxz 默认拒绝覆盖并跳过，加上 -f 才强制覆盖。如果你希望在解压之后仍然保留压缩文件本身，用 -k 即可，这样原压缩件和还原出的文件会同时存在，适合需要反复取用备份的场合。一次给出多个文件名时，unxz 会逐个解压，彼此独立。

unxz 也能把结果写到标准输出，-c 让解压数据不落地成文件而是打印出来，配合管道可以直接交给后面的程序继续处理，或者用重定向保存成另一个名字。它同样支持从标准输入读取，方法是省略文件名，所以 `cat example.txt.xz | unxz` 这种写法是可行的，常用来解压别人通过管道传来的压缩数据。

解压大文件时可以用 -T 指定线程数，-T0 会使用机器上的所有核心来加快处理，不过 XZ 文件能否真正并行解压还取决于它内部是否划分了多个块，单块文件无法从多线程中获益。-v 会在解压时报告处理过程，便于确认进度。-t 用来检查压缩文件的完整性而不输出数据，-l 列出压缩包的信息。还有一些细节值得注意：XZ 文件靠 xz 后缀被识别，不要随意改名，否则 unxz 可能无法正确处理；用 -q 可以抑制警告信息，让脚本运行得更安静。

## 常用选项

- `-c`：把解压结果写到标准输出，原来的 xz 文件保持不变。这是接入管道的核心选项，例如 `unxz -c example.txt.xz | grep Linux`，解压数据直接流向后面的命令而不生成中间文件。

- `-k`：解压时保留输入的压缩文件，默认情况下 xz 文件会被删除。加上它后原压缩件和还原出的文件同时存在，适合需要留底的备份场景。

- `-f`：强制覆盖已经存在的输出文件，也允许处理符号链接。不加它时若目标文件已存在，unxz 会拒绝覆盖并跳过，加上后就直接覆盖写入。

- `-v`：输出详细的处理信息，报告压缩前后大小和比例，多用一个 -v（即 -vv）还能显示更多细节，便于观察解压进度。

- `-T`：指定解压时使用的线程数，默认值是 1。写成 -T0 表示使用机器上所有的处理器核心；需要注意只有内部划分为多个块的 XZ 文件才能真正利用多线程，单块文件的并行效果有限。

- `-t`：测试压缩文件的完整性，`unxz -t example.txt.xz` 成功时没有输出并返回 0，文件损坏时报错并返回非零状态。它只检查不改动文件。

- `-l`：列出压缩文件的信息而不解压它，显示流数、块数、压缩后大小、解压后大小、压缩比、校验类型和文件名等列。

- `-q`：抑制警告信息，让命令在脚本里安静运行；写两次即 -qq 可进一步抑制错误信息。

## 常用用法示例

**解压单个文件**

最基本的用法，把 xz 文件还原成原文件，压缩件随之删除。

```bash
unxz example.txt.xz
cat example.txt
```

输出：

```
Hello World
This is a test file for compression.
Linux command documentation examples.
```

解压后 example.txt.xz 消失，得到 example.txt，cat 显示了还原出来的内容。

**解压时保留压缩文件**

加上 -k 后压缩件不会被删除，原文件和压缩副本同时留在目录里。

```bash
unxz -k example.txt.xz
ls -l example.txt*
```

输出：

```
-rw-r--r-- 1 root root 456 Jan 15 10:30 example.txt
-rw-r--r-- 1 root root 144 Jan 15 10:30 example.txt.xz
```

两行分别对应解压出的原文件和仍然保留的压缩文件。

**把解压结果写到标准输出**

-c 让内容打印出来而不生成文件，配合重定向可以换个名字保存。

```bash
unxz -c example.txt.xz > restored.txt
cat restored.txt
```

输出：

```
Hello World
This is a test file for compression.
Linux command documentation examples.
```

内容被解压到 restored.txt，原来的 example.txt.xz 一点没动。

**作为管道的一环直接解压查看**

把 unxz 的输出接给其他命令，可以在不生成中间文件的情况下筛选内容。

```bash
unxz -c example.txt.xz | grep Linux
```

输出：

```
Linux command documentation examples.
```

压缩数据被解开后立即送给 grep，只打印含有 Linux 的那一行。

**从标准输入解压**

不指定文件名时 unxz 从标准输入读取，适合处理管道传来的压缩数据。

```bash
cat example.txt.xz | unxz
```

输出：

```
Hello World
This is a test file for compression.
Linux command documentation examples.
```

cat 把压缩文件的字节流送进管道，unxz 解开后把原文打印到屏幕。

**列出压缩文件的信息**

-l 不输出内容，只报告压缩包的流数、块数、大小和校验类型等元数据。

```bash
unxz -l example.txt.xz
```

输出：

```
Strms  Blocks   Compressed Uncompressed  Ratio  Check   Filename
    1       1        144 B         87 B  1.655  CRC64   example.txt.xz
```

各列依次是流数、块数、压缩后大小、解压后大小、压缩比、校验算法和文件名，这里校验类型是 CRC64。

**校验压缩文件的完整性**

-t 只做检查不改动文件，常用来确认备份在传输中有没有损坏。

```bash
unxz -t example.txt.xz
echo "退出状态：$?"
```

输出：

```
退出状态：0
```

unxz -t 成功时没有输出，退出状态 0 表示校验通过，压缩包完好无损。

**解压多个文件**

一次给出多个文件名，unxz 会逐个解压，彼此独立。

```bash
unxz -k a.txt.xz b.txt.xz c.txt.xz
ls -l a.txt b.txt c.txt
```

输出：

```
-rw-r--r-- 1 root root 456 Jan 15 10:30 a.txt
-rw-r--r-- 1 root root 890 Jan 15 10:30 b.txt
-rw-r--r-- 1 root root 120 Jan 15 10:30 c.txt
```

三个 xz 文件分别还原成对应的普通文件，因为用了 -k，压缩件也都还在。

**使用多线程解压大文件**

-T0 让 unxz 尝试使用所有处理器核心来加快大文件的解压。

```bash
unxz -k -T0 -v big.log.xz
ls -l big.log
```

输出：

```
big.log.xz: 420 B / 1802 B = 0.233
-rw-r--r-- 1 root root 1802 Jan 15 10:35 big.log
```

-v 报告了解压比例，ls 显示还原出的 big.log 为 1802 字节。若该文件在压缩时只划分为一个块，多线程带来的提速会很有限。

**强制覆盖已存在的同名文件**

若解压出的文件已经存在，unxz 默认拒绝覆盖，加上 -f 才能顺利写入。

```bash
ls -l example.txt
unxz -f -k example.txt.xz
ls -l example.txt
```

输出：

```
-rw-r--r-- 1 root root   0 Jan 15 10:40 example.txt
-rw-r--r-- 1 root root 456 Jan 15 10:40 example.txt
```

第一条 ls 显示已存在一个 0 字节的同名文件，不加 -f 时 unxz 会跳过它，加上后解压结果直接覆盖，文件变成 456 字节。
