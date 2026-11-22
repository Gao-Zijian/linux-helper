# unrar

## 功能

把 rar 格式的归档文件解压还原出其中的内容

## 基本用法

```bash
unrar <命令> [开关] 归档文件.rar [文件...] [目标路径...]
rar <命令> [开关] 归档文件.rar [文件...] [目标路径...]
```

unrar 采用和 zip 类工具不同的组织方式：先给出一个命令告诉它要做什么，再跟上调节行为的开关，最后指定归档文件和可选的文件或路径参数。rar 是一种专有的归档格式，Linux 上常用的 unrar 只能查看和测试归档、把内容解压出来，不能用来创建新的 rar 归档。如果系统上安装的是 rar 命令，它的参数形式与 unrar 一致，并且额外具备创建能力，本节以 unrar 为主说明解压和查看的用法。

常用的命令有 x 和 e 两个，都用于解压但行为不同。x 保留归档中记录的完整目录结构，例如归档里存着 dir/file.txt，解压后仍是 dir 目录下的 file.txt；e 则忽略所有目录信息，把文件全部平铺到目标目录中，适合只想要文件本身的情况。l 列出归档的文件清单，v 给出更详细的资料，t 只检查归档是否完好而不写出文件，p 把某个文件的内容打印到标准输出，lb 则只列出文件名，一行一个，便于交给其它命令处理。

每次运行 unrar 都会先打印一段横幅，包含版本号、freeware 字样和作者信息，随后才是本次操作的输出。解压和列出时通常会看到归档的路径、类型、分卷数量、是否固实、是否加密等描述信息；列出的表格给出文件名、原始大小、压缩后大小、压缩比、时间、属性、校验值和压缩方法。解压过程中每个条目对应一行 Extracting 或 Creating，最后出现 All OK 才表示整件事顺利完成，没有这个结尾就要回头检查是密码错误、分卷缺失还是数据损坏。

归档被分成多个分卷时，并对第一个分卷执行操作就够了，unrar 会自动按顺序找到后续分卷，不要把每个分卷分别解压。遇到带密码的归档，直接执行解压会提示输入密码，输入过程不回显；-p 可以在命令行上给出密码以便自动执行，但密码会暴露在命令历史和进程列表里，只在可信环境中使用。开关 -o+ 和 -o- 分别控制覆盖和跳过已有文件，-y 对所有提问回答是，-inul 关闭全部消息输出，便于在脚本中只保留需要的结果。

## 常用选项

- `x`：带完整路径解压。按照归档中保存的目录结构还原文件，归档里位于子目录的文件解压后仍留在对应子目录中，是最常用的解压命令。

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

- `-c-`：不显示注释。列出或解压时不输出归档的注释文字，让输出更简洁。

## 常用用法示例

**列出归档中的文件**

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

即使解压成功，屏幕上也不会出现任何内容，文件已经按 x 的规则写到 output 目录中。脚本里应通过命令的退出状态来判断是否成功，或者事先用 unrar t 做一次检查；错误处理时可以把 -inul 换成 -ierr，让消息改写到标准错误输出，方便单独收集。
