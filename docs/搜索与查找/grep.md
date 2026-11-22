# grep

## 功能

在文件中搜索匹配指定模式的行并输出

## 基本用法

```bash
grep [选项] 模式 [文件...]
```

grep 的工作方式是一行一行地扫描输入，把每行内容和给定的模式相比较，凡是有某一行符合模式，就把这一行原样打印出来。模式可以是最普通的文字，比如 grep error log.txt 找出含 error 的那些行，也可以是描述共同特征的表达式，用来匹配一类内容。如果不指定文件，grep 会从标准输入读取数据，因此它能很自然地接在管道后面过滤别的命令产生的输出，例如 ps aux | grep nginx 从进程列表里筛出和 nginx 有关的进程。

模式默认按基本正则表达式来解释，也就是说除了普通字符，还能用少量元字符描述规则，比如用 ^ 表示行首、用 $ 表示行尾、用 . 表示任意单个字符。加上 -i 可以忽略大小写，加上 -v 则反过来输出不含模式的行，加上 -n 会在每行结果前标出它在文件中的行号。这些开关可以叠加使用，组合出几乎任意你需要的筛选方式。

一次给出多个文件时，grep 会在结果前自动加上文件名，方便知道每行来自哪个文件；只搜一个文件时则不加。想改变这种默认行为，可以用 -H 强制带文件名、用 -h 强制不带。遇到目录时 grep 默认会跳过，想深入子目录逐层搜索需要用 -r 或 -R，再配合 --include、--exclude 限定只看某些后缀的文件，就能在整棵目录树里高效定位代码或配置。

还有一个在脚本里非常重要的特性：grep 用退出码表达结果——找到匹配返回 0，没找到返回 1，发生错误返回 2。脚本可以据此判断某个关键词是否出现、日志里是否有错误，从而决定后续流程怎么走。需要提醒的是，模式或文件名里含有空格、通配符、$ 之类特殊字符时要用引号包住，否则会被 shell 提前展开或拆开，导致搜索结果和预期不符。

## 常用选项

- `-i`，`--ignore-case`：忽略模式与输入内容的大小写差异。搜 error 时也能匹配 ERROR、Error。还有一个过时的同义写法 -y。

- `--no-ignore-case`：不忽略大小写，这是默认状态，写出来主要用于抵消前面出现过的 -i。

- `-v`，`--invert-match`：反转匹配含义，输出所有不含模式的行。常用来剔除注释、空行或调试信息，例如 grep -v '^#' config.conf 过滤掉以 # 开头的注释行。

- `-w`，`--word-regexp`：只把模式作为完整单词来匹配，单词字符指字母、数字和下划线。搜 app 时不会命中 apple 里的 app。若同时用了 -x，此项不再起作用。

- `-x`，`--line-regexp`：要求整行内容与模式完全一致才算匹配，而不是行内包含即可。

- `-c`，`--count`：不列出匹配的行，改为输出每个文件各有多少行匹配。配合 -v 时统计的是不匹配的行数。

- `--color[=WHEN]`，`--colour[=WHEN]`：把匹配到的文本高亮显示，方便肉眼定位。WHEN 可取 always、never、auto，单独写 --color 等价于 --color=auto，颜色细节由 GREP_COLORS 环境变量控制。

- `-l`，`--files-with-matches`：不输出匹配的行，只列出含有匹配内容的文件名，并且找到第一个匹配就停止读取该文件，所以只想知道哪些文件命中时它很快。

- `-L`，`--files-without-match`：与 -l 相反，列出没有任何匹配内容的文件名。

- `-m num`，`--max-count=num`：每个文件最多选出 num 行后就停止。num 为 0 表示立即停止，-1 表示不限制（默认）。配合 -c 时计数不会超过 num。

- `-o`，`--only-matching`：只打印每行中真正匹配到的那部分，而不是整行，每个匹配片段单独占一行。提取 IP、邮箱、数字等片段时非常有用。

- `-q`，`--quiet`，`--silent`：静默模式，不往标准输出写任何内容，一旦发现匹配就立即以状态 0 退出。适合在脚本里只做判断、不要输出的场景。

