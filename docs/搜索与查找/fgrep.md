# fgrep

## 功能

按固定字符串搜索文件并输出匹配的行

## 基本用法

```bash
fgrep [选项] 模式 [文件...]
```

fgrep 的行为完全等同于 grep 加上 -F 选项，也就是把模式当作固定的普通字符串来搜索。可以把它理解成 grep 的一个便捷入口：写 fgrep '文本' 文件 和写 grep -F '文本' 文件 是一回事，很多系统里 fgrep 本身就是调用 grep 并自动带上 -F 的一个封装。它支持的输出控制选项、退出码规则都和 grep 一致，差别只在于模式如何被解释——fgrep 里没有正则表达式这一层，模式里的每个字符都按它字面的样子去匹配。

这种"所见即所得"的匹配方式带来一个直接的好处：所有正则元字符在 fgrep 里都失去了特殊含义。点号 . 就是真正的句点，不再表示任意字符；星号 *、加号 +、问号 ?、方括号 []、花括号 {}、竖线 |、圆括号 ()、插入符 ^ 和美元符 $，全都被当成普通字符本身。因此当你要查找的内容恰好包含这些符号时，比如配置文件里的 IP、代码里的括号表达式、日志里带方括号的标签，用 fgrep 就不必费心写反斜杠去转义，也不必担心漏转义导致匹配出错。

在性能上，fgrep 也有优势。由于不需要把模式编译成正则表达式，并且内部针对固定串做了优化（特别是配合 -f 一次提供大量模式时，可以高效地同时查找），在搜索大量固定字符串的场景下，它通常比等价的正则搜索更快。要是你只是想找出某个确定的词或句子，而不需要任何模糊规则，fgrep 是更直接也更高效的选择。

使用时的注意点和其他 grep 家族命令一样：模式或文件名里含有空格、$ 之类对 shell 有特殊意义的字符，要用引号把模式包起来。另外 fgrep 已经固定为字符串匹配，不能再通过命令行选项改成正则模式——同时指定 -E 和 -F 这类相互冲突的匹配器会报错。确实需要正则表达式时，应改用 grep 或 egrep。

## 常用选项

fgrep 的选项与 grep 完全一致，下面列出最常用的那些。

- `-i`，`--ignore-case`：忽略模式与输入的大小写差异。

- `-v`，`--invert-match`：反转匹配，输出所有不含模式的行。

- `-n`，`--line-number`：在每行结果前加上行号，格式为“行号:匹配行”；搜多个文件时自动再加上文件名。

- `-c`，`--count`：不列出匹配行，只输出每个文件匹配了多少行；配合 -v 则统计不匹配的行数。

- `-o`，`--only-matching`：只输出每行中真正匹配到的片段。在 fgrep 中模式是固定串，所以输出的就是那个字符串本身，同一行出现多次会分行重复输出。

- `-l`，`--files-with-matches`：只列出含匹配内容的文件名，不显示具体行。

- `-L`，`--files-without-match`：只列出不含匹配内容的文件名。

- `-w`，`--word-regexp`：只把模式作为完整单词匹配，单词字符为字母、数字和下划线；固定串作为单词边界判断的依据。

- `-x`，`--line-regexp`：要求整行内容与模式完全一致才算匹配，而不是行内包含即可。

- `-A num`，`--after-context=num`：额外输出匹配行之后 num 行。

- `-B num`，`--before-context=num`：额外输出匹配行之前 num 行。

- `-C num`，`--context=num`：额外输出匹配行前后各 num 行。

- `-e patterns`，`--regexp=patterns`：指定一个或多个固定字符串模式，可重复使用；模式以减号开头时尤其要用它。

- `-f file`，`--file=file`：从 file 中逐行读取模式，每行作为一个固定字符串；这是利用 fgrep 速度优势的常见做法。

- `-m num`，`--max-count=num`：每个文件最多匹配 num 行后就停止。

- `-q`，`--quiet`，`--silent`：静默模式，不输出内容，找到匹配就以状态 0 退出。

- `-s`，`--no-messages`：抑制文件不存在或不可读时的错误消息。

- `-r`，`--recursive`：递归搜索目录下的文件；-R，--dereference-recursive 还会跟随符号链接。

