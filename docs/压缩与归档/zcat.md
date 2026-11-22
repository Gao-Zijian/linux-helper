# zcat

## 功能

把 gzip 压缩文件的内容解压后输出到标准输出

## 基本用法

```bash
zcat [选项] [文件...]
```

zcat 解开 gz 文件并把内容直接送到标准输出，也就是打印到屏幕上，而不会在磁盘上生成任何解压后的文件，原始的压缩包也原封不动地留在原处。它的本质就是把 gzip -cd 这两件事合在了一个命令名里：等价于让 gzip 进入解压模式、再把结果写到标准输出。因此 zcat 最适合"只想看一眼内容、并不打算真的把文件解压出来"的场合。

最常见的用法是直接跟上压缩文件名，zcat example.txt.gz 会把里面的文本一字不差地显示出来，就好像你对一个普通文件执行 cat 那样，这也是它名字的由来。它同样可以一次接收多个文件，按给出的顺序依次把内容打印出来，彼此首尾相接。如果不写文件名，或者把文件名写成减号，zcat 就从标准输入读取压缩数据，于是它能很自然地接在管道后面。

真正发挥威力的是它和管道的组合。因为 zcat 的输出是纯数据流，你可以把它交给 grep 过滤关键行、交给 head 只看开头几行、交给 less 分页浏览，或者交给其他压缩工具重新压缩。例如 `zcat access.log.gz | grep error` 能在不解压整个日志的前提下找出所有错误行，处理几个 GB 的大日志时这一点尤其省力。它还可以和重定向配合，用 `zcat example.txt.gz > example.txt` 在需要时手动生成一个解压文件，效果与 gunzip -c 相同。

需要说明的是，zcat 面向的是字节流，所以既可以用来查看文本，也可以用来传递二进制数据，只是把二进制内容直接打到终端会显示成乱码。若压缩文件使用了非默认的后缀，需要用 -S 告诉它后缀是什么；若想了解压缩包本身的信息而不是内容，可以用 -l 列出大小与压缩率；-t 则用来校验完整性而不输出数据。-v 会在处理时附带一些过程信息，-f 允许即使输入来自终端也照样读取压缩数据。

## 常用选项

- `-f`：强制读取压缩数据，即使输入来自终端而不是普通文件或管道。在交互场景下，当数据来自终端时 zcat 默认会拒绝读取，加上它后照常处理，也允许处理一些边缘情况。

- `-l`：列出压缩文件的信息而不输出其内容，显示 compressed、uncompressed、ratio 和 uncompressed_name 四列，分别给出压缩后字节数、压缩前字节数、压缩率和原始文件名。

- `-q`：抑制警告信息，让命令在脚本中安静地运行。它只影响提示信息，不影响解压出来的数据本身。

- `-r`：递归处理目录，进入目录及其子目录，把遇到的每个 gz 文件的内容都输出到标准输出。多个文件的内容会依次打印，彼此之间没有额外分隔。

- `-S`：指定自定义的后缀来替代默认的 gz。例如文件是以 .zipold 结尾的压缩件，就要写 `zcat -S .zipold example.txt.zipold` 才能正确识别并解压。

- `-t`：测试压缩文件的完整性，检查内部校验和是否正确。使用这个选项时 zcat 不输出文件数据，`zcat -t example.txt.gz` 成功时没有输出并返回 0，文件损坏时报错并返回非零状态。

- `-v`：输出详细的过程信息，例如压缩率与生成的文件名等。借助它可以在处理多个文件时了解 zcat 正在做什么。

## 常用用法示例

**查看压缩文件的文本内容**

最直接的用法，像 cat 读普通文件那样把 gz 文件的内容显示出来。

```bash
zcat example.txt.gz
```

输出：

```
Hello World
This is a test file for compression.
Linux command documentation examples.
```

内容被原样打印到屏幕，example.txt.gz 文件本身没有任何变化。

**确认原压缩包仍然存在**

zcat 不会删除输入文件，这一点可以用 ls 对比确认。

```bash
ls -l example.txt.gz
zcat example.txt.gz > /dev/null
ls -l example.txt.gz
```

输出：

```
-rw-r--r-- 1 root root 102 Jan 15 10:30 example.txt.gz
-rw-r--r-- 1 root root 102 Jan 15 10:30 example.txt.gz
```

两次 ls 的结果完全一样，说明查看操作没有改动压缩文件。

**通过管道过滤压缩日志**

这是 zcat 最常见的实战场景，不解压就直接搜索大日志里的关键字。

```bash
zcat access.log.gz | grep "404"
```

输出：

```
192.168.1.10 - - [15/Jan/2024:10:32:01 +0800] "GET /old.html HTTP/1.1" 404 209
192.168.1.23 - - [15/Jan/2024:10:35:47 +0800] "GET /missing.png HTTP/1.1" 404 153
```

压缩日志被解开后交给 grep，只打印了包含 404 的两条记录。

**只看压缩文件的前几行**

配合 head 可以在不解压整个文件的情况下快速预览开头内容。

```bash
zcat big.txt.gz | head -3
```

输出：

```
The quick brown fox jumps over the lazy dog.
The quick brown fox jumps over the lazy dog.
The quick brown fox jumps over the lazy dog.
```

head 在拿到前三行后就结束管道，zcat 不必把整个文件都处理完，对大文件来说很高效。

**统计压缩文件的行数**

把内容交给 wc 可以在解压的同时统计行数，无需落地中间文件。

```bash
zcat example.txt.gz | wc -l
```

输出：

```
3
```

说明解压后的内容共有三行，wc 只接收到数据流，磁盘上没有生成任何文件。

**从标准输入读取压缩数据**

省略文件名时 zcat 从标准输入读取，适合接在生成压缩数据的命令后面。

```bash
cat example.txt.gz | zcat | head -1
```

输出：

```
Hello World
```

cat 把压缩字节流送进管道，zcat 解开后由 head 取第一行。

**解压并保存成新文件**

用重定向接收 zcat 的输出，就能在保留压缩件的同时得到解压文件。

```bash
zcat example.txt.gz > example.txt
cat example.txt
```

输出：

```
Hello World
This is a test file for compression.
Linux command documentation examples.
```

这种方式与 gunzip -c 效果相同，压缩文件仍在，同时多了一个解压出来的 example.txt。

**列出压缩文件的信息**

-l 不输出内容，只报告压缩包的大小和压缩率等元数据。

```bash
zcat -l example.txt.gz
```

输出：

```
         compressed        uncompressed  ratio uncompressed_name
                 102                  456  77.6% example.txt
```

四列分别给出压缩后大小、解压后大小、节省比例和原始文件名。

**校验压缩文件的完整性**

-t 只做校验不输出数据，常用来确认文件在传输中有没有损坏。

```bash
zcat -t example.txt.gz
echo "退出状态：$?"
```

输出：

```
退出状态：0
```

zcat -t 成功时没有输出，退出状态 0 表示校验通过，压缩包完好无损。

**重新压缩数据流**

zcat 的输出可以再次交给别的压缩工具，实现格式转换而不用生成临时文件。

```bash
zcat example.txt.gz | gzip -9 > example-small.gz
gzip -l example-small.gz
```

输出：

```
         compressed        uncompressed  ratio uncompressed_name
                  99                  456  78.3% stdin
```

数据先被 zcat 解开，再用 gzip 以更高级别重新压缩，uncompressed_name 显示为 stdin 表明数据来自管道。