- `-s`，`--no-messages`：抑制因文件不存在或不可读而产生的错误消息。注意它只压掉提示信息，退出码仍然是 2。

- `-b`，`--byte-offset`：在每行结果前加上该行在文件中的字节偏移量，从 0 开始计数；配合 -o 时给出的是匹配片段本身的偏移。

- `-H`，`--with-filename`：强制在每行结果前打印文件名。搜索多个文件时这已是默认行为，搜单个文件或标准输入时用它把文件名补上。

- `-h`，`--no-filename`：不在结果前打印文件名。搜索单个文件时这是默认行为，搜索多个文件时用它把文件名去掉。

- `--label=LABEL`：把来自标准输入的数据当成名为 LABEL 的文件来显示文件名，常和 -H 一起用在管道场景。

- `-n`，`--line-number`：在每行结果前加上该行在文件中的行号，从 1 开始计数。

- `-T`，`--initial-tab`：在行内容前补一个制表符，让 -H、-n、-b 等前缀和正文对齐，输出更整齐。

- `-Z`，`--null`：文件名之后用 NUL 字节分隔而不是换行，便于和 find -print0、sort -z、xargs -0 配合，正确处理含空格或特殊字符的文件名。

- `-u`，`--unix-byte-offsets`：按 Unix 风格报告字节偏移，即把回车符 CR 当作不存在来计算，主要用于 MS-DOS/MS-Windows 平台，在其他平台上通常看不出效果。

- `-A num`，`--after-context=num`：除了匹配行，再打印它后面 num 行的内容，称为后导上下文。

- `-B num`，`--before-context=num`：除了匹配行，再打印它前面 num 行的内容，称为前导上下文。

- `-C num`，`--context=num`，`-num`：在匹配行的前后各打印 num 行内容。单独写一个数字如 -2 等价于 -C 2。

- `--group-separator=string`：使用上下文选项时，用自定义字符串替代不同结果块之间默认的 -- 分隔线。

- `--no-group-separator`：使用上下文选项时，不在不同结果块之间打印分隔线。

- `-a`，`--text`：把二进制文件当作文本文件来处理，等价于 --binary-files=text。

- `--binary-files=type`：控制如何对待被判定为二进制的文件，type 可取 binary（默认，只提示匹配不显示内容）、text（按文本处理，等价 -a）、without-match（视为无匹配，等价 -I）。

- `-D action`，`--devices=action`：当输入是设备、管道或套接字时如何处置，action 为 read 表示像普通文件一样读，skip 表示跳过。

- `-d action`，`--directories=action`：当输入是目录时如何处置，action 可取 read、skip、recurse，其中 recurse 等价于 -r。

- `--exclude=glob`：跳过名字符合 glob 的文件，递归搜索时也可以使用，支持 *、?、[] 等通配符。

- `--exclude-from=file`：从 file 中逐行读取要排除的文件名模式。

- `--exclude-dir=glob`：跳过名字符合 glob 的目录，常用来排除 .git、node_modules 这类目录。

- `-I`：把二进制文件视为不含匹配内容，等价于 --binary-files=without-match。

- `--include=glob`：只搜索名字符合 glob 的文件，例如 --include='*.c' 只搜 C 源文件。若与 --exclude 条件冲突，以最后匹配的规则为准。

- `-r`，`--recursive`：递归读取目录下的所有文件；跟随命令行上给出的符号链接，但递归过程中遇到的符号链接会跳过。

- `-R`，`--dereference-recursive`：递归读取目录下的所有文件，并且跟随遇到的每一个符号链接。

- `-e patterns`，`--regexp=patterns`：把 patterns 当作模式，可多次使用以指定多个模式，也可用换行分隔多个模式；当模式以减号开头时尤其要用它来避免歧义。

- `-f file`，`--file=file`：从 file 中逐行读取模式，每行一个；file 为 - 时从标准输入读取模式。空文件表示没有模式，因而不会匹配任何内容。

- `-G`，`--basic-regexp`：把模式解释为基本正则表达式，这是默认的解释方式。

