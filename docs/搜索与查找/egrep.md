# egrep

## 功能

用扩展正则表达式搜索文件中匹配的行

## 基本用法

```bash
egrep [选项] 模式 [文件...]
```

egrep 的行为完全等同于 grep 加上 -E 选项，也就是用扩展正则表达式来解释模式。可以把它理解成 grep 的一个便捷入口：写 egrep '模式' 文件 和写 grep -E '模式' 文件 是同一回事，很多系统里 egrep 本身就是调用 grep 并自动带上 -E 的一个封装。因此它支持的所有输出控制选项、退出码规则都和 grep 一致，区别只在于模式按哪套正则语法来解析。

扩展正则表达式相比基本正则表达式最大的便利，是几个常用元字符不需要再加反斜杠转义。在 grep 的基本正则里，分组要写成 \(...\)，或者要写成 \|，重复次数要写成 \{n,m\}，问号和加号要写成 \?、\+；到了 egrep 里，这些符号直接写成 (...)、|、{n,m}、?、+ 就具有特殊含义，写法更简洁，也更接近多数编程语言里的正则习惯。^、$、.、*、[] 这些元字符在两套语法里含义相同。

正因为这种"元字符直接可用"的特性，egrep 特别适合写稍微复杂一点的匹配规则，比如用 | 表示"或者"、用 () 把一部分模式分组后整体重复、用 {n,m} 精确控制重复次数。查找 IP 地址、邮箱地址、带可选后缀的单词这类场景，用 egrep 写出来的模式往往比基本正则短一大截，可读性也更好。

使用时的注意点和 grep 一样：模式里含有空格或 |、()、$ 这类对 shell 有特殊意义的字符，要用单引号把整个模式包起来，否则还没传给 egrep 就会被 shell 拆开或替换。另外 egrep 已经默认启用扩展正则，所以再显式写 -E 不会有额外效果；如果某次反而想按固定字符串匹配，不能靠在它上面加 -F 来实现——那样会触发匹配器冲突的错误，而应改用 grep -F 或 fgrep。

## 常用选项

egrep 的选项与 grep 完全一致，下面列出最常用的那些。

- `-i`，`--ignore-case`：忽略模式与输入的大小写差异。

- `-v`，`--invert-match`：反转匹配，输出所有不含模式的行。

- `-n`，`--line-number`：在每行结果前加上行号，格式为“行号:匹配行”；搜多个文件时自动再加上文件名，变成“文件名:行号:匹配行”。

- `-c`，`--count`：不列出匹配行，只输出每个文件匹配了多少行；配合 -v 则统计不匹配的行数。

- `-o`，`--only-matching`：只输出每行中真正匹配到的片段，每个片段单独占一行，提取 IP、邮箱、数字时很好用。

- `-l`，`--files-with-matches`：只列出含匹配内容的文件名，不显示具体行。

- `-L`，`--files-without-match`：只列出不含匹配内容的文件名。

- `-w`，`--word-regexp`：只把模式作为完整单词匹配，单词字符为字母、数字和下划线。

- `-x`，`--line-regexp`：要求整行内容与模式完全一致才算匹配。

- `-A num`，`--after-context=num`：额外输出匹配行之后 num 行。

- `-B num`，`--before-context=num`：额外输出匹配行之前 num 行。

- `-C num`，`--context=num`：额外输出匹配行前后各 num 行。

- `-e patterns`，`--regexp=patterns`：指定一个或多个模式，可重复使用，模式以减号开头时尤其要用它。

- `-f file`，`--file=file`：从 file 中逐行读取模式，每行一个。

- `-m num`，`--max-count=num`：每个文件最多匹配 num 行后就停止。

- `-q`，`--quiet`，`--silent`：静默模式，不输出内容，找到匹配就以状态 0 退出。

- `-s`，`--no-messages`：抑制文件不存在或不可读时的错误消息。

- `-r`，`--recursive`：递归搜索目录下的文件；-R，--dereference-recursive 还会跟随符号链接。

- `-H`，`--with-filename`：强制在结果前显示文件名；-h，--no-filename 则强制不显示。

- `-Z`，`--null`：文件名后用 NUL 字节分隔，便于配合 xargs -0 处理特殊文件名。

- `--color[=WHEN]`：把匹配文本高亮显示，WHEN 可取 always、never、auto。

