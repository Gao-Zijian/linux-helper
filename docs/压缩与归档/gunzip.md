# gunzip

## 功能

把 gzip 压缩的文件还原成压缩前的原始数据

## 基本用法

```bash
gunzip [选项] [文件...]
```

gunzip 专门负责解开以 gz 为后缀的压缩文件，把里面的数据还原成原来的样子。它默认在原地工作：给出一个 example.txt.gz，解压后就得到 example.txt，而那个 gz 文件会被删除。这和 gzip -d 的行为完全等价，换句话说，写 gunzip example.txt.gz 和写 gzip -d example.txt.gz 得到的結果一模一样，只是前者把解压这个意图直接写在了命令名里，读起来更直观。

解压时原文件名和时间戳通常会自动恢复，因为这些信息本来就保存在压缩文件的头部。还原出来的文件如果出现同名冲突，gunzip 默认拒绝覆盖，会提示 not overwritten 并跳过，加上 -f 才强制覆盖。若你希望在解压之后仍然保留压缩文件本身，用 -k 即可，这样原压缩件和还原出的文件会同时存在。

 gunzip 同样支持把结果写到标准输出，-c 让解压数据不落地成文件而是打印出来，配合管道可以直接把内容交给后面的程序继续处理，或者用重定向保存成另一个名字。它也能从标准输入读取，方法是省略文件名或写成减号，所以 `cat example.txt.gz | gunzip` 这种写法是可行的，常用于解压别人通过管道传来的数据。

在批量处理方面，gunzip 可以一次接收多个文件逐个解压，给目录加 -r 则会递归进入子目录处理里面所有的 gz 文件。想知道一个压缩包的情况而不真正解开它，可以用 -l 列出压缩后大小、解压后大小和压缩率；想检查它有没有在传输中损坏，用 -t 做完整性测试，它只校验不改动文件。-v 会在解压时打印每个文件的处理过程，包括还原出的文件名和节省的比例。

还有一些细节值得注意。如果压缩文件使用了非标准的后缀，需要用 -S 指定相同的后缀 gunzip 才能识别。通过 -c 或标准输入输出时文件名信息可能会丢失，这时 -N 可以强制从压缩文件头部恢复原始名称和时间戳，而 -n 则相反，表示不恢复这些信息，让输出更具确定性。

## 常用选项

- `-c`：把解压结果写到标准输出，原来的 gz 文件保持不变。这是把 gunzip 接入管道的核心选项，例如 `gunzip -c example.txt.gz | grep hello`，解压数据直接流向后面的命令而不生成中间文件。

- `-k`：解压时保留输入的压缩文件，默认情况下 gz 文件会被删除。加上它之后，解压出的原文件和压缩件会同时存在，适合需要反复使用压缩备份的场合。

- `-f`：强制覆盖已经存在的输出文件，也允许处理符号链接。不加它时若目标文件已存在，gunzip 会提示 not overwritten 并跳过，加上后就直接覆盖。

- `-r`：递归处理目录，进入目录及其子目录，把遇到的每个 gz 文件都解压。注意它是逐个文件解开而不是合并，解压后目录结构保持不变。

- `-v`：输出详细的处理过程，打印每个压缩文件的名称、压缩率和还原出的文件名。例如 `example.txt.gz: 77.6% -- created example.txt`，便于确认批量解压的进度。

- `-l`：列出压缩文件的信息而不解压它，输出 compressed、uncompressed、ratio 和 uncompressed_name 四列，分别给出压缩后字节数、压缩前字节数、压缩率与原始文件名。

- `-t`：测试压缩文件的完整性，检查内部校验和是否正确。`gunzip -t example.txt.gz` 成功时不打印任何内容并返回 0，文件损坏时报错并返回非零状态，常用于备份校验。

- `-n`：不恢复压缩文件中保存的原始文件名和时间戳，解压出的文件使用压缩文件去掉后缀后的名字。这样结果更确定，便于在不同环境得到一致的输出。

- `-N`：强制恢复压缩文件头部保存的原始文件名和时间戳，即使数据是通过标准输入或管道进来的。在文件名信息默认会丢失的场景下，这个选项能把它找回来。