- `-E`，`--extended-regexp`：把模式解释为扩展正则表达式，+ ? () {} | 等元字符无需反斜杠转义。

- `-F`，`--fixed-strings`：把模式当作固定的普通字符串，其中的正则元字符全部按字面理解。

- `-P`，`--perl-regexp`：把模式解释为 Perl 兼容正则表达式，功能最强，但需要系统提供支持。

- `--line-buffered`：对标准输出使用行缓冲，每输出一行就刷新，适合配合 tail -f 实时观察日志匹配。

- `-U`，`--binary`：在区分文本与二进制输入输出的系统上强制使用二进制方式读取，在多数 Unix 系统上没有效果。

- `-z`，`--null-data`：把输入和输出都视为由 NUL 字节分隔的“行”，而不是用换行符分行，适合处理特殊格式的数据。

- `--`：标志选项结束，其后的参数都当作普通参数和模式，即使以减号开头也不再被当成选项。

- `-V`，`--version`：打印 grep 的版本号后退出。

- `--help`：打印简要的用法说明与选项列表后退出。

grep 的基本正则表达式常用的元字符包括：^（匹配行首）、$（匹配行尾）、.（匹配任意单个字符）、*（匹配前一个字符零次或多次）、[]（匹配方括号内列出的任意一个字符，如 [abc] 或范围 [a-z]）、[^...]（匹配不在括号内的字符）、\（转义，让后面的元字符按字面理解）、\(\)（分组，基本正则中括号要加反斜杠）、\|（或者，基本正则中竖线要加反斜杠）、\{n,m\}（重复前面的字符 n 到 m 次，基本正则中花括号要加反斜杠）。其中 \< 和 \> 分别匹配单词的左边界和右边界，用来实现单词级别的锚定。

基本正则与扩展正则的主要区别在于元字符是否需要转义：在基本正则里，分组括号、竖线、花括号、问号和加号要写成 \(\)、\|、\{n,m\}、\?、\+ 才具有特殊含义；而在扩展正则（grep -E）里，这些符号直接写成 ()、|、{n,m}、?、+ 即可，无需反斜杠，反而更简单直观。反过来，基本正则里直接写 {n,m} 通常被当成普通字符。

## 常用用法示例

**在单个文件中搜索关键词**

最基本的用法，把含有指定文字的行找出来。这里先生成一个水果清单，再从中找出 apple。

```bash
printf 'apple\nbanana\nApple pie\norange\ngrape\napricot\n' > fruit.txt
grep apple fruit.txt
```

输出：

```
apple
```

只有第一行含有小写的 apple，注意第三行的 Apple 因为首字母大写，默认不会被匹配到。

**忽略大小写搜索**

加上 -i 后不再区分大小写，Apple 和 apple 都会被找出。

```bash
grep -i apple fruit.txt
```

输出：

```
apple
Apple pie
```

**显示匹配行的行号**

加上 -n 会在每行结果前标出行号，格式为“行号:匹配行”，行号从 1 开始。

```bash
grep -n apple fruit.txt
```

输出：

```
1:apple
```

这一行可以拆成两段理解：冒号前的 1 是行号，表示内容位于文件第一行；冒号后的 apple 是实际匹配到的那一行内容。也就是说，单文件搜索时输出格式是“行号:匹配行”，并没有文件名。

**搜索多个文件并显示行号**

一次给出多个文件时，grep 会自动在结果前加上文件名，格式变为“文件名:行号:匹配行”。

```bash
printf 'apple juice\nbanana bread\ncherry cake\n' > file1.txt
printf 'Apple pie\nbanana split\ndate shake\n' > file2.txt
grep -n banana file1.txt file2.txt
```

输出：

```
file1.txt:2:banana bread
file2.txt:2:banana split
```

以第一行为例，用冒号分成三段：file1.txt 是文件名，说明结果来自这个文件；2 是行号，表示在第二行；banana bread 是匹配到的整行内容。正因为搜索多个文件时会自动带出文件名，所以格式比单文件时多出最前面那一段。若觉得文件名多余，可以用 -h 去掉。

