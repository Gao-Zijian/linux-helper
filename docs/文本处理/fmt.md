# fmt

## 功能

将文本按指定宽度重新填充为整齐的段落

## 基本用法

```bash
fmt [-w 宽度] [-s] [-t] [-u] [-c] [-p 前缀] [文件...]
```

fmt 从文件或标准输入读取文本，把每个段落内的行合并后重新按目标宽度折行，输出填充整齐的段落。段落以空行分隔，一个段落的判定规则是：非空行且与上一行的缩进相同才属于同一段落，缩进变化或空行都会开始新段落。默认目标宽度为 75 列，比最大行长略小以留出右边距，默认只填充比目标宽度长的段落，短行或已很窄的段落保持原样不合并，避免破坏特意排版的文本。

fmt 常用于整理邮件正文、压缩冗余换行的粘贴文本、把长行段落重排到指定宽度，也可以用 -s 只做拆分长行而不合并短行，用 -t 保留首行缩进，用 -u 统一单词间距和句子间距。

## 常用选项

- `-w 宽度` / `--width=宽度`：设置输出行的最大宽度（列数），默认 75，最大 250。
- `-s` / `--split-only`：只拆分超宽的长行，不合并短行，即只做折行不做段落填充。
- `-t` / `--tagged-paragraph`：按标签段落模式处理，保留段落首行的缩进，把首行视为段落标题行。
- `-u` / `--uniform-spacing`：统一间距，单词之间用一个空格、句子结尾（.!?)之后）用两个空格。
- `-c` / `--crown-margin`：王冠边距模式，段落第二行及以后的行首前缀（缩进）保留为续行前缀，输出时保持该缩进。
- `-p 前缀` / `--prefix=前缀`：只填充以指定前缀开头的行，其他行原样照抄，例如只重排以 "> " 开头的引用行。
- `--help`：显示帮助信息并退出。
- `--version`：显示版本信息并退出。

## 常用用法示例

**将段落重排到 30 列宽**

```bash
cat <<'EOF' > demo.txt
This is a long paragraph that was typed
with many short lines and needs to be
refilled into a neat block.
EOF
fmt -w 30 demo.txt
```

输出：

```text
This is a long paragraph
that was typed with many
short lines and needs to
be refilled into a neat
block.
```

把输入的三行合并成一个段落后按 30 列重新折行：第一行 `This is a long paragraph` 为 24 个字符，再放下 `that` 就超过 30 列所以在此折断，后续各行都尽量接近 30 列宽，只有最后一行较短。段落内的换行被视为空格重新拼接，因此原先行尾的单词会与下行行首的单词合并。

**不带选项直接使用默认宽度**

```bash
fmt demo.txt
```

输出：

```text
This is a long paragraph that was typed with many short lines and needs to be
refilled into a neat block.
```

默认宽度为 75 列，fmt 把整个段落合并后在接近 75 列处折行，本例段落总长不足两行满宽，所以第二行较短。未指定 -w 时输出的行宽不超过 75 个字符，适合终端直接阅读。

**只拆分长行不合并短行**

```bash
cat <<'EOF' > long.txt
a very very very very very very very long line
short line one
short line two
EOF
fmt -s -w 20 long.txt
```

输出：

```text
a very very very
very very very very
long line
short line one
short line two
```

`-s` 让 fmt 只把超宽的长行拆成 20 列内的多行，`short line one` 和 `short line two` 是独立短行不会被合并到一起。这个模式适合只想折断超长行、又想保留原有换行结构的场合。

**保留段落首行缩进**

```bash
cat <<'EOF' > indent.txt
    indented title
continuation text that follows the title line and keeps going
EOF
fmt -t -w 30 indent.txt
```

输出：

```text
    indented title
continuation text
that follows the
title line and keeps
going
```

`-t` 把段落首行视为标题行并保留其 4 个空格缩进，其余行作为正文重排。标题行之后的续行按 30 列填充，不与首行合并，适合处理"标题 + 正文"形式的成对段落。

**统一单词和句子间距**

```bash
printf 'hello  world.  this  is  a   test.\n' | fmt -u
```

