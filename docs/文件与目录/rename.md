# rename

## 功能

按给定的规则批量修改文件名

## 基本用法

```bash
rename [选项] '替换表达式' 文件...
rename [选项] 原字符串 新字符串 文件...
```

rename 按一条规则给一批文件改名，比一个一个敲 mv 省事得多。常见的一种形态把第一个参数当作 Perl 风格的替换表达式，例如 rename 's/\.txt$/\.md/' *.txt 会把所有以 txt 结尾的文件名改成以 md 结尾。表达式作用在文件名上，只有名字真的被它改变的文件才会被重命名，没匹配上的文件保持原样不动。如果不把文件名写在命令行上，rename 还会从标准输入读取待处理的文件名，方便和 find 这类命令配合。

替换表达式里最常用的是 s/// 替换和 y/// 字符转换。s/旧/新/ 把匹配到的部分换成新内容，加上末尾的 g 表示全局替换，否则只换第一处；锚点 ^ 和 $ 分别代表名字的开头和结尾，点号这类特殊字符要用反斜杠转义。y/大写/小写/ 则按位置逐字符转换，适合做大小写统一。表达式里还能用括号捕获片段，在替换部分用 $1、$2 引用，从而重新拼装文件名，甚至用 /e 修饰符执行一段代码来生成编号。

因为批量改名一旦写错表达式影响范围很大，实际动手前几乎总要先用 -n 预览。这个模式只打印它打算怎么做，并不真的改文件，输出形如 rename(旧名, 新名)，确认无误后再去掉 -n 执行。执行时加上 -v 可以看到每个文件被改成了什么。默认情况下如果新名字已经存在，rename 会跳过并提示冲突，加上 -f 才允许覆盖。

还有一种形态的 rename 不认识替换表达式，而是接收两个字符串，把文件名里出现的第一个原字符串换成新字符串，例如把 .jpeg 换成 .jpg。它更简单直观，但表达能力和前者相差很远。两种形态的命令行写法和输出格式都不同，使用前需要先弄清楚当前系统提供的是哪一种，本文以第一种为主，并在示例最后给出第二种的样子。

## 常用选项

- `-n`：只预览不执行，把每个文件将要发生的改名打印成 rename(旧名, 新名) 的形式，方便先确认规则是否正确。
- `-v`：显示实际改名的详细过程，把每个成功改名的旧名和新名打印出来。
- `-f`：强制覆盖，遇到新文件名已经存在时不再跳过而是直接覆盖，用于确实想替换掉旧文件的场合。
- `-d`：只处理路径里的文件名部分，不改动它前面的目录部分，避免表达式中的规则误改了目录名。
- `-e 表达式`：把代码作为一段表达式来处理文件名，可以多次给出，按顺序依次应用，适合把复杂规则拆成几步。
- `-E 语句`：与 -e 类似，但把给出的内容当作一条完整的 Perl 语句，末尾会自动补上分号。
- `-0`：从标准输入读取文件名时以空字符作为分隔，用来正确接收 find -print0 输出、包含空格或换行的名字。
- `-h`：显示简短的帮助信息后退出，列出可用的选项。
- `-m`：显示完整的手册页后退出，包含表达式写法的进一步说明。
- `-V`：显示版本号后退出，可用来确认当前rename的形态与版本。
- `--`：表示选项结束，其后的参数即使以减号开头也按文件名处理。

## 常用用法示例

下面这些示例假设当前目录里有 a.txt、b.txt、report_v1.log、report_v2.log、IMG_001.JPG、my photo 1.jpg、notes.bak 等文件，另有一个 scripts 目录，里面是 reports.py 和 toc.sh。

**预览批量修改扩展名**

用 -n 先看看规则会把哪些文件改成什么名字，此时磁盘上的文件没有任何变化。

```bash
rename -n 's/\.txt$/\.md/' *.txt
```

输出：

```
rename(a.txt, a.md)
rename(b.txt, b.md)
```

每一行都是 rename(旧名, 新名) 的形式，表达式里的 \.txt$ 只在文件名末尾匹配 txt，所以中间出现的点不会被误改。

**实际修改扩展名并显示过程**

确认预览结果无误后去掉 -n，加上 -v 就能看到每个文件真正改名的情况。

```bash
rename -v 's/\.txt$/\.md/' *.txt
ls
```

输出：

```
a.txt renamed as a.md
b.txt renamed as b.md
a.md  b.md
```

前两行是 -v 打印的改名过程，最后的 ls 结果证实目录里已经是 a.md 和 b.md，原来的 txt 文件不再存在。