**去掉文件名前缀**

在搜索多个文件时加上 -h，就只保留行号和内容，不再显示文件名。

```bash
grep -n -h banana file1.txt file2.txt
```

输出：

```
2:banana bread
2:banana split
```

和上一个例子对比，最前面的 file1.txt、file2.txt 消失了，这正是 -h 的作用。反过来，搜单个文件时若想强制显示文件名，可以用 -H。

**反向匹配，输出不含关键词的行**

加上 -v 后结果被反转，输出的是不含 apple 的行。

```bash
grep -v apple fruit.txt
```

输出：

```
banana
Apple pie
orange
grape
apricot
```

注意 Apple pie 里的大写 Apple 因为与小写 apple 不匹配，所以也出现在了结果中。

**统计匹配的行数**

加上 -c 只输出每个文件的匹配行数，不列出具体内容。

```bash
grep -c apple fruit.txt
```

输出：

```
1
```

**只输出匹配到的部分**

加上 -o 不再打印整行，只把真正匹配到的片段单独输出。下面的模式表示 cat 后面跟任意个数字。

```bash
printf 'cat123 dog456 cat789\n' | grep -o 'cat[0-9]*'
```

输出：

```
cat123
cat789
```

原来三个词在同一行里，加上 -o 后只抽出符合模式的 cat123 和 cat789，每个片段各占一行，dog456 因为不符合被丢弃。

**按完整单词匹配**

加上 -w 要求模式是独立的单词，不能只是别的单词的一部分。

```bash
grep -w app fruit.txt
```

没有任何输出。因为清单里虽然有 apple 和 Apple，但 app 只是它们的一部分，并不是独立出现的单词，所以 -w 把它们全都排除了。

**按整行完全匹配**

加上 -x 要求整行内容与模式完全相同。

```bash
grep -x apple fruit.txt
```

输出：

```
apple
```

只有内容恰好就是 apple 的那一行被选中，Apple pie、apricot 等都不算，因为它们的整行内容和 apple 并不完全一致。

**用行首和行尾锚定**

^ 表示行首，$ 表示行尾，把模式夹在中间就能要求整行精确匹配，或者只匹配出现在特定位置的内容。

```bash
grep -n '^apple' fruit.txt
grep -n 'e$' fruit.txt
```

输出依次为：

```
1:apple
```

和

```
1:apple
3:Apple pie
4:orange
5:grape
```

第一条命令要求行首就是 apple，因此只有第 1 行命中。第二条命令要求以字母 e 结尾，apple、Apple pie（pie 以 e 结尾）、orange、grape 都符合。注意模式里含有 ^ 和 $，要用单引号包住，避免被 shell 特殊处理。

**用点号和星号做模糊匹配**

. 匹配任意一个字符，星号表示它前面的字符可以重复零次或多次，两者搭配能描述很灵活的规则。模式 a.*e 表示以 a 开头、中间经过任意内容、最后以 e 结尾。

```bash
grep -n 'a.*e' fruit.txt
```

输出：

```
1:apple
4:orange
5:grape
```

这三行都以 a 开头、以 e 结尾，中间可以是任意多个字符，因此都被匹配到。

**用字符类匹配一组字符**

方括号表示匹配其中任意一个字符，[Aa] 表示大写 A 或小写 a 都可以。

```bash
grep -n '^[Aa]' fruit.txt
```

输出：

```
1:apple
3:Apple pie
6:apricot
```

这三行分别以小写 a 或大写 A 开头，都被选出。字符类还支持范围写法如 [a-z]、[0-9]，以及取反写法 [^abc]。

**基础正则与扩展正则的重复写法对比**

在基本正则里，表示重复次数的花括号要写成 \{n,m\}；加上 -E 启用扩展正则后，直接写 {n,m} 即可。两者结果相同，但写法不同。

```bash
printf 'aa\na\naaa\n' | grep 'a\{2\}'
printf 'aa\na\naaa\n' | grep -E 'a{2}'
```

两条命令输出相同：

```
aa
aaa
```