- `-S`：指定自定义的后缀来替代默认的 gz，例如压缩时用了 .zipold 后缀，解压就要写 `gunzip -S .zipold example.txt.zipold` 才能正确识别。

- `-q`：抑制警告信息，让命令在脚本里安静运行，需要完全静默时可写两次即 -qq。

## 常用用法示例

**解压单个文件**

最基本的用法，把 gz 文件还原成原文件，压缩件随之删除。

```bash
gunzip example.txt.gz
cat example.txt
```

输出：

```
Hello World
This is a test file for compression.
Linux command documentation examples.
```

解压后 example.txt.gz 消失，得到 example.txt，cat 显示了还原出来的内容。

**解压时保留压缩文件**

加上 -k 后压缩件不会被删除，原文件和压缩副本同时留在目录里。

```bash
gunzip -k example.txt.gz
ls -l example.txt*
```

输出：

```
-rw-r--r-- 1 root root 456 Jan 15 10:30 example.txt
-rw-r--r-- 1 root root 102 Jan 15 10:30 example.txt.gz
```

两行分别对应解压出的原文件和仍然保留的压缩文件。

**把解压结果写到标准输出**

-c 让内容打印出来而不生成文件，配合重定向可以换个名字保存。

```bash
gunzip -c example.txt.gz > restored.txt
cat restored.txt
```

输出：

```
Hello World
This is a test file for compression.
Linux command documentation examples.
```

gzip 文件原样解压到 restored.txt，原来的 example.txt.gz 一点没动。

**作为管道的一环直接解压查看**

把 gunzip 的输出接给其他命令，可以在不生成中间文件的情况下筛选内容。

```bash
gunzip -c example.txt.gz | grep Linux
```

输出：

```
Linux command documentation examples.
```

压缩数据被解开后立即送给 grep，只打印含有 Linux 的那一行。

**从标准输入解压**

不指定文件名时 gunzip 从标准输入读取，适合处理管道传来的压缩数据。

```bash
cat example.txt.gz | gunzip
```

输出：

```
Hello World
This is a test file for compression.
Linux command documentation examples.
```

cat 把压缩文件的字节流送进管道，gunzip 解开后把原文打印到屏幕。

**查看压缩文件的信息**

-l 只读取文件头，不解开内容就能看到压缩前后大小和压缩率。

```bash
gunzip -l example.txt.gz
```

输出：

```
         compressed        uncompressed  ratio uncompressed_name
                 102                  456  77.6% example.txt
```

四列依次是压缩后字节数、解压后字节数、节省比例和原始文件名。

**测试压缩文件的完整性**

-t 只做校验不改动文件，常用来确认备份在传输中有没有损坏。

```bash
gunzip -t example.txt.gz
echo "退出状态：$?"
```

输出：

```
退出状态：0
```

gunzip -t 成功时没有输出，退出状态 0 说明校验通过，文件完好。

**解压多个文件**

一次给出多个文件名，gunzip 会逐个解压，彼此独立。

```bash
gunzip -k a.txt.gz b.txt.gz c.txt.gz
ls -l a.txt b.txt c.txt
```

输出：

```
-rw-r--r-- 1 root root 456 Jan 15 10:30 a.txt
-rw-r--r-- 1 root root 890 Jan 15 10:30 b.txt
-rw-r--r-- 1 root root 120 Jan 15 10:30 c.txt
```

三个 gz 文件分别还原成对应的普通文件，因为用了 -k，压缩件也都还在。

**递归解压目录中的文件**

-r 会进入目录及其子目录，把里面每个 gz 文件都解开。

```bash
gunzip -r logs/
find logs/ -type f
```

输出：

```
logs/access.log
logs/error.log
logs/old/archive.log
```

子目录 old 里的压缩文件也被处理了，目录结构保持不变。

**显示解压的详细过程**

-v 会在解压时打印每个文件的处理信息，便于观察批量任务的进度。

```bash
gunzip -k -v example.txt.gz
```

输出：

```
example.txt.gz:	 77.6% -- created example.txt
```

这行报告说明 example.txt.gz 含有 77.6% 的压缩率，并成功还原出 example.txt。