- `-F`，`--fixed-strings`：按固定字符串解释模式，此时元字符都按字面匹配。但要注意 egrep 本身已固定为扩展正则，再指定 -F 会报“conflicting matchers specified”并以状态 2 退出，并不能切换成功；确实需要固定字符串搜索时应直接用 grep -F 或 fgrep。

- `-E`，`--extended-regexp`：声明使用扩展正则，这对 egrep 来说本就是默认行为，显式写出没有额外作用。

- `-P`，`--perl-regexp`：改用 Perl 兼容正则，功能更强，但需要系统支持 PCRE。

- `-V`，`--version`：打印版本信息后退出；--help：打印用法说明后退出。

扩展正则表达式的元字符包括：^（行首）、$（行尾）、.（任意单个字符）、*（前一字符零次或多次）、+（前一字符一次或多次）、?（前一字符零次或一次）、{n}、{n,}、{n,m}（前一字符重复指定次数）、[]（字符集合）、[^...]（取反字符集合）、()（分组）、|（或者）、\（转义，让后面的元字符按字面理解）。注意在扩展正则里，{、}、(、) 等符号若想匹配它们的字面形式，需要用反斜杠转义；这与基本正则恰好相反。

## 常用用法示例

**用 egrep 做最基本的搜索**

对于不含元字符的普通文字，egrep 的搜索效果和 grep 完全一样。

```bash
printf 'apple\nbanana\napple pie\norange\n' | egrep apple
```

输出：

```
apple
apple pie
```

**用花括号控制重复次数**

{n,m} 表示前面的字符重复 n 到 m 次，这是扩展正则的写法，无需反斜杠。

```bash
printf 'a\naa\naaa\naaaa\n' | egrep 'a{2,3}'
```

输出：

```
aa
aaa
aaaa
```

a{2,3} 要求连续出现 2 到 3 个 a。aa 符合，aaa 符合，aaaa 因为其中含有连续三个 a 的子串，同样被匹配到。注意匹配是按"行内是否含有符合规则的子串"来判断的，并不要求整行恰好是三个 a。

**用加号表示一次或多次**

+ 要求它前面的字符至少出现一次。

```bash
printf 'ac\nabc\nabbc\n' | egrep 'ab+c'
```

输出：

```
abc
abbc
```

ab+c 中的 b+ 表示一个或多个 b，所以 abc（一个 b）和 abbc（两个 b）都匹配，而 ac 因为没有 b 被排除。

**用问号表示零次或一次**

? 允许它前面的字符出现零次或一次，常用来匹配可带可不带的部分。

```bash
printf 'color\ncolour\ncolouur\n' | egrep 'colou?r'
```

输出：

```
color
colour
```

colou?r 中的 u? 表示 u 可有可无，于是美式 color（无 u）和英式 colour（一个 u）都命中，而 colouur（两个 u）超出上限，不匹配。

**用竖线表示或者**

| 把多个候选模式连在一起，任何一项命中即可。

```bash
printf 'cat\ndog\nbird\n' | egrep 'cat|dog'
```

输出：

```
cat
dog
```

只要行内出现 cat 或 dog 任意一个就会被输出，bird 两个都不含，被排除。竖线在 shell 里是管道符号，所以整个模式必须用单引号包住。

**用圆括号分组**

括号把一部分模式组合成一个整体，可以对这个整体再用 +、* 等量词。

```bash
printf 'abab\ncdcd\nabcd\n' | egrep '(ab)+'
```

输出：

```
abab
abcd
```

(ab)+ 表示字符串 ab 作为一个整体重复一次或多次。abab 是两个 ab 相连，abcd 以 ab 开头，都符合；cdcd 不含 ab，被排除。如果不用括号写成 ab+，含义会变成"a 后面跟一个或多个 b"，结果就完全不同了。

**用行首行尾锚定整行**

^ 和 $ 分别把模式锚定到行首和行尾，两者结合可要求整行完全符合某种格式。

```bash
printf 'abc\n123\n1a2\n' | egrep '^[0-9]+$'
```

输出：

```
123
```

^[0-9]+$ 要求整行从头到尾全是数字。123 符合，abc 和 1a2 因为含有非数字字符被排除。

**扩展正则与基本正则的写法对比**