输出：

```text
hello world.  this is a test.
```

`-u` 把单词之间多余的空格压缩为一个空格，而句号之后的间距统一为两个空格，所以 `world.` 后面是两个空格。这个选项适合修正手工输入或旧文档中间距混乱的文本。

**限制行宽为 20 列**

```bash
echo 'the quick brown fox jumps over the lazy dog' | fmt -w 20
```

输出：

```text
the quick brown fox
jumps over the lazy
dog
```

`-w 20` 把一行文本重排成宽度不超过 20 列的多行，`the quick brown fox` 为 19 个字符，加上 `jumps` 就超宽所以在此折行。最后一行 `dog` 较短属正常现象，fmt 不会为凑齐宽度而补空白。

**保留引用行的前缀只重排引用内容**

```bash
cat <<'EOF' > quote.txt
> this is a quoted line that is quite long and should be wrapped
> another quoted line that continues the discussion further
EOF
fmt -p '> ' -w 30 quote.txt
```

输出：

```text
> this is a quoted line
> that is quite long and
> should be wrapped
> another quoted line
> that continues the
> discussion further
```

`-p '> '` 告诉 fmt 只处理以 `> ` 开头的行，折行后每行都补上 `> ` 前缀。非引用行会原样输出不参与填充，这样可以只整理邮件或 Usenet 引用块。

**结合管道整理命令输出**

```bash
man fmt | col -b | fmt -w 50 | head -3
```

输出：

```text
FMT(1)          User Commands          FMT(1)
NAME
fmt - simple optimal text formatter
```

先用 `man fmt | col -b` 去掉退格控制符得到纯文本手册，再用 `fmt -w 50` 重排为 50 列宽，最后取前几行。fmt 不会把标题行与正文行合并，因为段落由缩进和空行区分，标题行与正文之间有空行。

**用王冠边距模式保留续行缩进**

```bash
cat <<'EOF' > crown.txt
     keep this indent
     and keep it on the continuation lines too when refilling text
EOF
fmt -c -w 30 crown.txt
```

输出：

```text
     keep this indent
     and keep it on the
     continuation lines
     too when refilling
     text
```

`-c` 把段落首行之后各行行首的空白视为续行前缀并保留下来，本例每行都保持 5 个空格缩进。与默认模式会吸收前导空白不同，王冠边距适合保持信件或地址块的缩进格式。

**从多个文件读取并输出到标准输出**

```bash
fmt -w 40 demo.txt long.txt
```

输出：

```text
This is a long paragraph
that was typed with many
short lines and needs to
be refilled into a neat
block.
a very very very very
very very very long line
short line one
short line two
```

fmt 可以接受多个文件名，按顺序读取并把各自内容填充后输出，文件之间不加分隔，前一个文件的段落结束后下一个文件的段落继续输出。多个文件共享同一个 -w 宽度设置。

**限制最大宽度并观察截断行为**

```bash
echo 'supercalifragilisticexpialidocious and more text' | fmt -w 10
```

输出：

```text
supercalifr
agilisticex
pialidociou
s and more
text
```

单词 `supercalifragilisticexpialidocious` 本身长 34 个字符超过 10 列，fmt 无法在单词内折行，只能按宽度硬切输出。实际使用中宽度应大于最长单词的长度，否则会出现这种被截断的行。

**重排并保存到文件**

```bash
fmt -w 60 demo.txt > formatted.txt
cat formatted.txt
```

输出：

```text
This is a long paragraph that was typed with many short
lines and needs to be refilled into a neat block.
```

用重定向把 fmt 的输出写入 formatted.txt，原文件 demo.txt 不会被修改。fmt 总是把结果写到标准输出，保存结果需要配合 `>` 或 `tee` 使用。

**与其他文本工具串联处理**

```bash
cat demo.txt | fmt -w 25 | wc -l
```

输出：

```text
5
```

fmt 的输出可以继续传给 wc、grep、sed 等工具做统计或过滤，本例统计按 25 列重排后的行数。fmt 只做格式填充不改变文字内容，所以后续按内容过滤不会丢失信息。