- `-H`，`--with-filename`：强制在结果前显示文件名；-h，--no-filename 则强制不显示。

- `-Z`，`--null`：文件名后用 NUL 字节分隔，便于配合 xargs -0 处理特殊文件名。

- `--color[=WHEN]`：把匹配文本高亮显示，WHEN 可取 always、never、auto。

- `-F`，`--fixed-strings`：按固定字符串解释模式，这是 fgrep 本身已固定的行为，显式写出不改变结果。

- `-E`，`--extended-regexp`：声明使用扩展正则，这与 fgrep 的固定字符串模式冲突，同时指定会报“conflicting matchers specified”并以状态 2 退出。需要正则时请改用 grep -E 或 egrep。

- `-V`，`--version`：打印版本信息后退出；--help：打印用法说明后退出。

## 常用用法示例

**按固定字符串搜索**

最基本的用法，找出含有指定文字的行。

```bash
printf 'apple\nbanana\napple pie\norange\n' | fgrep apple
```

输出：

```
apple
apple pie
```

和 grep 搜索普通文字的效果一样，只要行内含有 apple 就会被输出。

**普通搜索与固定字符串搜索的对比**

这是理解 fgrep 的关键例子：同一个模式 a.c，用正则解释和按字面解释结果不同。

```bash
printf 'a.c\nabc\n' | grep 'a.c'
printf 'a.c\nabc\n' | fgrep 'a.c'
```

第一段 grep 'a.c' 的输出：

```
a.c
abc
```

在正则里点号 . 表示任意单个字符，所以 a.c 既匹配 a.c 本身，也匹配 abc。第二段 fgrep 'a.c' 的输出：

```
a.c
```

在 fgrep 里点号就是字面的句点，只有真正含有 a.c 的行才命中，abc 被排除。这就是"元字符按字面处理"的直观体现。

**方括号被当作普通字符**

正则里的 [abc] 表示 a、b、c 中任意一个字符，而在 fgrep 里它就是这三个字符连成的字符串。

```bash
printf 'a.c\nabc\na+c\na*c\n[abc]\n^abc$\nx.yz\nhello world\n' > meta.txt
fgrep '[abc]' meta.txt
```

输出：

```
[abc]
```

只有字面上就是 [abc] 的那一行被匹配，abc、a.c 等都不会因为"含有 a、b 或 c"而被误选。若用正则 grep '[abc]'，结果会完全不同。

**行首行尾符号被当作普通字符**

^ 和 $ 在正则里是锚点，在 fgrep 里只是两个普通符号。

```bash
fgrep '^abc$' meta.txt
```

输出：

```
^abc$
```

只有内容恰好包含字符序列 ^abc$ 的那一行命中，普通的 abc 行不会被当成"整行是 abc"而匹配。

**加号和星号被当作普通字符**

+ 与 * 在正则里是重复量词，在 fgrep 里按字面处理。

```bash
fgrep 'a+c' meta.txt
fgrep 'a*c' meta.txt
```

第一段输出：

```
a+c
```

第二段输出：

```
a*c
```

a+c 只匹配字面上带加号的那一行，不会像正则那样把 c 重复任意次；a*c 同理。这类模式若用正则写，往往还得先转义才得到字面效果，而 fgrep 直接写即可。

**忽略大小写搜索**

-i 让大小写不再敏感，模式里写小写也能命中大写内容。

```bash
printf 'A.C\na.c\n' | fgrep -i 'a.c'
```

输出：

```
A.C
a.c
```

不加 -i 时只有 a.c 命中，加上后 A.C 也符合要求。

**反向匹配，输出不含关键词的行**

-v 把结果反转。

```bash
printf 'a.c\nabc\n' | fgrep -v 'a.c'
```

输出：

```
abc
```

a.c 行被排除，剩下的 abc 行被输出。

**显示匹配行的行号**

加上 -n 会在结果前标出“行号:匹配行”。

```bash
printf 'a.c\nabc\na.c\n' | fgrep -n 'a.c'
```

输出：

```
1:a.c
3:a.c
```

冒号前的 1 和 3 是行号，表明这两处匹配分别位于第一行和第三行，冒号后是匹配到的整行内容。

**搜索多个文件并显示行号**