这是 egrep 最关键的价值：同样的规则，在基本正则里要写反斜杠，在扩展正则里直接写元字符。

```bash
printf 'a\naa\naaa\n' | grep 'a{2}'
printf 'a\naa\naaa\n' | grep -E 'a{2}'
printf 'a\naa\naaa\n' | egrep 'a{2}'
```

第一段 grep 'a{2}' 没有输出，因为基本正则把 {2} 当成普通字符，几乎无人匹配。第二段和第三段输出相同：

```
aa
aaa
```

可以看到 grep -E 与 egrep 的结果完全一致，而直接写 a{2} 只有在扩展正则下才表示"重复两次"。同理，基本正则里的 \(...\)、\|、\?、\+ 在 egrep 中写作 (...)、|、?、+。

**匹配 IP 地址**

结合字符集合、花括号重复和分组，可以描述点分四段的数字格式。

```bash
printf 'ip=192.168.1.1\nip=10.0.0.1\nname=abc\nip=999.1.1.1\n' | egrep -o '[0-9]{1,3}(\.[0-9]{1,3}){3}'
```

输出：

```
192.168.1.1
10.0.0.1
999.1.1.1
```

这个模式可以拆成几段理解：[0-9]{1,3} 匹配一段 1 到 3 位的数字；(\.[0-9]{1,3}){3} 表示"一个点加一段数字"这个组合再重复三次，合起来就是四段数字用点隔开。前面的 ip= 等内容不在模式内，所以配合 -o 只抽出了地址本身，name=abc 因为不是数字格式被跳过。需要注意：这个模式只校验每段的位数，并不检查数值是否在 0 到 255 之间，所以 999.1.1.1 也会被算作匹配。要严格校验 IP 还需要更复杂的模式或专门的工具。

**匹配邮箱地址**

邮箱由用户名、@ 符号和域名组成，各段都可以用字符集合加量词描述。

```bash
printf 'user@example.com\nbad@@example\nfoo.bar+tag@mail.co.uk\nnot-an-email\n' | egrep -o '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
```

输出：

```
user@example.com
foo.bar+tag@mail.co.uk
```

模式分为四段：[A-Za-z0-9._%+-]+ 匹配用户名，允许字母、数字以及点、下划线、百分号、加号、减号；@ 是字面符号；[A-Za-z0-9.-]+ 匹配域名主体；\. 匹配那个字面点号；[A-Za-z]{2,} 匹配至少两个字母的顶级域。user@example.com 和带加号标签的 foo.bar+tag@mail.co.uk 都符合，而 bad@@example 结构不对、not-an-email 根本没有 @，都被排除。同样地，这只是格式上的粗略匹配，并不保证地址真实存在。

**只提取匹配到的片段**

配合 -o 可以把长行里的目标内容单独抽出来，每个结果一行。

```bash
printf 'ip 1.2.3.4 host 5.6.7.8\n' | egrep -o '[0-9]+(\.[0-9]+){3}'
```

输出：

```
1.2.3.4
5.6.7.8
```

原来两个地址挤在同一行，加上 -o 后被拆成两行单独输出，便于进一步处理或统计。

**忽略大小写与反向筛选**

-i 让大小写不再敏感，-v 把结果反转，这两个选项和 grep 的用法一致。

```bash
printf 'Error\nerror\nINFO\n' | egrep -i 'error'
printf 'Error\nerror\nINFO\n' | egrep -vi 'error'
```

第一段输出：

```
Error
error
```

第二段输出：

```
INFO
```

-i 让 Error 和 error 都命中；再加上 -v 后，输出变成不含 error 的行，也就是 INFO。

**显示行号并搜索多个文件**

和 grep 一样，多文件时结果会自动带出文件名。

```bash
printf 'apple juice\nbanana bread\n' > a.txt
printf 'Apple pie\nbanana split\n' > b.txt
egrep -n 'banana|apple' a.txt b.txt
```

输出：

```
a.txt:1:apple juice
a.txt:2:banana bread
b.txt:2:banana split
```

每行按“文件名:行号:匹配行”三段解读：a.txt 是来源文件，1、2 是行号，后面是完整内容。这里模式用了 |：a.txt 第一行含 apple、第二行含 banana，都命中；b.txt 第一行是大写的 Apple，与小写模式 apple 不匹配，因此只有第二行的 banana split 入选。可见大小写敏感同样作用于扩展正则。

