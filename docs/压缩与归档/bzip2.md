# bzip2

## 功能

用 bzip2 算法压缩文件以获得较高的压缩比

## 基本用法

```bash
bzip2 [选项] [文件...]
```

bzip2 读取给出的文件，用块排序压缩算法重新编码数据，把结果写成以 bz2 为后缀的文件。它默认同样在原地工作：对 example.txt 执行 bzip2 example.txt，得到的只是 example.txt.gz 的同类物 example.txt.bz2，原来的 example.txt 会被删除。想保留原文件就加 -k，原文件和压缩副本会同时留下。bzip2 一次可以接收多个文件，逐个压缩，彼此独立，而不是把它们打成一个包。

和 gzip 相比，bzip2 的压缩比通常更高，代价是速度更慢、占用的内存也更多。对于重复性强的文本、源代码和日志文件，它往往能把体积压得更小；但压缩大文件时你会明显感到它比 gzip 慢一些。正因为这种特性，它适合"压缩一次、多次分发"的场景，比如发布源码包时，多花一点压缩时间能让下载者节省带宽。是否值得切换，取决于你更在意压缩速度还是最终体积。

-c 让压缩结果写到标准输出而不动原文件，配合管道或重定向可以自行决定去向；不指定文件名时它从标准输入读取、把结果写到标准输出，所以 `cat example.txt | bzip2 > example.txt.bz2` 是行得通的用法。解压用 -d 选项，或者直接用 bunzip2，两者等价，都是把 bz2 文件还原并删除压缩件。-t 用于检查压缩文件的完整性，-v 会在压缩或解压时报告详细的统计信息，包括压缩比、每字节位数和节省比例。

压缩级别以 -1 到 -9 指定，在 bzip2 里这些数字实际对应的是块大小，从 100k 递增到 900k，级别越高块越大、压缩比通常也越高，但内存占用随之上升，默认级别是 -9。因此小文件用低级别就够，大文件若内存紧张可以适当降低级别，用 -s 还能把内存占用压到很低（最多 2500k），只是会牺牲一些压缩效果。若遇到一个已经存在的同名输出文件，bzip2 默认拒绝覆盖，加 -f 才强制覆盖。

还有几个细节值得留意。bzip2 对已经压缩过的文件（比如图片、视频或其他压缩格式）几乎无能为力，压缩结果可能反而更大，这种情况它会保留原文件。经过 bzip2 压缩的文件通常以 bz2 结尾，解压时工具靠这个后缀识别格式，所以不要随意改名。-q 可以抑制非关键的错误信息，让脚本运行得更安静。

## 常用选项

- `-c`：把压缩或解压的结果写到标准输出，原文件保持不变。这是接入管道的关键选项，例如 `bzip2 -c example.txt > backup.bz2`，压缩数据不落地成默认文件，而是由你决定输出到哪里。

- `-d`：切换到解压模式，把 bz2 文件还原成原始文件。`bzip2 -d example.txt.bz2` 执行后得到 example.txt，压缩文件被删除，效果等同于 bunzip2。

- `-k`：压缩或解压时保留输入文件，默认情况下原文件会被删除。加上它后原文件和结果文件同时存在，适合需要保留原始资料的备份场景。

- `-f`：强制覆盖已经存在的输出文件。不加它时若目标文件已存在，bzip2 会拒绝覆盖并跳过，加上后就直接覆盖写入。

- `-v`：输出详细的处理信息，显示压缩比、每字节位数、节省比例和输入输出字节数。例如 `example.txt: 0.784:1, 10.207 bits/byte, -27.59% saved, 87 in, 111 out.`，多加一个 -v 还能得到更详细的内容。

- `-1` 到 `-9`：设置压缩块大小，-1 对应 100k、-9 对应 900k，级别越高压缩比通常越高但内存开销越大，默认 -9。--fast 是 -1 的别名，--best 是 -9 的别名。需要权衡速度与体积时可选用中间的级别。

- `-t`：测试压缩文件的完整性，`bzip2 -tv example.txt.bz2` 会显示 `example.txt.bz2: ok` 表示校验通过，文件损坏时报错并返回非零状态。它只检查不改动文件。

- `-z`：强制进入压缩模式。当命令以 bunzip2 等名字调用时默认是解压，用 -z 可以强制执行压缩，通常直接调用 bzip2 时无需此选项。

- `-s`：使用较少的内存，把内存占用限制在大约 2500k 以内。适合内存受限的环境，代价是压缩比会有所下降。

