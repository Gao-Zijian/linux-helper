# rev

## 功能

反转文件中每一行的字符顺序后输出

## 基本用法

```bash
rev [文件...]
```

rev 从文件或标准输入读取文本，把每一行的字符顺序整体反转后输出到标准输出，行与行之间的顺序保持不变，只反转行内字符。rev 按字节处理输入，对 ASCII 文本效果直观，对 UTF-8 多字节字符会按字节反转，可能导致中文等字符显示异常。rev 不修改原文件，只把结果写到标准输出。

rev 常用于检查回文字符串、配合 cut 从行尾向前截取字段、处理固定宽度的右侧对齐数据，或与其他文本工具组合实现按行尾方向的处理。

## 常用选项

- `--help`：显示帮助信息并退出。
- `--version`：显示版本信息并退出。

rev 本身没有功能选项，只接受文件名参数，省略文件名时从标准输入读取。

## 常用用法示例

**反转一行字符串**

```bash
echo 'hello world' | rev
```

输出：

```text
dlrow olleh
```

把 `hello world` 整体反转后变成 `dlrow olleh`：原来的最后一个字符 `d` 变成第一个，原来的空格仍处于中间位置，只是前后单词各自被翻转。rev 反转的是整行字节序列，不做任何分词处理。

**反转文件中的每一行**

```bash
cat <<'EOF' > demo.txt
abc
12345
Hello
EOF
rev demo.txt
```

输出：

```text
cba
54321
olleH
```

文件共 3 行，rev 逐行处理：`abc` 反转为 `cba`，`12345` 反转为 `54321`，`Hello` 反转为 `olleH`。行的排列顺序不变，第 1 行还是第 1 行，只是行内字符被翻转。

**配合 cut 从行尾截取字段**

```bash
echo 'file.tar.gz' | rev | cut -d. -f1 | rev
```

输出：

```text
gz
```

先用 rev 把 `file.tar.gz` 反转为 `zz.gat.elif`，再用 `cut -d. -f1` 取第一个 `.` 之前的部分得到 `zz`，最后再 rev 一次还原为 `gz`。这个三步组合等效于"取最后一个扩展名"，比 sed 或 awk 更简短。

**检查回文字符串**

```bash
echo 'racecar' | rev
```

输出：

```text
racecar
```

`racecar` 反转后与原文相同，是典型的回文字符串。可以用 `test "$(echo "$s" | rev)" = "$s"` 判断任意字符串是否为回文，rev 输出与原串相等即为回文。

**从右向左取每行的前 N 个字符**

```bash
echo '2024-06-15' | rev | cut -c1-2 | rev
```

输出：

```text
15
```

日期字符串反转后变为 `51-60-4202`，取前 2 个字符得到 `51`，再反转还原为 `15`，即原字符串的最后两位（日）。这个技巧可以避开复杂的正则，直接提取行尾固定长度的内容。

**反转含空格的多词行**

```bash
echo 'one two three' | rev
```

输出：

```text
eerht owt eno
```

整行反转后单词顺序和每个单词内部的字符都翻转了：`three` 变 `eerht`、`two` 变 `owt`、`one` 变 `eno`，空格位置也随之对调。如果只想反转单词顺序而不翻转单词本身，需要用 awk 或 tac 等其他工具。

**处理标准输入的管道数据**

```bash
printf 'line1\nline2\nline3\n' | rev
```

输出：

```text
1enil
2enil
3enil
```

rev 从管道读取三行输入并逐行反转：`line1` 反转为 `1enil`，`line2` 反转为 `2enil`，`line3` 反转为 `3enil`。rev 可以直接接入任何产生文本的命令的输出。

**反转数字字符串**

```bash
echo '1234567890' | rev
```

输出：

```text
0987654321
```

纯数字字符串按字符逐一翻转，`1` 移到末尾、`0` 移到开头。rev 不识别数值含义，只做字节序翻转，不会把它当作数字进行算术取反。

**保留多行文本的行序只反转行内内容**

```bash
cat <<'EOF' > multi.txt
first line
second line
third line
EOF
rev multi.txt
```

输出：

```text
enil tsrif
enil dnoces
enil driht
```

三行各自的字符被翻转，但行的先后顺序仍然是"first、second、third"对应的三行。rev 与 tac 不同，tac 反转行序而不反转行内字符，rev 反转行内字符而不改变行序。

**处理 Windows 换行符的行**

```bash
printf 'abc\r\n' | rev
```

输出：

```text
cba
```

输入行 `abc\r\n` 中 rev 会把 `\r` 也算作一个字节参与反转，反转结果是 `\rcba`，但 `\r` 是不可见的回车控制符，终端显示时看起来像 `cba` 后面跟着回车。处理 Windows 换行文件时建议先用 `tr -d '\r'` 去掉回车符再反转。

**与其他工具组合做对齐检查**

```bash
echo '    indented text' | rev | sed 's/^ *//' | rev
```

输出：

```text
indented text
```

先反转使行尾空格变成行首空格，用 sed 去掉行首空格，再反转还原，整体效果是删除行尾空白。这比直接用 sed 处理行尾空白更直观地展示了 rev 在"把行尾转换为行头"上的用途。

**反转含标点的句子**

```bash
echo 'Hello, world!' | rev
```

输出：

```text
!dlrow ,olleH
```

标点符号与普通字符一样参与反转：感叹号 `!` 移到行首，逗号 `,` 移到空格之后。rev 不区分标点和字母，全部按字节序翻转。
