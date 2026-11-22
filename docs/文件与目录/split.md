# split

## 功能

把大文件按行或按字节切分成若干个小文件

## 基本用法

```bash
split [选项] [输入文件 [输出前缀]]
```

split 把一个大文件拆成多个小文件，原文件保持不动。它逐段读取输入，为每一段创建一个新的输出文件，文件名由前缀加上顺序后缀组成。默认前缀是 x，默认后缀是两个字母，于是最先产生的三个文件依次叫 xaa、xab、xac；后缀按字典顺序递增，所以把切出来的文件按名字排序再拼接回去，顺序不会乱。你不指定输入文件时，split 从标准输入读取；不指定前缀时，就用默认的 x。

切分方式由几个互斥的选项决定。-l 按行数切，每凑够指定行数就换一个新文件；-b 按字节数切，每读满指定字节就换一个；-C 也是按字节控制，但它保证不把一行从中间砍断，因此每个文件的实际大小可能略小于你给的值。-n 则换个思路，你先说要分成几份，split 自行计算每份多大。不带任何选项时按默认的每 1000 行切一次。

后缀的形态可以调整。-a 指定后缀长度，例如 -a 3 得到 xaaa、xaab；-d 把字母后缀换成数字后缀，得到 x00、x01；--numeric-suffixes=1 让编号从 1 开始；--additional-suffix 在每个文件名末尾追加固定的扩展名，便于切分后直接被识别为文本或日志。给出自定义前缀时，后缀会接在前缀后面，例如 part_aa、part_01。

有几个实用的细节。因为输出文件是按顺序创建的，可以用 cat x* 把它们重新拼回原文件，再用 cmp 或 md5sum 校验一致性，这是验证切分是否正确最直接的办法。--filter 让 split 不直接写文件，而是把每块数据通过管道交给指定命令处理，常用于切完立即压缩。处理超大文件时，-b 和 -C 的区别要分清：二进制数据可以放心按字节切，文本日志则优先用 -C 或 -l，否则一条完整记录可能被拆到两个文件里。-p 提供一些实现中才有，它按匹配正则表达式的行来切分，命中的那一行会成为下一个文件的开头。

## 常用选项

- `-l 行数`：按行数切分，每个输出文件最多包含指定的行数，最后一个文件可能不足这个数。
- `-b 字节数`：按字节数切分，每个输出文件最多包含指定的字节数，数字后可跟 K、M、G 单位，最后一个文件可能不满。
- `-C 字节数`：按字节数切分但保持行的完整，不会把一行拆到两个文件里，因此单个输出文件的大小可能略小于指定值。
- `-a 位数`：指定顺序后缀的长度，默认两位，例如取 3 时后缀为 aaa、aab、aac。
- `-d`：使用数字后缀替代字母后缀，默认从 00 开始，产生 x00、x01、x02 这样的文件名。
- `--numeric-suffixes[=起始值]`：使用数字后缀并指定起始编号，默认是 0；指定起始值时通常与 -a 搭配以确定后缀宽度。
- `--additional-suffix=后缀`：在每个输出文件名的末尾追加固定后缀，例如指定 .log 后得到 xaa.log、xab.log。
- `-p 正则表达式`：按行匹配切分，每当某行匹配表达式就开始一个新文件，且匹配的那一行作为新文件的第一行，此选项在 BSD 风格的实现中提供，与 -b 和 -l 互斥。
- `-n 份数`：把输入均匀分成指定数量的输出文件，每份大小尽量接近，最后一份收纳余数。
- `--filter=命令`：把每块数据通过管道交给指定的 shell 命令，而不是直接写入文件，命令里用 $FILE 引用本应写入的文件名。
- `--verbose`：每创建或打开一个输出文件就打印一行提示，便于观察大任务的进度。
- `-t 分隔符`：用指定的单字节字符代替换行作为行的分隔标志，处理以特殊符号分界的记录时有用。
- `--help`：显示帮助信息并退出。
- `--version`：显示版本信息并退出。

## 常用用法示例

下面这些示例假设当前目录里有 access.log、big.bin、report.log、data.txt 等文件，其中 access.log 共 255 行，data.txt 共 10 行且每行一个短单词。

**按行数切分日志**

-l 指定每个输出文件放多少行，默认前缀是 x。

```bash
split -l 100 access.log
ls
wc -l xaa xab xac
```

输出：

```
access.log  xaa  xab  xac
  100 xaa
  100 xab
   55 xac
  255 total
```

255 行按每份 100 行切开，得到两个满 100 行的文件和一个装剩余 55 行的文件，三份行数相加正好等于原文件的 255 行。

**按字节数切分二进制文件**

-b 按固定字节数切开，适合没有"行"概念的二进制数据。

```bash
split -b 1M big.bin
ls -lh xaa xab xac
```

输出：

```
-rw-r--r-- 1 user user 1.0M Nov 22 10:00 xaa
-rw-r--r-- 1 user user 1.0M Nov 22 10:00 xab
-rw-r--r-- 1 user user 356K Nov 22 10:00 xac
```