- `-q`：抑制非关键的错误信息，让命令在脚本里运行得更安静。

## 常用用法示例

**压缩单个文件**

最基本的用法，压缩后原文件被删除，只留下 bz2 文件。

```bash
ls -l example.txt
bzip2 example.txt
ls -l example.txt*
```

输出：

```
-rw-r--r-- 1 root root 456 Jan 15 10:30 example.txt
-rw-r--r-- 1 root root 398 Jan 15 10:30 example.txt.bz2
```

第一条 ls 显示压缩前为 456 字节，压缩后原文件消失，只剩 example.txt.bz2，体积降到 398 字节。

**压缩时保留原文件**

加上 -k 后原文件和压缩副本会同时保留。

```bash
bzip2 -k example.txt
ls -l example.txt*
```

输出：

```
-rw-r--r-- 1 root root 456 Jan 15 10:30 example.txt
-rw-r--r-- 1 root root 398 Jan 15 10:30 example.txt.bz2
```

与上一例不同，这里 example.txt 仍然存在，同时又多出了压缩副本。

**压缩并显示详细统计**

-v 会在压缩时打印压缩比、每字节位数和节省比例等信息。

```bash
bzip2 -k -v example.txt
```

输出：

```
  example.txt:  1.145:1, 6.986 bits/byte, 12.72% saved, 456 in, 398 out.
```

这行报告依次给出压缩比、平均每字节占用位数、节省的空间比例，以及压缩前后的字节数。

**解压文件**

-d 让 bzip2 进入解压模式，还原出原文件并删除压缩件。

```bash
bzip2 -d example.txt.bz2
cat example.txt
```

输出：

```
Hello World
This is a test file for compression.
Linux command documentation examples.
```

解压后得到 example.txt，bz2 文件随之消失，cat 显示了还原后的内容。

**把解压结果写到标准输出**

-c 让解压数据流向标准输出，配合重定向可以换个名字保存。

```bash
bzip2 -cd example.txt.bz2 > restored.txt
cat restored.txt
```

输出：

```
Hello World
This is a test file for compression.
Linux command documentation examples.
```

内容被解压到 restored.txt，原来的 example.txt.bz2 保持不变。

**校验压缩文件的完整性**

-t 只做检查不改动文件，常用来确认备份有没有损坏。

```bash
bzip2 -tv example.txt.bz2
```

输出：

```
  example.txt.bz2: ok
```

带上 -v 后显示 ok，表示这个文件完好无损；若损坏则会打印相应的错误信息。

**一次压缩多个文件**

bzip2 会按给出的文件名逐个压缩，彼此独立。

```bash
bzip2 -k a.txt b.txt c.txt
ls -l a.txt.bz2 b.txt.bz2 c.txt.bz2
```

输出：

```
-rw-r--r-- 1 root root 398 Jan 15 10:30 a.txt.bz2
-rw-r--r-- 1 root root 512 Jan 15 10:31 b.txt.bz2
-rw-r--r-- 1 root root 105 Jan 15 10:31 c.txt.bz2
```

每个文件都被单独压缩成自己的 bz2 文件，而不是合并成一个归档。

**从标准输入压缩**

不指定文件名时 bzip2 从标准输入读取，适合接在其他命令后面。

```bash
echo "hello linux command" | bzip2 > message.bz2
ls -l message.bz2
```

输出：

```
-rw-r--r-- 1 root root 51 Jan 15 10:32 message.bz2
```

管道传来的文本被压缩成 message.bz2，可以看到对于很短的内容，压缩格式的头部开销占了很大比例。

**用最高压缩级别处理大文件**

-9 是默认的最高级别，使用最大的 900k 块，追求最小体积。

```bash
bzip2 -k -9 big.log
ls -l big.log big.log.bz2
```

输出：

```
-rw-r--r-- 1 root root 1802 Jan 15 10:33 big.log
-rw-r--r-- 1 root root  420 Jan 15 10:33 big.log.bz2
```

压缩后体积明显缩小，代价是压缩过程比低级别更慢、内存占用更高。

**通过管道解压并过滤内容**

把 bzip2 的输出交给其他命令，可以在不生成中间文件的情况下处理数据。

```bash
bzip2 -cd access.log.bz2 | grep "error" | head -5
```

输出：

```
Jan 15 10:31:02 host kernel: error: disk timeout
Jan 15 10:32:18 host app: error: connection reset
```

压缩日志被解开后送给 grep 筛选，再由 head 取前五条，实际匹配到两条，全程没有落地解压文件。
