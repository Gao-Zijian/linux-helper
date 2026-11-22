# gzip

## 功能

压缩文件以减小其占用的磁盘空间

## 基本用法

```bash
gzip [选项] [文件...]
```

gzip 读取你给出的文件，用压缩算法重新编码其中的数据，把结果写成一个以 gz 为后缀的新文件。它默认在原地完成这件事：原文件会被同名的压缩文件取代，压缩结束后原来的普通文件就不存在了。例如对 example.txt 执行 gzip example.txt，得到的就是 example.txt.gz，而 example.txt 本身被删除。这一点和不少人的直觉不同，第一次使用时常常会因为原文件"消失"而紧张，实际上数据已经完整地装进了那个带 gz 后缀的文件里，随时可以用 -d 还原。

如果你希望压缩之后仍然保留原文件，可以加上 -k 选项，这样命令行上会同时存在原文件和压缩文件。想把压缩结果送到别处而不是生成文件，用 -c 让结果写到标准输出，再配合管道或重定向自行决定去向，这种方式同样不会动原文件。gzip 也可以不指定文件名，此时它从标准输入读取数据、把压缩结果写到标准输出，所以 `cat example.txt | gzip > example.txt.gz` 这种写法是完全可行的。

压缩效果可以用 -v 在压缩过程中直接看到，它会打印每个文件的压缩率和生成的文件名；也可以用 -l 查看已经生成的压缩文件，输出中包含压缩后大小、压缩前大小、压缩率和原始文件名。压缩比率取决于文件内容，文本、日志这类重复度高的内容往往能压掉一大半，而本身已经压缩过的图片和视频几乎压不动，甚至可能略微变大，这时 gzip 会保留原样而不再生成一个更大的文件。

压缩级别用 -1 到 -9 指定，-1 最快但压缩率最低，-9 最慢但压缩率最高，默认是 -6。级别越高消耗的 CPU 时间越多，处理几 kilobyte 的小文件时差别微乎其微，但面对成百上千兆的大文件或成批任务时，这个权衡就值得认真考虑。日常使用保持默认通常就足够，只有在追求极限体积或极限速度时才需要显式调整。

解压时用 -d 选项，或者干脆使用 gunzip，两者效果完全一样，都是把 gz 文件还原成原文件并删除压缩文件。要确认一个压缩文件是否完整无损，可以用 -t 做完整性测试，它只做检查而不改动文件。还有几个细节值得留意：gzip 默认把原文件名和时间戳一起存进压缩文件，解压时一并还原，用 -n 可以不保存，用 -N 则强制保存；遇到已经存在的同名压缩文件，gzip 默认拒绝覆盖并报出 not overwritten，加上 -f 才会强制覆盖；对目录使用时要加 -r 递归处理，否则 gzip 不会进入目录内部。

## 常用选项

- `-c`：把压缩或解压的结果写到标准输出，原文件保持不变。这是把 gzip 接入管道的关键选项，例如 `gzip -c example.txt > backup.gz` 或 `cat example.txt | gzip -c > backup.gz`，压缩数据不会落地成默认的 gz 文件，而是由你决定送到哪里。

- `-d`：切换到解压模式，把 gz 文件还原成原始文件。执行 `gzip -d example.txt.gz` 后得到 example.txt，同时压缩文件被删除。这个选项让 gzip 与 gunzip 的行为完全一致。

- `-k`：压缩或解压时保留输入文件，默认情况下原文件会被删除，加上它之后原文件和结果文件会同时存在。备份场景里很常用，因为既能得到压缩副本又不丢失原始资料。

- `-f`：强制覆盖已经存在的输出文件，也允许压缩符号链接。不加它时若目标文件已存在，gzip 会提示 not overwritten 并跳过，加上后就直接覆盖。

- `-r`：递归处理目录，把目录及其子目录中遇到的每个文件分别压缩或解压。注意它是逐个文件处理而不是打成一个包，所以压缩后目录结构不变，只是每个普通文件都变成了对应的 gz 文件。

- `-v`：输出详细过程，显示每个文件的名称、压缩率和生成的文件名。压缩时类似 `example.txt: 77.6% -- created example.txt.gz`，解压时显示还原过程。多用一个 -v（即 -vv）可以显示更多细节。

- `-1` 到 `-9`：指定压缩级别，-1 对应 --fast 压缩最快，-9 对应 --best 压缩率最高，默认级别是 -6。级别越高 CPU 开销越大，低级别适合追求速度，高级别适合追求体积，需要结合文件大小和机器性能权衡。

- `-l`：列出压缩文件的信息而不解压它，输出 compressed、uncompressed、ratio 和 uncompressed_name 四列，分别给出压缩后字节数、压缩前字节数、压缩率和原始文件名。加上 -v 还会显示压缩方法、校验码和时间戳。

- `-t`：测试压缩文件的完整性，检查其内部校验和是否正确。`gzip -t example.txt.gz` 什么也不打印就表示文件完好，若有损坏会报错并返回非零状态，常用于备份后的健康检查。

- `-n`：不把原始文件名和时间戳保存进压缩文件，解压时也就不会恢复它们。这样生成的文件内容更确定，便于比较或构建可复现的产物。

- `-N`：与 -n 相反，强制把原始文件名和时间戳保存进压缩文件，解压时按这些信息还原文件名和时间。在通过管道或标准输入输出时，这个选项尤其有用，因为此时文件名信息默认会丢失。

- `-S`：指定自定义的后缀来替代默认的 gz，例如 `gzip -S .zipold example.txt` 会生成 example.txt.zipold。解压时也要用相同的 -S 才能正确识别。

- `-q`：抑制警告信息，让命令在非交互脚本里安静地运行。需要更彻底的静默可以写两次，即 -qq。