**统一文件名的大小写**

y/// 按位置逐字符转换，这里把大写文件名整体转成小写，连扩展名一起变。

```bash
rename -n 'y/A-Z/a-z/' *.JPG
```

输出：

```
rename(IMG_001.JPG, img_001.jpg)
```

A 到 Z 的每个大写字母都被映射成对应的小写字母，因此 IMG_001.JPG 变成了 img_001.jpg。

**给一批文件名加前缀**

用 ^ 锚定名字开头，在前面插入一段固定文字。

```bash
rename -n 's/^/backup_/' *.log
```

输出：

```
rename(report_v1.log, backup_report_v1.log)
rename(report_v2.log, backup_report_v2.log)
```

替换部分为空匹配加上固定前缀，于是两个日志文件都被加上了 backup_ 开头。

**去掉文件名里的某段文字**

把要删除的部分匹配出来，替换部分留空即可删除它。

```bash
rename -n 's/\.bak$//' *.bak
```

输出：

```
rename(notes.bak, notes)
```

表达式匹配结尾的 .bak 并替换成空，文件名就只剩 notes，这里的点同样需要转义。

**用捕获组重新拼装文件名**

括号捕获的内容可以用 $1、$2 在替换部分引用，从而调整文件名的结构。

```bash
touch report1.txt report2.txt
rename -n 's/^report(\d+)\.txt$/$1_report.txt/' report*.txt
```

输出：

```
rename(report1.txt, 1_report.txt)
rename(report2.txt, 2_report.txt)
```

\d+ 捕获到的数字存进 $1，替换时把它放到前面并接上 _report.txt，于是编号从名字中间移到了开头。

**把空格替换成下划线**

加上 g 修饰符让替换作用于名字里的每一处空格，而不是只改第一处。

```bash
rename -n 's/\s+/_/g' *.jpg
```

输出：

```
rename(my photo 1.jpg, my_photo_1.jpg)
```

两个空格都被替换成了下划线，得到适合脚本处理的无空格文件名。

**新名字已存在时默认跳过**

rename 不会在无人确认的情况下覆盖同名文件，遇到冲突会报告并跳过。

```bash
rename 's/v1/v2/' report_v1.log report_v2.log
```

输出：

```
report_v1.log not renamed: report_v2.log already exists
```

report_v2.log 本来就存在，所以 report_v1.log 没有改名，两个文件都保持原状。

**强制覆盖同名文件**

确实需要用新名字替换已有文件时，加上 -f 就允许覆盖。

```bash
rename -fv 's/v1/v2/' report_v1.log
```

输出：

```
report_v1.log renamed as report_v2.log
```

这一次改名成功执行，原有的 report_v2.log 被 report_v1.log 覆盖，只剩下改过来的这一个文件。

**只改文件名不改目录部分**

传入带路径的文件名时，-d 把规则限制在最后一段文件名上，目录名不受影响。

```bash
rename -n -d 's/./\u$&/' scripts/*
```

输出：

```
rename(scripts/reports.py, scripts/Reports.py)
rename(scripts/toc.sh, scripts/Toc.sh)
```

\u 把首字母转成大写，路径里的 scripts 保持不变；如果不加 -d，规则会先命中路径开头的 s，变成 Scripts/reports.py 那样把目录也改掉。

**用表达式生成递增编号**

借助 /e 修饰符执行代码，可以让一批文件名自动带上三位数的序号。

```bash
touch 1.png 2.png 3.png
rename -n 's/\d+/sprintf "%03d", ++$a/e' *.png
```

输出：

```
rename(1.png, 001.png)
rename(2.png, 002.png)
rename(3.png, 003.png)
```

sprintf 把递增的计数格式化成三位数，于是三个文件分别得到 001、002、003 的前导零编号。

**按字面字符串替换的另一种形态**

另一种 rename 接收两个字符串，把文件名里第一次出现的旧串换成新串，不认识正则规则。

```bash
touch photo1.jpeg photo2.jpeg
rename -nv .jpeg .jpg *.jpeg
```

输出：

```
`photo1.jpeg' -> `photo1.jpg'
`photo2.jpeg' -> `photo2.jpg'
```

这种形态用两个参数分别给出要查找和要替换的文字，输出是用箭头连接的旧名与新名，与前面的 rename(旧名, 新名) 明显不同；在一些系统上它以 rename.ul 的名字提供，使用前可以用 rename --version 确认自己面对的是哪一种。