一次给出多个文件时，格式变为“文件名:行号:匹配行”。

```bash
printf 'abc\na.c\n' > f1.txt
fgrep -n 'a.c' f1.txt meta.txt
```

输出：

```
f1.txt:2:a.c
meta.txt:1:a.c
```

每行按三段解读：f1.txt 和 meta.txt 是文件名，2 和 1 是行号，最后是匹配内容。多文件时自动带出文件名，便于区分结果来源。

**统计匹配的行数**

-c 只输出每个文件的匹配数量。

```bash
printf 'a.c\nabc\na.c\n' | fgrep -c 'a.c'
```

输出：

```
2
```

含 a.c 的行有两行，所以结果为 2。

**只输出匹配到的字符串**

-o 把匹配到的部分单独拎出来，同一行出现多次就分行重复输出。

```bash
printf 'a.c x a.c\n' | fgrep -o 'a.c'
```

输出：

```
a.c
a.c
```

这一行里出现了两次 a.c，于是输出两行。因为 fgrep 的模式是固定串，所以抽出的内容就是模式本身，不会像正则那样出现长度不定的匹配。

**按整行完全匹配**

-x 要求整行内容与模式一模一样。

```bash
fgrep -x 'a.c' meta.txt
```

输出：

```
a.c
```

只有内容恰好是 a.c 的那一行符合，x.yz、a.c 出现在其他文字中间的情况都不算。

**按完整单词匹配**

-w 要求作为独立单词出现，不能是别的词的一部分。

```bash
printf 'hello world\nhello there\nsay hello\nhelloworld\n' | fgrep -w 'hello'
```

输出：

```
hello world
hello there
say hello
```

前三行里的 hello 是独立单词，helloworld 中的 hello 只是词的一部分，被排除。

**用多个模式或从文件读取模式**

-e 可指定多个固定串，-f 把模式逐行写进文件。一次给出大量固定串时，fgrep 的速度优势最明显。

```bash
printf 'a.c\na+c\n' > pats.txt
fgrep -n -f pats.txt meta.txt
printf 'a.c\nabc\na+c\n' | fgrep -e 'a.c' -e 'a+c'
```

第一段输出：

```
1:a.c
3:a+c
```

pats.txt 里每行一个模式，第 1 行的 a.c 和第 3 行的 a+c 被找出。第二段输出：

```
a.c
a+c
```

-e 连接的两个模式是"或者"关系，命中任意一个即可。这种"一次查很多确定字符串"的场景，比如从一大堆日志里筛出几十个关键错误码，正是 fgrep 最擅长、也最快的用法。

**列出包含或不包含关键词的文件**

-l 列出有匹配的文件名，-L 列出没有匹配的文件名。

```bash
printf 'xyz\n' > f2.txt
fgrep -l 'abc' f1.txt f2.txt
fgrep -L 'abc' f1.txt f2.txt
```

第一段输出：

```
f1.txt
```

第二段输出：

```
f2.txt
```

f1.txt 含 abc 被 -l 列出，f2.txt 不含被 -L 列出，都不显示具体行内容。

**静默判断与退出码**

-q 不产生输出，只靠退出码表达是否找到，便于脚本判断。

```bash
fgrep -q 'abc' f1.txt; echo "找到:$?"
fgrep -q 'nope' f1.txt; echo "没找到:$?"
```

输出：

```
找到:0
没找到:1
```

找到匹配返回 0，没找到返回 1，发生错误返回 2。脚本里可以写成 if fgrep -q '错误码' 日志; then ... fi，据此决定后续动作。

**匹配器冲突的注意事项**

fgrep 固定为字符串匹配，不能再叠加 -E 改成正则模式。

```bash
fgrep -E 'a.c' meta.txt; echo "退出码:$?"
grep -E 'a.c' meta.txt
```

第一段在标准错误上输出：

```
grep: conflicting matchers specified
```

退出码是 2，没有任何搜索结果。第二段改用 grep -E 后，模式 a.c 里的点号按正则解释，会匹配 a.c、abc 等更多内容。可见 -E 与 -F 属于互斥的匹配器，同时出现就会报错；需要正则时应当直接用 grep -E 或 egrep，而不是在 fgrep 上叠加选项。
