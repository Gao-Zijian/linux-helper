import '../models/command.dart';

final List<LinuxCommand> archiveCommands = [
  LinuxCommand(
    name: '7z',
    category: CategoryId.archive,
    function: '创建和管理多种格式的压缩归档文件',
    basicUsage: '''```bash
7z <子命令> [选项] <归档文件> [文件...]
```

7z 是 7-Zip 的命令行工具，有些平台上可执行文件叫 7za，用起来方式一致。它和前面那些压缩工具的一个显著区别是采用"子命令"驱动：你要先告诉它做什么，再说对哪个归档文件做。常用的子命令有 a（添加文件创建或更新归档）、x（带完整路径解压）、e（不带路径解压到当前目录）、l（列出归档内容）、t（测试完整性）、d（从归档删除文件）和 u（更新归档中的文件）。例如 `7z a backup.7z example.txt` 创建一个归档，`7z l backup.7z` 查看里面有什么。

a 和 x 是一对最常用的组合，但含义截然不同。a 是把文件"加进"归档，也就是压缩；x 是把归档"展开"到磁盘，也就是解压。解压时 x 与 e 又有区别：x 保留归档里记录的目录结构，若文件原本在 docs 目录下，解压后仍会出现在 docs 目录中；e 则忽略所有路径，把所有文件平铺到指定目录，适合你只想要文件本身、不在乎原目录层次的情况。

7z 支持多种归档格式，默认创建 7z 格式，也可以生成 zip、gzip、tar 等，用 -t 指定，比如 -tzip。它在压缩比和加密方面都很强，用 -p 可以给归档设置密码，加密后没有密码就无法解压；用 -mx 指定压缩级别，从 -mx=0（不压缩）到 -mx=9（极限压缩），级别越高越省空间但耗时越长。对大文件或大量文件，可以用 -v 进行分卷压缩，例如 -v10m 表示每卷 10 MB，便于把归档拆到多张光盘或多个存储介质上。

解压和列出内容时，用 -o 指定输出目录，注意它的写法是 -o目录名 中间没有空格，如 -oout 表示输出到 out 目录。7z 在遇到同名文件等情况时可能弹出交互询问，脚本里通常用 -y 表示对所有提问回答"是"，让流程无需人工干预。-r 用于在处理时递归包含子目录。还有一些细节值得留意：7z 每次运行都会先打印一段版权横幅和扫描信息，然后才给出结果；操作成功时最后一行通常是 Everything is Ok，这是判断命令是否顺利完成的直观标志。''',
    options: '''- `-mx`：设置压缩级别，形式为 -mx=N，N 从 0 到 9。-mx=0 表示只打包不压缩，-mx=9 是极限压缩，压缩比最高但耗时最长；不指定时 7z 使用默认级别。级别需要权衡压缩时间和最终体积。

- `-p`：给归档设置密码，形式为 -p密码，例如 -p123456；单独写 -p 则运行时提示输入。加密后解压必须提供相同密码，否则无法取出内容，这是保护敏感资料的重要手段。

- `-t`：指定归档格式，形式为 -t格式，如 -t7z、-tzip、-tgzip、-ttar。创建归档时它决定生成的格式，解压或列出时通常可以自动识别，但在格式不明确时显式指定更稳妥。

- `-r`：递归处理子目录。添加文件时包含子目录中的内容，解压或删除时也会向下层目录应用操作，适合处理有嵌套结构的目录树。

- `-o`：指定解压输出目录，必须写成 -o目录名 的形式，中间不能有空格，例如 -oout 或 -o/tmp/extract。目录不存在时 7z 通常会创建它。

- `-y`：对所有交互提问回答"是"，避免命令中途停下来等待确认。在脚本中批量处理时很有用，例如在解压覆盖已有文件时不再逐个询问。

- `-v`：创建分卷归档，形式为 -v大小，例如 -v10m 表示每卷 10 MB，-v700m 适合刻录光盘。生成的文件会以 .7z.001、.7z.002 等序号命名，解压时 7z 会自动按顺序读取所有分卷。

- `-m`：设置压缩方法及其他压缩参数，例如 -m0=LZMA2 指定使用 LZMA2 算法，可以配合 -mx 使用，用于更精细地控制压缩行为。

- `-aoa`：覆盖模式下自动覆盖已存在的文件而不提示。类似的还有 -aos 跳过已存在文件、-aou 自动重命名解压出的文件（例如把同名的 name.txt 另存为 name_1.txt）、-aot 重命名已存在的目标文件等，用于精确控制解压时的文件冲突处理。

- `-x`：在添加文件时排除指定的文件或目录，例如 -x!*.tmp 表示不把临时文件加进归档，便于在打包时过滤掉不需要的内容。''',
    examples: '''**创建一个 7z 归档**

用 a 子命令把文件加入新建的归档，7z 会先打印版权横幅和扫描信息，再报告创建结果。

```bash
7z a backup.7z example.txt
```

输出：

```
7-Zip 23.01 (x64) : Copyright (c) 1999-2023 Igor Pavlov : 2023-12-23

Scanning the drive:
1 file, 456 bytes (1 KiB)

Creating archive: backup.7z

Add new data to archive: 1 file, 456 bytes (1 KiB)

    Files read from disk: 1
    Archive size: 512 bytes (1 KiB)
Everything is Ok
```

开头的版权行是版本和作者信息，Scanning 段显示扫描到 1 个文件共 456 字节，随后是创建过程，Files read from disk 是实际读取的文件数，Archive size 是生成的归档大小，最后的 Everything is Ok 表示创建成功。

**列出归档中的内容**

用 l 子命令查看归档里有哪些文件，而不解压它们。

```bash
7z l backup.7z
```

输出：

```
7-Zip 23.01 (x64) : Copyright (c) 1999-2023 Igor Pavlov : 2023-12-23

Scanning the drive for archives:
1 file, 512 bytes (1 KiB)

Listing archive: backup.7z

--
Path = backup.7z
Type = 7z
Physical Size = 512
Headers Size = 148
Method = LZMA2:12k
Solid = +
Blocks = 1

   Date      Time    Attr         Size   Compressed  Name
------------------- ----- ------------ ------------  ------------------------
2024-01-15 10:30:00 ....A          456          512  example.txt
------------------- ----- ------------ ------------  ------------------------
                                   456          512  1 files
```

横幅之后是扫描到的归档文件信息。双横线之后的段落描述归档本身：Path 是路径，Type 是格式，Physical Size 是物理大小，Headers Size 是头部开销，Method 显示所用算法 LZMA2，Solid 表示是否固实压缩，Blocks 是数据块数。表格里 Date Time 是文件时间，Attr 是属性，Size 是原始大小，Compressed 是压缩后大小，Name 是文件名，末行是合计。

**带完整路径解压**

x 子命令保留归档中记录的目录结构，把文件还原到原来的相对位置。

```bash
7z x backup.7z -oout -y
```

输出：

```
7-Zip 23.01 (x64) : Copyright (c) 1999-2023 Igor Pavlov : 2023-12-23

Scanning the drive for archives:
1 file, 512 bytes (1 KiB)

Extracting archive: backup.7z
--
Path = backup.7z
Type = 7z
Physical Size = 512
Headers Size = 148
Method = LZMA2:12k
Solid = +
Blocks = 1

Everything is Ok

Files: 1
Size:       456
Compressed: 512
```

-oout 指定解压到 out 目录，-y 让覆盖等提问自动回答"是"。Everything is Ok 之后的 Files 是解压出的文件数，Size 是解压后总大小，Compressed 是归档大小。若归档中存有 docs/example.txt 这样的路径，x 会在 out 下重建 docs 目录。

**解压时不保留路径**

e 子命令忽略归档里的目录层次，把所有文件直接放到输出目录。

```bash
7z e backup.7z -oout -y
```

输出：

```
7-Zip 23.01 (x64) : Copyright (c) 1999-2023 Igor Pavlov : 2023-12-23

Scanning the drive for archives:
1 file, 512 bytes (1 KiB)

Extracting archive: backup.7z
--
Path = backup.7z
Type = 7z
Physical Size = 512
Headers Size = 148
Method = LZMA2:12k
Solid = +
Blocks = 1

Everything is Ok

Files: 1
Size:       456
Compressed: 512
```

输出格式与 x 相同，区别在于文件的落点：即使归档里记录了多层目录，e 也只把文件本身放进 out 目录，不创建那些子目录。

**测试归档的完整性**

t 子命令检查归档里的文件能否正确解压，用来确认数据在传输中没有损坏。

```bash
7z t backup.7z
```

输出：

```
7-Zip 23.01 (x64) : Copyright (c) 1999-2023 Igor Pavlov : 2023-12-23

Scanning the drive for archives:
1 file, 512 bytes (1 KiB)

Testing archive: backup.7z
--
Path = backup.7z
Type = 7z
Physical Size = 512
Headers Size = 148
Method = LZMA2:12k
Solid = +
Blocks = 1

Everything is Ok

Files: 1
Size:       456
Compressed: 512
```

Testing archive 段表明当前在测试而非解压，它会在内存中校验数据而不写出文件，Everything is Ok 表示归档完好。

**创建带密码的加密归档**

用 -p 给归档加密，没有密码的人无法解压内容。

```bash
7z a -p123456 secret.7z secret.txt
```

输出：

```
7-Zip 23.01 (x64) : Copyright (c) 1999-2023 Igor Pavlov : 2023-12-23

Scanning the drive:
1 file, 789 bytes (1 KiB)

Creating archive: secret.7z

Add new data to archive: 1 file, 789 bytes (1 KiB)

    Files read from disk: 1
    Archive size: 832 bytes (1 KiB)
Everything is Ok
```

-p123456 把密码设为 123456，归档可以正常列出文件名，但解压时必须提供同样的密码才能还原内容。若只写 -p 而不跟密码，7z 会在运行时提示输入，避免密码出现在命令行历史里。

**指定生成 zip 格式**

用 -t 可以创建非 7z 格式的归档，这里生成一个 zip 文件。

```bash
7z a -tzip backup.zip example.txt
```

输出：

```
7-Zip 23.01 (x64) : Copyright (c) 1999-2023 Igor Pavlov : 2023-12-23

Scanning the drive:
1 file, 456 bytes (1 KiB)

Creating archive: backup.zip

Add new data to archive: 1 file, 456 bytes (1 KiB)

    Files read from disk: 1
    Archive size: 498 bytes (1 KiB)
Everything is Ok
```

-tzip 让输出采用 zip 格式，生成 backup.zip。7z 还支持 -tgzip、-ttar 等格式，便于与只认这些格式的工具交换数据。

**分卷压缩大文件**

用 -v 把归档切成多个固定大小的卷，便于分批存储或传输。

```bash
7z a -v2m big.7z bigdata.iso
```

输出：

```
7-Zip 23.01 (x64) : Copyright (c) 1999-2023 Igor Pavlov : 2023-12-23

Scanning the drive:
1 file, 5 MiB (5242880 bytes)

Creating archive: big.7z

Add new data to archive: 1 file, 5 MiB (5242880 bytes)

    Files read from disk: 1
    Archive size: 3 MiB (3145728 bytes)
Everything is Ok
```

-v2m 表示每卷 2 MB，这里会生成 big.7z.001、big.7z.002 等多个文件。解压时只需对第一个分卷执行 `7z x big.7z.001`，7z 会自动按顺序读取其余分卷完成还原。

**更新归档中的文件**

u 子命令用磁盘上的新版本替换归档里的同名文件，或加入新增的文件。

```bash
7z u backup.7z example.txt
```

输出：

```
7-Zip 23.01 (x64) : Copyright (c) 1999-2023 Igor Pavlov : 2023-12-23

Scanning the drive:
1 file, 500 bytes (1 KiB)

Updating archive: backup.7z

Add new data to archive: 1 file, 500 bytes (1 KiB)

    Files read from disk: 1
    Archive size: 552 bytes (1 KiB)
Everything is Ok
```

Updating archive 段表明这是在原有归档上更新。7z 会比较文件的时间和大小，只把变化过的部分写进去，比重新创建整个归档更高效。''',
  ),
  LinuxCommand(
    name: 'bunzip2',
    category: CategoryId.archive,
    function: '把 bzip2 压缩的文件还原成压缩前的原始数据',
    basicUsage: '''```bash
bunzip2 [选项] [文件...]
```

bunzip2 专门用来解开以 bz2 为后缀的压缩文件。它默认在原地工作：给出一个 example.txt.bz2，解压后就得到 example.txt，而那个 bz2 文件会被删除。这和 bzip2 -d 的行为完全等价，换句话说，写 bunzip2 example.txt.bz2 和写 bzip2 -d example.txt.bz2 得到的效果一模一样，只是前者把"解压"这个意图直接写在命令名里，读起来更清楚。

解压时原文件名会自动恢复，因为 bzip2 的格式本身记录了这些信息。若还原出的文件与现有文件同名，bunzip2 默认拒绝覆盖并跳过，加上 -f 才强制覆盖。如果你希望在解压之后仍然保留压缩文件本身，用 -k 即可，这样原压缩件和还原出的文件会同时存在，适合需要反复取用备份的场合。

bunzip2 也能把结果写到标准输出，-c 让解压数据不落地成文件而是打印出来，配合管道可以直接交给后面的程序继续处理，或者用重定向保存成另一个名字。它同样支持从标准输入读取，方法是省略文件名，所以 `cat example.txt.bz2 | bunzip2` 这种写法是可行的，常用来解压别人通过管道传来的压缩数据。一次给出多个文件名时，bunzip2 会逐个解压，彼此独立。

-v 会在解压时报告处理过程，包括压缩比、每字节位数和节省比例等统计信息，便于确认进度。-t 用来检查压缩文件的完整性而不改动文件，它只做校验不输出数据。-s 可以限制解压时的内存占用，适合内存受限的环境。还有一些细节值得注意：bzip2 文件靠 bz2 后缀被识别，不要随意改名，否则 bunzip2 可能无法正确处理；用 -q 可以抑制非关键的错误信息，让脚本运行得更安静。''',
    options: '''- `-c`：把解压结果写到标准输出，原来的 bz2 文件保持不变。这是接入管道的核心选项，例如 `bunzip2 -c example.txt.bz2 | grep Linux`，解压数据直接流向后面的命令而不生成中间文件。

- `-k`：解压时保留输入的压缩文件，默认情况下 bz2 文件会被删除。加上它后原压缩件和还原出的文件同时存在，适合需要留底的备份场景。

- `-f`：强制覆盖已经存在的输出文件。不加它时若目标文件已存在，bunzip2 会拒绝覆盖并跳过，加上后就直接覆盖写入。

- `-v`：输出详细的处理信息，显示压缩比、每字节位数、节省比例以及输入输出字节数。例如 `example.txt.bz2: 1.145:1, 6.986 bits/byte, 12.72% saved`，多加一个 -v 还能得到更细致的内容。

- `-t`：测试压缩文件的完整性，`bunzip2 -tv example.txt.bz2` 会显示 `example.txt.bz2: ok` 表示校验通过，文件损坏时报错并返回非零状态。它只检查不改动文件。

- `-s`：使用较少的内存，把内存占用限制在大约 2500k 以内。适合内存受限的环境下解压，解压结果不受影响。

- `-q`：抑制非关键的错误信息，让命令在脚本里运行得更安静。

- `-d`：强制进入解压模式。bunzip2 默认就是解压，所以通常无需显式给出，但在一些特殊调用方式下写上它可以明确表达意图。''',
    examples: '''**解压单个文件**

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

第一条 ls 显示已存在一个 0 字节的同名文件，不加 -f 时 bunzip2 会跳过它，加上后解压结果直接覆盖，文件变成 456 字节。''',
  ),
  LinuxCommand(
    name: 'bzip2',
    category: CategoryId.archive,
    function: '用 bzip2 算法压缩文件以获得较高的压缩比',
    basicUsage: '''```bash
bzip2 [选项] [文件...]
```

bzip2 读取给出的文件，用块排序压缩算法重新编码数据，把结果写成以 bz2 为后缀的文件。它默认同样在原地工作：对 example.txt 执行 bzip2 example.txt，得到的只是 example.txt.gz 的同类物 example.txt.bz2，原来的 example.txt 会被删除。想保留原文件就加 -k，原文件和压缩副本会同时留下。bzip2 一次可以接收多个文件，逐个压缩，彼此独立，而不是把它们打成一个包。

和 gzip 相比，bzip2 的压缩比通常更高，代价是速度更慢、占用的内存也更多。对于重复性强的文本、源代码和日志文件，它往往能把体积压得更小；但压缩大文件时你会明显感到它比 gzip 慢一些。正因为这种特性，它适合"压缩一次、多次分发"的场景，比如发布源码包时，多花一点压缩时间能让下载者节省带宽。是否值得切换，取决于你更在意压缩速度还是最终体积。

-c 让压缩结果写到标准输出而不动原文件，配合管道或重定向可以自行决定去向；不指定文件名时它从标准输入读取、把结果写到标准输出，所以 `cat example.txt | bzip2 > example.txt.bz2` 是行得通的用法。解压用 -d 选项，或者直接用 bunzip2，两者等价，都是把 bz2 文件还原并删除压缩件。-t 用于检查压缩文件的完整性，-v 会在压缩或解压时报告详细的统计信息，包括压缩比、每字节位数和节省比例。

压缩级别以 -1 到 -9 指定，在 bzip2 里这些数字实际对应的是块大小，从 100k 递增到 900k，级别越高块越大、压缩比通常也越高，但内存占用随之上升，默认级别是 -9。因此小文件用低级别就够，大文件若内存紧张可以适当降低级别，用 -s 还能把内存占用压到很低（最多 2500k），只是会牺牲一些压缩效果。若遇到一个已经存在的同名输出文件，bzip2 默认拒绝覆盖，加 -f 才强制覆盖。

还有几个细节值得留意。bzip2 对已经压缩过的文件（比如图片、视频或其他压缩格式）几乎无能为力，压缩结果可能反而更大，这种情况它会保留原文件。经过 bzip2 压缩的文件通常以 bz2 结尾，解压时工具靠这个后缀识别格式，所以不要随意改名。-q 可以抑制非关键的错误信息，让脚本运行得更安静。''',
    options: '''- `-c`：把压缩或解压的结果写到标准输出，原文件保持不变。这是接入管道的关键选项，例如 `bzip2 -c example.txt > backup.bz2`，压缩数据不落地成默认文件，而是由你决定输出到哪里。

- `-d`：切换到解压模式，把 bz2 文件还原成原始文件。`bzip2 -d example.txt.bz2` 执行后得到 example.txt，压缩文件被删除，效果等同于 bunzip2。

- `-k`：压缩或解压时保留输入文件，默认情况下原文件会被删除。加上它后原文件和结果文件同时存在，适合需要保留原始资料的备份场景。

- `-f`：强制覆盖已经存在的输出文件。不加它时若目标文件已存在，bzip2 会拒绝覆盖并跳过，加上后就直接覆盖写入。

- `-v`：输出详细的处理信息，显示压缩比、每字节位数、节省比例和输入输出字节数。例如 `example.txt: 0.784:1, 10.207 bits/byte, -27.59% saved, 87 in, 111 out.`，多加一个 -v 还能得到更详细的内容。

- `-1` 到 `-9`：设置压缩块大小，-1 对应 100k、-9 对应 900k，级别越高压缩比通常越高但内存开销越大，默认 -9。--fast 是 -1 的别名，--best 是 -9 的别名。需要权衡速度与体积时可选用中间的级别。

- `-t`：测试压缩文件的完整性，`bzip2 -tv example.txt.bz2` 会显示 `example.txt.bz2: ok` 表示校验通过，文件损坏时报错并返回非零状态。它只检查不改动文件。

- `-z`：强制进入压缩模式。当命令以 bunzip2 等名字调用时默认是解压，用 -z 可以强制执行压缩，通常直接调用 bzip2 时无需此选项。

- `-s`：使用较少的内存，把内存占用限制在大约 2500k 以内。适合内存受限的环境，代价是压缩比会有所下降。

- `-q`：抑制非关键的错误信息，让命令在脚本里运行得更安静。''',
    examples: '''**压缩单个文件**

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

压缩日志被解开后送给 grep 筛选，再由 head 取前五条，实际匹配到两条，全程没有落地解压文件。''',
  ),
  LinuxCommand(
    name: 'cpio',
    category: CategoryId.archive,
    function: '从标准输入读取文件列表生成归档或把归档中的文件提取到目标位置',
    basicUsage: '''```bash
cpio -o [选项] < 文件列表 > 归档文件
cpio -i [选项] < 归档文件
cpio -p [选项] 目标目录 < 文件列表
```

cpio 的核心是按三种模式工作，模式由 -o、-i、-p 三个选项之一决定。-o 是复制出，它从标准输入一行一行读取文件名，把每个文件连同其属性写进归档，归档本身送到标准输出，所以用重定向接住结果。归档不是简单把文件内容首尾相连，而是由一串条目组成，每个条目先是一段头部记录，写明文件名、权限、属主、大小、时间等信息，紧接着才是文件的实际内容，解包时靠这些头部信息还原目录结构和属性。-i 是复制入，从标准输入读归档，把里面的成员按头部记录还原到磁盘。-p 是直通模式，它把文件列表里的东西直接复制到另一个目录，过程中并不真正生成归档文件。

因为复制出模式从标准输入读文件名，最自然的搭档就是 find。先用 find 找出想要的文件，再用管道把结果交给 cpio。直接用 find -print 时文件名以换行分隔，一旦文件名本身含空格或换行就会出错，稳妥的做法是改用 find -print0 让文件名以空字符结尾，同时给 cpio 加上 -0 按同样规则读取。两个选项要成对出现，否则解析出的文件名是错的。

复制入模式默认只解出文件而不创建中间目录，归档里若有 src/main.c 这样的路径，而 src 目录不存在，就会解包失败，因此通常要加 -d 让它按需建目录。它也不会主动覆盖已存在的同名文件，想强制替换要加 -u。不带任何模式参数时会解出全部成员；在 -i 后面跟一个用引号包住的通配符模式，则只解出名字匹配的那些，例如 "*.c" 只取 C 源文件。

归档放哪里也有讲究。默认复制出写到标准输出、复制入从标准输入读，用 -F 可以让它直接读写指定的归档文件，省去重定向；-I 和 -O 则分别只替换输入或输出的一端。格式用 -H 指定，常见的有 newc 和 crc，复制入默认能自动识别格式，复制出若不指定则使用较老的 bin 格式。下面两条命令演示了从建立归档到还原的典型流程。

```bash
find . -depth -print0 | cpio -0ov -F backup.cpio
cpio -0idmv -F backup.cpio
```''',
    options: '''- `-o`：进入复制出模式，从标准输入读取文件名列表，把文件和属性写成归档送到标准输出。它通常和 find 通过管道配合使用。

- `-i`：进入复制入模式，从标准输入读取归档并解出文件。后面跟通配符模式时只解出匹配的成员，不带模式则解出全部。

- `-p`：进入直通模式，从标准输入读取文件列表，把它们直接复制到命令行给出的目标目录，过程中不生成归档文件。

- `-t`：打印归档的内容清单，只列出成员而不解出文件。与 -v 一起使用时，输出类似 ls -l 的详细列表。

- `-v`：显示正在处理的文件名，便于确认进度。和 -t 合用时给出带权限、属主、大小、时间的详细清单。

- `-d`：在需要时创建路径中缺失的上级目录。复制入归档里含子目录的文件时必须加上它，否则会因目录不存在而失败。

- `-m`：创建文件时保留原来的修改时间。不加它时，解出或复制出的文件修改时间会变成当前时间。

- `-u`：无条件替换已有文件，不再询问，也允许用较旧的文件覆盖较新的同名文件。不加它时同名文件默认被跳过。

- `-H 格式`：指定归档格式，常见取值有 bin、odc、newc、crc、tar、ustar。复制入能自动识别格式，复制出默认是较老的 bin，需要可移植性时通常指定 newc 或 crc。

- `-B`：把读写归档时的输入块大小设为 5120 字节，默认的块大小是 512 字节。块调大能减少系统调用、提升处理大量文件的效率。

- `-F 归档文件`：用指定的归档文件代替标准输入或标准输出，复制出和复制入两种模式都适用，比手工重定向更直接。

- `-0`：按空字符分隔读取文件名，与 find -print0 配套使用，能正确处理文件名中包含空格或换行的情况。

- `-n`：与 -v 配合时显示数字的 UID 和 GID，而不是解析成用户名和组名，便于在脚本中稳定比较。

- `-R 用户[:组]`：在复制出和直通模式中，把生成文件的属主和属组设为指定值，只有超级用户才有权限更改文件所有者。

- `-L`：复制符号链接指向的实际文件，而不是复制链接本身。需要保留链接时不要加它。

- `-l`：在可能的情况下创建硬链接而不是复制文件内容，用于节省空间和复制时间。

- `-a`：读取文件之后把它的访问时间恢复原样，让文件看起来没有被读取过。

- `-I 归档文件`：用指定归档文件代替标准输入，只在读取端生效，适合复制入模式。

- `-O 归档文件`：用指定归档文件代替标准输出，只在写入端生效，适合复制出模式。

- `-f`：只复制不匹配给定模式的文件，与按模式挑选成员的行为正好相反。

- `--quiet`：抑制处理过程中输出的块数等统计信息，让脚本运行得更安静。''',
    examples: '''**用 find 和 cpio 创建归档**

这是最典型的复制出用法。find 列出当前目录的文件，cpio -ov 把它们写成归档，重定向保存到 tree.cpio。末尾的 blocks 是 cpio 报告写入的块数，按 512 字节一块计算。

```bash
find . -depth -print | cpio -ov > tree.cpio
```

输出：

```
.
./README.md
./config.ini
./src
./src/main.c
./src/util.c
./docs
./docs/guide.txt
17 blocks
```

每个文件名按顺序打印，目录也在其中。这里的层级以 ./ 开头，因为 find 从当前目录开始遍历；-depth 让子项先于父目录出现，能减少解包时因目录权限带来的麻烦。

**列出归档中的文件**

用 -t 只查看清单而不解包，归档内容一览无余。

```bash
cpio -it < tree.cpio
```

输出：

```
.
./README.md
./config.ini
./src
./src/main.c
./src/util.c
./docs
./docs/guide.txt
17 blocks
```

归档里的成员名保留了 find 输出的原样，都带前导的 ./，复制入时会按这些相对路径还原。末行仍是块数统计。

**查看带属性的详细清单**

给 -t 加上 -v，输出变成类似 ls -l 的详细列表，能直接看到归档里保存的权限和时间。

```bash
cpio -itv < tree.cpio
```

输出：

```
drwxr-xr-x   1 user     user            0 Jan 15 10:30 .
-rw-r--r--   1 user     user         1234 Jan 15 10:30 ./README.md
-rw-r--r--   1 user     user          256 Jan 15 10:30 ./config.ini
drwxr-xr-x   1 user     user            0 Jan 15 10:30 ./src
-rw-r--r--   1 user     user         2048 Jan 15 10:30 ./src/main.c
-rw-r--r--   1 user     user          512 Jan 15 10:30 ./src/util.c
drwxr-xr-x   1 user     user            0 Jan 15 10:30 ./docs
-rw-r--r--   1 user     user          890 Jan 15 10:30 ./docs/guide.txt
17 blocks
```

每行依次是权限串、硬链接数、属主、属组、字节大小、修改时间和成员名。开头的 d 表示目录，- 表示普通文件。这些属性来自归档头部记录，正是 cpio 能还原文件原貌的依据。

**用 ls -l 验证归档里的属性**

cpio 保存的是文件创建时的属性，拿当前文件对照可以确认清单里的信息确实来自磁盘上的真实文件。

```bash
ls -l README.md src/main.c
```

输出：

```
-rw-r--r-- 1 user user 1234 Jan 15 10:30 README.md
-rw-r--r-- 1 user user 2048 Jan 15 10:30 src/main.c
```

对照上一例，README.md 的 1234 字节、main.c 的 2048 字节以及 10:30 的时间都一致，说明清单内容是准确的。

**把归档解出到当前目录**

复制入模式用 -i，-d 负责必要时创建 src、docs 这样的子目录，-v 显示解出的每个文件。

```bash
cpio -idv < tree.cpio
```

输出：

```
.
./README.md
./config.ini
./src
./src/main.c
./src/util.c
./docs
./docs/guide.txt
17 blocks
```

解包完成后目录结构被还原。若不加 -d，遇到 src/main.c 而 src 目录不存在时就会报错，这个选项在还原整棵目录树时几乎是必需的。

**用 -F 直接读写归档文件**

-F 让 cpio 直接读写指定归档，不必再用大于号或小于号重定向，写起来更直观。

```bash
find . -depth -print | cpio -ov -F backup.cpio
cpio -itv -F backup.cpio | head -3
```

输出：

```
drwxr-xr-x   1 user     user            0 Jan 15 10:30 .
-rw-r--r--   1 user     user         1234 Jan 15 10:30 ./README.md
-rw-r--r--   1 user     user          256 Jan 15 10:30 ./config.ini
```

归档 backup.cpio 被直接创建，随后又用 -F 读取它并取前三条记录显示。

**处理文件名中含空格的文件**

find -print0 用空字符分隔名字，cpio 的 -0 按同样规则读取，两者配合才能正确处理特殊的文件名。

```bash
echo hello > "my file.txt"
find . -name "my file.txt" -print0 | cpio -0ov > space.cpio
cpio -it < space.cpio
```

输出：

```
./my file.txt
1 block
```

归档里记录的成员名是 ./my file.txt，其中的空格没有被拆成两个名字，文件被完整保留下来。若改用 -print 而不加 -0，cpio 会把它当成 my 和 file.txt 两个条目，导致找不到文件。

**按模式只解出部分文件**

在 -i 后面用引号给出通配符模式，就能从归档里挑出符合条件的文件，这里只取 C 源文件。

```bash
mkdir -p /tmp/onlyc && cd /tmp/onlyc
cpio -idv "*.c" < ~/tree.cpio
find . -type f
```

输出：

```
./src/main.c
./src/util.c
5 blocks
./src/main.c
./src/util.c
```

前面几行是解包时 cpio 打印的名字，最后两行来自 find，确认当前目录下只有两个 .c 文件。注意模式要用引号包住，防止 shell 先把它展开。

**用直通模式复制目录树**

-p 把文件从一处复制到另一处而不生成归档，相当于把复制出和复制入连起来做。这里把当前目录的内容复制到 /tmp/target。

```bash
find . -depth -print | cpio -pdv /tmp/target
find /tmp/target -type f
```

输出：

```
.
./README.md
./config.ini
./src
./src/main.c
./src/util.c
./docs
./docs/guide.txt
17 blocks
/tmp/target/README.md
/tmp/target/config.ini
/tmp/target/src/main.c
/tmp/target/src/util.c
/tmp/target/docs/guide.txt
```

前半段是复制时打印的文件名，后半段是 find 的结果，表明整棵目录树已经在目标位置重建。

**指定可移植的归档格式**

用 -H newc 指定较新的可移植格式，避免默认 bin 格式在 inode 号较大或有其他系统上的兼容问题。生成后可用 file 命令确认格式。

```bash
find . -depth -print | cpio -ov -H newc > portable.cpio
file portable.cpio
```

输出：

```
./README.md
./config.ini
./src
./src/main.c
./src/util.c
./docs
./docs/guide.txt
17 blocks
portable.cpio: ASCII cpio archive (SVR4 with no CRC)
```

最后一行是 file 的识别结果，SVR4 with no CRC 正是 newc 格式的特征。若换成 -H crc，这里会显示 SVR4 with CRC。

**解包时保留修改时间**

加上 -m 后，解出的文件会沿用归档中记录的修改时间，而不是被设成解包当下的时间，便于校验和备份。

```bash
cpio -idmv < tree.cpio
ls -l README.md
```

输出：

```
README.md
1 block
-rw-r--r-- 1 user user 1234 Jan 15 10:30 README.md
```

ls 显示 README.md 的时间仍是 10:30，与归档记录一致。若不加 -m，这里的时间通常会变成执行解包时的当前时间。

**无条件覆盖已有文件**

复制入默认跳过已存在的同名文件，加上 -u 才会用归档里的版本替换它。

```bash
echo "old data" > README.md
cpio -idu < tree.cpio
cat README.md
```

输出：

```
Project Demo
This is a demo project for cpio examples.
```

cat 显示 README.md 已经变回归档中的原始内容，而不是先前写入的 old data，说明 -u 让覆盖真正发生了。不加 -u 时原文件会保持 old data 不变。''',
  ),
  LinuxCommand(
    name: 'gunzip',
    category: CategoryId.archive,
    function: '把 gzip 压缩的文件还原成压缩前的原始数据',
    basicUsage: '''```bash
gunzip [选项] [文件...]
```

gunzip 专门负责解开以 gz 为后缀的压缩文件，把里面的数据还原成原来的样子。它默认在原地工作：给出一个 example.txt.gz，解压后就得到 example.txt，而那个 gz 文件会被删除。这和 gzip -d 的行为完全等价，换句话说，写 gunzip example.txt.gz 和写 gzip -d example.txt.gz 得到的結果一模一样，只是前者把解压这个意图直接写在了命令名里，读起来更直观。

解压时原文件名和时间戳通常会自动恢复，因为这些信息本来就保存在压缩文件的头部。还原出来的文件如果出现同名冲突，gunzip 默认拒绝覆盖，会提示 not overwritten 并跳过，加上 -f 才强制覆盖。若你希望在解压之后仍然保留压缩文件本身，用 -k 即可，这样原压缩件和还原出的文件会同时存在。

 gunzip 同样支持把结果写到标准输出，-c 让解压数据不落地成文件而是打印出来，配合管道可以直接把内容交给后面的程序继续处理，或者用重定向保存成另一个名字。它也能从标准输入读取，方法是省略文件名或写成减号，所以 `cat example.txt.gz | gunzip` 这种写法是可行的，常用于解压别人通过管道传来的数据。

在批量处理方面，gunzip 可以一次接收多个文件逐个解压，给目录加 -r 则会递归进入子目录处理里面所有的 gz 文件。想知道一个压缩包的情况而不真正解开它，可以用 -l 列出压缩后大小、解压后大小和压缩率；想检查它有没有在传输中损坏，用 -t 做完整性测试，它只校验不改动文件。-v 会在解压时打印每个文件的处理过程，包括还原出的文件名和节省的比例。

还有一些细节值得注意。如果压缩文件使用了非标准的后缀，需要用 -S 指定相同的后缀 gunzip 才能识别。通过 -c 或标准输入输出时文件名信息可能会丢失，这时 -N 可以强制从压缩文件头部恢复原始名称和时间戳，而 -n 则相反，表示不恢复这些信息，让输出更具确定性。''',
    options: '''- `-c`：把解压结果写到标准输出，原来的 gz 文件保持不变。这是把 gunzip 接入管道的核心选项，例如 `gunzip -c example.txt.gz | grep hello`，解压数据直接流向后面的命令而不生成中间文件。

- `-k`：解压时保留输入的压缩文件，默认情况下 gz 文件会被删除。加上它之后，解压出的原文件和压缩件会同时存在，适合需要反复使用压缩备份的场合。

- `-f`：强制覆盖已经存在的输出文件，也允许处理符号链接。不加它时若目标文件已存在，gunzip 会提示 not overwritten 并跳过，加上后就直接覆盖。

- `-r`：递归处理目录，进入目录及其子目录，把遇到的每个 gz 文件都解压。注意它是逐个文件解开而不是合并，解压后目录结构保持不变。

- `-v`：输出详细的处理过程，打印每个压缩文件的名称、压缩率和还原出的文件名。例如 `example.txt.gz: 77.6% -- created example.txt`，便于确认批量解压的进度。

- `-l`：列出压缩文件的信息而不解压它，输出 compressed、uncompressed、ratio 和 uncompressed_name 四列，分别给出压缩后字节数、压缩前字节数、压缩率与原始文件名。

- `-t`：测试压缩文件的完整性，检查内部校验和是否正确。`gunzip -t example.txt.gz` 成功时不打印任何内容并返回 0，文件损坏时报错并返回非零状态，常用于备份校验。

- `-n`：不恢复压缩文件中保存的原始文件名和时间戳，解压出的文件使用压缩文件去掉后缀后的名字。这样结果更确定，便于在不同环境得到一致的输出。

- `-N`：强制恢复压缩文件头部保存的原始文件名和时间戳，即使数据是通过标准输入或管道进来的。在文件名信息默认会丢失的场景下，这个选项能把它找回来。

- `-S`：指定自定义的后缀来替代默认的 gz，例如压缩时用了 .zipold 后缀，解压就要写 `gunzip -S .zipold example.txt.zipold` 才能正确识别。

- `-q`：抑制警告信息，让命令在脚本里安静运行，需要完全静默时可写两次即 -qq。''',
    examples: '''**解压单个文件**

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
echo "退出状态：\$?"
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

这行报告说明 example.txt.gz 含有 77.6% 的压缩率，并成功还原出 example.txt。''',
  ),
  LinuxCommand(
    name: 'gzip',
    category: CategoryId.archive,
    function: '压缩文件以减小其占用的磁盘空间',
    basicUsage: '''```bash
gzip [选项] [文件...]
```

gzip 读取你给出的文件，用压缩算法重新编码其中的数据，把结果写成一个以 gz 为后缀的新文件。它默认在原地完成这件事：原文件会被同名的压缩文件取代，压缩结束后原来的普通文件就不存在了。例如对 example.txt 执行 gzip example.txt，得到的就是 example.txt.gz，而 example.txt 本身被删除。这一点和不少人的直觉不同，第一次使用时常常会因为原文件"消失"而紧张，实际上数据已经完整地装进了那个带 gz 后缀的文件里，随时可以用 -d 还原。

如果你希望压缩之后仍然保留原文件，可以加上 -k 选项，这样命令行上会同时存在原文件和压缩文件。想把压缩结果送到别处而不是生成文件，用 -c 让结果写到标准输出，再配合管道或重定向自行决定去向，这种方式同样不会动原文件。gzip 也可以不指定文件名，此时它从标准输入读取数据、把压缩结果写到标准输出，所以 `cat example.txt | gzip > example.txt.gz` 这种写法是完全可行的。

压缩效果可以用 -v 在压缩过程中直接看到，它会打印每个文件的压缩率和生成的文件名；也可以用 -l 查看已经生成的压缩文件，输出中包含压缩后大小、压缩前大小、压缩率和原始文件名。压缩比率取决于文件内容，文本、日志这类重复度高的内容往往能压掉一大半，而本身已经压缩过的图片和视频几乎压不动，甚至可能略微变大，这时 gzip 会保留原样而不再生成一个更大的文件。

压缩级别用 -1 到 -9 指定，-1 最快但压缩率最低，-9 最慢但压缩率最高，默认是 -6。级别越高消耗的 CPU 时间越多，处理几 kilobyte 的小文件时差别微乎其微，但面对成百上千兆的大文件或成批任务时，这个权衡就值得认真考虑。日常使用保持默认通常就足够，只有在追求极限体积或极限速度时才需要显式调整。

解压时用 -d 选项，或者干脆使用 gunzip，两者效果完全一样，都是把 gz 文件还原成原文件并删除压缩文件。要确认一个压缩文件是否完整无损，可以用 -t 做完整性测试，它只做检查而不改动文件。还有几个细节值得留意：gzip 默认把原文件名和时间戳一起存进压缩文件，解压时一并还原，用 -n 可以不保存，用 -N 则强制保存；遇到已经存在的同名压缩文件，gzip 默认拒绝覆盖并报出 not overwritten，加上 -f 才会强制覆盖；对目录使用时要加 -r 递归处理，否则 gzip 不会进入目录内部。''',
    options: '''- `-c`：把压缩或解压的结果写到标准输出，原文件保持不变。这是把 gzip 接入管道的关键选项，例如 `gzip -c example.txt > backup.gz` 或 `cat example.txt | gzip -c > backup.gz`，压缩数据不会落地成默认的 gz 文件，而是由你决定送到哪里。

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

- `-q`：抑制警告信息，让命令在非交互脚本里安静地运行。需要更彻底的静默可以写两次，即 -qq。''',
    examples: '''**压缩单个文件并观察原文件被替换**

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
echo "退出状态：\$?"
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

可以看到子目录 old 里的文件也被处理了，目录结构保持不变，只是每个文件都带上了 gz 后缀。''',
  ),
  LinuxCommand(
    name: 'tar',
    category: CategoryId.archive,
    function: '把多个文件和目录收集起来打包成一个归档文件并按需压缩',
    basicUsage: '''```bash
tar [选项] [归档文件] [待打包文件...]
```

tar 把一批文件和目录写进同一个文件里，这个结果就叫归档文件。归档会把它们原本的目录结构、文件名、权限、属主和修改时间一并保存下来，日后可以完整地还原。一次操作由三部分组成：先决定做什么，再指明对哪个归档做，最后给出涉及哪些文件。这三部分分别由主操作选项、紧跟 -f 的归档文件名和命令行末尾的文件列表承担。

主操作选项决定这一趟要干的活。-c 表示创建，把给出的文件打进一个新归档；-x 表示解出，把归档里的成员还原到磁盘；-t 表示列出，只看看里面装了什么而不动它；-r 表示追加，把新文件加到已有归档的末尾；-u 表示更新，只有当某个文件比归档里的副本更新时才把它追加进去。这几个动作一次只选一个，写多个时由最后出现的主操作决定实际行为，所以通常只写一个就够了。

归档放在哪儿由 -f 告诉它，紧随其后的参数就是归档文件名，例如 -f backup.tar。压缩交给另外几个选项：-z 调用 gzip，-j 调用 bzip2，-J 调用 xz，它们都和 -c 或 -x 写在一起，像 -czf 就是创建并用 gzip 压缩，-xzf 是用 gzip 解压并还原。加上 -v 会在处理每个文件时把名字打印出来，方便确认进度，也便于事后核对归档内容。

-C 是个位置敏感的选项，它只影响写在它后面的相对路径。项目里常见的做法是先切到项目的父目录再打包，这样归档里记录的是 project/README.md 这样的相对路径，而不是一长串绝对路径，解包时也就不会把文件铺得到处都是。解包时若发现归档最外层统一套着一个目录，而你想让内容直接落到当前位置，可以用 --strip-components=N 去掉前面 N 层路径，N 取 1 就是去掉最外面那层目录名。

路径上有个必须留意的细节。默认创建归档时，tar 会自动去掉文件名开头的斜杠，并给出一条 Removing leading `/\u0027 from member names 的提示，归档里存的是 etc/hostname 而不是 /etc/hostname。这是出于安全考虑：一旦归档保留了绝对路径，解包时尤其是以 root 身份，文件会被写到原来的绝对位置，可能覆盖系统文件。确实要保留前导斜杠时才显式加 -P，但解包这类归档务必先确认来源可靠。

打包时想跳过某些文件，用 --exclude=模式 指定要排除的名字，模式支持通配符，需要排除多类文件时可以重复写多次；--wildcards 则让列出和解包时也能用通配符去匹配成员名。下面两条命令展示了项目备份中最常见的组合：先切目录打包，再解到别处并去掉顶层路径。

```bash
tar -czf /backup/project.tar.gz -C /home/user project
tar -xzf /backup/project.tar.gz -C /tmp/restore --strip-components=1
```''',
    options: '''- `-c`：创建新的归档文件，把命令行上给出的文件和目录写进去。目录默认会连同其内容递归地一起打包，它是打包这个动作的核心选项。

- `-x`：从归档中解出文件，把成员按记录的路径和属性还原到磁盘。若后面跟了成员名，则只解出指定的那几个。

- `-t`：列出归档的内容清单，只显示成员名字而不真正解包。配合 -v 可以看到权限、属主、大小、时间等详细信息。

- `-r`：把文件追加到已有归档的末尾。目标必须是未压缩的普通归档，压缩过的归档无法直接追加。

- `-u`：更新归档，只有当指定文件比归档中的同名成员修改时间更新时才把它追加进去。旧版本不会被替换，而是继续留在归档里，因此归档中可能出现同名成员的多个副本。

- `-A`：把一个归档的内容拼接追加到另一个归档末尾。参与拼接的归档格式必须一致，压缩归档不能拼接。

- `-f`：指定归档文件名，紧跟其后的参数就是归档路径。它几乎每次都会出现，因为不指定时 tar 会去找默认的磁带设备而不是你要的文件。

- `-v`：显示详细过程，把正在处理的每个文件名打印出来。多用几个 -v（如 -vv）还能看到更细的信息。

- `-z`：调用 gzip 处理归档数据，创建时压缩、解包时解压，总是与 -c 或 -x 组合使用。

- `-j`：调用 bzip2 处理归档数据，用法与 -z 类似，生成的归档通常以 tar.bz2 结尾。

- `-J`：调用 xz 处理归档数据，压缩率通常更高，生成的归档以 tar.xz 结尾。

- `-C`：在处理文件前先切换到指定目录。它是位置敏感的，只影响写在它之后的相对路径参数，因此常放在文件列表前面用来整理归档内的路径层级。

- `-p`：解包时保留归档中记录的权限设置，把文件权限还原成归档时的样子。普通用户解包时默认会适当放宽权限，加上它则尽量原样恢复。

- `-P`：保留文件名开头的斜杠，创建归档时不去掉绝对路径的前导斜杠。解包这类归档会把文件写到绝对位置，有覆盖系统文件的风险，使用前要确认归档来源。

- `--exclude=模式`：把匹配指定模式的文件排除在归档之外，模式支持通配符，需要排除多类文件时可重复使用该选项。

- `--wildcards`：在成员名的匹配中使用通配符，影响列出和解包时按名字筛选成员的行为。

- `--strip-components=N`：解包时从每个成员的路径开头去掉 N 层目录，常用于去掉归档最外层统一的目录名，让内容直接落到目标目录。

- `--delete`：从归档中删除指定的成员，删除后会重写归档文件。它不能作用于压缩归档。

- `-O`：把解出的文件内容写到标准输出而不是磁盘上，适合只查看某个成员的内容或把它交给管道处理。

- `-k`：解包时不覆盖已经存在的文件，目标文件若已存在就跳过，用于保护现有数据。

- `-N`：只归档比指定日期更新的文件，只有该日期之后的改动才会被打包进去，常用于做增量备份。''',
    examples: '''**把目录打包成归档文件**

这是最基本的用法。当前目录下有一个 project 目录，用 -c 创建、-f 指定文件名，就能把它连同内容打成一个包。

```bash
tar -cf project.tar project/
ls -l project.tar
```

输出：

```
-rw-r--r-- 1 user user 8192 Jan 15 10:35 project.tar
```

归档 project.tar 已经生成，大小 8192 字节。

**创建 gzip 压缩归档**

把 -z 和 -c、-f 写在一起（合并为 -czf），打包的同时用 gzip 压缩，生成的文件通常以 tar.gz 结尾。

```bash
tar -czf project.tar.gz project/
ls -l project.tar project.tar.gz
```

输出：

```
-rw-r--r-- 1 user user 8192 Jan 15 10:35 project.tar
-rw-r--r-- 1 user user 2148 Jan 15 10:36 project.tar.gz
```

同样一批文件，压缩后的 project.tar.gz 只有 2148 字节，明显小于未压缩的 8192 字节。

**列出归档里有哪些文件**

用 -t 查看归档内容，不会把文件解出来。

```bash
tar -tf project.tar
```

输出：

```
project/
project/README.md
project/src/
project/src/main.c
project/src/util.c
project/docs/
project/docs/guide.txt
project/config.ini
```

目录成员以斜杠结尾，文件按其相对路径逐行列出，能看到完整的目录层级。

**查看归档的详细清单**

给 -t 再加一个 -v，会像 ls -l 那样逐项显示详细信息。

```bash
tar -tvf project.tar
```

输出：

```
drwxr-xr-x user/user         0 2024-01-15 10:30 project/
-rw-r--r-- user/user      1234 2024-01-15 10:30 project/README.md
drwxr-xr-x user/user         0 2024-01-15 10:30 project/src/
-rw-r--r-- user/user      2048 2024-01-15 10:30 project/src/main.c
-rw-r--r-- user/user       512 2024-01-15 10:30 project/src/util.c
drwxr-xr-x user/user         0 2024-01-15 10:30 project/docs/
-rw-r--r-- user/user       890 2024-01-15 10:30 project/docs/guide.txt
-rw-r--r-- user/user       256 2024-01-15 10:30 project/config.ini
```

每一行的字段依次是：第一列十位权限串，开头 d 表示目录，- 表示普通文件，其后三组 rwx 分别对应属主、属组和其他用户的读写执行权限；第二列是属主和属组，这里都是 user；第三列是以字节为单位的大小，目录通常显示为 0；第四、五列是修改日期和时间，即 2024-01-15 10:30；最后一列是成员在归档中的路径名。

**把归档解包到当前目录**

用 -x 解包，不给 -v 时命令安静地完成任务，成功后没有任何输出。

```bash
tar -xf project.tar
```

（无输出）

tar 默认把成员还原到当前目录，并按归档记录重建 project 目录及其中的文件。解包不会打印进度，是否成功可以用 echo \$? 查看退出状态，为 0 即成功。

**用 -C 从别的目录打包并保持路径简洁**

因为 -C 只作用于其后的相对路径，常见的做法是先切到父目录，再只把项目目录名交给 tar，这样归档里不会带上冗长的绝对路径。

```bash
tar -czf /backup/project.tar.gz -C /home/user project
tar -tzf /backup/project.tar.gz
```

输出：

```
project/
project/README.md
project/src/
project/src/main.c
project/src/util.c
project/docs/
project/docs/guide.txt
project/config.ini
```

归档内的路径都以 project/ 开头，而不是 /home/user/project/，这正是 -C 放在文件列表前带来的效果，解包时不会把文件写到深层目录里。

**解包到指定目录**

同样利用 -C，把归档还原到一个空的临时目录，便于检验或试运行。

```bash
mkdir -p /tmp/restore
tar -xf project.tar -C /tmp/restore
ls /tmp/restore/project
```

输出：

```
README.md  config.ini  docs  src
```

文件被解到 /tmp/restore/project 下，原来的 project.tar 本身不受影响，可以反复解包到不同位置。

**解包时去掉顶层路径**

归档里所有成员都在 project/ 这一层下面，加 --strip-components=1 去掉这一层，内容就直接落在当前目录。

```bash
mkdir -p /tmp/flat
tar -xzf project.tar.gz -C /tmp/flat --strip-components=1
ls /tmp/flat
```

输出：

```
README.md  config.ini  docs  src
```

当前目录下不再多出 project 一层，README.md、docs、src 直接出现，这正是去掉一层路径的结果。若写 --strip-components=2，则会继续去掉 src/、docs/ 这一层，把里面的文件也铺到当前目录。

**向已有归档追加文件**

-r 把新文件加到未压缩归档的末尾，适合归档已经生成后又想补进去几个文件的情形。

```bash
echo "extra" > extra.txt
tar -rf project.tar extra.txt
tar -tf project.tar | tail -3
```

输出：

```
project/docs/guide.txt
project/config.ini
extra.txt
```

新增的 extra.txt 出现在清单末尾，说明它被成功追加。注意 -r 不能用于 project.tar.gz 这类压缩归档。

**只把更新的文件追加进归档**

-u 会比较文件与归档中副本的修改时间，只有更新的才追加，常用于增量备份。

```bash
echo "new content" >> project/README.md
tar -uf project.tar project/README.md
tar -tvf project.tar | grep README.md
```

输出：

```
-rw-r--r-- user/user      1250 2024-01-15 11:02 project/README.md
-rw-r--r-- user/user      1234 2024-01-15 10:30 project/README.md
```

清单里出现了两条 README.md：上面一条是 11:02 修改后新追加的版本，大小 1250；下面一条是原来 10:30 的旧版本，大小 1234。-u 不会删除旧副本，解包时后出现的版本通常会覆盖先出现的版本。

**从归档中删除指定文件**

--delete 从归档里移除某个成员，它只能作用于未压缩的归档。

```bash
tar --delete -f project.tar project/docs/guide.txt
tar -tf project.tar | grep docs
```

输出：

```
project/docs/
```

guide.txt 已经不在清单里，只剩下空的 docs 目录成员，说明删除成功。

**打包时排除不需要的文件**

假设 project 下还有一个 cache 目录存放临时文件，用 --exclude 把它排除掉。

```bash
tar -czf clean.tar.gz --exclude=\u0027project/cache\u0027 project/
tar -tzf clean.tar.gz
```

输出：

```
project/
project/README.md
project/src/
project/src/main.c
project/src/util.c
project/docs/
project/docs/guide.txt
project/config.ini
```

与之前的清单相比，project/cache 及其中的内容完全没有出现。--exclude 的模式支持通配符，写成 --exclude=\u0027*.log\u0027 就能排除所有日志文件。

**保留绝对路径时的提示**

默认创建归档时 tar 会去掉前导斜杠并给出警告；显式加 -P 才会保留绝对路径。

```bash
tar -cf abs.tar /etc/hostname
```

输出：

```
tar: Removing leading `/\u0027 from member names
```

这条警告写在标准错误上，说明前导斜杠已被去掉，归档里实际存的是 etc/hostname。若改用 tar -Pcf abs.tar /etc/hostname，成员名就保留为 /etc/hostname，解包时会写到绝对路径，可能覆盖系统文件，因此只在确认来源可靠时才这样做。''',
  ),
  LinuxCommand(
    name: 'unrar',
    category: CategoryId.archive,
    function: '把 rar 格式的归档文件解压还原出其中的内容',
    basicUsage: '''```bash
unrar <命令> [开关] 归档文件.rar [文件...] [目标路径...]
rar <命令> [开关] 归档文件.rar [文件...] [目标路径...]
```

unrar 采用和 zip 类工具不同的组织方式：先给出一个命令告诉它要做什么，再跟上调节行为的开关，最后指定归档文件和可选的文件或路径参数。rar 是一种专有的归档格式，Linux 上常用的 unrar 只能查看和测试归档、把内容解压出来，不能用来创建新的 rar 归档。如果系统上安装的是 rar 命令，它的参数形式与 unrar 一致，并且额外具备创建能力，本节以 unrar 为主说明解压和查看的用法。

常用的命令有 x 和 e 两个，都用于解压但行为不同。x 保留归档中记录的完整目录结构，例如归档里存着 dir/file.txt，解压后仍是 dir 目录下的 file.txt；e 则忽略所有目录信息，把文件全部平铺到目标目录中，适合只想要文件本身的情况。l 列出归档的文件清单，v 给出更详细的资料，t 只检查归档是否完好而不写出文件，p 把某个文件的内容打印到标准输出，lb 则只列出文件名，一行一个，便于交给其它命令处理。

每次运行 unrar 都会先打印一段横幅，包含版本号、freeware 字样和作者信息，随后才是本次操作的输出。解压和列出时通常会看到归档的路径、类型、分卷数量、是否固实、是否加密等描述信息；列出的表格给出文件名、原始大小、压缩后大小、压缩比、时间、属性、校验值和压缩方法。解压过程中每个条目对应一行 Extracting 或 Creating，最后出现 All OK 才表示整件事顺利完成，没有这个结尾就要回头检查是密码错误、分卷缺失还是数据损坏。

归档被分成多个分卷时，并对第一个分卷执行操作就够了，unrar 会自动按顺序找到后续分卷，不要把每个分卷分别解压。遇到带密码的归档，直接执行解压会提示输入密码，输入过程不回显；-p 可以在命令行上给出密码以便自动执行，但密码会暴露在命令历史和进程列表里，只在可信环境中使用。开关 -o+ 和 -o- 分别控制覆盖和跳过已有文件，-y 对所有提问回答是，-inul 关闭全部消息输出，便于在脚本中只保留需要的结果。''',
    options: '''- `x`：带完整路径解压。按照归档中保存的目录结构还原文件，归档里位于子目录的文件解压后仍留在对应子目录中，是最常用的解压命令。

- `e`：不带路径解压。忽略归档里的目录结构，把所有文件直接放进目标目录，默认目标目录是当前目录；不同目录下若有同名文件，平铺后可能发生覆盖。

- `l`：列出归档内容。以表格形式显示文件名、原始大小、压缩后大小、压缩比、日期时间、属性、CRC 校验值和压缩方法，只查看不解压。

- `v`：详细列出归档。比 l 输出更多的技术细节，例如每个条目的宿主系统、压缩算法参数和块信息，适合排查来自其它系统的归档。

- `t`：测试归档。读取并校验归档内的每个文件，不把内容写到磁盘上，全部通过时以 All OK 结束，适合在解压前确认数据传输或下载没有出错。

- `p`：打印到标准输出。把指定文件的内容写到标准输出而不生成文件，适合快速查看归档里的文本条目，配合 -inul 可以让输出只剩文件内容本身。

- `lb`：只列文件名。以每行一个的形式输出归档内的路径，没有表格和说明文字，便于用管道传给 grep 或 wc 做筛选和计数。

- `-o+`：覆盖已有文件。解压时遇到同名文件直接覆盖而不提示，适合明确希望用归档版本替换本地版本的场合。

- `-o-`：不覆盖已有文件。遇到同名文件直接跳过，保留磁盘上的原文件，适合往已有目录里补充缺失内容。

- `-p`：指定密码。写成 -p 时运行时提示输入密码，写成 -p密码 时直接使用给定密码；后者会留在命令历史和进程列表中，安全性较差。

- `-p-`：不查询密码。禁止 unrar 弹出密码提示，常用于脚本中，配合 -inul 可以让命令在无法满足条件时直接失败而不挂起等待输入。

- `-inul`：关闭所有消息。不打印横幅、进度和提示信息，只留下数据本身或错误状态，适合在管道和自动化脚本中使用。

- `-y`：全部回答是。对解压过程中出现的确认提问一律回答是，让命令无需人工干预地跑完。

- `-r`：递归处理子目录。在指定要解压的文件时使用通配符，可以向下层目录继续匹配，便于按模式取出分布在多个层级中的文件。

- `-x`：排除文件。写成 -x文件名 时把指定文件排除在操作之外，也可以写成 -x@列表文件 从文件中读取要排除的名字。

- `-f`：刷新文件。只解压归档中比磁盘上版本更新的文件，不处理本地不存在的文件。

- `-u`：更新文件。解压比本地版本更新的文件，并且把本地尚不存在的文件也解压出来。

- `-kb`：保留损坏的解压结果。默认情况下解压出错时会删除已经写出的损坏文件，加上它之后会把这些文件留在磁盘上供进一步检查。

- `-c-`：不显示注释。列出或解压时不输出归档的注释文字，让输出更简洁。''',
    examples: '''**列出归档中的文件**

l 命令给出归档的概览和文件表格，解压前先看一眼是很好的习惯。

```bash
unrar l files.rar
```

输出：

```
UNRAR 7.00 freeware      Copyright (c) 1993-2024 Alexander Roshal

Listing archive: files.rar

Path: files.rar
Type: RAR
Format: RAR4
Version: 4.0
Volumes: 1
Solid: -
Recovery record: no
Encryption: no

   Name             Size   Packed Ratio  Date   Time     Attr      CRC   Meth Ver
-------------------------------------------------------------------------------
 example.txt        1234      800  64% 01-15-24 10:30  ....A   1A2B3C4D  m3g b
 dir/file.txt        856      512  59% 01-15-24 10:31  ....A   9F8E7D6C  m3g b
-------------------------------------------------------------------------------
    2 files          2090     1312  62%
```

开头是版本横幅。Listing archive 说明当前是在列出归档，接下来的段落描述归档本身：Type 为 RAR 格式，Format 和 Version 表明这是 RAR4 版本，Volumes 为分卷数量，Solid 显示是否固实压缩，Recovery record 说明是否带有恢复记录，Encryption 说明内容是否加密。表格里 Name 是归档内的相对路径，Size 是原始大小，Packed 是压缩后大小，Ratio 是压缩比，Date 与 Time 是修改时间，Attr 是文件属性，CRC 是校验值，Meth 与 Ver 是压缩方法和版本。末行汇总两个条目共两千零九十字节被压到一千三百一十二字节，整体压缩比百分之六十二。

**保留目录结构解压**

x 命令按归档里记录的路径还原文件，输出中每个条目都有明确的处理结果。

```bash
unrar x files.rar
```

输出：

```
UNRAR 7.00 freeware      Copyright (c) 1993-2024 Alexander Roshal

Extracting from files.rar

Extracting  example.txt                                                  OK
Creating    dir                                                          OK
Extracting  dir/file.txt                                                  OK
All OK
```

Extracting from 一行说明正在从哪个归档解压。Extracting 行对应文件内容被写出，Creating 行对应目录被创建，dir/file.txt 仍然位于 dir 目录下，说明目录结构被保留。行尾的 OK 表示这个条目处理成功，最后的 All OK 是整批操作成功的标志。

**解压到指定目录**

把目标路径作为最后一个参数给出，解压结果就会落到那个目录里。

```bash
unrar x files.rar output/
```

输出：

```
UNRAR 7.00 freeware      Copyright (c) 1993-2024 Alexander Roshal

Extracting from files.rar

Extracting  output/example.txt                                           OK
Creating    output/dir                                                   OK
Extracting  output/dir/file.txt                                          OK
All OK
```

所有路径前面都多了 output，说明文件被放进 output 目录，而且原来的 dir 子目录仍然保留。目标目录不存在时 unrar 会创建它，路径末尾的斜杠可以省略，这里写出来只是让目录的含义更清楚。

**解压时不保留目录结构**

e 命令把所有文件直接放进目标目录，不重建归档中的目录层次。

```bash
unrar e files.rar flat/
```

输出：

```
UNRAR 7.00 freeware      Copyright (c) 1993-2024 Alexander Roshal

Extracting from files.rar

Extracting  flat/example.txt                                             OK
Extracting  flat/file.txt                                                OK
All OK
```

原本位于 dir 目录下的 file.txt 现在直接出现在 flat 目录中，名为 file.txt，输出里也没有 Creating 行，说明没有创建 dir 目录。若归档的不同目录里有同名文件，用 e 平铺解压时它们会相互覆盖，最好先用 l 查看文件名再决定。

**测试归档完整性**

t 命令校验每个文件的数据而不写出文件，用来确认归档有没有损坏。

```bash
unrar t files.rar
```

输出：

```
UNRAR 7.00 freeware      Copyright (c) 1993-2024 Alexander Roshal

Testing archive files.rar

Testing     example.txt                                                  OK
Testing     dir/file.txt                                                  OK
All OK
```

Testing archive 段说明当前是在测试，每个条目的校验结果都是 OK，结尾的 All OK 表示归档完好。若看到 CRC failed 或 Unexpected end of archive 之类的信息，说明数据校验失败或归档不完整，应重新下载或找齐缺失的分卷。

**只列出文件名**

lb 命令去掉表格和说明，只输出归档内的路径，一行一个，适合交给脚本处理。

```bash
unrar lb files.rar
```

输出：

```
UNRAR 7.00 freeware      Copyright (c) 1993-2024 Alexander Roshal

example.txt
dir/file.txt
```

横幅之后的两行就是归档内的相对路径，没有任何大小或时间信息。这种格式便于用管道传给 grep 判断是否存在某个文件，或者用 wc 统计文件数量；如果要附加技术字段，可以改用 lt 命令。

**打印文件内容到标准输出**

p 命令把归档中某个文本条目的内容直接送到标准输出，不生成磁盘文件。

```bash
unrar p files.rar example.txt
```

输出：

```
UNRAR 7.00 freeware      Copyright (c) 1993-2024 Alexander Roshal

Printing file example.txt from files.rar

Hello, this is the content of example.txt.
```

横幅和 Printing file 行是提示信息，真正的文件内容从下面一行开始。在管道或脚本中如果不想要这些提示，可以加上 -inul 开关，这样输出里就只剩文件本身的内容，例如 `unrar p -inul files.rar example.txt > copy.txt` 会把条目另存为 copy.txt。

**只解压指定的文件**

在归档名后面列出需要的条目，unrar 就只处理这几个文件，其余内容留在归档里不动。

```bash
unrar x files.rar dir/file.txt
```

输出：

```
UNRAR 7.00 freeware      Copyright (c) 1993-2024 Alexander Roshal

Extracting from files.rar

Creating    dir                                                          OK
Extracting  dir/file.txt                                                  OK
All OK
```

只有 dir/file.txt 被解压，example.txt 完全没有被处理。因为 x 会保留路径，所以即使只取一个文件，unrar 仍然先创建了 dir 目录。指定的文件名要与 l 命令列出的相对路径完全一致，否则 unrar 会报告找不到对应条目。

**覆盖已有的文件**

-o+ 让解压直接替换同名文件，不再停下来等待确认。

```bash
unrar x -o+ files.rar
```

输出：

```
UNRAR 7.00 freeware      Copyright (c) 1993-2024 Alexander Roshal

Extracting from files.rar

Extracting  example.txt                                                  OK
Creating    dir                                                          OK
Extracting  dir/file.txt                                                  OK
All OK
```

输出形式与普通解压相同，关键在于本地已有的 example.txt 会被归档中的版本覆盖，而且不会弹出询问。对应的 -o- 则相反，遇到已有文件会跳过并保留本地版本，两者不要同时使用。

**解压带密码的归档**

用 -p 直接给出密码可以让解压在无人值守的情况下完成。

```bash
unrar x -ps3cr3t secret.rar
```

输出：

```
UNRAR 7.00 freeware      Copyright (c) 1993-2024 Alexander Roshal

Extracting from secret.rar

Extracting  secret.txt                                                   OK
All OK
```

密码正确时加密条目被正常写出并以 All OK 结束，密码错误则会在对应条目上报错。这里要提醒的是，-ps3cr3t 这种写法会把密码留在命令历史和进程列表中，安全性有限；手动操作时只写 -p，让 unrar 提示并不回显地读取密码更稳妥。

**解压分卷归档**

分卷归档只要指定第一个分卷，unrar 会自动读取后续所有分卷。

```bash
unrar x backup.part1.rar
```

输出：

```
UNRAR 7.00 freeware      Copyright (c) 1993-2024 Alexander Roshal

Extracting from backup.part1.rar

Extracting  docs/report.pdf                                              OK
Extracting  docs/data.csv                                                OK
All OK
```

虽然只给出了 part1 这一个文件名，unrar 仍顺利取出了两个文件，说明它自动找到了 part2、part3 等后续分卷。所有分卷必须放在同一个目录下并保持原来的文件名，任何一个分卷缺失或下载不完整都会导致解压中途报错，这时应补齐分卷而不是逐个单独解压。

**关闭全部输出消息**

-inul 让 unrar 不打印横幅和进度信息，适合在脚本里只关心执行结果。

```bash
unrar x -inul files.rar output/
```

输出：

```
（无输出）
```

即使解压成功，屏幕上也不会出现任何内容，文件已经按 x 的规则写到 output 目录中。脚本里应通过命令的退出状态来判断是否成功，或者事先用 unrar t 做一次检查；错误处理时可以把 -inul 换成 -ierr，让消息改写到标准错误输出，方便单独收集。''',
  ),
  LinuxCommand(
    name: 'unxz',
    category: CategoryId.archive,
    function: '把 XZ 格式压缩的文件还原成压缩前的原始数据',
    basicUsage: '''```bash
unxz [选项] [文件...]
```

unxz 专门用来解开以 xz 为后缀的压缩文件。它默认在原地工作：给出一个 example.txt.xz，解压后就得到 example.txt，而那个 xz 文件会被删除。这和 xz -d 的行为完全等价，换句话说，写 unxz example.txt.xz 和写 xz -d example.txt.xz 得到的效果一模一样，只是前者把"解压"这个意图直接写在命令名里，读起来更清楚。

解压时原文件名会自动恢复，因为 XZ 格式本身记录了这些信息。若还原出的文件与现有文件同名，unxz 默认拒绝覆盖并跳过，加上 -f 才强制覆盖。如果你希望在解压之后仍然保留压缩文件本身，用 -k 即可，这样原压缩件和还原出的文件会同时存在，适合需要反复取用备份的场合。一次给出多个文件名时，unxz 会逐个解压，彼此独立。

unxz 也能把结果写到标准输出，-c 让解压数据不落地成文件而是打印出来，配合管道可以直接交给后面的程序继续处理，或者用重定向保存成另一个名字。它同样支持从标准输入读取，方法是省略文件名，所以 `cat example.txt.xz | unxz` 这种写法是可行的，常用来解压别人通过管道传来的压缩数据。

解压大文件时可以用 -T 指定线程数，-T0 会使用机器上的所有核心来加快处理，不过 XZ 文件能否真正并行解压还取决于它内部是否划分了多个块，单块文件无法从多线程中获益。-v 会在解压时报告处理过程，便于确认进度。-t 用来检查压缩文件的完整性而不输出数据，-l 列出压缩包的信息。还有一些细节值得注意：XZ 文件靠 xz 后缀被识别，不要随意改名，否则 unxz 可能无法正确处理；用 -q 可以抑制警告信息，让脚本运行得更安静。''',
    options: '''- `-c`：把解压结果写到标准输出，原来的 xz 文件保持不变。这是接入管道的核心选项，例如 `unxz -c example.txt.xz | grep Linux`，解压数据直接流向后面的命令而不生成中间文件。

- `-k`：解压时保留输入的压缩文件，默认情况下 xz 文件会被删除。加上它后原压缩件和还原出的文件同时存在，适合需要留底的备份场景。

- `-f`：强制覆盖已经存在的输出文件，也允许处理符号链接。不加它时若目标文件已存在，unxz 会拒绝覆盖并跳过，加上后就直接覆盖写入。

- `-v`：输出详细的处理信息，报告压缩前后大小和比例，多用一个 -v（即 -vv）还能显示更多细节，便于观察解压进度。

- `-T`：指定解压时使用的线程数，默认值是 1。写成 -T0 表示使用机器上所有的处理器核心；需要注意只有内部划分为多个块的 XZ 文件才能真正利用多线程，单块文件的并行效果有限。

- `-t`：测试压缩文件的完整性，`unxz -t example.txt.xz` 成功时没有输出并返回 0，文件损坏时报错并返回非零状态。它只检查不改动文件。

- `-l`：列出压缩文件的信息而不解压它，显示流数、块数、压缩后大小、解压后大小、压缩比、校验类型和文件名等列。

- `-q`：抑制警告信息，让命令在脚本里安静运行；写两次即 -qq 可进一步抑制错误信息。''',
    examples: '''**解压单个文件**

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
echo "退出状态：\$?"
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

第一条 ls 显示已存在一个 0 字节的同名文件，不加 -f 时 unxz 会跳过它，加上后解压结果直接覆盖，文件变成 456 字节。''',
  ),
  LinuxCommand(
    name: 'unzip',
    category: CategoryId.archive,
    function: '把 zip 格式的归档文件解压还原出其中的内容',
    basicUsage: '''```bash
unzip [选项] 归档文件.zip [文件...] [-d 目标目录]
```

unzip 读取 zip 归档，把里面保存的文件逐一还原到磁盘上。不加任何选项直接跟上归档名，它会把内容解压到当前目录，并按归档中记录的路径重建子目录。解压过程中屏幕上会出现一个 Archive 行说明正在处理哪个归档，随后每个条目对应一行，inflating 表示文件被解压出来，creating 表示正在创建目录。已经存在的文件默认会询问是否覆盖，所以处理来源不明的归档时，先看清单再决定怎么处理会更稳妥。

归档名后面可以再跟一个或多个文件名，只解压指定的条目，不写则解压全部。这些名字要与归档内部保存的相对路径一致，包含通配符时记得加引号，让 unzip 自己去匹配归档里的条目，而不是让 shell 先拿当前目录的文件名去匹配。-l 只列出归档里有什么而不解压，-v 给出更详细的列表，-t 只做完整性检查，这三个操作都不会在磁盘上写出文件，常用于解压前的检查。

-d 可以指定解压的目标目录，目录不存在时 unzip 会创建它，所有路径都相对于这个目录重建。处理文件冲突时，-o 表示直接覆盖而不询问，-n 表示已经存在的文件一律跳过，两者不要同时使用。-f 只解压磁盘上已经存在且归档中版本更新的文件，-u 除此之外还会把磁盘上还没有的新文件也解压出来，这两个操作依赖正确的时区设置来判断文件时间。-j 会丢弃归档里的目录结构，把所有文件平铺到同一个目录，适合只想要文件内容而不在乎原目录层次的情况。-x 用来排除不想解压的条目，-q 让过程保持安静。

遇到加密的归档，unzip 默认会停下来提示输入密码，输入过程不回显。-P 可以在命令行上直接给出密码，但这种方式不安全，密码会留在命令历史和进程列表里，只在完全可信的自动化环境里才考虑使用。-p 是一个特殊的选项，它把解压出来的内容直接送到标准输出而不生成文件，文件始终按存储时的二进制形式写出，配合重定向或管道可以就地查看或继续加工。-Z 进入 zipinfo 模式，后面按 zipinfo 的选项解释，适合需要更专业的归档信息输出时使用。''',
    options: '''- `-l`：列出归档内容。以短格式打印每个条目的大小、修改日期时间和名称，并在末尾汇总总大小与条目数，只查看不解压。

- `-d`：指定解压目录。把文件解压到给定的目录中而不是当前目录，目录不存在时会自动创建，所有重建的路径都相对于这个目录。

- `-o`：覆盖已有文件。遇到同名文件时不询问直接覆盖，操作不可撤销，属于需要谨慎使用的选项，适合你明确希望用归档版本替换本地版本的场合。

- `-n`：不覆盖已有文件。遇到已经存在的条目直接跳过且不提示，本地文件保持原样，适合只想补进缺失文件的场景，与 -o 的作用相反。

- `-f`：刷新已有文件。只解压本地已经存在且归档中版本更新的文件，归档里新增但本地没有的文件不会被解压出来。

- `-u`：更新文件。解压比本地副本更新的文件，并且把本地尚不存在的新文件也解压出来，比 -f 更完整，常用于把归档中的变化同步到工作目录。

- `-t`：测试完整性。在内存中逐个展开文件并用解压后的校验值与归档中保存的 CRC 比较，不写出文件，全部通过时报告一切正常。

- `-p`：输出到标准输出。只把文件的数据写到标准输出，不打印文件名也不创建文件，始终按二进制形式输出，适合配合管道或重定向使用。

- `-P`：指定解密密码。直接在命令行给出密码以解开加密条目，但由于密码会出现在命令历史和进程列表中，这种方式不安全，通常更推荐让 unzip 交互式地提示输入。

- `-q`：安静模式。隐藏正在解压的文件名、解压方法、注释以及结束摘要等信息，成功时屏幕可以完全没有输出，错误仍然会报告。

- `-v`：详细列出归档。列出每个条目的压缩方法、压缩后大小、压缩率、时间和 CRC 校验值，单独执行时不带归档名则显示版本与编译信息。

- `-Z`：进入 zipinfo 模式。当它位于命令行第一个选项位置时，后续选项按 zipinfo 解释，可以获取更专业或更精简的归档信息输出。

- `-x`：排除指定条目。后面跟一个匹配模式列表，符合模式的归档成员不会被处理，模式按归档内的相对路径匹配，通配符需要加引号。

- `-j`：忽略路径。解压时不重建归档中的目录结构，所有文件都直接放进解压目录，同名文件可能相互覆盖，使用前应先确认文件名不冲突。

- `-c`：输出到屏幕。类似 -p，但每个文件解压前会先打印它的名字，并允许必要的文本转换，适合想看清每段内容来自哪个文件的场合。

- `-a`：按文本方式解压。对被归档标记为文本的文件进行行尾和字符集转换，并标注每个文件是文本还是二进制，不加时所有文件都按存储时的原样写出。

- `-C`：忽略大小写匹配。选择归档条目时不再区分大小写，让 makefile 这样的模式也能匹配 Makefile，不影响对归档文件本身的查找。

- `-D`：跳过时间恢复。默认会恢复归档中记录的时间戳，使用它可以保留目录当前的时间，写成 -DD 时所有条目都使用当前时间。

- `-L`：转换文件名大小写。把来自只支持大写的文件系统上的名字转成小写，-LL 则无论来源如何都把所有名字转成小写。

- `-X`：恢复所有者信息。在具备相应权限时恢复归档中记录的用户和组信息，普通权限下新文件仍属于执行解压的用户，不应盲目信任来源不明的归档。

- `-T`：调整归档时间。把归档文件本身的时间戳设置为其中最新条目的时间，便于按内容的新旧程度排序和管理。

- `-z`：只显示注释。打印归档的整体注释而不解压任何文件，适合快速查看打包者留下的说明文字。''',
    examples: '''**解压到当前目录**

不带选项直接给出归档名，unzip 会把所有内容按归档里的路径还原到当前目录。

```bash
unzip files.zip
```

输出：

```
Archive:  files.zip
  inflating: example.txt
   creating: dir/
  inflating: dir/file.txt
```

Archive 行指明正在处理的归档。后面三行与归档内的条目一一对应：inflating 表示文件内容被解压出来，creating 表示创建了一个目录，行首空格的多少只是为了让几类动作的名称对齐。如果 dir 下还有更深的目录，输出中也会相应出现 creating 行。

**解压到指定目录**

-d 让所有内容落到指定的位置，目录不存在时会自动创建。

```bash
unzip files.zip -d output
```

输出：

```
Archive:  files.zip
  inflating: output/example.txt
   creating: output/dir/
  inflating: output/dir/file.txt
```

每条路径前面都加上了 -d 指定的 output，说明文件被放到 output 目录中，并且原来的 dir 子目录结构也一并保留。这个写法很适合把归档内容单独隔离到一个新目录，避免弄乱当前工作目录。

**列出归档内容**

-l 只查看清单不解压，用来确认归档里到底有什么。

```bash
unzip -l files.zip
```

输出：

```
Archive:  files.zip
  Length      Date    Time    Name
---------  ---------- -----   ----
     1234  2024-01-15 10:30   example.txt
        0  2024-01-15 10:30   dir/
      856  2024-01-15 10:31   dir/file.txt
---------                     -------
     2090                     3 files
```

Length 是每个条目的原始字节数，Date 和 Time 是打包时记录的文件修改时间，Name 是归档内的相对路径，以斜杠结尾且长度为零的项是目录。末行汇总原始总大小并给出条目数，这里的三个条目合计两千零九十字节。

**详细列出归档内容**

-v 在清单的基础上补充压缩方法、压缩后大小和校验值，便于分析压缩效果。

```bash
unzip -v files.zip
```

输出：

```
Archive:  files.zip
  Length   Method    Size  Cmpr    Date    Time   CRC-32   Name
--------  ------  ------- ---- ---------- ----- --------  ----
    1234  Defl:N      154  88% 2024-01-15 10:30 1a2b3c4d  example.txt
       0  Stored       0   0% 2024-01-15 10:30 00000000  dir/
     856  Defl:N      112  87% 2024-01-15 10:31 9f8e7d6c  dir/file.txt
--------          -------  ----                   -------  -------
    2090               266  87%                            3 files
```

Method 列中 Defl:N 表示普通的 deflate 压缩，Stored 表示没有压缩；Size 是压缩后实际占用的字节数，Cmpr 是节省下来的比例；CRC-32 是校验值，可用于比较两个归档中的同名文件是否一致。目录条目没有数据，所以大小为压缩率为零，校验值为全零。末行显示三个条目从两千零九十字节压到二百六十六字节，整体压缩率百分之八十七。

**测试归档完整性**

-t 在写出任何文件之前检查每个条目能否正确解压，下载来的归档先测一下更放心。

```bash
unzip -t files.zip
```

输出：

```
Archive:  files.zip
    testing: example.txt           OK
    testing: dir/                  OK
    testing: dir/file.txt          OK
No errors detected in compressed data of files.zip.
```

每个条目后面跟一个 OK，说明它的数据能够顺利展开且校验值匹配。最后一行汇总说明压缩数据中没有发现错误。若某个文件损坏，那一行会显示 CRC 失败等信息，此时应先重新获取归档而不是强行解压。

**只解压指定的文件**

在归档名后面列出需要的条目，unzip 就只处理这几个文件。

```bash
unzip files.zip example.txt
```

输出：

```
Archive:  files.zip
  inflating: example.txt
```

输出中只有 example.txt 被解压，归档里的目录和其它文件都保持原样不动。要解压多个文件时依次把名字列在后面即可，名字要与清单里的相对路径完全一致；文件名含通配符时加引号，让 unzip 按归档内的路径去匹配。

**覆盖已有文件而不询问**

-o 让归档中的版本直接替换磁盘上的同名文件，整个过程不会停下来等待确认。

```bash
unzip -o files.zip -d output
```

输出：

```
Archive:  files.zip
  inflating: output/example.txt
   creating: output/dir/
  inflating: output/dir/file.txt
```

输出和平常解压一样，看不出是否发生过覆盖，但 output 目录下原有的同名文件已经被归档里的版本替换。因为这一步不提示也不备份，执行前要确认本地没有需要保留的改动。

**跳过已经存在的文件**

-n 保留本地已有的文件，只把归档里缺失的条目解压出来。

```bash
unzip -n files.zip -d output
```

输出：

```
Archive:  files.zip
skipping: output/example.txt (file already exists)
   creating: output/dir/
  inflating: output/dir/file.txt
```

example.txt 因为 output 目录中已有同名文件而被跳过，屏幕上明确标注了跳过原因；dir/file.txt 在本地不存在，所以被正常解压出来。这个做法适合往已有目录里补充文件而不想覆盖任何现有内容。

**把文件内容输出到标准输出**

-p 只把数据送到标准输出，不创建任何文件，适合快速查看内容或接在管道后面。

```bash
unzip -p files.zip example.txt
```

输出：

```
Hello, this is the content of example.txt.
```

屏幕上只有文件的原始内容，没有 Archive 行也没有 inflating 行，当前目录不会多出任何文件。加上重定向可以写成 `unzip -p files.zip example.txt > copy.txt`，效果是把归档中的那个条目取出来另存为 copy.txt。

**解压时不保留目录结构**

-j 把所有文件直接放进目标目录，不重建归档中记录的目录层次。

```bash
unzip -j files.zip -d flat
```

输出：

```
Archive:  files.zip
  inflating: flat/example.txt
  inflating: flat/file.txt
```

原本位于 dir/file.txt 的文件现在直接出现在 flat 目录下，名为 file.txt，dir 这个目录根本没有被创建。如果归档里不同目录中有同名文件，平铺后后者会覆盖前者，使用前最好先用 -l 看看文件名是否冲突。

**排除部分条目**

-x 后面跟匹配模式，符合模式的归档成员不会被解压。

```bash
unzip files.zip -x \u0027dir/*\u0027
```

输出：

```
Archive:  files.zip
  inflating: example.txt
   creating: dir/
```

dir 目录下的 file.txt 被排除，所以只有 example.txt 被解压出来。这里仍然出现了 creating: dir/，因为 -x 排除的是 dir 下的文件而不是目录条目本身；模式要加引号，这样是 unzip 按归档内路径去匹配，而不是由 shell 展开当前目录的文件名。

**解压加密的归档**

遇到加密条目时 unzip 默认会提示输入密码，这里用 -P 直接给出以便非交互执行。

```bash
unzip -P s3cr3t secret.zip
```

输出：

```
Archive:  secret.zip
  inflating: secret.txt
```

提供正确密码后加密条目被正常解压，密码错误时解压会失败并提示校验或密码相关问题。要提醒的是，-P 会把密码明文留在命令行、命令历史和进程列表里，在共享主机上并不安全；手动操作时直接执行 `unzip secret.zip`，让 unzip 提示并不回显地读取密码更为稳妥。''',
  ),
  LinuxCommand(
    name: 'xz',
    category: CategoryId.archive,
    function: '用 XZ 格式压缩文件以获得很高的压缩比',
    basicUsage: '''```bash
xz [选项] [文件...]
```

xz 用 LZMA2 算法压缩数据，把结果写成以 xz 为后缀的文件，通常能获得比前面那些工具更高的压缩比，代价是压缩过程更慢、占用内存更多。它默认在原地工作：对 example.txt 执行 xz example.txt，得到的是 example.txt.xz，原来的 example.txt 被删除。想保留原文件就加 -k，原文件和压缩副本会同时留下。一次给出多个文件时，xz 逐个压缩，彼此独立，而不是把它们打成一个包。

因为压缩比高但速度相对慢，xz 特别适合"压缩一次、长期存放或反复分发"的场景，比如发布软件源码、制作系统镜像、归档冷数据。对文本、日志、源代码这类内容效果尤其明显；对已经压缩过的图片或视频则帮助不大，甚至可能略微变大，这时 xz 通常保留原文件而不再生成更大的压缩件。是否采用它，需要在体积、压缩时间和内存开销之间权衡。

压缩级别用 -0 到 -9 指定，默认是 -6，数字越大压缩比越高，但压缩时间和内存占用也越多，特别是 -7 到 -9 对内存的要求明显上升，使用前需要考虑机器的实际配置。-e 可以在不改变解压内存需求的前提下尝试进一步提高压缩比，代价是压缩时多花一些 CPU 时间。若想利用多核处理器加快压缩，可以用 -T 指定线程数，-T0 会使用机器上的所有核心，这对大文件的压缩速度提升很可观。

-c 让压缩结果写到标准输出而不动原文件，配合管道或重定向可以自行决定去向；不指定文件名时 xz 从标准输入读取、把结果写到标准输出。解压用 -d 选项，或者直接用 unxz，两者等价。-l 或 --list 用来列出 xz 文件的信息，包括流数、块数、压缩后大小、解压后大小、压缩比、校验类型和文件名。-t 检查压缩文件的完整性，-v 输出详细过程。若目标文件已存在，xz 默认拒绝覆盖，加 -f 才强制覆盖。xz 只处理单个文件，不会像归档工具那样把整个目录收进一个包里，所以面对目录时通常先用 tar 把它打包，再用 xz 压缩生成的 tar 文件，这样既保留了目录结构又得到了高压缩比。''',
    options: '''- `-c`：把压缩或解压的结果写到标准输出，原文件保持不变。这是接入管道的关键选项，例如 `xz -c example.txt > backup.xz`，压缩数据不落地成默认文件，而是由你决定输出到哪里。

- `-d`：切换到解压模式，把 xz 文件还原成原始文件。`xz -d example.txt.xz` 执行后得到 example.txt，压缩文件被删除，效果等同于 unxz。

- `-k`：压缩或解压时保留输入文件，默认情况下原文件会被删除。加上它后原文件和结果文件同时存在，适合需要保留原始资料的备份场景。

- `-f`：强制覆盖已经存在的输出文件，也允许压缩或解压符号链接。不加它时若目标文件已存在，xz 会拒绝覆盖并跳过，加上后就直接覆盖。

- `-v`：输出详细的处理信息，例如 `example.txt: 144 B / 87 B = 1.655` 这样的比例报告。多用一个 -v（即 -vv）还能显示更多细节，便于观察进度。

- `-0` 到 `-9`：指定压缩预设级别，默认 -6。级别越高压缩比越好，但压缩时间和内存占用越大，其中 -7 到 -9 的内存需求显著上升，使用前要同时考虑压缩端和解压端的内存情况。

- `-T`：指定压缩时使用的线程数，默认值是 1。写成 -T0 表示使用机器上所有的处理器核心，能显著加快大文件的压缩；线程数受限于输入文件的块结构，小文件未必能充分利用多线程。

- `-e`：尝试用更多的 CPU 时间改善压缩比，即 --extreme。它不会增加解压时的内存需求，适合愿意用时间换体积的场景。

- `-l` 或 `--list`：列出 xz 文件的信息而不解压它，输出 Strms、Blocks、Compressed、Uncompressed、Ratio、Check 和 Filename 等列，分别给出流数、块数、压缩后大小、解压后大小、压缩比、校验类型和文件名。

- `-t`：测试压缩文件的完整性，`xz -t example.txt.xz` 成功时没有输出并返回 0，文件损坏时报错并返回非零状态。它只检查不改动文件。

- `-q`：抑制警告信息，让命令在脚本里安静运行；写两次即 -qq 可进一步抑制错误信息。''',
    examples: '''**压缩单个文件**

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
echo "退出状态：\$?"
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

tar 把目录打包成数据流交给 xz 压缩，最终生成一个归档压缩文件，这是备份目录时的常见组合。''',
  ),
  LinuxCommand(
    name: 'zcat',
    category: CategoryId.archive,
    function: '把 gzip 压缩文件的内容解压后输出到标准输出',
    basicUsage: '''```bash
zcat [选项] [文件...]
```

zcat 解开 gz 文件并把内容直接送到标准输出，也就是打印到屏幕上，而不会在磁盘上生成任何解压后的文件，原始的压缩包也原封不动地留在原处。它的本质就是把 gzip -cd 这两件事合在了一个命令名里：等价于让 gzip 进入解压模式、再把结果写到标准输出。因此 zcat 最适合"只想看一眼内容、并不打算真的把文件解压出来"的场合。

最常见的用法是直接跟上压缩文件名，zcat example.txt.gz 会把里面的文本一字不差地显示出来，就好像你对一个普通文件执行 cat 那样，这也是它名字的由来。它同样可以一次接收多个文件，按给出的顺序依次把内容打印出来，彼此首尾相接。如果不写文件名，或者把文件名写成减号，zcat 就从标准输入读取压缩数据，于是它能很自然地接在管道后面。

真正发挥威力的是它和管道的组合。因为 zcat 的输出是纯数据流，你可以把它交给 grep 过滤关键行、交给 head 只看开头几行、交给 less 分页浏览，或者交给其他压缩工具重新压缩。例如 `zcat access.log.gz | grep error` 能在不解压整个日志的前提下找出所有错误行，处理几个 GB 的大日志时这一点尤其省力。它还可以和重定向配合，用 `zcat example.txt.gz > example.txt` 在需要时手动生成一个解压文件，效果与 gunzip -c 相同。

需要说明的是，zcat 面向的是字节流，所以既可以用来查看文本，也可以用来传递二进制数据，只是把二进制内容直接打到终端会显示成乱码。若压缩文件使用了非默认的后缀，需要用 -S 告诉它后缀是什么；若想了解压缩包本身的信息而不是内容，可以用 -l 列出大小与压缩率；-t 则用来校验完整性而不输出数据。-v 会在处理时附带一些过程信息，-f 允许即使输入来自终端也照样读取压缩数据。''',
    options: '''- `-f`：强制读取压缩数据，即使输入来自终端而不是普通文件或管道。在交互场景下，当数据来自终端时 zcat 默认会拒绝读取，加上它后照常处理，也允许处理一些边缘情况。

- `-l`：列出压缩文件的信息而不输出其内容，显示 compressed、uncompressed、ratio 和 uncompressed_name 四列，分别给出压缩后字节数、压缩前字节数、压缩率和原始文件名。

- `-q`：抑制警告信息，让命令在脚本中安静地运行。它只影响提示信息，不影响解压出来的数据本身。

- `-r`：递归处理目录，进入目录及其子目录，把遇到的每个 gz 文件的内容都输出到标准输出。多个文件的内容会依次打印，彼此之间没有额外分隔。

- `-S`：指定自定义的后缀来替代默认的 gz。例如文件是以 .zipold 结尾的压缩件，就要写 `zcat -S .zipold example.txt.zipold` 才能正确识别并解压。

- `-t`：测试压缩文件的完整性，检查内部校验和是否正确。使用这个选项时 zcat 不输出文件数据，`zcat -t example.txt.gz` 成功时没有输出并返回 0，文件损坏时报错并返回非零状态。

- `-v`：输出详细的过程信息，例如压缩率与生成的文件名等。借助它可以在处理多个文件时了解 zcat 正在做什么。''',
    examples: '''**查看压缩文件的文本内容**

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
echo "退出状态：\$?"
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

数据先被 zcat 解开，再用 gzip 以更高级别重新压缩，uncompressed_name 显示为 stdin 表明数据来自管道。''',
  ),
  LinuxCommand(
    name: 'zip',
    category: CategoryId.archive,
    function: '把文件和目录打包压缩为 zip 格式的归档文件',
    basicUsage: '''```bash
zip [选项] 归档文件.zip 文件...
```

zip 把指定的文件收集到一个归档文件中，并在收集的过程中对内容进行压缩。归档文件的名字习惯以 .zip 结尾，如果你给出的名字没有带这个后缀，zip 会自己补上，所以写 `zip backup report.txt` 得到的也是 backup.zip。每处理一个条目，它都会在屏幕上打印一行报告，例如 `adding: example.txt (deflated 12%)`。开头的 adding 说明这是一个新加入归档的文件，括号里的 deflated 12% 表示使用了 deflate 算法压缩并节省了百分之十二的空间。如果括号里显示的是 stored 0%，则说明这个文件没有被压缩，原因通常是文件本身很小或者已经是某种压缩过的格式，再压也省不下空间，zip 就把它原样存进归档。

默认情况下，归档里保存的是文件相对于当前目录的路径，路径信息会随着文件一起被记录。要收进整个目录，必须加上 -r 让它递归地进入子目录，否则 zip 只会往归档里放一个空目录条目，例如 `adding: dir/ (stored 0%)`，目录里的文件一个都不会被包含。真正递归时，输出里会先出现目录行，再出现其中的文件行，像 `adding: dir/file.txt (deflated 12%)` 这样，目录名以斜杠结尾，方便你从输出里区分条目类型。多个文件可以直接跟在归档名后面依次列出，也可以用通配符一次匹配一批，不过通配符最好加上引号，交给 zip 自己去解释，这样匹配的是归档内部的相对路径，能跨目录层级生效。

对已有归档再次执行 zip 时，新出现的文件会被添加进去，同名的文件会被磁盘上的新版本替换。如果只想处理变化过的文件，可以用 -u 更新，它既添加新文件也替换变旧的同名条目；-f 则只刷新归档中已经存在的条目，不会引入新文件。想从归档里去掉某些内容，用 -d 加上匹配模式删除；想修复损坏的归档，用 -F 重新整理归档结构。-m 会在压缩成功后删除原始文件，配合 -T 先测试归档再删除会更稳妥。

选项之间可以自由组合，用来精细地控制打包行为。-q 让过程保持安静，适合写在脚本里；-v 给出详细报告，便于查看压缩细节；-1 到 -9 调整压缩力度，数字越大越省空间但越慢；-Z 可以直接指定压缩方法。-x 排除不想打包的文件，-i 则只纳入符合条件的文件，-j 丢弃路径只保留文件名，-y 把符号链接当作链接保存而不是展开成目标文件。需要逐行从标准输入读取文件清单时用 -@，需要把归档拆成多个分卷时用 -s。加密方面，-e 会在终端上提示你输入密码，而 -P 直接把密码写在命令行里，这种方式不安全，因为同一台机器上的其他用户可能通过进程列表看到它，脚本里明文保存密码更是危险，能交互输入就尽量交互输入。''',
    options: '''- `-r`：递归处理目录。把指定目录及其所有子目录和文件一起收进归档，不加这个选项时目录只会留下一个空条目，里面的内容不会被打包。

- `-q`：静默模式。压缩过程中不打印 adding 等提示信息，也不弹出注释输入提示，适合在脚本和定时任务中使用，让输出保持干净。

- `-v`：详细模式。压缩时显示更丰富的处理信息，同时打印程序的版本说明。它和列出归档清单没有关系，想查看归档里的条目应该用 unzip 的 -l 或 -v。

- `-m`：移动式压缩。归档成功创建后删除被打包的原始文件，如果目录因此变空也会一并删除，能节省磁盘空间；因为它会删除源文件，建议配合 -T 先验证归档无误。

- `-d`：从归档中删除条目。后面跟匹配模式，把归档里符合条件的文件去掉，模式中的通配符建议加引号，避免被 shell 提前展开成当前目录的文件名。

- `-u`：更新归档。只有当磁盘上的文件比归档中的版本更新时才替换对应条目，同时也会把归档里尚不存在的新文件添加进来，适合维护长期使用的备份归档。

- `-f`：刷新归档。只替换归档中已经存在且已经变旧的文件，不会添加新文件，与 -u 的差别就在于它不引入新条目。

- `-F`：修复归档。当归档尾部损坏或中央目录出现不一致时尝试重建结构，把无法读取的坏条目排除掉；损坏更严重时可以用 -FF 从归档头部扫描签名重新划分成员边界。

- `-e`：加密归档。运行时在终端上提示输入密码并要求再输入一次确认，输入过程不回显，归档中的文件内容会被加密，没有密码无法正确解开。

- `-P`：指定加密密码。直接在命令行后面写出密码，便于非交互调用，但这种方式不安全，密码会留在命令历史和进程列表里，敏感场合应优先使用 -e 交互输入。

- `-1`：压缩级别中最快的一档，级别从 -1 到 -9 依次变慢，数字越大压缩比越高，默认级别是 -6；-0 表示完全不压缩只做存储。

- `-9`：压缩级别中最慢但压缩比最高的一档，生成的归档最小，处理大文件时耗时也最长，适合不急着完成且希望尽量省空间的场合。

- `-x`：排除文件。后面跟一个或多个匹配模式，符合模式的文件不会被加入归档，模式要与归档内保存的相对路径相匹配，可以用反斜杠或引号阻止 shell 展开。

- `-i`：只包含指定文件。与 -x 相反，只有匹配给定模式的文件才会被收进归档，适合只打包某一类文件，例如只取源代码文件而忽略其它内容。

- `-@`：从标准输入读取文件名。文件清单按每行一个的方式从管道或重定向传入，适合文件列表已经由其它命令生成好的场景。

- `-j`：丢弃路径。只保存文件名而不保存目录结构，所有文件在归档里都处于同一层，适合你只关心文件本身而不想保留原来的目录层次。

- `-y`：保存符号链接。在类 Unix 系统上把符号链接作为链接本身存入归档，而不是去压缩它指向的目标文件，避免递归目录时同一个文件被重复收录。

- `-Z`：指定压缩方法。常用的取值有 store 表示不压缩、deflate 表示使用默认的 deflate 算法、bzip2 表示使用 bzip2 算法，也可以简写成 -Zstore 这样的形式。

- `-s`：创建分卷归档。按指定大小把归档拆成多个文件，大小可以用 k、m、g 等后缀，例如 10m 表示十兆；分卷以 .z01、.z02 依次命名，最后一个文件才是 .zip 后缀。

- `-T`：测试归档。创建完成后调用解压测试检查归档是否完整，如果检查失败则保留旧归档，与 -m 配合时也能在测试通过之前不删除源文件。

- `-D`：不创建目录条目。默认归档会为每个目录保存一个条目以记录目录属性，加上它之后目录条目不再写入，文件本身的路径仍然保留。

- `-z`：添加归档注释。运行时提示你输入多行说明文字，单独用一个句点构成的行或文件结束符来结束输入，注释会随归档一起保存。

- `-n`：按后缀跳过压缩。列出的后缀名文件直接存储而不压缩，多个后缀之间用冒号或分号隔开，默认已经会跳过一些本身已压缩的格式。

- `-l`：转换行尾。把 Unix 的换行符转换成兼容 MSDOS 的回车换行形式，只适合文本文件，对二进制文件使用会破坏数据。

- `-o`：调整归档时间。把归档文件的修改时间设置为归档内所有条目中最新的那个时间，让归档本身的时间能反映内容的更新情况。''',
    examples: '''**压缩单个文件**

最基本的用法是把一个文件收进新建的归档，zip 会报告条目名称、压缩方法和压缩率。

```bash
zip example.zip example.txt
```

输出：

```
adding: example.txt (deflated 12%)
```

adding 表示这是新加入的条目，example.txt 是归档内保存的名字，deflated 12% 说明采用 deflate 压缩，原始的一千二百多字节被压到约一千零八十字节，节省了约百分之十二的空间。

**递归压缩整个目录**

要连目录里的子目录和文件一起打包，必须加上 -r，输出中目录和文件会分行列出。

```bash
zip -r site.zip website
```

输出：

```
adding: website/ (stored 0%)
adding: website/css/ (stored 0%)
adding: website/css/style.css (stored 0%)
adding: website/js/ (stored 0%)
adding: website/js/app.js (stored 0%)
adding: website/index.html (deflated 16%)
```

以斜杠结尾的 website/、website/css/ 等是目录条目，它们没有实际数据所以显示 stored 0%。style.css 和 app.js 因为体积很小，压缩后反而不会更小，所以也是 stored 0%。只有 index.html 内容较多，显示为 deflated 16%，表示压缩后省下百分之十六的空间。如果这里不加 -r，输出就只有第一行，目录内容不会被收进去。

**静默压缩不显示过程**

在脚本里打包时通常不希望屏幕上刷出大量 adding 行，用 -q 可以让整个过程保持安静。

```bash
zip -q backup.zip *.log
```

输出：

```
（无输出）
```

-q 关闭了信息提示和注释询问，所以屏幕上看不到任何内容，但 backup.zip 已经正常生成。需要确认结果时可以另外执行 `unzip -l backup.zip` 查看里面有哪些文件。

**查看归档的详细列表**

zip 本身只负责创建归档，列出清单要看细节时得交给 unzip 的 -v，它能给出比 -l 更丰富的信息，包括每个条目的压缩方法和校验值。

```bash
unzip -v files.zip
```

输出：

```
Archive:  files.zip
  Length   Method    Size  Cmpr    Date    Time   CRC-32   Name
--------  ------  ------- ---- ---------- ----- --------  ----
    1234  Defl:N      154  88% 2024-01-15 10:30 1a2b3c4d  example.txt
       0  Stored       0   0% 2024-01-15 10:30 00000000  dir/
     856  Defl:N      112  87% 2024-01-15 10:31 9f8e7d6c  dir/file.txt
--------          -------  ----                   -------  -------
    2090               266  87%                            3 files
```

第一行说明当前查看的是哪个归档。表头各列的含义是：Length 为文件原始大小，Method 为压缩方法，其中 Defl:N 表示普通的 deflate 压缩、Stored 表示未压缩，Size 为压缩后占用的字节数，Cmpr 为压缩率，Date 与 Time 为文件最后修改时间，CRC-32 为用于校验完整性的循环冗余校验值，Name 为归档内保存的路径。末行是合计，显示三个条目共两千零九十字节被压到二百六十六字节，整体压缩率百分之八十七。

**用短格式列出归档内容**

-l 只给出文件名、大小和修改时间，是最常用的快速查看方式，不会解压任何文件。

```bash
zip -l files.zip
```

输出：

```
Archive:  files.zip
  Length      Date    Time    Name
---------  ---------- -----   ----
     1234  2024-01-15 10:30   example.txt
        0  2024-01-15 10:30   dir/
      856  2024-01-15 10:31   dir/file.txt
---------                     -------
     2090                     3 files
```

Length 列是条目的原始字节数，Date 和 Time 是归档时记录的文件修改时间，Name 是归档内的相对路径，目录条目以斜杠结尾且长度为零。最后一行汇总所有条目的原始大小并显示条目数量。

**从归档中删除文件**

-d 后面跟匹配模式，归档里对应的条目会被移除，zip 会用一行 deleting 报告被删掉的文件。

```bash
zip -d files.zip obsolete.txt
```

输出：

```
deleting: obsolete.txt
```

deleting 行说明条目已经被删除。通配符在删除时同样按归档内路径匹配，例如 `zip -d files.zip \u0027cache/*\u0027` 会清掉缓存目录下的所有条目，但不会动其它目录。删除之后可以再用 `zip -l files.zip` 确认条目确实消失。

**更新归档中的文件**

当磁盘上的文件比归档里的版本更新时，用 -u 可以只替换变化过的条目，同时补进新出现的文件。

```bash
zip -u files.zip example.txt
```

输出：

```
updating: example.txt (deflated 15%)
```

updating 表示这次是替换已有条目而不是新建，括号里的 deflated 15% 说明新版本压缩后节省了百分之十五的空间。如果 example.txt 的时间没有变化，这条命令不会输出任何 adding 或 updating 行，归档保持原样。

**只打包指定类型的文件**

-i 让 zip 只纳入符合模式的文件，适合从一整个目录树里挑出需要的部分。

```bash
zip -r src.zip project -i \u0027*.c\u0027 \u0027*.h\u0027
```

输出：

```
adding: project/main.c (deflated 45%)
adding: project/util.c (deflated 38%)
adding: project/util.h (stored 0%)
```

三个条目都是匹配 .c 或 .h 的文件，其它类型的文件被忽略。注意这里匹配的是归档内部的相对路径，所以模式要能对应 project/main.c 这样的形式；如果写成只匹配顶层文件的模式，深层目录里的同名类型文件就不会被收进来。

**排除不需要的文件**

-x 与 -i 相反，用于把符合条件的文件排除在打包范围之外，常和 -r 一起使用。

```bash
zip -r app.zip app -x \u0027*.tmp\u0027 \u0027app/cache/*\u0027
```

输出：

```
adding: app/ (stored 0%)
adding: app/main.py (deflated 42%)
adding: app/README.md (deflated 18%)
```

所有以 .tmp 结尾的文件以及 app/cache 目录下的内容都没有出现在输出里，说明它们被排除掉了。模式要加引号，这样是 zip 而不是 shell 来解释通配符，从而能在所有目录层级上匹配。

**使用最高压缩级别**

-9 让 zip 用最慢但最彻底的压缩方式处理文件，适合不太在意时间、希望归档尽量小的场合。

```bash
zip -9 report.zip report.log
```

输出：

```
adding: report.log (deflated 71%)
```

与默认级别相比，这里的压缩率明显提高，report.log 的体积被压掉了大约百分之七十一。付出的代价是压缩过程更慢，对超大文件尤其明显。反过来，-1 会快得多但归档更大，可以根据需要权衡。

**用交互方式加密归档**

-e 会在压缩前提示输入密码，输入内容不在屏幕上回显，并且需要再输入一次确认。

```bash
zip -e secure.zip secret.txt
```

输出：

```
Enter password:
Verify password:
adding: secret.txt (deflated 30%)
```

前两行是密码提示，两次输入一致后才开始压缩。归档生成后，里面文件的实际内容已经加密，用 unzip 解压时必须提供正确密码。交互输入的好处是密码不会出现在命令行和命令历史里，比 -P 更安全。

**在命令行直接给出密码加密**

-P 适合无人值守的自动化场景，但密码会明文留在命令行上。

```bash
zip -P s3cr3t secret.zip secret.txt
```

输出：

```
adding: secret.txt (deflated 30%)
```

归档正常生成，密码被设置为 s3cr3t，用 unzip -P s3cr3t 才能解开。需要强调的是，同一台机器上的其他用户可能通过进程列表看到这个密码，命令也会被记进历史文件，所以除非环境完全可信，否则应改用 -e 交互输入。

**压缩后删除原文件**

-m 在确认归档创建成功后才删除源文件，可以在归档完成后腾出磁盘空间。

```bash
zip -m archive.zip old.log
```

输出：

```
adding: old.log (deflated 60%)
```

输出本身看不出文件已被删除，但命令结束后当前目录下的 old.log 会消失，内容只存在于 archive.zip 中。由于这一步不可撤销，稳妥的做法是写成 `zip -m -T archive.zip old.log`，让 zip 先测试新归档的完整性，测试通过后再动手删除原文件。

**把归档拆成多个分卷**

-s 可以按固定大小把归档切成若干卷，便于分批复制到移动介质或绕过单个文件的大小限制。

```bash
zip -s 2m big.zip bigdata.iso
```

输出：

```
adding: bigdata.iso (deflated 3%)
```

命令结束后会得到 big.z01、big.z02 等一系列分卷，最后一个文件才是 big.zip。分卷命名不能随意改动，解压时只需对最后的 .zip 文件执行 unzip，它会自动按顺序读取前面的分卷完成还原。ISO 镜像本身已经是压缩过的格式，所以这里只压掉了百分之三的空间。''',
  ),
  LinuxCommand(
    name: 'zstd',
    category: CategoryId.archive,
    function: '用 Zstandard 算法压缩文件在速度与压缩比之间取得平衡',
    basicUsage: '''```bash
zstd [选项] [文件...]
```

zstd 是 Zstandard 算法的命令行工具，把输入文件压缩成以 zst 为后缀的文件。它最大的特点是速度和压缩比之间取得了很好的平衡：在默认级别下压缩速度远快于 bzip2 和 xz，而压缩比又能接近甚至超过它们，因此在实时压缩、日志处理、数据分发等场景里非常受欢迎。它默认会保留输入文件，这一点和前面那些压缩工具不同——执行 zstd example.txt 后，example.txt 和 example.txt.zst 会同时存在，原文件并不会被删除。若确实想在成功后删掉原文件，需要显式使用 --rm。

压缩级别用 -1 到 -19 指定，默认是 -3，数字越大压缩比越高但速度越慢；低于默认值的级别（如 --fast）追求极致速度，适合实时场景。普通用户能用到的最高级别是 -19，若想再往上直到 -22，需要加上 --ultra，它会显著增加内存占用，适合一次性的高压缩比归档。zstd 的级别体系设计得很平滑，从 fast 到 19 之间可以按需求细调，不必像其他工具那样在"快"和"小"之间做剧烈取舍。

-c 或 --stdout 让压缩结果写到标准输出而保留输入文件，配合管道或重定向可自行决定去向；不指定输入文件时 zstd 从标准输入读取。输出文件名可以用 -o 指定，这样就能精确控制结果放在哪里。解压用 -d 或 --decompress，--list 或 -l 列出压缩文件的帧数、大小、压缩比和校验类型等信息，-t 测试完整性，-v 输出详细过程。-T 指定压缩线程数，-T0 使用所有核心，对大文件压缩提速明显。

zstd 还支持字典压缩，通过 -D 指定字典文件，能大幅提升大量小文件之间的压缩效果，而 --train 可以从一组样本文件里训练出这样一个字典。-b 是基准测试模式，用来测量不同级别下的压缩速度和压缩比，帮助为具体数据挑选合适级别。还有一些细节值得留意：zstd 默认会在压缩数据里加入 XXH64 校验和以保证完整性；对目录压缩需要加 -r 递归处理；遇到已存在的输出文件默认会报错，加 -f 强制覆盖。''',
    options: '''- `-c`：把压缩或解压的结果写到标准输出，输入文件保持不变。这是接入管道的关键选项，例如 `zstd -c example.txt > backup.zst`，压缩数据由你决定输出到哪里。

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

- `-r`：递归处理目录，进入子目录压缩遇到的每个文件。zstd 是逐文件压缩而不是打包，所以目录结构保持不变。''',
    examples: '''**压缩单个文件**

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

第一条命令从 samples 目录的样本里生成了字典 mydict.dict，第二条用这个字典压缩小文件得到 small1.zst。解压时也必须带上同一个 -D 字典才能正确还原。''',
  ),
];
