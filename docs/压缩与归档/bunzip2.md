# bunzip2

## 功能

把 bzip2 压缩的文件还原成压缩前的原始数据

## 基本用法

```bash
bunzip2 [选项] [文件...]
```

bunzip2 专门用来解开以 bz2 为后缀的压缩文件。它默认在原地工作：给出一个 example.txt.bz2，解压后就得到 example.txt，而那个 bz2 文件会被删除。这和 bzip2 -d 的行为完全等价，换句话说，写 bunzip2 example.txt.bz2 和写 bzip2 -d example.txt.bz2 得到的效果一模一样，只是前者把"解压"这个意图直接写在命令名里，读起来更清楚。

解压时原文件名会自动恢复，因为 bzip2 的格式本身记录了这些信息。若还原出的文件与现有文件同名，bunzip2 默认拒绝覆盖并跳过，加上 -f 才强制覆盖。如果你希望在解压之后仍然保留压缩文件本身，用 -k 即可，这样原压缩件和还原出的文件会同时存在，适合需要反复取用备份的场合。

bunzip2 也能把结果写到标准输出，-c 让解压数据不落地成文件而是打印出来，配合管道可以直接交给后面的程序继续处理，或者用重定向保存成另一个名字。它同样支持从标准输入读取，方法是省略文件名，所以 `cat example.txt.bz2 | bunzip2` 这种写法是可行的，常用来解压别人通过管道传来的压缩数据。一次给出多个文件名时，bunzip2 会逐个解压，彼此独立。

-v 会在解压时报告处理过程，包括压缩比、每字节位数和节省比例等统计信息，便于确认进度。-t 用来检查压缩文件的完整性而不改动文件，它只做校验不输出数据。-s 可以限制解压时的内存占用，适合内存受限的环境。还有一些细节值得注意：bzip2 文件靠 bz2 后缀被识别，不要随意改名，否则 bunzip2 可能无法正确处理；用 -q 可以抑制非关键的错误信息，让脚本运行得更安静。

## 常用选项

- `-c`：把解压结果写到标准输出，原来的 bz2 文件保持不变。这是接入管道的核心选项，例如 `bunzip2 -c example.txt.bz2 | grep Linux`，解压数据直接流向后面的命令而不生成中间文件。

- `-k`：解压时保留输入的压缩文件，默认情况下 bz2 文件会被删除。加上它后原压缩件和还原出的文件同时存在，适合需要留底的备份场景。

- `-f`：强制覆盖已经存在的输出文件。不加它时若目标文件已存在，bunzip2 会拒绝覆盖并跳过，加上后就直接覆盖写入。

- `-v`：输出详细的处理信息，显示压缩比、每字节位数、节省比例以及输入输出字节数。例如 `example.txt.bz2: 1.145:1, 6.986 bits/byte, 12.72% saved`，多加一个 -v 还能得到更细致的内容。

- `-t`：测试压缩文件的完整性，`bunzip2 -tv example.txt.bz2` 会显示 `example.txt.bz2: ok` 表示校验通过，文件损坏时报错并返回非零状态。它只检查不改动文件。

- `-s`：使用较少的内存，把内存占用限制在大约 2500k 以内。适合内存受限的环境下解压，解压结果不受影响。

- `-q`：抑制非关键的错误信息，让命令在脚本里运行得更安静。

- `-d`：强制进入解压模式。bunzip2 默认就是解压，所以通常无需显式给出，但在一些特殊调用方式下写上它可以明确表达意图。

## 常用用法示例

**解压单个文件**

最基本的用法，把 bz2 文件还原成原文件，压缩件随之删除。

```bash
bunzip2 example.txt.bz2
cat example.txt
```

输出：

```
Hello World
This is a test file for compression.
Linux command documentation examples.
```

解压后 example.txt.bz2 消失，得到 example.txt，cat 显示了还原出来的内容。

**解压时保留压缩文件**

加上 -k 后压缩件不会被删除，原文件和压缩副本同时留在目录里。

```bash
bunzip2 -k example.txt.bz2
ls -l example.txt*
```

输出：

```
-rw-r--r-- 1 root root 456 Jan 15 10:30 example.txt
-rw-r--r-- 1 root root 398 Jan 15 10:30 example.txt.bz2
```

两行分别对应解压出的原文件和仍然保留的压缩文件。

**把解压结果写到标准输出**

-c 让内容打印出来而不生成文件，配合重定向可以换个名字保存。

```bash
bunzip2 -c example.txt.bz2 > restored.txt
cat restored.txt
```

输出：

```
Hello World
This is a test file for compression.
Linux command documentation examples.
```

内容被解压到 restored.txt，原来的 example.txt.bz2 一点没动。

**作为管道的一环直接解压查看**

把 bunzip2 的输出接给其他命令，可以在不生成中间文件的情况下筛选内容。

```bash
bunzip2 -c example.txt.bz2 | grep Linux
```

输出：

```
Linux command documentation examples.
```

压缩数据被解开后立即送给 grep，只打印含有 Linux 的那一行。

**从标准输入解压**

不指定文件名时 bunzip2 从标准输入读取，适合处理管道传来的压缩数据。

```bash
cat example.txt.bz2 | bunzip2
```

输出：

```
Hello World
This is a test file for compression.
Linux command documentation examples.
```

cat 把压缩文件的字节流送进管道，bunzip2 解开后把原文打印到屏幕。

**校验压缩文件的完整性**

-t 只做检查不改动文件，常用来确认备份有没有损坏。

```bash
bunzip2 -tv example.txt.bz2
```

输出：

```
  example.txt.bz2: ok
```

带上 -v 后显示 ok 表示文件完好；若损坏则会打印相应的错误信息并返回非零状态。

**解压多个文件**

一次给出多个文件名，bunzip2 会逐个解压，彼此独立。

```bash
bunzip2 -k a.txt.bz2 b.txt.bz2 c.txt.bz2
ls -l a.txt b.txt c.txt
```

输出：

```
-rw-r--r-- 1 root root 456 Jan 15 10:30 a.txt
-rw-r--r-- 1 root root 890 Jan 15 10:30 b.txt
-rw-r--r-- 1 root root 120 Jan 15 10:30 c.txt
```

三个 bz2 文件分别还原成对应的普通文件，因为用了 -k，压缩件也都还在。

**显示解压的详细过程**

-v 会在解压时打印统计信息，便于观察处理进度。

```bash
bunzip2 -k -v example.txt.bz2
```

输出：

```
  example.txt.bz2:  1.145:1, 6.986 bits/byte, 12.72% saved, 398 in, 456 out.
```

这行报告依次给出压缩比、平均每字节位数、节省比例，以及解压前后的字节数。

**通过管道解压并统计内容**

把 bunzip2 的输出交给其他命令，可以在不落地文件的情况下统计数据。

```bash
bunzip2 -c access.log.bz2 | grep -c "GET"
```

输出：

```
128
```

压缩日志被解开后交给 grep 统计，得到含有 GET 的行数为 128，全程没有生成解压文件。

**强制覆盖已存在的同名文件**

若解压出的文件已经存在，bunzip2 默认拒绝覆盖，加上 -f 才能顺利写入。

```bash
ls -l example.txt
bunzip2 -f -k example.txt.bz2
ls -l example.txt
```

输出：

```
-rw-r--r-- 1 root root   0 Jan 15 10:40 example.txt
-rw-r--r-- 1 root root 456 Jan 15 10:40 example.txt
```

第一条 ls 显示已存在一个 0 字节的同名文件，不加 -f 时 bunzip2 会跳过它，加上后解压结果直接覆盖，文件变成 456 字节。