a\{2\}（扩展正则里写作 a{2}）表示字符 a 连续出现至少 2 次，所以 aa 和 aaa 命中，只有一个 a 的那行不命中。可以看到扩展正则省去了反斜杠，更简洁；+ ? () | 这些元字符在 -E 下同样无需转义。

**显示匹配行附近的上下文**

-A 看后面几行，-B 看前面几行，-C 看前后各几行。下面从日志里找 ERROR，并各看前后一行。

```bash
printf '2024-01-01 INFO System started\n2024-01-01 DEBUG Loading modules\n2024-01-01 ERROR Disk full\n2024-01-01 INFO Retrying\n2024-01-02 ERROR Connection lost\n2024-01-02 INFO Reconnected\n' > log.txt
grep -A2 ERROR log.txt
grep -B1 ERROR log.txt
grep -C1 ERROR log.txt
```

grep -A2 ERROR log.txt 的输出：

```
2024-01-01 ERROR Disk full
2024-01-01 INFO Retrying
2024-01-02 ERROR Connection lost
2024-01-02 INFO Reconnected
```

每个 ERROR 行后面都附带了 2 行。grep -B1 ERROR log.txt 的输出：

```
2024-01-01 DEBUG Loading modules
2024-01-01 ERROR Disk full
2024-01-01 INFO Retrying
2024-01-02 ERROR Connection lost
```

每个 ERROR 行前面都附带了 1 行。grep -C1 ERROR log.txt 的输出：

```
2024-01-01 DEBUG Loading modules
2024-01-01 ERROR Disk full
2024-01-01 INFO Retrying
2024-01-02 ERROR Connection lost
2024-01-02 INFO Reconnected
```

前后各附带 1 行。当两个结果块之间隔着较远的不匹配内容时，grep 会用一行 -- 把它们分隔开；这里因为命中比较密集、上下文相互重叠，所以合并成了一整块，没有出现分隔线。排障时想看清错误的来龙去脉，-C 非常顺手。

**列出包含或不包含关键词的文件名**

-l 只列出有匹配的文件名，-L 列出没有匹配的文件名，都不显示具体内容。

```bash
printf 'nothing here\njust text\n' > file3.txt
grep -l banana file1.txt file2.txt file3.txt
grep -L banana file1.txt file2.txt file3.txt
```

第一段输出：

```
file1.txt
file2.txt
```

第二段输出：

```
file3.txt
```

三个文件里，file1.txt 和 file2.txt 含 banana，被 -l 列出；file3.txt 不含，被 -L 列出。

**递归搜索目录并按后缀过滤**

-r 深入子目录逐层搜索，--include 限定只看某些后缀的文件，--exclude 排除不要的目录或文件。

```bash
mkdir -p proj/sub
printf 'int main(void){}\n' > proj/a.c
printf 'int main(int c){}\n' > proj/b.c
printf 'int main is mentioned\n' > proj/notes.txt
printf 'int main(){}\n' > proj/sub/c.c
grep -rn --include='*.c' 'int main' proj
grep -rn --exclude='*.c' 'int main' proj
```

grep -rn --include='*.c' 的输出：

```
proj/a.c:1:int main(void){}
proj/b.c:1:int main(int c){}
proj/sub/c.c:1:int main(){}
```

只搜了三个 .c 文件，包括子目录 sub 里的 c.c，notes.txt 被排除。grep -rn --exclude='*.c' 的输出：

```
proj/notes.txt:1:int main is mentioned
```

正好相反，只剩非 .c 的 notes.txt。这种组合在整棵代码树里查找符号时很常用；也可以用 --exclude-dir='.git' 排除版本控制目录。-R 和 -r 类似，区别在于 -R 会跟随递归过程中遇到的符号链接。

**用多个模式或从文件读取模式**

-e 可以指定多个模式，-f 把模式写在一个文件里逐行读取，两者也能配合使用。

```bash
grep -e apple -e grape fruit.txt
printf 'apple\ngrape\n' > pats.txt
grep -f pats.txt fruit.txt
```

两条命令输出相同：

```
apple
grape
```

