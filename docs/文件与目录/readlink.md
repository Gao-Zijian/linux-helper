# readlink

## 功能

读取符号链接所指向的目标路径

## 基本用法

```bash
readlink [选项] 文件...
```

readlink 的工作是把符号链接里保存的那段路径字符串原样打印出来。默认情况下它只做这一件事：给它一个符号链接，屏幕上就出现这个链接指向哪里。比如某个链接记录了 report.txt，readlink 就输出 report.txt，不多也不少。这里有个关键细节，它只是读取链接自身保存的文字，并不会去检查那个目标到底存不存在，也不会把相对路径补全成绝对路径，看到什么就输出什么。如果传给它的不是一个符号链接，而是一个普通文件或者目录，它不会产生任何输出，并以非零状态退出，你可以据此在脚本里判断一个路径是不是符号链接。

当参数不止一个时，readlink 会按给定的顺序逐个处理，每个结果单独占一行。需要注意的是，默认的读取模式并不保证输出末尾一定带换行这一行为在所有版本里都一致，而且它不会自动帮你过滤读取失败的项目，所以批量处理时要留意退出状态。

加上 -f、-e 或 -m 之后，readlink 会切换到规范化模式，做的工作就完全不同了。这时它不再满足于打印链接里那一段字符串，而是把路径里出现的符号链接逐层展开，把当前目录点和上级目录点这样的成分消掉，把重复的斜杠合并，最后给出一个绝对路径。这三种模式的区别在于对路径成分是否存在的要求：-f 要求除最后一段之外的所有成分都存在，最后一段允许不存在；-e 要求所有成分都存在，任何一个缺失就失败；-m 则完全不要求存在，遇到不存在的成分就当作目录继续推算。

还有一些细节影响实际使用。默认输出以换行结束，用 -n 可以去掉这个结尾换行，让结果后面接上别的文字时不另起一行。用 -z 则把结尾改成空字符，这样即使目标路径里含有空格或换行，也能安全地交给 xargs -0 这类工具继续处理。出错信息默认大多被抑制，加上 -v 才会显示，而 -q 和 -s 则明确要求保持安静，只靠退出状态反映成败。

## 常用选项

- `-f`：启用规范化模式，递归展开路径中每一段的符号链接，消除当前目录点和上级目录点，合并重复斜杠，输出绝对路径。要求除最后一段以外的所有路径成分都存在，最后一段可以不存在。

- `-e`：启用规范化模式，要求路径中的所有成分都必须真实存在。任何一段缺失或不可访问就没有任何输出并以非零状态退出；如果路径以斜杠结尾，还要求最终解析结果是一个目录。

- `-m`：启用规范化模式，但对路径成分是否存在没有任何要求，遇到不存在的部分就当作目录继续推算。适合用来算出某个尚未创建的路径最终会落在哪里。

- `-n`：输出结果后面不打印结尾的换行符。它只在只指定一个文件时生效，如果给了多个文件会给出警告，因为多个结果之间仍然需要分隔。

- `-v`：报告错误信息。默认情况下多数错误消息被抑制，加上它之后读取失败的原因会显示在标准错误上，便于排查。

- `-q`：抑制多数错误信息，效果等同于 -s。读取失败时保持安静，只用非零退出状态告诉你发生了问题。

- `-s`：与 -q 同义，抑制多数错误信息，让命令在失败时不输出诊断文字。

- `-z`：用空字符而不是换行符结束每一条输出。这样即便目标路径中含有空格或换行，也能被 xargs -0 等工具正确切分，不会被错误地拆成多个字段。

- `--help`：显示命令的帮助信息后退出，其中列出所有可用选项的简要说明。

- `--version`：显示命令的版本号后退出，用来确认当前使用的工具版本。

## 常用用法示例

**读取符号链接的目标**

最基本的用法，直接打印链接里记录的路径字符串。

```bash
ln -s report.txt report_link.txt
readlink report_link.txt
```

输出：

```
report.txt
```

这里输出的是链接保存的原始字符串 report.txt，是一个相对路径，readlink 并没有把它补全成绝对路径。

**对普通文件不会产生输出**

如果参数不是符号链接，readlink 不打印任何内容，并返回非零退出状态。

```bash
readlink report.txt
echo $?
```

输出：

```
1
```

第一行没有任何输出，因为 report.txt 是普通文件；第二行的 1 是退出状态，非零表示这次读取没有成功。

**一次读取多个符号链接**

给出多个参数时，每个链接的目标各占一行，顺序与输入一致。

```bash
ln -s data.csv data_link
ln -s notes.txt notes_link
readlink data_link notes_link
```