**用扩展元字符组合做精确匹配**

把 + 和 ? 等元字符组合起来，可以表达更细的规则。

```bash
printf 'abc\nabcdef\nabbbcdef\n' | egrep 'ab+c?def'
```

输出：

```
abcdef
abbbcdef
```

ab+c?def 中 b+ 表示一个或多个 b，c? 表示 c 可有可无。abcdef 是一个 b 加一个 c，abbbcdef 是三个 b 加一个 c，都符合；abc 没有 def 后缀，被排除。

**统计匹配的行数**

-c 只给出数量，不显示具体内容。

```bash
printf 'a\naa\naaa\naaaa\n' | egrep -c 'a{2}'
```

输出：

```
3
```

含至少两个连续 a 的行有 aa、aaa、aaaa 共三行，所以结果是 3。

**按单词和整行匹配**

-w 要求独立单词，-x 要求整行完全一致，这两个选项与正则元字符可以搭配使用。

```bash
printf 'cat\ncatch\ncat nap\n' | egrep -w 'cat'
printf 'cat\ncatch\ncat nap\n' | egrep -x 'cat'
```

第一段输出：

```
cat
cat nap
```

第二段输出：

```
cat
```

-w 下 cat 作为独立单词出现在第一行和第三行，而 catch 里的 cat 只是词的一部分，被排除。-x 下只有整行恰好是 cat 的第一行符合。

**查看匹配行附近的上下文**

-A、-B、-C 的用法和 grep 完全相同。

```bash
printf 'INFO start\nERROR disk full\nINFO retry\nERROR net down\nINFO done\n' | egrep -C1 'ERROR'
```

输出：

```
INFO start
ERROR disk full
INFO retry
ERROR net down
INFO done
```

每个 ERROR 行的前后各带一行上下文。由于命中频繁、上下文块相互重叠，这里合并成一整块输出；若两处命中相隔较远，grep 会用一行 -- 把不同的上下文块分开。

**指定多个模式或从文件读取模式**

-e 和 -f 在 egrep 中同样可用，模式本身仍按扩展正则解释。

```bash
printf 'apple\nbanana\ngrape\n' | egrep -e '^app' -e 'banana'
printf '^apple$\nbanana\n' > pats.txt
printf 'apple\nbanana\ngrape\n' | egrep -f pats.txt
```

第一段输出：

```
apple
banana
```

两个模式 ^app 和 banana 之间仍是"或者"的关系：apple 以 app 开头，命中第一个模式；banana 命中第二个模式；grape 两者都不符，被排除。模式里的 ^ 依然按扩展正则的锚定含义解释。

第二段输出：

```
apple
banana
```

pats.txt 中每行是一个模式，^apple$ 用锚定精确匹配 apple，banana 则按普通文字匹配，两行都被选出，-f 让模式集中写在文件里，便于管理大量规则。

**静默判断与退出码**

egrep 的退出码规则与 grep 一致，可在脚本中据此判断。

```bash
printf 'apple\nbanana\n' | egrep -q 'apple'; echo "找到:$?"
printf 'apple\nbanana\n' | egrep -q 'grape'; echo "没找到:$?"
```

输出：

```
找到:0
没找到:1
```

找到匹配返回 0，没找到返回 1，发生错误返回 2。配合 -q 不产生任何输出，只靠退出码表达结果，正是脚本里做条件判断的理想方式。

**匹配器冲突的注意事项**

egrep 已经固定为扩展正则，不能再叠加 -F 切换成固定字符串匹配，强行指定只会报错。

```bash
printf 'a.c\nabc\n' | egrep -F 'a.c'; echo "退出码:$?"
printf 'a.c\nabc\n' | grep -F 'a.c'
```

第一段在标准错误上输出：

```
grep: conflicting matchers specified
```

退出码是 2，并且没有任何匹配结果。第二段改用 grep -F 后输出：

```
a.c
```

原因是从命令行传来的 -E 与 -F 是相互冲突的匹配器选项，同时出现就会报错。所以当确实需要按字面匹配普通字符串时，应直接使用 grep -F 或 fgrep，而不要在 egrep 上叠加 -F。