只要一行命中 apple 或 grape 任意一个模式就会被输出。当模式很多、或者模式以减号开头时，用 -f 或 -e 比在命令行上一长串写更清晰可靠。

**让匹配内容高亮显示**

--color 会把匹配到的部分用颜色标出来，肉眼定位特别快。

```bash
grep --color=auto apple fruit.txt
```

在终端上，输出到屏幕的 apple 一词会以醒目的颜色高亮显示，其余文字保持原样。写成 --color=auto 时只有输出到终端才着色，重定向到文件或管道时自动关闭，避免颜色控制码混进数据里；若想无论如何都着色可用 --color=always，可用 --color=never 明确关闭。

**静默判断与退出码**

-q 不输出内容，只通过退出码表达是否找到，配合 $? 就能在脚本里做判断。

```bash
grep -q apple fruit.txt; echo "找到:$?"
grep nomatch fruit.txt; echo "没找到:$?"
grep a /no/such/file 2>/dev/null; echo "出错:$?"
```

输出：

```
找到:0
没找到:1
出错:2
```

三个数字正是 grep 的退出码约定：找到匹配返回 0，没找到返回 1，发生错误返回 2。脚本里常见写法是 if grep -q 关键词 文件; then ... fi，据此判断某个配置或日志里是否出现了目标内容。-s 可以抑制文件不存在这类错误消息，但不会改变退出码，仍是 2。

**限制匹配的行数**

-m 让 grep 找到指定的行数后就停止，既能少输出结果，也能更早结束读取。

```bash
grep -m1 a fruit.txt
```

输出：

```
apple
```

第一行 apple 已经含字母 a，达到 -m1 的上限后 grep 立即停止，所以后面那些同样含 a 的行都不再看、也不输出。处理超大文件时，限制匹配数能明显加快速度。

**处理二进制文件**

面对含特殊字节的二进制文件，grep 默认只提示有一处匹配；-I 把它当作无匹配，-a 则强制按文本读取。

```bash
printf 'abc\000def\n' > bin.dat
grep def bin.dat
grep -I def bin.dat
grep -a def bin.dat | cat -v
```

第一段输出：

```
Binary file bin.dat matches
```

第二段（grep -I）没有输出，因为它把二进制文件视为不含匹配。第三段输出：

```
abc^@def
```

-a 强制按文本处理，于是整行被打印出来，其中 ^@ 是 cat -v 显示出来的 NUL 字节。搜索时若不想被二进制文件干扰，可以加 -I 或用 --exclude 把它们排除。

**输出前缀与分隔符控制**

-b 给出字节偏移，-H 强制带文件名，-T 让前缀与正文对齐，-Z 用 NUL 分隔文件名，便于与 xargs 配合。

```bash
grep -b banana fruit.txt
grep -b -o apple fruit.txt
grep -H banana file1.txt
grep -nT apple fruit.txt
```

各命令输出依次为：

```
6:banana
```

```
0:apple
```

```
file1.txt:banana bread
```

```
 1:	apple
```

第一行里 6 表示 banana 所在行的起始字节偏移是 6（前面 apple 占 5 个字节再加一个换行符），这一点从“apple\n”共 6 字节可以算出。第二行配合 -o 后，0 是匹配片段 apple 本身的偏移，因为 apple 就在文件最开头。第三行说明单文件搜索时 -H 也能强制显示文件名。第四行里 -T 在行号前缀后补了一个制表符，使正文 apple 对齐到下一个制表位，前缀和正文之间看着更整齐。多个前缀同时出现时，顺序固定为文件名、行号、字节偏移，与选项书写顺序无关。

-Z 把文件名后的分隔符换成 NUL 字节。例如 grep -lZ banana file1.txt file2.txt | cat -v 的输出呈现为：

```
file1.txt^@file2.txt^@
```

这里的 ^@ 代表一个 NUL 字节。正因为文件名中即使有空格也不会与 NUL 冲突，这种输出可以安全地交给 xargs -0 处理。-u 则只在特定平台上改变字节偏移的计算方式（忽略 CR 字符），在普通 Linux 环境里通常看不出差别。