输出：

```
data.csv
notes.txt
```

两行分别对应 data_link 和 notes_link，输出的先后顺序和命令行上给出的顺序相同。

**用 -f 解析出最终的绝对路径**

-f 会顺着符号链接一路展开，得到去掉所有点和上级目录点之后的绝对路径。

```bash
mkdir -p /home/user/project
ln -s report.txt /home/user/project/current
ln -s project/current /home/user/work
readlink -f /home/user/work
```

输出：

```
/home/user/project/report.txt
```

work 指向 project/current，而 current 又指向 report.txt，-f 把这两层链接都解开，直接给出最终文件的绝对路径。

**用 -e 要求所有成分都存在**

-e 比 -f 更严格，只要路径中任何一段不存在就失败。

```bash
readlink -e /home/user/work
ln -s nowhere broken_link
readlink -e broken_link
echo $?
```

输出：

```
/home/user/project/report.txt
1
```

第一条对 work 的解析成功，因为整条路径上的文件都在；broken_link 指向的 nowhere 不存在，所以 -e 没有任何输出，退出状态为 1。

**用 -f 与 -e 处理断链的区别**

-f 允许最后一段不存在，而 -e 不允许，这是两者最常见的分歧点。

```bash
ln -s missing_file dangling_link
readlink -f dangling_link
readlink -e dangling_link
echo $?
```

输出：

```
/home/user/missing_file
1
```

-f 接受最后一段 missing_file 不存在，仍给出规范化路径；-e 因为最后一段缺失而失败，没有输出，退出状态为 1。

**用 -m 推算尚不存在的路径**

-m 完全不检查路径是否存在，适合算出将来创建的文件会落在哪里。

```bash
readlink -m /home/user/newdir/subdir/file.txt
```

输出：

```
/home/user/newdir/subdir/file.txt
```

尽管 newdir 和 subdir 都还不存在，-m 仍把它们当作目录逐级推算，给出规整后的绝对路径。

**消除点成分和重复斜杠**

规范化模式会把当前目录点、上级目录点和重复斜杠都清理掉。

```bash
readlink -m /home/user/docs//../report.txt
```

输出：

```
/home/user/report.txt
```

重复的斜杠被合并，docs 与其后的上级目录点相互抵消，最终结果简洁地指向 /home/user/report.txt。

**用 -n 去掉结尾换行**

-n 让结果后面紧跟的文字留在同一行，方便拼接提示语。

```bash
readlink -n report_link.txt
echo " <-结尾"
```

输出：

```
report.txt <-结尾
```

因为 -n 去掉了换行，echo 输出的内容直接接在 report.txt 后面，而不是另起一行。

**默认读取与递归解析的差别**

不带选项时只解开一层链接，-f 则一路解析到最终目标。

```bash
ln -s report_link.txt second_link
readlink second_link
readlink -f second_link
```

输出：

```
report_link.txt
/home/user/report.txt
```

默认读取只返回 second_link 里保存的 report_link.txt，而 -f 继续往下解析，得到最终文件的绝对路径。

**相对路径链接的两种表现**

同一个相对链接，默认输出保留原始写法，-f 给出解析后的绝对路径。

```bash
cd /tmp
ln -s ../home/user/report.txt tmp_link
readlink tmp_link
readlink -f tmp_link
```

输出：

```
../home/user/report.txt
/home/user/report.txt
```

第一行是链接里原样保存的相对路径，第二行是把它相对于链接所在目录解析后得到的绝对路径。

**用 -v 显示错误信息**

读取一个不存在的链接时，-v 会把失败原因打印出来。

```bash
readlink -v no_such_link
echo $?
```

输出：

```
readlink: failed to readlink 'no_such_link': No such file or directory
1
```

错误说明指出 readlink 操作失败及原因是文件不存在，随后的 1 表示命令没有成功。

**用 -q 抑制错误信息**

-q 让失败的命令保持安静，只通过退出状态反映结果。

```bash
readlink -q no_such_link
echo $?
```

输出：

```
1
```

这次没有出现任何错误文字，只有退出状态 1 表明读取失败，在脚本里可以用它做静默判断。

**用 -z 安全处理含空格的目标**

-z 把每条结果以空字符结尾，配合 xargs -0 就能正确处理带空格的路径。

```bash
ln -s "my report.txt" space_link
readlink -z space_link | xargs -0 -I{} echo "目标为 {}"
```

输出：

```
目标为 my report.txt
```

目标路径 my report.txt 中含有空格，若用换行分隔可能被拆成两段，而空字符分隔让 xargs -0 把它作为一个完整参数交给后面的命令。
