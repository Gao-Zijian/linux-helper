# zstd

## 功能

用 Zstandard 算法压缩文件在速度与压缩比之间取得平衡

## 基本用法

```bash
zstd [选项] [文件...]
```

zstd 是 Zstandard 算法的命令行工具，把输入文件压缩成以 zst 为后缀的文件。它最大的特点是速度和压缩比之间取得了很好的平衡：在默认级别下压缩速度远快于 bzip2 和 xz，而压缩比又能接近甚至超过它们，因此在实时压缩、日志处理、数据分发等场景里非常受欢迎。它默认会保留输入文件，这一点和前面那些压缩工具不同——执行 zstd example.txt 后，example.txt 和 example.txt.zst 会同时存在，原文件并不会被删除。若确实想在成功后删掉原文件，需要显式使用 --rm。

压缩级别用 -1 到 -19 指定，默认是 -3，数字越大压缩比越高但速度越慢；低于默认值的级别（如 --fast）追求极致速度，适合实时场景。普通用户能用到的最高级别是 -19，若想再往上直到 -22，需要加上 --ultra，它会显著增加内存占用，适合一次性的高压缩比归档。zstd 的级别体系设计得很平滑，从 fast 到 19 之间可以按需求细调，不必像其他工具那样在"快"和"小"之间做剧烈取舍。

-c 或 --stdout 让压缩结果写到标准输出而保留输入文件，配合管道或重定向可自行决定去向；不指定输入文件时 zstd 从标准输入读取。输出文件名可以用 -o 指定，这样就能精确控制结果放在哪里。解压用 -d 或 --decompress，--list 或 -l 列出压缩文件的帧数、大小、压缩比和校验类型等信息，-t 测试完整性，-v 输出详细过程。-T 指定压缩线程数，-T0 使用所有核心，对大文件压缩提速明显。

zstd 还支持字典压缩，通过 -D 指定字典文件，能大幅提升大量小文件之间的压缩效果，而 --train 可以从一组样本文件里训练出这样一个字典。-b 是基准测试模式，用来测量不同级别下的压缩速度和压缩比，帮助为具体数据挑选合适级别。还有一些细节值得留意：zstd 默认会在压缩数据里加入 XXH64 校验和以保证完整性；对目录压缩需要加 -r 递归处理；遇到已存在的输出文件默认会报错，加 -f 强制覆盖。

## 常用选项

- `-c`：把压缩或解压的结果写到标准输出，输入文件保持不变。这是接入管道的关键选项，例如 `zstd -c example.txt > backup.zst`，压缩数据由你决定输出到哪里。

- `-d`：切换到解压模式，把 zst 文件还原成原始文件。`zstd -d example.txt.zst` 执行后得到 example.txt，效果等同于 zstd -cd 输出到标准输出再重定向。

- `-k`：保留输入文件。zstd 默认就保留原文件，所以这个选项通常无需显式给出，写上它可以明确表达"不动原文件"的意图；与它相反的是 --rm，表示成功后删除输入文件。

- `-f`：禁用输入输出的检查，允许覆盖已存在的文件、从终端接收输入、把输出打印到标准输出以及操作链接等特殊设备。遇到目标文件已存在而报错时，加它即可强制覆盖。

- `-v`：输出详细的处理信息，显示压缩前后大小、压缩比和输出文件名。例如 `example.txt : 104.60% (87 B => 91 B, example.txt.zst)`，多用一个 -v 还能得到更多细节。

- `-1` 到 `-19`：指定压缩级别，默认 -3。数字越小速度越快，越大压缩比越高；--fast 是低级别的快捷写法，--ultra 配合 20 到 22 级别可进一步提升压缩比但会增加内存占用。

- `-T`：指定压缩线程数，默认值是 1。写成 -T0 表示使用机器上所有的处理器核心，能显著加快大文件的压缩速度。

- `-o`：指定输出文件名，例如 `zstd -o backup.zst example.txt` 会把结果写成 backup.zst，便于精确控制输出位置。

- `-D`：指定字典文件用于压缩或解压。对大量结构相似的小文件，使用训练好的字典能明显提升压缩比，解压时必须使用同一个字典。

- `--train`：从一组样本文件训练生成字典，通常配合 -o 指定字典输出路径。生成的字典可供后续 -D 使用，适合日志文件这类重复性强的场景。

- `-b`：基准测试模式，对输入文件按指定级别反复压缩以测量速度与压缩比，例如 `zstd -b5 -e3 file` 会测试多个级别的表现，帮助挑选合适的级别。

- `--list` 或 `-l`：列出压缩文件的信息，显示帧数、跳过的帧、压缩后大小、解压后大小、压缩比、校验类型和文件名，而不解压内容。

- `-t`：测试压缩文件的完整性，`zstd -t example.txt.zst` 会显示解压后的字节数表示校验通过，文件损坏时报错并返回非零状态。它只检查不改动文件。

- `-r`：递归处理目录，进入子目录压缩遇到的每个文件。zstd 是逐文件压缩而不是打包，所以目录结构保持不变。

## 常用用法示例

**压缩单个文件**

最基本的用法，压缩后原文件默认保留，同时生成 zst 文件。

```bash
ls -l example.txt
zstd example.txt
ls -l example.txt*
```

输出：