前两个文件各占满 1 MiB 即 1048576 字节，最后一个装剩余部分，所以只有 356K。这里的 M 按 1024 进制计算。

**切分文本但不切断行**

-C 限制字节数，同时保证一行不会被拆开，更适合切日志和配置文件。

```bash
split -C 1M report.log
ls -l xaa xab xac
```

输出：

```
-rw-r--r-- 1 user user 1048560 Nov 22 10:00 xaa
-rw-r--r-- 1 user user 1048572 Nov 22 10:00 xab
-rw-r--r-- 1 user user  342100 Nov 22 10:00 xac
```

每个文件的大小都不超过 1M，但都没有严格等于 1048576 字节，因为 split 必须等到一整行写完才换文件，剩余空间不够放下一行时就提前收尾。

**使用数字后缀并指定宽度**

-d 把后缀换成数字，-a 3 让后缀固定为三位。

```bash
split -d -a 3 -l 4 data.txt part_
ls part_*
```

输出：

```
part_000  part_001  part_002
```

data.txt 的 10 行按每份 4 行切开，得到装满 4 行的 part_000、装满 4 行的 part_001，以及只剩 2 行的 part_002。数字后缀的好处是排序直观，part_010 一定排在 part_009 后面，文件很多时也不会出现字母后缀跨位排序错乱的问题。

**让编号从指定数字开始**

--numeric-suffixes 可以改变数字后缀的起点。

```bash
split -l 2 --numeric-suffixes=1 -a 2 data.txt q_
ls q_*
```

输出：

```
q_01  q_02  q_03  q_04  q_05
```

10 行按每份 2 行切成 5 个文件，编号从 1 开始而不是从 0 开始，-a 2 保证编号不足两位时前面补零。

**给切出的文件加上扩展名**

--additional-suffix 在后缀末尾追加固定文字，切完的文件可以直接被相应程序识别。

```bash
split -l 3 --additional-suffix=.txt data.txt seg_
ls seg_*
```

输出：

```
seg_aa.txt  seg_ab.txt  seg_ac.txt  seg_ad.txt
```

每个文件名由自定义前缀 seg_、顺序后缀 aa 到 ad，以及追加的 .txt 三部分组成。

**按内容中的分隔行切分**

某些实现提供的 -p 按正则匹配切分，匹配行成为下一块的开头。假设 sections.log 内容如下。

```bash
cat sections.log
split -p '^=== ' sections.log sec_
ls sec_*
```

输出：

```
head
=== A
one
two
=== B
three
sec_aa  sec_ab  sec_ac
```

继续查看每块的内容。

```bash
cat sec_aa
cat sec_ab
cat sec_ac
```

输出：

```
head
=== A
one
two
=== B
three
```

以 === 开头的两行各自触发一次切分，因此第一块只有标题前的 head，第二块从 === A 开始，第三块从 === B 开始。注意第一行的前面永远不会切分。

**合并切分后的文件并校验**

用 cat 按名字顺序拼接，再用 cmp 和 md5sum 确认与原文件完全一致。

```bash
cat xaa xab xac > merged.log
cmp access.log merged.log
echo $?
md5sum access.log merged.log
```

输出：

```
0
9e107d9d372bb6826bd81d3542a419d6  access.log
9e107d9d372bb6826bd81d3542a419d6  merged.log
```

cmp 没有任何输出且返回码为 0，表示两个文件逐字节相同；两个 md5 摘要一致进一步印证了这一点。这是判断切分有没有丢字节的可靠方法。

**均匀分成固定份数**

-n 让你直接指定要几份，而不必自己算每份多大。

```bash
split -n 4 data.txt chunk_
wc -l chunk_*
```

输出：

```
  3 chunk_aa
  3 chunk_ab
  2 chunk_ac
  2 chunk_ad
 10 total
```

10 行分成 4 份，前两份各 3 行，后两份各 2 行，尽量均匀。对二进制文件，-n 按字节近似等分；对文本还可以用 -n l/4 要求不切断行。

**切分时直接压缩每一块**

--filter 让每块数据不落盘为普通文件，而是交给指定命令，这里用 gzip 压缩。

```bash
split -l 2 --filter='gzip > $FILE.gz' data.txt part_
ls part_*
```

输出：

```
part_aa.gz  part_ab.gz  part_ac.gz  part_ad.gz  part_ae.gz
```

split 每切出一块就把内容送到 gzip 的标准输入，$FILE 在命令执行时会被替换成本应使用的文件名 part_aa、part_ab 等，于是得到五个压缩文件，省去了先切后压的中间步骤。

**从标准输入读取数据**

文件或参数写成单个减号时，split 从管道读，适合放在其他命令后面。

```bash
seq 1 5 | split -l 2 - block_
ls block_*
```

输出：

```
block_aa  block_ab  block_ac
```

seq 产生 1 到 5 共 5 行数字，split 按每份 2 行切成三个文件，最后一块只有一行。