## 常用用法示例

**压缩单个文件并观察原文件被替换**

这是 gzip 最典型的用法，压缩后原文件消失，只留下 gz 文件。用 ls -l 对比前后可以清楚看到这一变化。

```bash
ls -l example.txt
gzip example.txt
ls -l example.txt*
```

输出：

```
-rw-r--r-- 1 root root 456 Jan 15 10:30 example.txt
-rw-r--r-- 1 root root 102 Jan 15 10:30 example.txt.gz
```

第一条 ls 显示压缩前 example.txt 为 456 字节，压缩后原文件不见了，只剩 example.txt.gz，大小降到 102 字节。

**压缩时保留原文件**

加上 -k 后原文件和压缩文件会同时保留，适合需要留底的场景。

```bash
gzip -k example.txt
ls -l example.txt*
```

输出：

```
-rw-r--r-- 1 root root 456 Jan 15 10:30 example.txt
-rw-r--r-- 1 root root 102 Jan 15 10:30 example.txt.gz
```

与上一例不同，这里 example.txt 仍然存在，同时又多出了压缩副本。

**压缩并显示压缩率**

用 -v 可以在压缩的同时看到处理过程，报告写在标准错误上。

```bash
gzip -v -k example.txt
```

输出：

```
example.txt:	 77.6% -- created example.txt.gz
```

这行信息说明原文件被压缩掉了 77.6% 的体积，并生成了 example.txt.gz。

**查看压缩文件的信息**

-l 只读取文件头信息，不需要真正解压，就能知道压缩前后的大小和压缩率。

```bash
gzip -l example.txt.gz
```

输出：

```
         compressed        uncompressed  ratio uncompressed_name
                 102                  456  77.6% example.txt
```

四列依次表示压缩后字节数、解压后字节数、节省的空间比例和原始文件名。这里 456 字节压成了 102 字节，节省 77.6%。

**查看带详细信息的列表**

给 -l 再加一个 -v，可以看到压缩方法、校验码和时间戳等更完整的信息。

```bash
gzip -lv example.txt.gz
```

输出：

```
method  crc     date  time           compressed        uncompressed  ratio uncompressed_name
defla 50658fb7 Jan 15 10:30                 102                  456  77.6% example.txt
```

method 列的 defla 表示使用的是 deflate 方法，crc 列是循环冗余校验值，后面依次是时间戳、两种大小和压缩率。

**解压文件**

-d 让 gzip 进入解压模式，还原出原文件并删除压缩文件。

```bash
gzip -d example.txt.gz
cat example.txt
```

输出：

```
Hello World
This is a test file for compression.
Linux command documentation examples.
```

解压后得到 example.txt，压缩文件随之消失，cat 显示了还原后的内容。

**把解压结果写到标准输出**

-c 让解压数据流向标准输出而不是生成文件，配合重定向可以指定一个新名字。

```bash
gzip -cd example.txt.gz > restored.txt
cat restored.txt
```

输出：

```
Hello World
This is a test file for compression.
Linux command documentation examples.
```

example.txt.gz 被原样解压到 restored.txt，原来的 gz 文件保持不变，这是在不破坏压缩件的前提下取回内容的常用办法。

**测试压缩文件是否完好**

-t 只校验不解压，适合在传输或备份之后快速检查文件有没有损坏。

```bash
gzip -t example.txt.gz
echo "退出状态：$?"
```

输出：

```
退出状态：0
```

gzip -t 成功时本身不输出任何内容，退出状态为 0 表示校验通过。若文件损坏则会打印错误信息并返回非零状态。

**一次压缩多个文件**

gzip 可以一次接收多个文件名，逐个压缩，彼此互不影响。

```bash
gzip -k a.txt b.txt c.txt
ls -l a.txt.gz b.txt.gz c.txt.gz
```

输出：

```
-rw-r--r-- 1 root root 102 Jan 15 10:30 a.txt.gz
-rw-r--r-- 1 root root 318 Jan 15 10:31 b.txt.gz
-rw-r--r-- 1 root root  87 Jan 15 10:31 c.txt.gz
```

每个文件都被单独压缩成自己的 gz 文件，而不是合并成一个，这一点和打包工具的行为不同。

**使用最高压缩级别**

-9 让 gzip 花更多时间换取更小的体积，适合一次压缩、长期保存的资料。

```bash
gzip -k -9 big.log
ls -l big.log big.log.gz
```

输出：

```
-rw-r--r-- 1 root root 1802 Jan 15 10:32 big.log
-rw-r--r-- 1 root root  180 Jan 15 10:32 big.log.gz
```

压缩级别提高后 big.log.gz 明显小于原文件，代价是压缩过程会占用更多 CPU 时间。

**通过管道压缩标准输入**

不指定文件名时 gzip 从标准输入读取数据，很适合接在其他命令后面使用。

```bash
echo "hello linux command" | gzip > message.gz
gzip -l message.gz
```

输出：

```
         compressed        uncompressed  ratio uncompressed_name
                  43                   20 -21.4% stdin
```

因为原始内容只有 20 字节， gzip 的头部开销反而让结果变大，所以这里的压缩率出现了负数，uncompressed_name 显示为 stdin 表示数据来自标准输入。

**递归压缩目录中的文件**

-r 会进入目录逐层处理，把遇到的每个普通文件都压缩成 gz 文件。

```bash
gzip -r logs/
find logs/ -type f
```

输出：

```
logs/access.log.gz
logs/error.log.gz
logs/old/archive.log.gz
```

可以看到子目录 old 里的文件也被处理了，目录结构保持不变，只是每个文件都带上了 gz 后缀。