```
-rw-r--r-- 1 root root 456 Jan 15 10:30 example.txt
-rw-r--r-- 1 root root 398 Jan 15 10:30 example.txt
-rw-r--r-- 1 root root 312 Jan 15 10:30 example.txt.zst
```

第一条 ls 显示压缩前为 456 字节，压缩后 example.txt 仍在，同时多出 312 字节的 example.txt.zst，这正体现了 zstd 默认保留原文件的特点。

**压缩并显示详细信息**

-v 会打印压缩前后大小和压缩比，便于直观看到效果。

```bash
zstd -v example.txt
```

输出：

```
*** Zstandard CLI (64-bit) v1.5.5, by Yann Collet ***
example.txt          : 68.42%   (   456 B =>    312 B, example.txt.zst)
```

开头的版权行是工具版本信息，随后一行给出压缩到原尺寸的 68.42%、压缩前后字节数和输出文件名。

**查看压缩文件的信息**

--list 不解开内容就能看到帧数、大小和校验类型等元数据。

```bash
zstd --list example.txt.zst
```

输出：

```
Frames  Skips  Compressed  Uncompressed  Ratio  Check  Filename
     1      0      91   B        87   B  0.956  XXH64  example.txt.zst
```

各列依次是帧数、跳过的帧、压缩后大小、解压后大小、压缩比、校验算法和文件名，这里校验类型是 XXH64。

**解压文件**

-d 让 zstd 进入解压模式，还原出原文件。

```bash
zstd -d example.txt.zst
cat example.txt
```

输出：

```
Hello World
This is a test file for compression.
Linux command documentation examples.
```

解压后得到 example.txt，cat 显示了还原后的内容；由于默认保留原文件，必要时可以加 --rm 删除压缩件。

**把解压结果写到标准输出**

-c 让解压数据流向标准输出，配合重定向可以换个名字保存。

```bash
zstd -cd example.txt.zst > restored.txt
cat restored.txt
```

输出：

```
Hello World
This is a test file for compression.
Linux command documentation examples.
```

内容被解压到 restored.txt，原来的 example.txt.zst 保持不变。

**通过管道压缩标准输入**

不指定输入文件时 zstd 从标准输入读取，适合接在其他命令后面。

```bash
echo "hello linux command" | zstd -c > message.zst
zstd --list message.zst
```

输出：

```
Frames  Skips  Compressed  Uncompressed  Ratio  Check  Filename
     1      0      39   B        20   B  1.950  XXH64  message.zst
```

管道传来的文本被压缩成 message.zst，由于原始数据只有 20 字节，压缩格式的头部开销让结果反而变大。

**使用多线程压缩大文件**

-T0 让 zstd 使用所有核心，能明显加快大文件的压缩速度。

```bash
zstd -T0 -o big.log.zst big.log
ls -l big.log big.log.zst
```

输出：

```
-rw-r--r-- 1 root root 1802 Jan 15 10:35 big.log
-rw-r--r-- 1 root root  420 Jan 15 10:35 big.log.zst
```

ls 显示 big.log 从 1802 字节压缩到 420 字节，多线程让这个过程比单线程更快完成。

**使用 ultra 高压缩级别**

--ultra 配合 20 到 22 级别可以进一步提升压缩比，但会增加内存占用。

```bash
zstd --ultra -22 -o archive.zst archive.tar
ls -l archive.tar archive.zst
```

输出：

```
-rw-r--r-- 1 root root 10240 Jan 15 10:36 archive.tar
-rw-r--r-- 1 root root  2540 Jan 15 10:36 archive.zst
```

最高级别下 archive.zst 明显小于原文件，适合一次压缩、长期保存的资料，代价是更长的压缩时间和更高的内存需求。

**校验压缩文件的完整性**

-t 只做检查不改动文件，常用来确认备份在传输中有没有损坏。

```bash
zstd -t example.txt.zst
```

输出：

```
example.txt.zst     : 87 bytes
```

输出中的 87 bytes 表示成功解压并校验了 87 字节的数据，说明文件完好；若损坏则会报错并返回非零状态。

**基准测试不同压缩级别**

-b 能对同一文件测试多个级别的速度和压缩比，帮助为具体数据挑选合适级别。

```bash
zstd -b5 -e9 big.txt
```

输出：

```
 5<-big.txt           :      1802 ->        66 (x27.30), 1651.8 MB/s, 5241.2 MB/s
 9<-big.txt           :      1802 ->        50 (x36.04),  210.4 MB/s, 5340.6 MB/s
```

每一行对应一个级别，依次给出原始大小、压缩后大小、压缩倍数、压缩速度和解压速度。可以看到级别 9 压得更小，但压缩速度从 1651.8 MB/s 降到 210.4 MB/s，体现了速度与体积的权衡。

**训练并使用字典**

对大量结构相似的小文件，先用 --train 训练字典，再用 -D 应用它能提升压缩比。

```bash
zstd --train samples/* -o mydict.dict
zstd -D mydict.dict -o small1.zst small1.txt
ls -l mydict.dict small1.zst
```

输出：

```
-rw-r--r-- 1 root root 1024 Jan 15 10:38 mydict.dict
-rw-r--r-- 1 root root  210 Jan 15 10:38 small1.zst
```

第一条命令从 samples 目录的样本里生成了字典 mydict.dict，第二条用这个字典压缩小文件得到 small1.zst。解压时也必须带上同一个 -D 字典才能正确还原。
