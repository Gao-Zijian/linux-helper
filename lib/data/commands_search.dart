import '../models/command.dart';

final List<LinuxCommand> searchCommands = [
  LinuxCommand(
    name: 'apropos',
    category: CategoryId.search,
    function: '按关键词在手册描述中搜索相关条目',
    basicUsage: '''```bash
apropos [选项] 关键词...
```

apropos 解决的是"我知道功能，但忘了命令叫什么"这类问题。它不去翻某一页手册，而是在所有手册页的简短描述中查找关键词，把命中的条目连同章节号和一句话描述列出来。例如 apropos printf 会列出 printf、fprintf、snprintf 等一大批相关条目，每行格式与 whatis 相同，都是"名字 章节 - 描述"。因为只检索索引数据库，查询速度很快。

关键词默认按正则表达式解释，且可以匹配页面名或描述中的任意位置。若给出多个关键词，默认只要命中其中任意一个就算匹配，属于"或"的关系；加上 -a 后则要求同时命中所有关键词，变成"与"的关系。加上 -e 会把关键词当作精确匹配，-w 则改用 shell 风格通配符。使用正则或通配符时，通常要给关键词加引号，以免 shell 先把特殊字符解释掉。

检索所用的数据库由 mandb 程序根据系统里的手册页建立，新装软件后若 apropos 查不到结果，以管理员身份运行 mandb 更新索引即可。与 whatis 只按名字查找不同，apropos 的核心是按描述内容查找，因此结果往往不止一条，同一概念可能同时出现在用户命令、库函数和配置文件的说明里。

还可以用 -s 把结果限制在某个章节，用 -l 避免长描述被终端宽度截断，从而更精确地筛选需要的条目。''',
    options: '''- `-e`, `--exact`：把每个关键词当作精确匹配，只对页面名或描述完全等于关键词的条目成立。例如 apropos -e printf 只列出名字或描述恰好是 printf 的条目，而不会带出 fprintf 之类。

- `-a`, `--and`：只显示同时匹配所有关键词的条目，默认是只要匹配任意一个关键词就显示。例如 apropos -a copy file 找出描述里同时包含 copy 和 file 的命令。

- `-s 列表`, `--sections=列表`, `--section=列表`：只在指定章节中搜索，列表用冒号或逗号分隔。例如 apropos -s 1 \u0027list directory\u0027 只查第 1 章的用户命令；列表项写成 3perl 这类带扩展名的形式时，只匹配该精确章节。

- `-l`, `--long`：不按终端宽度裁剪输出，保留完整描述。NAME 段写得较长时，默认输出会被截断，-l 便于脚本读取完整文本。

- `-r`, `--regex`：把每个关键词当作正则表达式，这是默认行为。匹配针对页面名和描述分别进行，可以命中其中任意部分，且不限于词边界。

- `-w`, `--wildcard`：把每个关键词当作含 shell 风格通配符的模式，分别匹配页面名和描述。若同时使用 -e，则要求展开后的模式匹配整个描述或页面名，否则也允许在描述的词边界处匹配。

- `-d`, `--debug`：打印调试信息，用于排查索引数据库或配置读取问题。

- `-v`, `--verbose`：打印更详细的警告信息，便于发现搜索过程中的异常。

- `-m 系统[,...]`, `--systems=系统[,...]`：搜索其他操作系统的手册页描述数据库，要连带本机数据库时需把 man 写进列表。该选项覆盖环境变量 SYSTEM。

- `-M 路径`, `--manpath=路径`：指定要搜索的手册页层级路径，覆盖环境变量 MANPATH；未设置时 apropos 依据 PATH 推导搜索路径。

- `-L 区域`, `--locale=区域`：临时覆盖由 setlocale 推断出的区域设置。该设置直到真正开始搜索页面时才生效，帮助信息等仍用初始区域显示。

- `-C 文件`, `--config-file=文件`：使用指定的用户配置文件代替默认的 ~/.manpath。

- `-?`, `--help`：打印帮助信息并退出；`--usage` 打印简短用法信息；`-V`, `--version` 显示版本信息。

apropos 与 `man -k` 查询同一套索引数据库，输出的内容与顺序一致，可以把它看作 man -k 的独立命令形式。

apropos 的退出状态与 whatis 一致：0 表示成功，1 表示用法或配置文件错误，2 表示运行错误，16 表示没有任何条目匹配。若设置了环境变量 POSIXLY_CORRECT，默认的搜索方式也是扩展正则，与现在的行为一致。''',
    examples: '''**按关键词搜索描述**

最常用用法，apropos 加关键词。

```bash
apropos printf
```

输出（因系统而异）：

```
asprintf (3)             - print to allocated string
dprintf (3)              - print to a file descriptor
fprintf (3)              - formatted output conversion
printf (1)               - format and print data
printf (3)               - formatted output conversion
snprintf (3)             - formatted output conversion
sprintf (3)              - formatted output conversion
vprintf (3)              - formatted output conversion
```

每行分三段：名字、括号里的章节号、连字符后的描述。出现多条结果说明"格式化输出"这一概念在系统里有多个实现，带 `printf` 字样的各项多为第 3 章的 C 库函数，而 `printf (1)` 是第 1 章的命令行工具；按需要选择后再用 `man 章节 名字` 查看详细手册。

**按关键词做精确匹配**

-e 只保留名字或描述恰好等于关键词的条目。

```bash
apropos -e printf
```

输出：

```
printf (1)               - format and print data
printf (3)               - formatted output conversion
```

与上例相比，asprintf、fprintf、snprintf 等都被排除了，只留下名字精确为 printf 的两个条目，分别来自第 1 章和第 3 章。

**要求同时匹配多个关键词**

-a 把默认的"或"关系改成"与"关系。

```bash
apropos -a copy file
```

输出：

```
cp (1)                   - copy files and directories
install (1)              - copy files and set attributes
```

两条结果的描述里都同时含 copy 和 file；若去掉 -a，`apropos copy file` 会返回所有描述含 copy 或含 file 的条目，数量会多得多。

**查看多个关键词的默认并集**

不带 -a 时多个关键词按"或"关系处理。

```bash
apropos copy file
```

输出片段：

```
cp (1)                   - copy files and directories
dd (1)                   - convert and copy a file
install (1)              - copy files and set attributes
rsync (1)                - fast, versatile, remote (and local) file-copying tool
wc (1)                   - print newline, word, and byte counts for each file
```

结果中 dd、rsync、wc 只含其中一个关键词也被列出，说明默认取并集；需要缩小范围时应加 -a。

**限定搜索章节**

-s 把结果限制在指定章节。

```bash
apropos -s 1 "list directory"
```

输出：

```
dir (1)                  - list directory contents
ls (1)                   - list directory contents
vdir (1)                 - list directory contents
```

只返回第 1 章的用户命令；若不指定 -s，同样的关键词还可能命中库函数或文件格式章节里的条目。

**用正则锚定精确词**

-r 允许使用完整的正则表达式语法。

```bash
apropos -r \u0027^gcc\$\u0027
```

输出：

```
gcc (1)                  - GNU C compiler
```

`^` 与 `\$` 把关键词锚定为完整单词，避免把 gcc-11 等一并列出；关键词要加引号，防止 shell 对括号等字符做解释。

**用通配符匹配**

-w 使用 shell 风格通配符。

```bash
apropos -w \u0027gcc*\u0027
```

输出（因系统而异）：

```
gcc (1)                  - GNU C compiler
gcc-11 (1)               - GNU C compiler
```

星号匹配任意后缀，因此带版本号的 gcc-11 也被找出；与正则相比，通配符写法更接近日常的文件名匹配习惯。

**查看未截断的长描述**

-l 保留完整描述文本。

```bash
apropos -l "print newline"
```

输出：

```
wc (1)                   - print newline, word, and byte counts for each file
```

在窄终端里默认输出可能被截断，加上 -l 后可看到以 `for each file` 结尾的完整描述，适合复制或写进脚本处理。

**指定手册搜索路径**

-M 覆盖默认的 MANPATH。

```bash
apropos -M /usr/local/share/man mytool
```

apropos 只在 /usr/local/share/man 下扫描索引，适合查找自行编译安装、未纳入系统默认路径的软件手册描述。

**临时指定查询语言**

-L 覆盖自动推断的区域设置。

```bash
apropos -L zh_CN.UTF-8 "目录"
```

若系统安装了中文手册及索引，会列出描述中含"目录"的条目；没有对应翻译时通常没有结果或回退到英文索引。

**打印调试信息**

-d 帮助排查查不到结果的原因。

```bash
apropos -d printf
```

输出片段（因系统而异）：

```
using \u0027/etc/manpath.config\u0027 as configuration file
found manpath /usr/share/man
searching in /var/cache/man/index.db
```

第一行指出读取的配置文件，第二行是解析出的手册搜索路径，第三行显示实际查询的索引数据库；当结果为空时，这些信息能判断是否路径或数据库出了问题。

**确认与 man -k 等价**

两条命令输出相同。

```bash
apropos printf
man -k printf
```

两者查询同一套索引数据库，列出的条目与顺序一致；apropos 是独立命令，man -k 则是 man 的搜索模式，按习惯选用即可。

**查询没有结果的关键词**

无匹配时返回特定退出码。

```bash
apropos zzzzznotfound; echo \$?
```

输出（因系统而异）：

```
zzzzznotfound: nothing appropriate.
16
```

退出状态 16 表示没有任何条目匹配。若本应存在的条目查不到，通常是索引未更新，以管理员身份运行 mandb 后重试。''',
  ),
  LinuxCommand(
    name: 'egrep',
    category: CategoryId.search,
    function: '用扩展正则表达式搜索文件中匹配的行',
    basicUsage: '''```bash
egrep [选项] 模式 [文件...]
```

egrep 的行为完全等同于 grep 加上 -E 选项，也就是用扩展正则表达式来解释模式。可以把它理解成 grep 的一个便捷入口：写 egrep \u0027模式\u0027 文件 和写 grep -E \u0027模式\u0027 文件 是同一回事，很多系统里 egrep 本身就是调用 grep 并自动带上 -E 的一个封装。因此它支持的所有输出控制选项、退出码规则都和 grep 一致，区别只在于模式按哪套正则语法来解析。

扩展正则表达式相比基本正则表达式最大的便利，是几个常用元字符不需要再加反斜杠转义。在 grep 的基本正则里，分组要写成 \\(...\\)，或者要写成 \\|，重复次数要写成 \\{n,m\\}，问号和加号要写成 \\?、\\+；到了 egrep 里，这些符号直接写成 (...)、|、{n,m}、?、+ 就具有特殊含义，写法更简洁，也更接近多数编程语言里的正则习惯。^、\$、.、*、[] 这些元字符在两套语法里含义相同。

正因为这种"元字符直接可用"的特性，egrep 特别适合写稍微复杂一点的匹配规则，比如用 | 表示"或者"、用 () 把一部分模式分组后整体重复、用 {n,m} 精确控制重复次数。查找 IP 地址、邮箱地址、带可选后缀的单词这类场景，用 egrep 写出来的模式往往比基本正则短一大截，可读性也更好。

使用时的注意点和 grep 一样：模式里含有空格或 |、()、\$ 这类对 shell 有特殊意义的字符，要用单引号把整个模式包起来，否则还没传给 egrep 就会被 shell 拆开或替换。另外 egrep 已经默认启用扩展正则，所以再显式写 -E 不会有额外效果；如果某次反而想按固定字符串匹配，不能靠在它上面加 -F 来实现——那样会触发匹配器冲突的错误，而应改用 grep -F 或 fgrep。''',
    options: '''egrep 的选项与 grep 完全一致，下面列出最常用的那些。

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

扩展正则表达式的元字符包括：^（行首）、\$（行尾）、.（任意单个字符）、*（前一字符零次或多次）、+（前一字符一次或多次）、?（前一字符零次或一次）、{n}、{n,}、{n,m}（前一字符重复指定次数）、[]（字符集合）、[^...]（取反字符集合）、()（分组）、|（或者）、\\（转义，让后面的元字符按字面理解）。注意在扩展正则里，{、}、(、) 等符号若想匹配它们的字面形式，需要用反斜杠转义；这与基本正则恰好相反。''',
    examples: '''**用 egrep 做最基本的搜索**

对于不含元字符的普通文字，egrep 的搜索效果和 grep 完全一样。

```bash
printf \u0027apple\\nbanana\\napple pie\\norange\\n\u0027 | egrep apple
```

输出：

```
apple
apple pie
```

**用花括号控制重复次数**

{n,m} 表示前面的字符重复 n 到 m 次，这是扩展正则的写法，无需反斜杠。

```bash
printf \u0027a\\naa\\naaa\\naaaa\\n\u0027 | egrep \u0027a{2,3}\u0027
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
printf \u0027ac\\nabc\\nabbc\\n\u0027 | egrep \u0027ab+c\u0027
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
printf \u0027color\\ncolour\\ncolouur\\n\u0027 | egrep \u0027colou?r\u0027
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
printf \u0027cat\\ndog\\nbird\\n\u0027 | egrep \u0027cat|dog\u0027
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
printf \u0027abab\\ncdcd\\nabcd\\n\u0027 | egrep \u0027(ab)+\u0027
```

输出：

```
abab
abcd
```

(ab)+ 表示字符串 ab 作为一个整体重复一次或多次。abab 是两个 ab 相连，abcd 以 ab 开头，都符合；cdcd 不含 ab，被排除。如果不用括号写成 ab+，含义会变成"a 后面跟一个或多个 b"，结果就完全不同了。

**用行首行尾锚定整行**

^ 和 \$ 分别把模式锚定到行首和行尾，两者结合可要求整行完全符合某种格式。

```bash
printf \u0027abc\\n123\\n1a2\\n\u0027 | egrep \u0027^[0-9]+\$\u0027
```

输出：

```
123
```

^[0-9]+\$ 要求整行从头到尾全是数字。123 符合，abc 和 1a2 因为含有非数字字符被排除。

**扩展正则与基本正则的写法对比**

这是 egrep 最关键的价值：同样的规则，在基本正则里要写反斜杠，在扩展正则里直接写元字符。

```bash
printf \u0027a\\naa\\naaa\\n\u0027 | grep \u0027a{2}\u0027
printf \u0027a\\naa\\naaa\\n\u0027 | grep -E \u0027a{2}\u0027
printf \u0027a\\naa\\naaa\\n\u0027 | egrep \u0027a{2}\u0027
```

第一段 grep \u0027a{2}\u0027 没有输出，因为基本正则把 {2} 当成普通字符，几乎无人匹配。第二段和第三段输出相同：

```
aa
aaa
```

可以看到 grep -E 与 egrep 的结果完全一致，而直接写 a{2} 只有在扩展正则下才表示"重复两次"。同理，基本正则里的 \\(...\\)、\\|、\\?、\\+ 在 egrep 中写作 (...)、|、?、+。

**匹配 IP 地址**

结合字符集合、花括号重复和分组，可以描述点分四段的数字格式。

```bash
printf \u0027ip=192.168.1.1\\nip=10.0.0.1\\nname=abc\\nip=999.1.1.1\\n\u0027 | egrep -o \u0027[0-9]{1,3}(\\.[0-9]{1,3}){3}\u0027
```

输出：

```
192.168.1.1
10.0.0.1
999.1.1.1
```

这个模式可以拆成几段理解：[0-9]{1,3} 匹配一段 1 到 3 位的数字；(\\.[0-9]{1,3}){3} 表示"一个点加一段数字"这个组合再重复三次，合起来就是四段数字用点隔开。前面的 ip= 等内容不在模式内，所以配合 -o 只抽出了地址本身，name=abc 因为不是数字格式被跳过。需要注意：这个模式只校验每段的位数，并不检查数值是否在 0 到 255 之间，所以 999.1.1.1 也会被算作匹配。要严格校验 IP 还需要更复杂的模式或专门的工具。

**匹配邮箱地址**

邮箱由用户名、@ 符号和域名组成，各段都可以用字符集合加量词描述。

```bash
printf \u0027user@example.com\\nbad@@example\\nfoo.bar+tag@mail.co.uk\\nnot-an-email\\n\u0027 | egrep -o \u0027[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}\u0027
```

输出：

```
user@example.com
foo.bar+tag@mail.co.uk
```

模式分为四段：[A-Za-z0-9._%+-]+ 匹配用户名，允许字母、数字以及点、下划线、百分号、加号、减号；@ 是字面符号；[A-Za-z0-9.-]+ 匹配域名主体；\\. 匹配那个字面点号；[A-Za-z]{2,} 匹配至少两个字母的顶级域。user@example.com 和带加号标签的 foo.bar+tag@mail.co.uk 都符合，而 bad@@example 结构不对、not-an-email 根本没有 @，都被排除。同样地，这只是格式上的粗略匹配，并不保证地址真实存在。

**只提取匹配到的片段**

配合 -o 可以把长行里的目标内容单独抽出来，每个结果一行。

```bash
printf \u0027ip 1.2.3.4 host 5.6.7.8\\n\u0027 | egrep -o \u0027[0-9]+(\\.[0-9]+){3}\u0027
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
printf \u0027Error\\nerror\\nINFO\\n\u0027 | egrep -i \u0027error\u0027
printf \u0027Error\\nerror\\nINFO\\n\u0027 | egrep -vi \u0027error\u0027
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
printf \u0027apple juice\\nbanana bread\\n\u0027 > a.txt
printf \u0027Apple pie\\nbanana split\\n\u0027 > b.txt
egrep -n \u0027banana|apple\u0027 a.txt b.txt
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
printf \u0027abc\\nabcdef\\nabbbcdef\\n\u0027 | egrep \u0027ab+c?def\u0027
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
printf \u0027a\\naa\\naaa\\naaaa\\n\u0027 | egrep -c \u0027a{2}\u0027
```

输出：

```
3
```

含至少两个连续 a 的行有 aa、aaa、aaaa 共三行，所以结果是 3。

**按单词和整行匹配**

-w 要求独立单词，-x 要求整行完全一致，这两个选项与正则元字符可以搭配使用。

```bash
printf \u0027cat\\ncatch\\ncat nap\\n\u0027 | egrep -w \u0027cat\u0027
printf \u0027cat\\ncatch\\ncat nap\\n\u0027 | egrep -x \u0027cat\u0027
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
printf \u0027INFO start\\nERROR disk full\\nINFO retry\\nERROR net down\\nINFO done\\n\u0027 | egrep -C1 \u0027ERROR\u0027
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
printf \u0027apple\\nbanana\\ngrape\\n\u0027 | egrep -e \u0027^app\u0027 -e \u0027banana\u0027
printf \u0027^apple\$\\nbanana\\n\u0027 > pats.txt
printf \u0027apple\\nbanana\\ngrape\\n\u0027 | egrep -f pats.txt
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

pats.txt 中每行是一个模式，^apple\$ 用锚定精确匹配 apple，banana 则按普通文字匹配，两行都被选出，-f 让模式集中写在文件里，便于管理大量规则。

**静默判断与退出码**

egrep 的退出码规则与 grep 一致，可在脚本中据此判断。

```bash
printf \u0027apple\\nbanana\\n\u0027 | egrep -q \u0027apple\u0027; echo "找到:\$?"
printf \u0027apple\\nbanana\\n\u0027 | egrep -q \u0027grape\u0027; echo "没找到:\$?"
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
printf \u0027a.c\\nabc\\n\u0027 | egrep -F \u0027a.c\u0027; echo "退出码:\$?"
printf \u0027a.c\\nabc\\n\u0027 | grep -F \u0027a.c\u0027
```

第一段在标准错误上输出：

```
grep: conflicting matchers specified
```

退出码是 2，并且没有任何匹配结果。第二段改用 grep -F 后输出：

```
a.c
```

原因是从命令行传来的 -E 与 -F 是相互冲突的匹配器选项，同时出现就会报错。所以当确实需要按字面匹配普通字符串时，应直接使用 grep -F 或 fgrep，而不要在 egrep 上叠加 -F。''',
  ),
  LinuxCommand(
    name: 'fgrep',
    category: CategoryId.search,
    function: '按固定字符串搜索文件并输出匹配的行',
    basicUsage: '''```bash
fgrep [选项] 模式 [文件...]
```

fgrep 的行为完全等同于 grep 加上 -F 选项，也就是把模式当作固定的普通字符串来搜索。可以把它理解成 grep 的一个便捷入口：写 fgrep \u0027文本\u0027 文件 和写 grep -F \u0027文本\u0027 文件 是一回事，很多系统里 fgrep 本身就是调用 grep 并自动带上 -F 的一个封装。它支持的输出控制选项、退出码规则都和 grep 一致，差别只在于模式如何被解释——fgrep 里没有正则表达式这一层，模式里的每个字符都按它字面的样子去匹配。

这种"所见即所得"的匹配方式带来一个直接的好处：所有正则元字符在 fgrep 里都失去了特殊含义。点号 . 就是真正的句点，不再表示任意字符；星号 *、加号 +、问号 ?、方括号 []、花括号 {}、竖线 |、圆括号 ()、插入符 ^ 和美元符 \$，全都被当成普通字符本身。因此当你要查找的内容恰好包含这些符号时，比如配置文件里的 IP、代码里的括号表达式、日志里带方括号的标签，用 fgrep 就不必费心写反斜杠去转义，也不必担心漏转义导致匹配出错。

在性能上，fgrep 也有优势。由于不需要把模式编译成正则表达式，并且内部针对固定串做了优化（特别是配合 -f 一次提供大量模式时，可以高效地同时查找），在搜索大量固定字符串的场景下，它通常比等价的正则搜索更快。要是你只是想找出某个确定的词或句子，而不需要任何模糊规则，fgrep 是更直接也更高效的选择。

使用时的注意点和其他 grep 家族命令一样：模式或文件名里含有空格、\$ 之类对 shell 有特殊意义的字符，要用引号把模式包起来。另外 fgrep 已经固定为字符串匹配，不能再通过命令行选项改成正则模式——同时指定 -E 和 -F 这类相互冲突的匹配器会报错。确实需要正则表达式时，应改用 grep 或 egrep。''',
    options: '''fgrep 的选项与 grep 完全一致，下面列出最常用的那些。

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

- `-V`，`--version`：打印版本信息后退出；--help：打印用法说明后退出。''',
    examples: '''**按固定字符串搜索**

最基本的用法，找出含有指定文字的行。

```bash
printf \u0027apple\\nbanana\\napple pie\\norange\\n\u0027 | fgrep apple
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
printf \u0027a.c\\nabc\\n\u0027 | grep \u0027a.c\u0027
printf \u0027a.c\\nabc\\n\u0027 | fgrep \u0027a.c\u0027
```

第一段 grep \u0027a.c\u0027 的输出：

```
a.c
abc
```

在正则里点号 . 表示任意单个字符，所以 a.c 既匹配 a.c 本身，也匹配 abc。第二段 fgrep \u0027a.c\u0027 的输出：

```
a.c
```

在 fgrep 里点号就是字面的句点，只有真正含有 a.c 的行才命中，abc 被排除。这就是"元字符按字面处理"的直观体现。

**方括号被当作普通字符**

正则里的 [abc] 表示 a、b、c 中任意一个字符，而在 fgrep 里它就是这三个字符连成的字符串。

```bash
printf \u0027a.c\\nabc\\na+c\\na*c\\n[abc]\\n^abc\$\\nx.yz\\nhello world\\n\u0027 > meta.txt
fgrep \u0027[abc]\u0027 meta.txt
```

输出：

```
[abc]
```

只有字面上就是 [abc] 的那一行被匹配，abc、a.c 等都不会因为"含有 a、b 或 c"而被误选。若用正则 grep \u0027[abc]\u0027，结果会完全不同。

**行首行尾符号被当作普通字符**

^ 和 \$ 在正则里是锚点，在 fgrep 里只是两个普通符号。

```bash
fgrep \u0027^abc\$\u0027 meta.txt
```

输出：

```
^abc\$
```

只有内容恰好包含字符序列 ^abc\$ 的那一行命中，普通的 abc 行不会被当成"整行是 abc"而匹配。

**加号和星号被当作普通字符**

+ 与 * 在正则里是重复量词，在 fgrep 里按字面处理。

```bash
fgrep \u0027a+c\u0027 meta.txt
fgrep \u0027a*c\u0027 meta.txt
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
printf \u0027A.C\\na.c\\n\u0027 | fgrep -i \u0027a.c\u0027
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
printf \u0027a.c\\nabc\\n\u0027 | fgrep -v \u0027a.c\u0027
```

输出：

```
abc
```

a.c 行被排除，剩下的 abc 行被输出。

**显示匹配行的行号**

加上 -n 会在结果前标出“行号:匹配行”。

```bash
printf \u0027a.c\\nabc\\na.c\\n\u0027 | fgrep -n \u0027a.c\u0027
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
printf \u0027abc\\na.c\\n\u0027 > f1.txt
fgrep -n \u0027a.c\u0027 f1.txt meta.txt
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
printf \u0027a.c\\nabc\\na.c\\n\u0027 | fgrep -c \u0027a.c\u0027
```

输出：

```
2
```

含 a.c 的行有两行，所以结果为 2。

**只输出匹配到的字符串**

-o 把匹配到的部分单独拎出来，同一行出现多次就分行重复输出。

```bash
printf \u0027a.c x a.c\\n\u0027 | fgrep -o \u0027a.c\u0027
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
fgrep -x \u0027a.c\u0027 meta.txt
```

输出：

```
a.c
```

只有内容恰好是 a.c 的那一行符合，x.yz、a.c 出现在其他文字中间的情况都不算。

**按完整单词匹配**

-w 要求作为独立单词出现，不能是别的词的一部分。

```bash
printf \u0027hello world\\nhello there\\nsay hello\\nhelloworld\\n\u0027 | fgrep -w \u0027hello\u0027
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
printf \u0027a.c\\na+c\\n\u0027 > pats.txt
fgrep -n -f pats.txt meta.txt
printf \u0027a.c\\nabc\\na+c\\n\u0027 | fgrep -e \u0027a.c\u0027 -e \u0027a+c\u0027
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
printf \u0027xyz\\n\u0027 > f2.txt
fgrep -l \u0027abc\u0027 f1.txt f2.txt
fgrep -L \u0027abc\u0027 f1.txt f2.txt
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
fgrep -q \u0027abc\u0027 f1.txt; echo "找到:\$?"
fgrep -q \u0027nope\u0027 f1.txt; echo "没找到:\$?"
```

输出：

```
找到:0
没找到:1
```

找到匹配返回 0，没找到返回 1，发生错误返回 2。脚本里可以写成 if fgrep -q \u0027错误码\u0027 日志; then ... fi，据此决定后续动作。

**匹配器冲突的注意事项**

fgrep 固定为字符串匹配，不能再叠加 -E 改成正则模式。

```bash
fgrep -E \u0027a.c\u0027 meta.txt; echo "退出码:\$?"
grep -E \u0027a.c\u0027 meta.txt
```

第一段在标准错误上输出：

```
grep: conflicting matchers specified
```

退出码是 2，没有任何搜索结果。第二段改用 grep -E 后，模式 a.c 里的点号按正则解释，会匹配 a.c、abc 等更多内容。可见 -E 与 -F 属于互斥的匹配器，同时出现就会报错；需要正则时应当直接用 grep -E 或 egrep，而不是在 fgrep 上叠加选项。''',
  ),
  LinuxCommand(
    name: 'find',
    category: CategoryId.search,
    function: '在目录树中递归遍历并按条件定位文件',
    basicUsage: '''```bash
find [-H] [-L] [-P] [路径...] [表达式]
```

find 会从一个或多个起始路径出发，一层一层地走进每个子目录，把遇到的每个文件都拿出来和表达式里的条件逐一比对，条件成立就把这个文件交给动作去处理。它的搜索是实时的，直接读取目录和文件的属性，所以结果反映当前磁盘上的真实状态。最简单的用法是只给一个路径，此时它会把该目录下的所有内容连同路径一起打印出来，一行一个。

表达式是 find 的核心，它由三样东西搭起来：测试用来判断文件的某项属性是否满足条件，比如名字是不是以 .log 结尾、大小是不是超过 100M、是不是最近七天改过；逻辑运算符把多个测试组合起来，支持与、或、非以及括号分组；动作决定对匹配到的文件做什么，默认是 -print，也就是把路径打印到屏幕。正因为测试、逻辑、动作能自由组合，find 既能做简单的"找出来"，也能做复杂的"找出来之后顺手处理掉"。

典型场景几乎贯穿日常运维：按文件名或扩展名找配置文件，按类型只找普通文件或只找目录，按修改时间找出最近产生的日志，按大小揪出撑爆磁盘的大文件，按属主或权限排查安全隐患。找到之后还可以直接对结果执行命令，比如批量改权限、批量压缩、批量删除过期备份，省去了手工逐个确认的麻烦。

用的时候有几个地方要留心。表达式里出现的通配符最好用引号包起来，例如 -name "*.log"，否则外层 shell 会先把星号展开成当前目录的文件列表，导致 find 收到的条件完全走样。数值条件里的加号和减号含义是"大于"和"小于"，不带符号才是"等于"，时间类的 n 通常按 24 小时计算。递归整个文件系统既慢又容易撞上没有权限的目录，先用 -maxdepth 限定层数往往能让搜索快很多。凡是要执行删除或批量修改，稳妥的做法是先把表达式原样配上 -print 跑一遍，确认列出的正是你想动的文件，再把动作换成真正执行的那个。''',
    options: '''- `-name 模式`：按文件名匹配，这里的名字指路径最后一段，不含目录部分。模式可以使用 shell 通配符，星号匹配任意字符、问号匹配单个字符、方括号匹配括号内任一字符。因为模式里常有通配符，务必用引号包住，避免被外层 shell 提前展开。这个测试区分大小写。

- `-iname 模式`：作用与 -name 相同，只是忽略大小写。查找扩展名时特别顺手，例如 -iname "*.JPG" 能把 jpg、JPG、JpG 都找出来。同样需要用引号保护模式。

- `-path 模式`：按完整路径匹配，匹配范围是从命令行给出的起始点开始算的整条路径，而不只是文件名。要匹配某个目录下的所有内容，通常写成 -path "./src/*" 这样的形式。注意它同样区分大小写，通配符里的斜杠会被当作普通字符正常参与匹配。

- `-ipath 模式`：忽略大小写版本的 -path，路径大小写不一致时也能匹配。在某些系统上也写作 -iwholename，含义相同，但可移植性稍差。

- `-regex 模式`：把整条路径当作正则表达式来匹配，默认使用 Emacs 风格的正则语法。它要求整条路径从头到尾整体匹配，而不是在路径里找子串，所以常常需要写成类似 ".*\\.txt\$" 的形式。需要更精确控制语法时，可用 -regextype 指定正则风格。

- `-iregex 模式`：忽略大小写版本的 -regex，其余行为一致。

- `-type 类型`：按文件类型筛选。常用取值有 f 表示普通文件、d 表示目录、l 表示符号链接、b 表示块设备、c 表示字符设备、p 表示命名管道、s 表示套接字。GNU 版本允许用逗号分隔多个类型，例如 -type f,d。做批量处理时加上 -type f 能避免误操作目录。

- `-size n[单位]`：按文件大小比较，数字后面的单位决定计量方式，常见的有 c 表示字节、k 表示 1024 字节、M 表示兆字节、G 表示吉字节，不带单位时默认以 512 字节块计算。尺寸会向上取整，所以 -size -1M 只匹配空文件，而 -size +100M 才是真正大于 100 兆的文件。加号表示大于，减号表示小于。

- `-mtime n`：按文件数据最后修改时间筛选，n 的单位是 24 小时。n 不带符号表示恰好在 n 天前修改，带减号表示 n 天以内，带加号表示超过 n 天。例如 -mtime -7 找出最近七天改过的文件，-mtime +30 找出一个月以上没动过的文件。注意小数部分会被忽略。

- `-atime n`：按文件最后访问时间筛选，计量方式与 -mtime 相同，同样支持加减号。很多文件系统出于性能考虑不会每次读取都更新访问时间，因此这个条件的准确性受挂载选项影响。

- `-ctime n`：按文件状态最后改变时间筛选，这里的改变指权限、属主、链接数等元数据变动，而不是文件内容修改。计量方式与前两个时间条件一致。

- `-mmin n`：与 -mtime 类似，但单位是分钟，适合做更精细的时间筛选，例如 -mmin -30 找出半小时内修改过的文件。对应的还有 -amin 和 -cmin，分别按访问时间和状态改变时间以分钟计量。

- `-newer 参照文件`：找出修改时间晚于指定参照文件的文件。它常用来做增量处理，比如找出比某个标记文件更新的所有文件。还有 -anewer 和 -cnewer 分别比较访问时间和状态改变时间，以及更灵活的 -newerXY，其中 X 和 Y 可取 a 访问时间、c 状态改变时间、m 修改时间、t 直接给出的时间字符串，例如 -newermt "2024-01-01" 表示修改时间晚于该日期。

- `-perm 权限`：按权限位筛选，写法决定匹配方式。直接写 -perm 644 要求权限位完全一致，-perm -664 表示指定的权限位全部置位即可，-perm /111 表示三者中任意一个置位即可。权限既可以用八进制数字，也可以用 u、g、o 加 r、w、x 的符号形式。老的 -perm +mode 写法已被废弃，应改用斜杠形式。

- `-user 用户名`：找出属主为指定用户的文件，用户名也可以用数字 UID 代替。对应的 -nouser 用来找出属主账号已被删除、只剩数字 UID 的孤儿文件。

- `-group 组名`：找出属组为指定组的文件，同样接受数字 GID。对应的 -nogroup 找出属组账号不存在的孤儿文件。

- `-uid n`：按数字用户 ID 筛选属主，适合在用户名不统一或账号已删除的场景下精确定位。

- `-gid n`：按数字组 ID 筛选属组，用法与 -uid 相同。

- `-empty`：找出空文件，也就是大小为 0 的普通文件，或者没有任何内容的空目录。清理日志和缓存时经常用到。

- `-links n`：按硬链接数量筛选，数字同样支持加减号表示大于和小于。查找有多个硬链接的文件或排查异常链接数时有用。

- `-fstype 类型`：限定文件所在的文件系统类型，例如 ext4、xfs、tmpfs。只在某些文件系统里搜索时，它比 -xdev 更精确。

- `-a`：逻辑与，也可写作长形式 -and。它连接两个条件，要求两边同时成立。不过相邻写两个测试本身就隐含"与"的关系，所以显式 -a 主要用来配合括号改善可读性。它的优先级高于 -o。

- `-o`：逻辑或，也可写作长形式 -or。连接两个条件，只要有一个成立即可。因为"-a 优先于 -o"这条规则，混用与或时几乎总要用括号把该先算的部分括起来，否则结果会和直觉不符。

- `-not`：对紧跟其后的条件取反，短写法是叹号 !。命令行里写 ! 时要用引号或反斜杠转义，避免被 shell 当成历史命令展开。它常用来排除某一类文件，例如排除所有备份文件。

- `\\( 表达式 \\)`：括号用来分组，强制改变条件的组合顺序。在 shell 中括号是特殊字符，必须写成 \\( 和 \\) 或用单引号把整段包住，才能让 find 真正收到括号字符而不是让 shell 去解释它。

- `-maxdepth n`：限制搜索深度，最多下降到起始点以下 n 层。-maxdepth 0 只处理起始点本身，-maxdepth 1 只处理起始点及其直接子项。把它放在表达式靠前的位置，可以显著减少遍历量。它属于全局选项，应写在路径之后、其他测试之前。

- `-mindepth n`：低于 n 层的地方不应用任何测试和动作。-mindepth 1 表示跳过起始点本身，只处理它下面的内容。和 -maxdepth 搭配能框定一个精确的层深区间。

- `-depth`：让 find 先处理目录里的内容，最后再处理目录本身，也就是自底向上的顺序。默认则是先处理目录再进入其中。做递归删除时这个顺序至关重要，因为要先删空目录里的内容才能删掉目录本身，-delete 会自动隐含它。

- `-prune`：当当前项是目录时，不再进入这个目录继续搜索。它常和 -path 配合，用来跳过整个无关目录树，例如 -path "./.git" -prune -o -print 会在打印时跳过 .git 目录。需要注意，一旦启用了 -depth 或 -delete，-prune 就不再生效。

- `-mount`：搜索时不跨越挂载点，到其他设备上的文件会被忽略。它和 -xdev 作用相近，细微差别在于某些实现里 -mount 连挂载点本身也不访问。

- `-xdev`：限制搜索只在起始点所在的同一个文件系统内进行，遇到挂载了其他分区的目录就不再深入。想避免搜进 /proc、/dev 或额外挂载的磁盘时非常实用。

- `-print`：把匹配到的完整路径打印到标准输出，每条一行。这是没有指定任何动作时的默认行为，但在混用 -o 等运算符时，显式写出 -print 往往更安全，否则默认动作可能只绑定到表达式的一部分上。

- `-print0`：和 -print 类似，但每条路径后面用空字符而不是换行结束。文件名可能包含空格、制表符甚至换行，用换行分隔会让后续处理错乱，空字符则不会出现在文件名里，因此它专门用于配合 xargs -0 安全传递结果。

- `-ls`：用类似 ls -dils 的详细格式列出每个匹配项，能看到 inode 号、占用块数、权限、链接数、属主、属组、大小和时间。想在不调用外部命令的情况下快速看清文件属性时很方便。

- `-exec 命令 \\;`：对每个匹配到的文件执行一次指定命令。命令里用一对花括号 {} 作为占位符，执行时会被替换成当前文件名；末尾必须用一个分号标记命令结束，而分号在 shell 里有特殊含义，所以要写成 \\; 或 \u0027;\u0027 来转义。花括号和分号之间要有空格，\\; 前面也要有空格。

- `-exec 命令 {} +`：把多个匹配文件一次性拼接到同一条命令行里执行，而不是每个文件单独执行一次。花括号只能出现一次，并且必须紧挨在加号之前。这种方式进程启动次数少、效率高，适合 rm、chmod 这类能接受多个参数的命令。

- `-ok 命令 \\;`：行为和 -exec 的单文件形式一样，但执行前会先把要运行的命令显示出来并询问用户，只有回答 y 才执行。删除或覆盖重要文件时，它提供了一道人工确认的防线，代价是文件多时交互很频繁。

- `-delete`：直接删除匹配到的文件。它隐含 -depth 效果，所以能正确删除目录树。这是一条不可逆的动作，风险很高，务必先用 -print 预览确认范围。另外它不能和 -prune 一起正常工作，删除非空目录也会失败，出错时 find 的最终退出码会非零。

- `-fprintf 文件 格式`：按自定义格式把结果写入指定文件，而不是打印到屏幕。格式串里可以用 %p 表示路径、%s 表示大小、%u 表示属主等占位符，末尾的 \\n 需要自己写上。输出文件即使没有匹配项也会被创建或清空，这是需要注意的副作用。

- `-printf 格式`：与 -fprintf 类似，但把格式化结果输出到标准输出，同样不会自动补换行。它比 -print 灵活得多，适合生成规整的清单。''',
    examples: '''**按文件名精确查找**

用 -name 加上引号包住的模式，在当前目录及其子目录里找出所有以 .conf 结尾的文件。

```bash
find . -name "*.conf"
```

输出：

```
./nginx/nginx.conf
./app/config/database.conf
./app/config/redis.conf
```

每一行都是匹配文件的路径，开头的 ./ 表示从当前目录开始。

**忽略大小写查找文件**

-iname 不区分大小写，适合扩展名写法不统一的场合。

```bash
find /home -iname "readme*"
```

输出：

```
/home/alice/README.md
/home/bob/ReadMe.txt
/home/docs/readme
```

三条结果的大小写各不相同，普通 -name 只会匹配其中符合精确大小写的那些。

**按完整路径查找**

-path 匹配的是整条路径，适合按目录层级定位特定位置的文件。

```bash
find . -path "./src/*/test_*.py"
```

输出：

```
./src/module_a/test_math.py
./src/module_b/test_string.py
```

模式里的星号可以跨越斜杠匹配中间的多级目录，这是 -path 与 -name 的重要区别。

**只查找普通文件**

加上 -type f 排除目录和链接，避免把同名目录混进结果。

```bash
find /etc -maxdepth 2 -type f -name "passwd*"
```

输出：

```
/etc/passwd
/etc/passwd-
```

如果去掉 -type f，任何同名目录也会被列出来。

**只查找目录**

-type d 把结果限定为目录，常用于统计或批量处理文件夹。

```bash
find . -type d -name "node_modules"
```

输出：

```
./web/node_modules
./web/admin/node_modules
```

**找出超过指定大小的大文件**

-size 配合加号找出大于阈值的文件，单位 M 表示兆字节。

```bash
find /var -type f -size +100M
```

输出：

```
/var/lib/mysql/ibdata1
/var/log/large_archive.log
```

-size 的结果按单位向上取整，要找真正大于 100 兆的文件必须用 +100M 而不是 100M。

**找出最近七天修改过的文件并查看详细信息**

这是最典型的组合用法：-type f 限定普通文件，-mtime -7 限定七天内修改，-exec 对每个结果执行 ls -l 显示详情。花括号代表当前文件，结尾的 \\; 表示命令到此结束。

```bash
find /var/log -type f -mtime -7 -exec ls -l {} \\;
```

输出：

```
-rw-r--r-- 1 root root  4096 Nov 20 03:14 /var/log/syslog
-rw-r----- 1 root adm  10240 Nov 18 12:33 /var/log/auth.log
-rw-r--r-- 1 root root    220 Nov 15 06:01 /var/log/dpkg.log
```

逐行解释：每一行都是一次 ls -l 的输出，对应一个符合条件的文件。第一段是权限位，如 -rw-r--r-- 表示属主可读写、其他人只读。后面的数字 1 是硬链接数。接着是属主和属组，如 root root、root adm。再往后的 4096、10240、220 是文件字节数。Nov 20 03:14 这类是最后修改时间，都落在最近七天内。最后一段是完整文件名。这里每个文件都单独启动了一次 ls，因为用的是 \\;。

**按分钟查找刚刚修改过的文件**

-mmin 以分钟为单位，适合比 -mtime 更精细的时效筛选。

```bash
find /tmp -type f -mmin -30
```

输出：

```
/tmp/session_8f3a.tmp
/tmp/upload_20241122.tmp
```

注意 -mmin -30 表示三十分钟以内，减号是"小于"的意思。

**找出比指定文件更新的文件**

-newer 把某个文件的时间戳当作参照，常用于增量备份前找出新产生的内容。

```bash
find /home -type f -newer /tmp/last_backup.stamp
```

输出：

```
/home/alice/notes.txt
/home/bob/project/new.py
```

这里列的是修改时间晚于 /tmp/last_backup.stamp 的文件。也可以用 -newermt "2024-11-01" 直接跟一个日期时间字符串作参照。

**按属主查找文件**

-user 按用户名筛选，是排查某个账号遗留文件的常用手段。

```bash
find /home -user alice -type f
```

输出：

```
/home/alice/.bashrc
/home/alice/notes/todo.txt
```

把 alice 换成数字也行，此时相当于 -uid 的效果。

**按权限查找文件**

-perm 配合斜杠可以找出设置了某类权限位的文件，这里找所有人可执行的文件。

```bash
find /usr/local/bin -type f -perm /111
```

输出：

```
/usr/local/bin/deploy.sh
/usr/local/bin/check_status
```

-perm /111 表示属主、属组、其他人这三类执行位中任意一个被置位即可。若要权限位完全等于 755，则写成 -perm 755。

**查找空文件和空目录**

-empty 同时覆盖大小为 0 的普通文件和没有任何条目的目录。

```bash
find . -empty
```

输出：

```
./logs/access.log
./cache
./tmp/placeholder
```

其中 access.log 是零字节文件，cache 和 placeholder 是空目录。

**按硬链接数查找**

-links 加上大于号找出拥有多个硬链接的文件。

```bash
find . -type f -links +1
```

输出：

```
./data/shared.dat
./backup/hardlinked.bin
```

这些文件至少有两个硬链接指向同一份数据，删除其中一个名字不会影响内容。

**组合多个条件并用括号分组**

-a 表示与、-o 表示或，括号用来明确谁先算。这里找出属于 alice 且以 .log 或 .txt 结尾的文件。

```bash
find /home -user alice -type f \\( -name "*.log" -o -name "*.txt" \\)
```

输出：

```
/home/alice/run.log
/home/alice/notes.txt
```

括号必须写成 \\( 和 \\) 转义，否则外层 shell 会试图解释它们。由于 -a 优先级高于 -o，不加括号的话"或"的条件会和 -user 错误地分开计算。

**排除特定目录**

用 -prune 配合 -path 把不想搜的目录整棵排除掉。

```bash
find . -path "./.git" -prune -o -type f -name "*.py" -print
```

输出：

```
./main.py
./src/utils.py
./tests/test_main.py
```

-prune 让 find 不再进入 .git 目录，-o 后面的条件负责打印其余路径。这里显式写出 -print 很重要，否则在混用 -o 时默认动作可能不会按预期作用到整条表达式。

**限制搜索深度**

-maxdepth 1 只看当前目录这一层，不再往子目录深入。

```bash
find /etc -maxdepth 1 -type f -name "*.conf"
```

输出：

```
/etc/ld.so.conf
/etc/nsswitch.conf
/etc/resolv.conf
```

子目录里同名的配置文件不会出现，这正是限定深度想要的效果。若改写成 -maxdepth 2，则会额外包含下一级子目录中的文件。

**只搜索起始目录以下而不含其本身**

-mindepth 1 跳过起始点自身，只处理它下面的内容。

```bash
find /var/log -mindepth 1 -maxdepth 1 -type d
```

输出：

```
/var/log/nginx
/var/log/apt
/var/log/journal
```

这条命令框定了恰好一层深的子目录，起始点本身被 -mindepth 排除。

**不跨文件系统搜索**

-xdev 把搜索限制在起始点所在的分区，避免误入其他挂载设备。

```bash
find / -xdev -type f -name "core" 2>/dev/null
```

输出：

```
/var/crash/core.1234
/opt/app/core
```

末尾的 2>/dev/null 把权限不足等报错丢掉。没有 -xdev 的话，搜索会进入 /proc、/sys 等虚拟文件系统，既慢又会产生大量干扰。

**对每个文件单独执行命令**

-exec 结尾的 \\; 表示对每个匹配文件分别启动一次命令，这里统计每个日志文件的行数。

```bash
find /var/log -type f -name "*.log" -exec wc -l {} \\;
```

输出：

```
   120 /var/log/syslog
    45 /var/log/auth.log
     8 /var/log/boot.log
```

花括号在每次执行时被换成具体文件名。因为用的是 \\;，wc 被调用了三次，每次只处理一个文件。

**把多个文件合并到一条命令里**

-exec ... + 把全部匹配文件一次性交给同一条命令，效率远高于逐个执行。

```bash
find /tmp -type f -name "*.tmp" -exec rm -f {} +
```

这条命令没有输出，但所有匹配的 .tmp 文件会被一次或少数几次 rm 调用删除干净。与 \\; 版本相比，rm 只启动了很少的次数。注意花括号只能出现一次，并且必须紧挨在加号前面。

**结合 print0 与 xargs 处理含空格的文件名**

-print0 用空字符分隔结果，xargs -0 按空字符读取，从而安全处理名字里带空格的文件。

```bash
find . -type f -name "*.txt" -print0 | xargs -0 grep -l "error"
```

输出：

```
./报告 最终版.txt
./notes/项目 说明.txt
```

这两个文件名都含空格，若换成普通的 -print 加默认 xargs，文件名会被空格拆成多个参数而查找失败。print0 与 xargs -0 必须成对使用。

**先预览再删除，避免误删**

-delete 不可逆，正确流程是先用 -print 看清楚，确认无误后再换成 -delete。

```bash
find /tmp -type f -name "*.tmp" -mtime +30 -print
find /tmp -type f -name "*.tmp" -mtime +30 -delete
```

第一条命令的输出：

```
/tmp/old_session.tmp
/tmp/cache_20241001.tmp
/tmp/upload_legacy.tmp
```

确认这些确实都是一个月前的临时文件后，才执行第二条命令真正删除。直接上 -delete 一旦条件写错，删掉的就是不该动的文件，而且无法撤销。

**执行前逐条询问确认**

-ok 会在处理每个文件前先问一句，适合文件数量不多但内容重要的场景。

```bash
find . -type f -name "*.bak" -ok rm {} \\;
```

输出：

```
< rm ... ./report.bak > ? y
< rm ... ./draft.bak > ? n
```

回答 y 才执行对应的 rm，回答 n 或其他内容则跳过当前文件。它相当于带人工确认的 -exec，安全性更高但需要逐个交互。

**用详细格式列出结果**

-ls 直接给出每个文件的完整属性，不必再逐个调用 ls。

```bash
find /etc -maxdepth 1 -type f -ls
```

输出：

```
   131073      4 -rw-r--r--   1 root     root         1512 Jan 10  2024 /etc/hosts
   131077      8 -rw-r--r--   1 root     root         5021 Mar  5  2024 /etc/services
   131081      4 -rw-r--r--   1 root     root          121 Nov  1 09:30 /etc/resolv.conf
```

每行字段依次是 inode 编号、占用块数、权限、硬链接数、属主、属组、字节大小、修改时间和完整路径。这些信息由 find 在遍历时直接取得。

**把结果按自定义格式写入文件**

-fprintf 把格式化后的结果保存到指定文件，便于生成清单交给别的程序使用。

```bash
find /home -type f -name "*.conf" -fprintf /tmp/conf_list.txt "%p %s 字节\\n"
cat /tmp/conf_list.txt
```

输出：

```
/home/alice/.config/app.conf 1024 字节
/home/bob/.config/editor.conf 512 字节
```

格式串里 %p 代表完整路径、%s 代表字节大小，\\n 代表换行。要留意的是，即使一个文件都没匹配到，/tmp/conf_list.txt 也会被创建并被清空。''',
  ),
  LinuxCommand(
    name: 'grep',
    category: CategoryId.search,
    function: '在文件中搜索匹配指定模式的行并输出',
    basicUsage: '''```bash
grep [选项] 模式 [文件...]
```

grep 的工作方式是一行一行地扫描输入，把每行内容和给定的模式相比较，凡是有某一行符合模式，就把这一行原样打印出来。模式可以是最普通的文字，比如 grep error log.txt 找出含 error 的那些行，也可以是描述共同特征的表达式，用来匹配一类内容。如果不指定文件，grep 会从标准输入读取数据，因此它能很自然地接在管道后面过滤别的命令产生的输出，例如 ps aux | grep nginx 从进程列表里筛出和 nginx 有关的进程。

模式默认按基本正则表达式来解释，也就是说除了普通字符，还能用少量元字符描述规则，比如用 ^ 表示行首、用 \$ 表示行尾、用 . 表示任意单个字符。加上 -i 可以忽略大小写，加上 -v 则反过来输出不含模式的行，加上 -n 会在每行结果前标出它在文件中的行号。这些开关可以叠加使用，组合出几乎任意你需要的筛选方式。

一次给出多个文件时，grep 会在结果前自动加上文件名，方便知道每行来自哪个文件；只搜一个文件时则不加。想改变这种默认行为，可以用 -H 强制带文件名、用 -h 强制不带。遇到目录时 grep 默认会跳过，想深入子目录逐层搜索需要用 -r 或 -R，再配合 --include、--exclude 限定只看某些后缀的文件，就能在整棵目录树里高效定位代码或配置。

还有一个在脚本里非常重要的特性：grep 用退出码表达结果——找到匹配返回 0，没找到返回 1，发生错误返回 2。脚本可以据此判断某个关键词是否出现、日志里是否有错误，从而决定后续流程怎么走。需要提醒的是，模式或文件名里含有空格、通配符、\$ 之类特殊字符时要用引号包住，否则会被 shell 提前展开或拆开，导致搜索结果和预期不符。''',
    options: '''- `-i`，`--ignore-case`：忽略模式与输入内容的大小写差异。搜 error 时也能匹配 ERROR、Error。还有一个过时的同义写法 -y。

- `--no-ignore-case`：不忽略大小写，这是默认状态，写出来主要用于抵消前面出现过的 -i。

- `-v`，`--invert-match`：反转匹配含义，输出所有不含模式的行。常用来剔除注释、空行或调试信息，例如 grep -v \u0027^#\u0027 config.conf 过滤掉以 # 开头的注释行。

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

- `--include=glob`：只搜索名字符合 glob 的文件，例如 --include=\u0027*.c\u0027 只搜 C 源文件。若与 --exclude 条件冲突，以最后匹配的规则为准。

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

grep 的基本正则表达式常用的元字符包括：^（匹配行首）、\$（匹配行尾）、.（匹配任意单个字符）、*（匹配前一个字符零次或多次）、[]（匹配方括号内列出的任意一个字符，如 [abc] 或范围 [a-z]）、[^...]（匹配不在括号内的字符）、\\（转义，让后面的元字符按字面理解）、\\(\\)（分组，基本正则中括号要加反斜杠）、\\|（或者，基本正则中竖线要加反斜杠）、\\{n,m\\}（重复前面的字符 n 到 m 次，基本正则中花括号要加反斜杠）。其中 \\< 和 \\> 分别匹配单词的左边界和右边界，用来实现单词级别的锚定。

基本正则与扩展正则的主要区别在于元字符是否需要转义：在基本正则里，分组括号、竖线、花括号、问号和加号要写成 \\(\\)、\\|、\\{n,m\\}、\\?、\\+ 才具有特殊含义；而在扩展正则（grep -E）里，这些符号直接写成 ()、|、{n,m}、?、+ 即可，无需反斜杠，反而更简单直观。反过来，基本正则里直接写 {n,m} 通常被当成普通字符。''',
    examples: '''**在单个文件中搜索关键词**

最基本的用法，把含有指定文字的行找出来。这里先生成一个水果清单，再从中找出 apple。

```bash
printf \u0027apple\\nbanana\\nApple pie\\norange\\ngrape\\napricot\\n\u0027 > fruit.txt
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
printf \u0027apple juice\\nbanana bread\\ncherry cake\\n\u0027 > file1.txt
printf \u0027Apple pie\\nbanana split\\ndate shake\\n\u0027 > file2.txt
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
printf \u0027cat123 dog456 cat789\\n\u0027 | grep -o \u0027cat[0-9]*\u0027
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

^ 表示行首，\$ 表示行尾，把模式夹在中间就能要求整行精确匹配，或者只匹配出现在特定位置的内容。

```bash
grep -n \u0027^apple\u0027 fruit.txt
grep -n \u0027e\$\u0027 fruit.txt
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

第一条命令要求行首就是 apple，因此只有第 1 行命中。第二条命令要求以字母 e 结尾，apple、Apple pie（pie 以 e 结尾）、orange、grape 都符合。注意模式里含有 ^ 和 \$，要用单引号包住，避免被 shell 特殊处理。

**用点号和星号做模糊匹配**

. 匹配任意一个字符，星号表示它前面的字符可以重复零次或多次，两者搭配能描述很灵活的规则。模式 a.*e 表示以 a 开头、中间经过任意内容、最后以 e 结尾。

```bash
grep -n \u0027a.*e\u0027 fruit.txt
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
grep -n \u0027^[Aa]\u0027 fruit.txt
```

输出：

```
1:apple
3:Apple pie
6:apricot
```

这三行分别以小写 a 或大写 A 开头，都被选出。字符类还支持范围写法如 [a-z]、[0-9]，以及取反写法 [^abc]。

**基础正则与扩展正则的重复写法对比**

在基本正则里，表示重复次数的花括号要写成 \\{n,m\\}；加上 -E 启用扩展正则后，直接写 {n,m} 即可。两者结果相同，但写法不同。

```bash
printf \u0027aa\\na\\naaa\\n\u0027 | grep \u0027a\\{2\\}\u0027
printf \u0027aa\\na\\naaa\\n\u0027 | grep -E \u0027a{2}\u0027
```

两条命令输出相同：

```
aa
aaa
```

a\\{2\\}（扩展正则里写作 a{2}）表示字符 a 连续出现至少 2 次，所以 aa 和 aaa 命中，只有一个 a 的那行不命中。可以看到扩展正则省去了反斜杠，更简洁；+ ? () | 这些元字符在 -E 下同样无需转义。

**显示匹配行附近的上下文**

-A 看后面几行，-B 看前面几行，-C 看前后各几行。下面从日志里找 ERROR，并各看前后一行。

```bash
printf \u00272024-01-01 INFO System started\\n2024-01-01 DEBUG Loading modules\\n2024-01-01 ERROR Disk full\\n2024-01-01 INFO Retrying\\n2024-01-02 ERROR Connection lost\\n2024-01-02 INFO Reconnected\\n\u0027 > log.txt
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
printf \u0027nothing here\\njust text\\n\u0027 > file3.txt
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
printf \u0027int main(void){}\\n\u0027 > proj/a.c
printf \u0027int main(int c){}\\n\u0027 > proj/b.c
printf \u0027int main is mentioned\\n\u0027 > proj/notes.txt
printf \u0027int main(){}\\n\u0027 > proj/sub/c.c
grep -rn --include=\u0027*.c\u0027 \u0027int main\u0027 proj
grep -rn --exclude=\u0027*.c\u0027 \u0027int main\u0027 proj
```

grep -rn --include=\u0027*.c\u0027 的输出：

```
proj/a.c:1:int main(void){}
proj/b.c:1:int main(int c){}
proj/sub/c.c:1:int main(){}
```

只搜了三个 .c 文件，包括子目录 sub 里的 c.c，notes.txt 被排除。grep -rn --exclude=\u0027*.c\u0027 的输出：

```
proj/notes.txt:1:int main is mentioned
```

正好相反，只剩非 .c 的 notes.txt。这种组合在整棵代码树里查找符号时很常用；也可以用 --exclude-dir=\u0027.git\u0027 排除版本控制目录。-R 和 -r 类似，区别在于 -R 会跟随递归过程中遇到的符号链接。

**用多个模式或从文件读取模式**

-e 可以指定多个模式，-f 把模式写在一个文件里逐行读取，两者也能配合使用。

```bash
grep -e apple -e grape fruit.txt
printf \u0027apple\\ngrape\\n\u0027 > pats.txt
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

-q 不输出内容，只通过退出码表达是否找到，配合 \$? 就能在脚本里做判断。

```bash
grep -q apple fruit.txt; echo "找到:\$?"
grep nomatch fruit.txt; echo "没找到:\$?"
grep a /no/such/file 2>/dev/null; echo "出错:\$?"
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
printf \u0027abc\\000def\\n\u0027 > bin.dat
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

第一行里 6 表示 banana 所在行的起始字节偏移是 6（前面 apple 占 5 个字节再加一个换行符），这一点从“apple\\n”共 6 字节可以算出。第二行配合 -o 后，0 是匹配片段 apple 本身的偏移，因为 apple 就在文件最开头。第三行说明单文件搜索时 -H 也能强制显示文件名。第四行里 -T 在行号前缀后补了一个制表符，使正文 apple 对齐到下一个制表位，前缀和正文之间看着更整齐。多个前缀同时出现时，顺序固定为文件名、行号、字节偏移，与选项书写顺序无关。

-Z 把文件名后的分隔符换成 NUL 字节。例如 grep -lZ banana file1.txt file2.txt | cat -v 的输出呈现为：

```
file1.txt^@file2.txt^@
```

这里的 ^@ 代表一个 NUL 字节。正因为文件名中即使有空格也不会与 NUL 冲突，这种输出可以安全地交给 xargs -0 处理。-u 则只在特定平台上改变字节偏移的计算方式（忽略 CR 字符），在普通 Linux 环境里通常看不出差别。''',
  ),
  LinuxCommand(
    name: 'help',
    category: CategoryId.search,
    function: '显示 bash 内建命令的帮助信息',
    basicUsage: '''```bash
help [选项] [模式]
```

help 是 bash 自带的一个内建命令，专门用来查询 shell 内建命令和复合命令的用法。想知道 cd、echo、read 这类命令怎么用时，输入 help 加上命令名，例如 help echo，终端就会打印该命令的语法格式、功能说明、各选项含义和退出状态。由于帮助文本来自当前正在运行的 bash 本身，所以看到的内容与当前 shell 版本严格对应，不会因系统里安装的其他软件而改变。

不带任何参数直接输入 help，会列出当前 shell 中全部可用的内建命令和复合命令，每条只占一行，右边通常还带一句简短说明。这个清单在忘记命令名字时很有用，可以先扫一遍找到目标，再用 help 加名字查看细节。清单里的复合命令包括 if、for、while、case 这样的控制结构，以及方括号测试 `[`、双括号 `(( ))` 等语法形式，它们虽然不像普通命令，但同样能通过 help 查到说明。

模式参数支持几种匹配方式：如果模式中含有 shell 通配符，help 就按通配模式匹配并逐个显示帮助；如果模式恰好等于某个帮助主题的名字，就只显示这一个主题；否则按前缀匹配，把所有以该模式开头的主题都列出来。例如 help read 显示 read 的帮助，而 help \u0027r*\u0027 会把所有以 r 开头的命令帮助一起显示。查询成功时退出状态为 0，没有任何主题匹配时返回非 0。

help 的输出分三种详略程度：默认给出完整说明，-d 只给一行简介，-s 只给语法梗概，-m 则排成类似手册页的格式。完整模式通常包含 NAME、SYNOPSIS、DESCRIPTION 以及选项列表和退出状态说明，读起来比冗长的系统手册更直接。''',
    options: '''- `-d`：对每个匹配的主题只显示一行简短描述。想快速了解一批命令各自的用途时很有用，例如 help -d \u0027read*\u0027 会列出每个匹配命令的一句话说明。

- `-m`：以类似 man 手册页的格式显示帮助，输出会分出 NAME、SYNOPSIS、DESCRIPTION 等段落，适合习惯阅读手册页排版的人。注意这只是排版相似，内容仍来自 bash 内建的帮助文本。

- `-s`：只显示简短的用法梗概，也就是 SYNOPSIS 那一行语法格式。例如 help -s echo 只输出 echo 的参数形式，适合在写脚本时快速确认调用格式。

关于 `-t` 的澄清：当前 bash 的 help 内建命令只支持 -d、-m、-s 三个选项，并没有 -t 选项；部分资料里出现的 -t 属于误记，容易与 type 的 -t 选项混淆。实际可用选项请以 `help help` 或 bash 手册中 help 条目的说明为准。

help 与 man 的取值来源不同，因此适用的场合也不同。bash 内建命令直接由 shell 解释执行，多数并没有独立的 man 手册页，这时就该用 help 查询；而磁盘上的可执行程序通常有 man 手册，用 man 查询更合适。一个典型例子是 echo：help echo 看到的是 bash 内建版本，man echo 看到的通常是 coreutils 提供的外部程序版本，两者的选项行为可能并不完全一致。当不确定某个名字是内建命令还是可执行文件时，可以先用 type 判断，再选择相应的查询方式。''',
    examples: '''**列出所有内建命令**

不带参数运行 help，得到当前 shell 的内建命令与复合命令清单。

```bash
help
```

输出片段（因 bash 版本而异）：

```
GNU bash, version 5.1.16(1)-release (x86_64-pc-linux-gnu)
These shell commands are defined internally.  Type `help\u0027 to see this list.
Type `help name\u0027 to find out more about the function `name\u0027.
Use `info bash\u0027 to find out more about the shell in general.
Use `man -k\u0027 or `info\u0027 to find out more about commands not in this list.

A star (*) next to a name means that the command is disabled.

 job_spec [&]                       history [-c] [-d offset] [n] or hist
 (( expression ))                   if COMMANDS; then COMMANDS; [ elif COMMANDS
 . filename [arguments]             kill [-s sigspec | -n signum | -sigspec]
 :                                  let arg [arg ...]
 [ arg... ]                         local [-a] [-i] [-l] [-n] [-r] [-t] [-u]
 [[ expression ]]                   logout [n]
 alias [-p] [name[=value] ... ]     mapfile [-d delim] [-n count] [-O origin]
```

开头几行是使用提示，说明 help 加名字可查看具体命令、info bash 可查整个 shell。之后的清单每行分两栏，左栏是命令的语法形式，右栏是简短说明；`(( expression ))`、`[ arg... ]`、`[[ expression ]]` 等是语法结构而非普通命令；名字前带星号表示该命令被禁用。

**查看某条内建命令的完整帮助**

最常用的用法，help 加命令名。

```bash
help echo
```

输出：

```
echo: echo [-neE] [arg ...]
    Write arguments to the standard output.
    Display the ARGs, separated by a single space character and followed by a
    newline, on the standard output.

    Options:
      -n  do not append a newline
      -e  enable interpretation of the following backslash escapes
      -E  explicitly suppress interpretation of backslash escapes

    `echo\u0027 interprets the following backslash-escaped characters:
      \\a  alert (bell)
      \\b  backspace
      \\c  suppress further output
      \\n  new line
      \\t  horizontal tab

    Exit Status:
    The return status is zero if successful, non-zero otherwise.
```

第一行是语法梗概，表明可接 -n、-e、-E 选项和任意多个参数；`Write arguments to the standard output.` 是功能说明；Options 段逐项解释三个选项；接着列出 echo 认识的反斜杠转义序列；Exit Status 段说明成功返回 0、失败返回非 0。

**只显示一行简短描述**

用 -d 快速了解命令用途。

```bash
help -d echo
```

输出：

```
echo - Write arguments to the standard output
```

格式是"命令名 - 一句话描述"，适合一次查多条命令时快速浏览，例如 `help -d read printf cd` 会依次给出三行简介。

**只显示语法梗概**

用 -s 拿到最短的调用格式。

```bash
help -s echo
```

输出：

```
echo: echo [-neE] [arg ...]
```

冒号前是主题名，冒号后是语法格式；方括号表示可选项，省略号表示可重复多个参数。写脚本时若只想确认参数顺序，这个输出最省事。

**以手册页格式显示**

用 -m 得到分段落的排版。

```bash
help -m echo
```

输出片段：

```
NAME
    echo - Write arguments to the standard output.

SYNOPSIS
    echo [-neE] [arg ...]

DESCRIPTION
    Write arguments to the standard output.
    Display the ARGs, separated by a single space character and followed by a
    newline, on the standard output.
    ...
```

NAME 段给出名称与简介，SYNOPSIS 段给出语法，DESCRIPTION 段展开说明；排版与 man 页一致，但内容来自 bash 内建帮助而非系统手册文件。

**查看目录切换命令**

cd 是典型的内建命令，没有常用 man 页，只能靠 help 查询。

```bash
help cd
```

输出片段：

```
cd: cd [-L|[-P [-e]] [-@]] [dir]
    Change the current directory.
    If dir is not supplied, the value of the HOME shell variable is the default.

    Options:
      -L  force symbolic links to be followed
      -P  use the physical directory structure without following symbolic links
```

首行语法指出 -L 与 -P 等选项互斥，dir 可省略；说明部分指出不带参数时切回 HOME；Options 段解释 -L 按逻辑路径处理符号链接、-P 按物理路径处理。

**查看 help 命令自身的帮助**

help 也能查询自己。

```bash
help help
```

输出：

```
help: help [-dms] [pattern ...]
    Display information about builtin commands.

    Displays brief summaries of builtin commands.  If PATTERN is
    specified, gives detailed help on all commands matching PATTERN,
    otherwise the list of help topics is printed.

    Options:
      -d  output short description for each topic
      -m  display usage in pseudo-manpage format
      -s  output only a short usage synopsis for each topic matching PATTERN
```

从语法行可以确认帮助命令只接受 -d、-m、-s 三个选项，这也印证了 -t 并不存在。

**查看测试命令**

条件测试既可以用 test 也可以写成方括号形式。

```bash
help test
help \u0027[\u0027
```

`help test` 会列出文件测试、字符串比较和数值比较等各类运算符；`help \u0027[\u0027` 给出的语法行是 `[ arg... ]`，并说明它与 test 等价但要求最后一个参数为 `]`。方括号需要加引号，以免被 shell 当成通配符。

**查看复合命令的帮助**

bash 的控制结构同样属于帮助主题。

```bash
help for
```

输出片段：

```
for: for NAME [in WORDS ... ] ; do COMMANDS; done
    Execute commands for each member in a list.

    The `for\u0027 loop executes a sequence of commands for each member in a
    list of items.  If `in WORDS ...;\u0027 is not present, then `in "\$@"\u0027 is
    assumed.
```

首行给出 for 循环的完整语法，说明部分解释它会依次对列表中的每个元素执行命令，省略 in 部分时默认遍历位置参数。

**用通配符批量查看简介**

模式中含通配符时会匹配多个主题。

```bash
help -d \u0027read*\u0027
```

输出：

```
read - Read a line from the standard input and split it into fields.
readarray - Read lines into arrays.
readonly - Mark variables and function names to be read-only.
```

每行是一个以 read 开头的主题及其一句话说明，可见 -d 与通配符结合能快速摸清一组相关命令的分工。

**用前缀匹配查找命令**

模式不完全匹配时 help 会按前缀查找。

```bash
help comp
```

会列出所有以 comp 开头的帮助主题，例如 compgen、complete、compopt 的简要说明，适合只记得命令开头几个字母的场合。

**查询不存在的帮助主题**

没有匹配项时 help 会报错并返回非 0。

```bash
help nosuchcmd
```

输出：

```
bash: help: no help topics match `nosuchcmd\u0027.  Try `help help\u0027 or `man -k nosuchcmd\u0027 or `info nosuchcmd\u0027.
```

提示信息不仅说明没有匹配，还建议改查 help help、man -k 或 info，便于进一步定位。

**区分子建命令与外部命令的手册**

同一个名字在两种查询途径下内容可能不同。

```bash
help echo
man echo
```

help echo 显示 bash 内建版本，语法行是 `echo [-neE] [arg ...]`；man echo 显示 coreutils 外部程序版本，通常带有 `--help`、`--version` 等 GNU 风格长选项。先看 type echo 的结果可以确认当前 shell 实际用的是哪一个。''',
  ),
  LinuxCommand(
    name: 'info',
    category: CategoryId.search,
    function: '阅读 GNU Info 格式的超文本文档',
    basicUsage: '''```bash
info [选项] [手册名] [菜单项...]
```

info 用来阅读 GNU 项目提供的 Info 格式文档。直接在终端输入 info 而不带参数，会显示一个由系统里所有 Info 文件汇总而成的目录，类似一本书的总目录；输入 info 加上手册名，例如 info coreutils，则打开对应手册的顶层节点，再按回车或空格逐屏往下读。文档内部被组织成一个个节点，节点之间通过菜单和交叉引用相互连接，读者可以像浏览网页一样在不同节点间跳转，而不是一页页线性地翻。

屏幕顶部通常会有一行类似 `File: coreutils, Node: Top, Next: ..., Up: (dir)` 的状态栏，它说明当前正在看哪个文件的哪个节点，以及相邻的上下文节点。带星号开头的行是菜单项，在菜单项上按回车就能进入对应节点；文中形如 `*Note (emacs)Files::` 的文字是交叉引用，能直接跳到另一本手册的另一个节点。这种结构让长篇文档既可按顺序阅读，也能按主题快速定位。

info 的查找入口有两个。一是 --apropos 配合关键词，在所有手册的索引里搜索，适合"知道概念但不知道在哪本书"的场景。二是直接给出手册名再加菜单项路径，例如 info emacs buffers 会先打开 emacs 手册，再进入其中的 buffers 菜单项；也可以用 `info \u0027(emacs)Files\u0027` 这种交叉引用格式一次指定文件与节点。若手册不在默认搜索路径里，可以用 -f 直接指定 .info 文件，或用 -d 追加搜索目录。

当标准输出不是终端时，info 不会进入交互界面，而是把选定节点的内容打印出来，这使它能配合重定向把整本手册导出成文本文件。-o 选项正是为此设计，加上 --subnodes 还能递归输出菜单里的各个节点。阅读时的按键也与 man 不同，下面在选项部分一并说明。''',
    options: '''- `-a`, `--all`：让 info 读取所有名字匹配的手册，而不是只取第一个匹配项。例如同名手册存在多个版本时，加上 -a 可以一并处理。

- `-k 字符串`, `--apropos=字符串`：在所有手册的所有索引中查找字符串，列出命中的索引项及其所属手册与节点。例如 info -k buffer 会列出各本手册里与 buffer 相关的索引条目，适合按概念反查文档。

- `-f 文件`, `--file=文件`：指定要访问的 Info 文件，不再通过 dir 目录搜索。例如 info -f ./foo.info 直接打开当前目录下的 foo.info，常用于阅读尚未安装的文档。

- `-n 节点名`, `--node=节点名`：指定最先访问的 Info 文件中的节点，通常和手册名或使用 -f 一起给出。例如 info emacs -n Files 直接定位到 emacs 手册的 Files 节点。

- `-w`, `--where`, `--location`：打印 Info 文件在磁盘上的实际位置而不是显示内容，例如 info -w ls 会输出包含 ls 文档的那个 .info 文件路径。

- `-o 文件`, `--output=文件`：把选定节点的内容写到指定文件，而不是输出到标准输出。若标准输出不是终端，info 默认就只打印文本而不进入交互界面，这个选项让导出行为更明确。

- `--subnodes`：递归输出当前节点的各个菜单项，配合 -o 可以一次导出整本手册。例如 info --subnodes -o out.txt emacs 会把 emacs 手册及其子节点内容写进 out.txt。

- `-d 目录`, `--directory=目录`：把目录加入环境变量 INFOPATH 所代表的搜索路径，用于读取自定义位置安装的 Info 文件，例如 info -d /usr/local/share/info coreutils。

- `--index-search=字符串`：跳到索引项字符串所指的节点。与 -k 只列出结果不同，该选项直接打开命中的节点。

- `-O`, `--show-options`, `--usage`：直接进入手册中讲命令行选项的那个节点，例如 info --show-options emacs 省去自己找选项章节的步骤。

- `-v 变量=值`, `--variable 变量=值`：给 Info 的内部变量赋值，用于调整例如每页行数一类的显示行为，普通查询很少用到。

- `--dribble=文件名`：把用户在交互界面敲击的按键记录下来，便于录制教学演示或回放操作，日常使用不必开启。

- `--restore=文件名`：从指定文件读取初始按键序列，与 --dribble 配对使用，可用于自动化演示。

- `-R`, `--raw-escapes`：按默认行为把文档里的 ANSI 转义序列原样输出；`--no-raw-escapes` 则把这些序列当作普通文本显示。

- `-h`, `--help`：打印帮助信息并退出；`--version` 显示版本信息。

- `--vi-keys`：改用类似 vi 和 less 的按键绑定，习惯 vi 操作方式的用户可以用它替换默认的 Emacs 风格按键。

关于选项的一点澄清：GNU info 并没有 `-e` 选项，容易与 -n 混淆的是 -O/--show-options；而"递归输出各节点"的功能由 --subnodes 提供，并不存在名为 `--nodes` 的选项。部分第三方资料里出现的 -e 或 --nodes 属于误记，实际使用时以 `info --help` 的输出为准。

info 与 man 的分工不同：man 页是分章节、按页显示的平面文档，侧重命令和调用接口的简明说明；Info 文档是带节点、菜单和交叉引用的超文本，GNU 项目的完整手册往往只提供 Info 版本。查某个命令的选项用法通常先看 man，需要系统深入地学习某个 GNU 工具时再看对应的 Info 手册。

交互界面的基本按键如下：空格或 PageDown 前进一屏，b 或 PageUp 后退一屏，n 跳到下一个节点、p 跳到上一个节点，u 返回上层节点，l 回到最近一次访问的节点，在 `/` 后输入关键词并回车向前搜索，q 退出 Info，? 或 h 打开按键帮助。把光标移到带星号的菜单项上按回车即可进入子节点，这也是浏览 Info 文档最常用的动作。''',
    examples: '''**查看 Info 的总目录**

不带任何参数运行 info，会看到所有已安装手册的汇总目录。

```bash
info
```

终端显示界面，典型片段如下：

```
File: dir,          Node: Top,        Up: (dir)

The GNU Info Directory
**********************

This is the directory of all Info files installed on this system.

Menu:
* Abook: (abook)Top.             address book program
* Coreutils: (coreutils)Top.     GNU core utilities
* Emacs: (emacs)Top.             the extensible, customizable editor
* Glibc: (libc)Top.              GNU C Library
```

逐字段解释：状态行 `File: dir, Node: Top, Up: (dir)` 表示当前位于 dir 目录文件的 Top 节点，上层节点仍是 dir；`Menu:` 之后每一条以 `*` 开头的行都是一个菜单项，星号后面的 `Coreutils:` 是菜单标题，括号里的 `(coreutils)Top.` 是交叉引用，指明它指向 coreutils 文件的 Top 节点，最后的文字是该手册的一句话说明。把光标移到某一项上按回车即可进入。

**打开一本手册的顶层节点**

给出手册名即可打开对应文档。

```bash
info coreutils
```

典型片段如下：

```
File: coreutils.info,  Node: Top,  Next: Introduction,  Up: (dir)

Coreutils
*********

This manual documents the GNU core utilities.

Menu:
* Introduction::       Introduction
* Common options::     Common options
* Output of entire files::  Output of entire files
* Input of entire files::   Input of entire files
* Working with files:: Working with files
```

`File: coreutils.info` 说明当前文件，Node 为 Top，Next 指向 Introduction 节点，Up 指回总目录；标题下方的 `Menu:` 列出各章菜单项，其中 `Introduction::` 这种写法表示同一文件内的交叉引用，双冒号是 Info 交叉引用的语法标记。

**沿菜单进入下一级节点**

可以在命令行直接给出菜单项路径，省去手工跳转。

```bash
info emacs buffers
```

info 先打开 emacs 手册的顶层节点，再在其中查找名为 buffers 的菜单项并显示它。若菜单项名字有歧义，info 会给出可选项提示，此时按提示输入数字或完整名字即可。

**在所有索引中按关键词搜索**

知道概念却不知道在哪本手册时用 -k 反查。

```bash
info -k buffer
```

输出（因已安装手册而异）：

```
"buffer" (emacs)
"buffer" (libc)
"Buffers" (coreutils)
```

每一行是一个索引命中项，引号里是索引词条，括号里是它所在的手册文件名，词条是该手册中对应节点的标题。出现的手册越多，说明这个概念在 GNU 工具里越常用，挑一本相关的进入即可。

**直接打开本地 Info 文件**

文档不在搜索路径中时，用 -f 指定文件。

```bash
info -f ./mypackage.info
```

info 直接读取当前目录下的 mypackage.info 并显示其顶层节点，不会去 INFOPATH 中搜索同名文件，适合阅读软件包刚编译出来、尚未安装的文档。

**直接跳到指定节点**

用 -n 或交叉引用格式指定起始节点。

```bash
info emacs -n Files
info \u0027(emacs)Files\u0027
```

两条命令作用相同，都直接打开 emacs 手册的 Files 节点。第一种用 -n 指定节点名，第二种用括号加节点名的交叉引用写法，后者在 shell 里需要加引号以免括号被解释。

**按索引项直接跳转**

--index-search 会直接打开索引命中的节点。

```bash
info --index-search printf libc
```

info 在 libc 手册的索引里查找 printf，找到后直接显示对应节点，而不是像 -k 那样只列出清单。

**查看 Info 文件的实际存放位置**

用 -w 定位某条文档所在的文件。

```bash
info -w ls
```

输出（因系统而异）：

```
/usr/share/info/coreutils.info.gz
```

输出是 Info 文件的完整路径，说明 ls 的文档其实收在 coreutils 手册里，且以 gzip 压缩形式存放；info 读取时会自动解压。

**把节点内容导出到文件**

非交互地打印指定手册的内容。

```bash
info -o emacs.txt emacs
head -n 15 emacs.txt
```

-o 把 emacs 手册顶层节点的内容写入 emacs.txt，head 取回前 15 行查看。输出片段可能如下：

```
File: emacs.info,  Node: Top,  Next: Introduction,  Up: (dir)

Emacs
*****

This is the Emacs manual.

Menu:
* Introduction::        Introduction
* Invoking Emacs::      Invoking Emacs
```

可见导出的文本保留了状态行、标题和菜单，方便离线阅读或再用文本工具处理。

**递归导出整本手册**

加上 --subnodes 把各级菜单节点一起写出。

```bash
info --subnodes -o coreutils.txt coreutils
```

该命令把 coreutils 手册的顶层节点以及菜单中引用的各子节点内容依次写入 coreutils.txt，得到一个接近全文的文本副本；文件会比较大，适合需要全文检索时生成。

**跳到命令行选项章节**

用 --show-options 直达选项说明节点。

```bash
info --show-options emacs
```

info 直接定位到 emacs 手册中讲解命令行选项的节点，省去从顶层菜单逐级寻找的步骤。

**追加自定义 Info 搜索路径**

用 -d 把额外目录加入搜索范围。

```bash
info -d /usr/local/share/info mypackage
```

info 在 /usr/local/share/info 下查找 mypackage 的手册，该目录相当于临时追加到 INFOPATH 中，适合读取用户自己安装而未被系统索引收录的文档。

**改用 vi 风格按键**

习惯 vi 或 less 操作方式的用户可以切换键位。

```bash
info --vi-keys coreutils
```

界面内容不变，但前进、后退等按键改为 vi 风格，与默认 Emacs 风格不同，进入界面后按 ? 可查看当前键位对应的帮助。''',
  ),
  LinuxCommand(
    name: 'locate',
    category: CategoryId.search,
    function: '从文件名数据库中快速定位文件路径',
    basicUsage: '''```bash
locate [选项] 模式...
```

locate 的查找速度和 find 完全不在一个量级，原因在于它根本不去遍历磁盘。系统里预先保存着一份文件名数据库，常见实现 mlocate 或 plocate 把它放在 /var/lib/mlocate/mlocate.db，里面记录了建立数据库那一刻整个文件系统里所有文件的路径。locate 要做的只是打开这份数据库，在里面检索包含给定模式的字符串，然后命中就输出，整个过程通常在瞬间完成，即使搜索整个系统也几乎感觉不到延迟。

"查快照"这个机制带来一个必须记住的代价：结果可能滞后。刚创建的文件还没进数据库，locate 搜不到；已经删除的文件依旧留在数据库里，locate 照样会列出来。数据库一般由系统的定时任务每天更新一次，也可以随时手工执行 sudo updatedb 重建。如果你刚装了软件或刚下载了文件却搜不到，先更新数据库往往就解决了。

给的模式如果不包含通配符，locate 会找出数据库里所有"包含这个字符串"的路径，而不是要求完全相等。模式里可以使用星号、问号和方括号这些通配符，此时要求整条路径与模式精确匹配，所以通常会写成 *关键词* 这种前后都带星号的形式。因为通配符对 shell 也有特殊含义，含通配符的模式一定要用引号包起来，否则会被 shell 提前展开。默认匹配的是完整路径，想只按最后一段文件名匹配，要加 -b。

还有几点值得留意。数据库在建立时受权限限制，普通用户可能看不到某些只有管理员才有权限访问的目录条目。加上 -e 之后，locate 会对每个结果做一次实时存在性检查，这能过滤掉已删除的文件，但匹配项很多时会明显变慢。当输出直接送到终端时，文件名里的特殊字符会被转义显示，而重定向到文件或管道时则原样输出。最后，locate 找到的是路径字符串，它并不保证你对这些文件有读写权限。''',
    options: '''- `-i`：忽略大小写，模式和数据库中的路径都不区分大小写。记不清文件名的大小写时非常方便，例如 locate -i readme 能同时匹配 README、readme 和 ReadMe。

- `-c`：只输出匹配结果的总数，而不逐条列出路径。想快速知道某个关键词命中多少个文件时用它。如果同时给了 -p，则仍然会把结果打印出来。

- `-l N`：把结果数量限制为 N 条，避免一次刷屏。它和 -c 一起用时，统计数字也不会超过这个上限，例如 locate -c -l 10 python 最多只报告 10 条。

- `-b`：只按文件名最后一段（基名）匹配，而不是整条路径。例如 locate -b passwd 只会匹配名叫 passwd 的文件，而不会因为某个目录叫 passwd 就命中整条路径。

- `-r`：把模式当作正则表达式来解释，而不是默认的 glob 通配模式。正则表达式匹配的是完整路径，想锚定开头或结尾要用 ^ 和 \$。可以用 --regextype 指定正则方言，默认是 emacs 风格。

- `-e`：只输出当前确实存在的文件名，把数据库里记录但已被删除的条目过滤掉。它以牺牲速度为代价换取准确性，匹配项很多时慢得明显。还有大写的 -E 作用相反，只输出当前已经不存在的文件名。

- `-S`：打印关于每个数据库的统计信息，例如数据库文件的路径大小、收录的文件数量、最后一次更新时间，然后退出而不执行搜索。若同时给了搜索模式，则统计和搜索都会进行。它是了解数据库新旧程度、判断是否需要 updatedb 的直接手段。

- `-q`：静默模式，不输出数据库缺失等错误消息。在脚本里使用 locate 时，如果不想因为数据库尚未建立而产生的报错干扰输出，可以加上它。

- `-d 路径`：指定要搜索的数据库文件，代替默认数据库。路径可以是多个数据库文件用冒号分隔的列表，其中用 - 表示从标准输入读取。也可以用环境变量 LOCATE_PATH 达到同样目的，而 -d 的优先级高于该环境变量。

- `-w`：按数据库中的完整路径名匹配，这是默认行为。显式写出来主要用于抵消某些环境下被设置成按基名匹配的默认配置。

- `-0`：用 ASCII 空字符而不是换行作为结果之间的分隔符。它专为配合 xargs -0 设计，能安全处理文件名中含空格或换行的情况。

- `-p`：即便出现了 -S 或 -c 这类通常抑制结果输出的选项，也仍然把匹配结果打印出来。

- `-P`、`-H`、`-L`：这三者控制用 -e 或 -E 检查存在性时如何看待断开的符号链接。默认 -L 把断链当作不存在，-P 和 -H 则把断链仍视作存在，其中推荐使用 -P。

- `-m`、`-s`：接受但不产生任何效果，纯粹为兼容 BSD 版本的 locate 而保留。

- `--version`：打印 locate 的版本号后退出。

- `--help`：显示选项摘要后退出。''',
    examples: '''**按关键词查找文件**

最基本的用法，找出路径中包含指定字符串的所有文件。

```bash
locate passwd
```

输出：

```
/etc/passwd
/etc/passwd-
/usr/share/man/man5/passwd.5.gz
/usr/bin/passwd
```

结果来自数据库快照，包含路径中出现该字符串的所有条目，而不只叫 passwd 的文件。

**忽略大小写查找**

-i 让大小写不再成为障碍，适合记不清确切写法的场景。

```bash
locate -i readme
```

输出：

```
/usr/share/doc/README
/home/alice/ReadMe.txt
/opt/app/README.md
```

README、ReadMe 等不同写法都被找了出来。

**限制返回结果的数量**

-l 把输出压到指定的条数，避免关键词太宽泛时刷屏。

```bash
locate -l 5 .conf
```

输出：

```
/etc/ld.so.conf
/etc/nsswitch.conf
/etc/resolv.conf
/etc/apt/sources.list.d/debian.sources
/etc/ssl/openssl.cnf
```

只显示前五条匹配结果。

**统计匹配结果的数量**

-c 不列路径，只给出一个总数。

```bash
locate -c -i "\\.log\$"
```

输出：

```
37
```

表示数据库中共有 37 条以 .log 结尾的路径。这里的模式用引号包住，避免被 shell 解释。

**只按文件名匹配**

-b 让匹配只发生在路径最后一段上。

```bash
locate -b httpd.conf
```

输出：

```
/etc/httpd/conf/httpd.conf
/usr/local/apache2/conf/httpd.conf
```

只列出文件名本身是 httpd.conf 的路径，不会因为某层目录名叫 httpd.conf 而误命中。

**使用通配符查找**

包含通配符时要求整条路径匹配，所以习惯在关键词两侧都加星号。

```bash
locate "*.jpg"
```

输出：

```
/home/alice/photos/vacation.jpg
/usr/share/backgrounds/wallpaper.jpg
```

星号必须有引号保护，否则 shell 会拿当前目录的文件去展开它，导致 locate 收到错误的模式。

**用正则表达式查找**

-r 把模式当作正则表达式，这里匹配以 .bak 结尾的路径。

```bash
locate -r \u0027\\.bak\$\u0027
```

输出：

```
/etc/apache2/httpd.conf.bak
/home/bob/notes.txt.bak
```

\$ 锚定结尾，所以只列出真正以 .bak 结束的路径。正则里的反斜杠要用单引号包住以免被 shell 吃掉。

**只显示当前真实存在的文件**

-e 会逐条核对文件是否还在，过滤掉数据库里的陈旧记录。

```bash
locate -e -i "report.*\\.pdf"
```

输出：

```
/home/alice/reports/annual_report.pdf
/home/bob/finance/monthly_report.pdf
```

数据库里可能还有早已删除的同名文件，加上 -e 后它们不会出现，代价是每一条都要访问一次磁盘确认。

**只显示已被删除的文件**

大写 -E 的作用与 -e 相反，专门找出数据库里有、磁盘上却已不存在的路径。

```bash
locate -E "*.tmp"
```

输出：

```
/tmp/session_old.tmp
/tmp/cache_temp.tmp
```

这些是数据库记录了但当前已经找不到文件，常用于清理残留记录或核对删除结果。

**查看数据库的统计信息**

-S 告诉你数据库的规模和新旧，是判断要不要更新数据库的依据。

```bash
locate -S
```

输出：

```
Database /var/lib/mlocate/mlocate.db:
	15,234 directories
	182,017 files
	9,876,543 bytes in file names
	4,123,456 bytes used to store database
```

各行含义依次是：数据库文件路径、收录的目录数、收录的文件数、文件名占用的字节数、数据库本身占用的字节数。执行这条命令时并不进行搜索。

**更新数据库后再查找**

新建的文件要先更新数据库才能被 locate 找到，完整过程如下。

```bash
touch /home/alice/new_project.txt
locate new_project.txt
sudo updatedb
locate new_project.txt
```

第一次 locate 没有输出，因为文件还没进数据库；执行 sudo updatedb 重建数据库后，第二次 locate 输出：

```
/home/alice/new_project.txt
```

updatedb 会重新扫描系统并覆盖数据库，通常需要几秒到几十秒，取决于文件数量。普通用户没有写数据库的权限，所以要加 sudo。

**静默模式下查找**

-q 抑制数据库缺失等错误消息，让脚本输出保持干净。

```bash
locate -q "some_pattern"
```

输出为空且没有任何报错，即便数据库尚未建立也不会在标准错误上打印提示。

**指定自定义数据库**

-d 可以改用你自己维护的数据库文件，而不是系统的默认库。

```bash
locate -d /tmp/myfiles.db "*.conf"
```

输出：

```
/tmp/myfiles/app.conf
/tmp/myfiles/service.conf
```

这里检索的是 /tmp/myfiles.db 里记录的条目。多个数据库路径可用冒号连起来一次搜索。

**把结果安全地交给其他命令**

-0 配合 xargs -0 能正确处理带空格的文件名。

```bash
locate -0 "*.txt" | xargs -0 -r grep -l "TODO"
```

输出：

```
/home/alice/项目 说明.txt
/home/bob/my notes.txt
```

这两个文件名都含空格，用默认的换行分隔会被拆错，空字符分隔则没有这个问题。-r 保证没有输入时 xargs 不执行命令。

**查找特定目录下的一类文件**

把目录片段和扩展名组合到一条模式里，可以缩小范围。

```bash
locate -i "/usr/share/doc/*/changelog*"
```

输出：

```
/usr/share/doc/bash/CHANGES
/usr/share/doc/nginx/changelog.Debian.gz
/usr/share/doc/zlib1g/changelog.Debian.gz
```

模式里的斜杠和星号按通配规则匹配整条路径，所以能限定在 doc 目录下查找变更日志文件。''',
  ),
  LinuxCommand(
    name: 'man',
    category: CategoryId.search,
    function: '显示系统参考手册中的联机帮助页',
    basicUsage: '''```bash
man [选项] [章节] 名称
```

man 是查阅系统参考资料最常用的工具。遇到一个不熟悉的命令、系统调用或配置文件时，输入 man 加上它的名字，例如 man ls，终端就会调用分页程序把对应条目的手册页一屏一屏显示出来，看完按 q 退出。手册页按内容划分为九个章节：第 1 章是普通用户可执行的命令和 shell 命令，第 2 章是内核提供的系统调用，第 3 章是程序库里的库函数，第 4 章是设备文件等特殊文件，第 5 章是文件格式与约定，第 6 章是游戏，第 7 章是杂项主题，第 8 章是系统管理命令，第 9 章是内核例程。同一份资料有时会同时出现在多个章节中，此时可以在名字前写明章节号来精确指定，例如 man 2 open 只看 open 系统调用，man 5 passwd 看的是 /etc/passwd 的文件格式，而不是 passwd 命令本身。

一份典型的手册页有着固定的段落结构，开头 NAME 给出条目名称和一行简介，SYNOPSIS 用紧凑的语法行说明怎么调用，DESCRIPTION 展开讲述功能与行为，OPTIONS 逐个解释各个选项，EXAMPLES 提供实际用法示例，末尾的 SEE ALSO 列出相关的其他条目。熟悉这个结构后，查资料时就能直奔需要的段落，不必从头读到尾。

除了直接翻看某一页，man 还能反过来检索。加上 -k 会按关键词在所有条目的简短描述中搜索，加上 -f 则只按名字查找并显示一行简介。用 -w 可以只打印手册页源文件的存放位置而不显示内容，加 -a 则让 man 依次显示所有同名条目。搜索路径由 manpath 决定，环境变量 MANPATH 可以覆盖它，这些机制让管理员能够为自定义软件安装的手册页指定查找位置。

阅读界面的操作也值得提前了解。手册页通常交给 less 这样的分页程序显示，空格或 f 向前翻一页，b 向后翻一页，回车只下移一行，输入斜杠加关键词向前搜索、问号加关键词向后搜索，n 和 N 在匹配项之间来回跳转，g 和 G 分别跳到首行和末行，q 退出阅读界面，h 打开按键帮助。掌握这些按键后，再长的手册页也能高效浏览。''',
    options: '''- `-k`, `--apropos`：按关键词搜索所有手册页的简短描述，并显示命中的条目名与描述，作用相当于 apropos。例如 man -k printf 会列出描述里含 printf 的所有条目。关键词可以是字符串，也可配合 --regex 使用正则。

- `-f`, `--whatis`：按名字精确查找并显示每个匹配条目的简短描述，作用相当于 whatis。例如 man -f printf 会分别列出第 1 章和第 3 章的 printf 条目，适合先确认一个名字在哪些章节存在。

- `-w`, `--where`, `--path`, `--location`：不显示手册内容，只打印将要被格式化的 nroff 源文件路径。常和 -a 配合列出所有同名条目的路径，也常用于脚本里定位手册文件。

- `-a`, `--all`：默认情况下 man 找到最合适的一页就显示并退出，加上 -a 后会依次显示所有符合搜索条件的同名或匹配条目，看完一页按 h 类分页键继续到下一页。

- `-C 文件`, `--config-file=文件`：使用指定的用户配置文件代替默认的 ~/.manpath，用于临时切换一套 man 行为配置。

- `-M 路径`, `--manpath=路径`：指定手册页搜索路径，覆盖环境变量 MANPATH，并使 -m 选项失效。路径必须是按章节组织的手册层级根目录，例如 /usr/share/man。

- `-P 分页器`, `--pager=分页器`：指定输出所用的分页程序，默认通常是 less，不可用时退回 cat。该设置覆盖 MANPAGER，后者又覆盖 PAGER；在 -f 和 -k 模式下不使用分页器。

- `-S 列表`, `-s 列表`, `--sections=列表`：指定要搜索的章节及顺序，列表用冒号或逗号分隔，例如 man -S 3 printf 只查第 3 章。该选项覆盖 MANSECT，-s 是为兼容 System V 保留的写法。

- `-L 区域`, `--locale=区域`：临时覆盖 man 推断出的区域设置，例如 man -L zh_CN.UTF-8 ls 尝试显示中文手册。该设置直到真正开始搜索页面时才生效，帮助信息等仍用初始区域。

- `-T[设备]`, `--troff-device[=设备]`：改变 groff 的输出设备，常见值有 ps、pdf、dvi、utf8、X75 等，若设备不是 nroff 设备则隐含 -t。例如 man -Tpdf ls > ls.pdf 生成 PDF 文件。

- `-K`, `--global-apropos`：在所有手册页的全文里搜索关键词，比 -k 更彻底但也更慢，建议配合 -S 限定章节。搜索的是源文件文本，可能出现误报或漏报。

- `-l`, `--local-file`：进入本地文件模式，直接格式化并显示本地手册源文件而不搜索系统手册库，参数写成 - 时从标准输入读取。

- `-W`, `--where-cat`, `--location-cat`：只打印将要显示的预格式化 cat 文件路径，与 -a 配合可列出全部位置；若与 -w 同用则源文件与 cat 文件路径一并输出。

- `-m 系统[,...]`, `--systems=系统[,...]`：访问其他操作系统的手册页集合，要连带本机手册时需把 man 写进列表。该选项覆盖环境变量 SYSTEM。

- `-e 子扩展名`, `--extension=子扩展名`：只在具有指定子扩展名的手册页中搜索，例如 man -e tcl exit 可定位 exit(3tcl)。

- `-i`, `--ignore-case`：搜索手册页时忽略大小写，这是默认行为。

- `-I`, `--match-case`：搜索手册页时区分大小写，与 -i 相反。

- `--regex`：把页面参数当作正则表达式，显示名字或描述中匹配的页面；因为通常无法挑出最佳页面，该选项隐含 -a。

- `--wildcard`：用 shell 风格通配符匹配页面名或描述，匹配整个名字或描述中的词边界，同样隐含 -a。

- `--names-only`：与 --regex 或 --wildcard 配合时只匹配页面名称而不匹配描述，单独使用没有效果。

- `-d`, `--debug`：打印调试信息，用于排查 man 为什么没找到预期的手册页。

- `-D`, `--default`：通常作为第一个选项使用，把 man 的行为重置为默认值，清除 MANOPT 中已设置的选项，其后出现的选项照常生效。

- `-u`, `--update`：更新已安装手册页的数据库缓存，日常很少用到，通常更推荐直接运行 mandb。

- `-r 提示串`, `--prompt=提示串`：使用较新版本的 less 作为分页器时设置提示符，提示串中可用 \$MAN_PN 代表当前手册页的名称与章节。

- `-7`, `--ascii`：在 7 位终端上查看纯 ASCII 手册页时，用 ASCII 字符替换部分 latin1 字符；使用 -t、-H、-T、-Z 时该选项被忽略。

- `-E 编码`, `--encoding=编码`：按指定的字符编码生成输出，为兼容起见编码也可以写成 ascii、latin1、utf8 等 nroff 设备名。

- `-p 字符串`, `--preprocessor=字符串`：指定在 nroff 或 troff 之前运行的预处理器序列，例如 eqn、pic、tbl 分别缩写为 e、p、t，该选项覆盖 MANROFFSEQ。

- `-t`, `--troff`：用 groff -mandoc 把手册页格式化后送到标准输出，而不是交给分页器浏览。

- `-H[浏览器]`, `--html[=浏览器]`：让 groff 生成 HTML 并调用网页浏览器显示，浏览器取自参数、BROWSER 变量或编译期默认值，该选项隐含 -t 且只适用于 GNU troff。

- `-X[分辨率]`, `--gxditview[=分辨率]`：用 gxditview 在图形窗口里显示 groff 输出，分辨率可写 75、100 等，默认 75。

- `-Z`, `--ditroff`：让 groff 运行 troff 并调用合适的后处理器生成目标设备输出，隐含 -t。

- `--no-hyphenation`, `--nh`：禁用 nroff 的自动断字，只有原文本身带连字符的词才会断开。

- `--no-justification`, `--nj`：取消两端对齐，只保留左对齐，形成右边参差的文本。

- `--warnings[=警告名]`, `--no-subpages`, `-c`, `--catman`, `-R`, `--recode`：分别用于启用 groff 警告、禁止把 `git diff` 这类成对参数解释为 `git-diff`、供 catman 程序内部使用、以及按指定编码转换源文件而不做常规格式化，普通用户极少用到。

- `-?`, `--help`：打印帮助信息并退出；`--usage` 打印简短用法信息；`-V`, `--version` 显示版本信息。

MANPATH 是决定手册页搜索路径的环境变量，若已设置，man 就以它的值作为搜索路径；未设置时 man 依据 PATH 等推导出一个合适的路径。命令 manpath 可以直接打印当前生效的手册页搜索路径，方便确认某条手册是否会被找到。`-M` 会覆盖 MANPATH，而 `~/.manpath` 或系统配置里的 SECTION 指令则可以改变默认章节搜索顺序，默认的顺序是 1 n l 8 3 0 2 3type 5 4 9 6 7，并不只是简单的 1 到 9。

阅读手册页时，分页程序（通常是 less）的常用按键如下：空格或 f 向前翻一页，b 向后翻一页，回车或下箭头向下移动一行，上箭头向上移动一行，`/关键词` 从当前位置向前搜索，`?关键词` 向后搜索，n 跳到下一个匹配处、N 跳到上一个匹配处，g 跳到首行、G 跳到末行，q 退出阅读界面，h 显示分页器自带的按键帮助。部分终端里左右箭头还可以横向滚动过长的行。''',
    examples: '''**查看某个命令的手册页**

man 最基础的用法，打开 ls 命令的手册页阅读。

```bash
man ls
```

终端进入分页界面，典型片段如下：

```
LS(1)                            User Commands                           LS(1)

NAME
       ls - list directory contents

SYNOPSIS
       ls [OPTION]... [FILE]...

DESCRIPTION
       List information about the FILEs (the current directory by default).
       Sort entries alphabetically if none of -cftuvSUX nor --sort is specified.

OPTIONS
       -a, --all
              do not ignore entries starting with .

       -l     use a long listing format

SEE ALSO
       http://www.gnu.org/software/coreutils/manual/
```

逐字段解释：首行 `LS(1)` 中的 LS 是条目名，括号里的 1 表示该条目位于第 1 章，右侧的 `User Commands` 是章节标题；`NAME` 段给出名字和一行简介 `list directory contents`；`SYNOPSIS` 用 `[OPTION]...` 表示可跟多个选项、`[FILE]...` 表示可跟多个文件；`DESCRIPTION` 说明默认列出当前目录且默认按字母排序；`OPTIONS` 中 `-a` 用于显示以点开头的隐藏项，`-l` 使用长格式；`SEE ALSO` 给出进一步阅读的在线文档地址。

**查看指定章节的手册页**

同一个名字可能属于不同章节，把章节号写在名字前可精确指定。

```bash
man 2 open
```

典型片段如下：

```
OPEN(2)                  Linux Programmer\u0027s Manual                  OPEN(2)

NAME
       open, openat, creat - open and possibly create a file

SYNOPSIS
       #include <fcntl.h>

       int open(const char *pathname, int flags);
       int open(const char *pathname, int flags, mode_t mode);

DESCRIPTION
       Given a pathname for a file, open() returns a file descriptor, a small,
       nonnegative integer used in subsequent system calls read(2), write(2),
       lseek(2), fcntl(2), etc.
```

`OPEN(2)` 表明这是第 2 章的系统调用条目，`Linux Programmer\u0027s Manual` 是章节标题；`NAME` 行列出相关函数 open、openat、creat；`SYNOPSIS` 中的 `#include <fcntl.h>` 说明需要包含的头文件，两个函数原型表示 open 有带 mode 参数和不带 mode 参数两种形式；`DESCRIPTION` 说明成功时返回文件描述符，并提示后续系统调用会用到它。

**按关键词搜索手册描述**

不记得命令叫什么时，可以按功能关键词检索。

```bash
man -k "list directory contents"
```

输出（因系统而异）：

```
ls            (1)  - list directory contents
dir           (1)  - list directory contents
vdir          (1)  - list directory contents
```

每行分三段：最左是条目名，中间括号里是章节号，连字符之后是该条目的简短描述。三条结果说明 ls、dir、vdir 都在第 1 章且描述相同，可按习惯选用。

**按名字查询简短描述**

只想知道某条目的章节和一句话简介时用 -f。

```bash
man -f printf
```

输出：

```
printf (1)               - format and print data
printf (3)               - formatted output conversion
```

两行说明 printf 同时存在于第 1 章（shell 或命令行工具，格式化并打印数据）和第 3 章（C 库函数，格式化输出转换）；这正是需要写 `man 3 printf` 才能看到库函数版本的原因。

**只查看手册文件的存放位置**

排查 man 找不到手册的问题时，先确认文件是否被搜索到。

```bash
man -w ls
```

输出：

```
/usr/share/man/man1/ls.1.gz
```

该路径表示 ls 的手册源文件位于 man1 章节目录，并以 gzip 压缩存放；man 读取时会自动解压并格式化。

**列出所有同名条目的文件位置**

配合 -a 可以一次列出多个章节的手册文件。

```bash
man -wa printf
```

输出：

```
/usr/share/man/man1/printf.1.gz
/usr/share/man/man3/printf.3.gz
```

两行分别对应第 1 章和第 3 章的 printf 手册，说明系统同时安装了命令版和库函数版的手册源文件。

**依次显示所有同名手册页**

用 -a 让 man 不只在第一处停下，而是把每个条目都显示一遍。

```bash
man -a printf
```

执行后先显示第 1 章的 printf 手册，按 q 退出当前分页器后会自动接着显示第 3 章的 printf 手册，直到所有匹配条目浏览完毕。

**指定分页器直接输出结果**

不希望进入交互式分页界面时，可以把分页器指定为 cat。

```bash
man -P cat 5 passwd | head -n 20
```

该命令让 man 把第 5 章的 passwd 文件格式手册直接输出到管道，再交给 head 取前 20 行，适合在脚本里提取手册内容而不需要人工翻页。

**限定搜索的章节**

只在指定章节里查找，避免串到同名条目。

```bash
man -S 3 printf
```

输出的是 C 库函数 printf 的手册内容，SYNOPSIS 部分会出现 `#include <stdio.h>` 和 `int printf(const char *format, ...);` 这样的函数原型，而不是命令行工具的用法说明。

**使用自定义手册搜索路径**

为自行编译安装的软件指定手册目录。

```bash
man -M /usr/local/share/man mytool
```

man 只在 /usr/local/share/man 下按章节层级查找 mytool，不再沿用默认的 MANPATH，因此能避免误命中系统自带的同名手册。

**临时切换手册语言**

在装有中文手册的系统上尝试以指定语言显示。

```bash
man -L zh_CN.UTF-8 ls
```

若系统安装了对应的中文翻译，手册内容会以中文显示；若没有翻译文件，man 通常回退到英文原文。语言是否生效还取决于系统是否安装了相应语言包。

**把手册页导出为 PDF**

借助 groff 的 troff 设备直接生成排版文件。

```bash
man -Tpdf ls > ls.pdf
```

-T 隐含了 -t，使 man 不经分页器而把 groff 的 PDF 输出写入标准输出，重定向后得到 ls.pdf。类似的还可以用 `-Tps` 生成 PostScript 文件。

**查看当前的手册搜索路径**

manpath 命令打印 man 实际使用的搜索路径。

```bash
manpath
```

输出（因系统而异）：

```
/usr/local/share/man:/usr/share/man:/usr/share/man/zh_CN
```

输出是用冒号分隔的目录列表，man 会依次在这些目录下按 man1、man2 等章节子目录查找手册；若设置了 MANPATH，这里显示的就是该变量的值。

**阅读本地手册源文件**

对不在搜索路径中的手册文件，可以直接格式化查看。

```bash
man -l ./mypage.1
```

-l 把 ./mypage.1 当作本地 nroff 源文件直接格式化并显示，而不会去 manpath 里搜索，适合作者校对尚未安装的手册页。''',
  ),
  LinuxCommand(
    name: 'type',
    category: CategoryId.search,
    function: '判断命令在当前 shell 中的类型',
    basicUsage: '''```bash
type [选项] 名称...
```

type 用来回答一个看似简单却很实用的问题：当你在命令行输入某个名字并回车时，shell 到底会把它当成什么来执行。它给出的结果可能是别名 alias、shell 保留字 keyword、shell 函数 function、shell 内建命令 builtin，或者磁盘上的可执行文件 file。例如 type wc 通常输出 `wc is /usr/bin/wc`，说明输入 wc 时执行的是那个路径下的程序。

理解这些分类很有必要。别名会先把命令替换成另一串文本，保留字是 if、for 这类语法结构，函数是一段在当前 shell 中定义的代码，内建命令由 shell 自己直接处理，可执行文件则是磁盘上的程序。type 还能显示命令是否被 shell 缓存，输出中带 hashed 字样表示 shell 已经记住了它的完整路径，以后执行时不再重新搜索 PATH。

不带选项时，type 会给出一段完整描述：对别名显示它展开成什么，对函数显示函数体，对文件显示路径。加 -t 则只输出一个表示类型的单词，便于在脚本里做条件判断。加 -a 会列出同名的所有定义，因为一个名字完全可能同时是内建命令、函数和可执行文件，而 shell 实际执行时是有优先顺序的。

type 还可以一次检查多个名字，只要在命令后依次列出即可。若某个名字找不到，type 会给出错误提示并返回非 0 状态；全部找到则返回 0。由于 type 是 shell 内建命令，它反映的是当前这个 shell 会话的真实状态，包括本次会话里刚定义的别名和函数，这一点与外部工具只看磁盘文件完全不同。''',
    options: '''- `-a`：列出所有名字相同的命令定义，包括别名、保留字、函数、内建命令和磁盘上的可执行文件，按 shell 的解析顺序列出。想弄清为什么输入一个名字得到的不是预期结果时，这个选项最有用。

- `-t`：只输出一个表示类型的单词，取值是 alias、keyword、function、builtin 或 file 之一；找不到名字时什么也不输出并返回失败状态。适合在脚本中用条件语句判断命令属于哪一类。

- `-p`：仅当名字会被解析为磁盘上的可执行文件时，输出它的路径，其余情况什么也不输出。与 -a 同用时，type 不再查询哈希表，只按 PATH 顺序搜索文件。

- `-P`：强制对每个名字执行 PATH 搜索，即使它本来是内建命令或函数。例如对 pwd 使用 -P 可以得到磁盘上 pwd 程序的路径。若名字在哈希表中，-p 和 -P 会输出缓存的路径，它未必是 PATH 中第一个匹配项。

- `-f`：查找时不考虑 shell 函数，效果类似 command 内建命令。当一个函数遮蔽了同名命令、而你想知道去掉函数后会执行什么时，用这个选项。

type 的返回状态规则是：所有名字都找到时为 0，只要有一个找不到就非 0。哈希表的存在解释了为什么有时安装了新版本命令却仍被忽略：shell 记住了旧路径，直到执行 hash -r 清空缓存，或用 `type -ap 名字` 绕过缓存按 PATH 重新搜索。''',
    examples: '''**查看某条命令的类型**

最基本用法，给出名字即可。

```bash
type wc
```

输出：

```
wc is /usr/bin/wc
```

表示 wc 会被解析为磁盘上 /usr/bin/wc 这个可执行文件。若本次会话已经执行过 wc，输出可能变成 `wc is hashed (/usr/bin/wc)`，说明 shell 缓存了该路径。

**一次查看多个名字**

type 接受多个参数，逐个给出结果。

```bash
type wc head echo
```

输出：

```
wc is /usr/bin/wc
head is /usr/bin/head
echo is a shell builtin
```

三行分别说明 wc 和 head 是磁盘文件，echo 是 shell 内建命令；结果按命令行参数顺序排列。

**只输出类型单词**

用 -t 得到便于程序判断的单个词。

```bash
type -t echo
```

输出：

```
builtin
```

可能的取值只有 alias、keyword、function、builtin、file 五种，找不到名字时该命令不输出任何内容并返回非 0，因此可写成 `if [ "\$(type -t name)" = file ]; then ...` 这样的脚本判断。

**列出同一名字的所有定义**

用 -a 查看同名命令的完整清单，这是排查"为什么执行的不是我想的那个"的关键手段。

```bash
type -a pwd
```

输出：

```
pwd is a shell builtin
pwd is /usr/bin/pwd
pwd is /bin/pwd
```

逐行解释：第一行 `pwd is a shell builtin` 说明 shell 内建的 pwd 优先级最高，平时输入 pwd 用的是它；第二行 `pwd is /usr/bin/pwd` 是磁盘上的可执行文件，只有在显式绕过内建命令时才会用到；第三行 `pwd is /bin/pwd` 是同一程序通过 /bin 链接呈现的另一条路径，在很多发行版里 /bin 是指向 /usr/bin 的符号链接，因此会列出两次。若该名字还有别名或函数，-a 的输出中也会一并出现，并排在最前面。

**查看别名**

别名会把输入替换成另一段文本。

```bash
type ls
```

输出（因系统配置而异）：

```
ls is aliased to `ls --color=auto\u0027
```

表示输入 ls 时实际执行的是 ls --color=auto；这正是有时没写颜色参数却有彩色输出的原因。想绕过别名可以在命令前加反斜杠，或写 command ls。

**查看 shell 函数**

本次会话中定义的函数也会被识别。

```bash
greet() { echo "Hello"; }
type greet
```

输出：

```
greet is a function
greet () 
{ 
    echo "Hello"
}
```

第一行给出类型，后续几行打印函数体；函数只存在于当前 shell 会话，换新终端后用 type 就查不到了。

**查看保留字**

if、for 这类语法结构也能被查询。

```bash
type -t if
```

输出：

```
keyword
```

keyword 表示它是 shell 保留字而非普通命令；同类还有 for、while、case、function、[[ 等。

**只显示可执行文件路径**

用 -p 过滤掉非文件类型的结果。

```bash
type -p wc
```

输出：

```
/usr/bin/wc
```

输出只有路径，没有 `wc is` 前缀。若名字是内建命令，例如 `type -p pwd`，则没有任何输出，但退出状态仍是 0，因为名字本身是被找到的。

**强制搜索磁盘文件**

用 -P 绕过内建命令和函数。

```bash
type -P pwd
```

输出：

```
/usr/bin/pwd
```

即便 pwd 是内建命令，-P 仍强制在 PATH 中查找并返回可执行文件路径；而普通 `type pwd` 只会说它是 shell builtin。

**忽略函数的干扰**

函数遮蔽命令时，用 -f 查看去除函数后的结果。

```bash
wc() { echo "这是我自己的 wc"; }
type -f wc
```

输出：

```
wc is /usr/bin/wc
```

由于 -f 不查找 shell 函数，type 直接定位到磁盘上的 wc；不加 -f 时则会先显示刚定义的函数体。

**识别被缓存的命令**

shell 会记住执行过的命令路径。

```bash
type -a grep
```

输出可能包含：

```
grep is aliased to `grep --color=auto\u0027
grep is hashed (/usr/bin/grep)
grep is /usr/bin/grep
```

`hashed` 一行说明 grep 的路径已被缓存，shell 执行时直接取缓存值；若刚安装了新版本却仍运行旧程序，可执行 hash -r 清空缓存。

**查询不存在的名字**

找不到名字时给出错误并返回非 0。

```bash
type nosuchcmd
```

输出：

```
bash: type: nosuchcmd: not found
```

同时退出状态为 1，可在脚本中利用这一点检查命令是否存在，例如 `type -P tool >/dev/null || echo "缺少 tool"`。

**按 PATH 顺序列出所有可执行文件**

-a 与 -p 组合可绕过哈希缓存。

```bash
type -ap ls
```

输出：

```
/usr/bin/ls
/bin/ls
```

每行是一个在 PATH 中找到的可执行文件路径，按 PATH 中的目录顺序排列；与 -a 单独使用时不同，这里不会列出别名、函数或内建命令，也不会读取哈希表中的缓存路径。''',
  ),
  LinuxCommand(
    name: 'updatedb',
    category: CategoryId.search,
    function: '更新 locate 命令使用的文件名数据库',
    basicUsage: '''```bash
updatedb [选项]...
```

updatedb 的职责是维护一份记录着系统里有哪些文件的数据库，供 locate 查询使用。如果每次查找文件都临时遍历整个磁盘，速度会慢得难以接受，所以系统提前把路径信息收集好存成数据库，查找时直接检索这份清单，瞬间就能得到结果。这份清单记录的是上一次建库时各个目录树里的文件名单，并不是实时数据。

大多数发行版会通过定时任务每天自动运行一次这个命令，因此平时不用手动去管。数据库有固定的默认位置，常见的是 /var/lib/mlocate/mlocate.db，具体路径取决于系统配置。更新的时候，命令会读取 /etc/updatedb.conf 里的配置，决定哪些目录要扫描、哪些目录要跳过、哪些文件系统不进去。如果数据库已经存在，它会尽量复用其中没有变化的目录信息，只重新读取变动过的部分，从而加快更新速度。

正因为数据库是定期生成的，新建的文件在刚创建完的那段时间里用 locate 是找不到的，直到下一次自动更新为止。遇到这种情况，手动运行一次 updatedb 就能让新文件进入索引，随后再查找即可命中。这也是很多人遇到"文件明明存在却搜不到"时最先要确认的事情。

更新系统级的数据库通常需要 root 权限，因为扫描范围默认覆盖整个文件系统，其中不少目录只有管理员才能读取。以普通身份运行时，往往只能建一份私有的数据库，用来索引自己有权限访问的目录。私有数据库可以放在任意位置，但要注意，凡是能读这份数据库的人，都能看到里面收录的完整路径列表。

命令提供了不少调整扫描范围的选项。可以只扫描以某个目录为根的子树，其余部分一概不管；可以在配置的基础上再排除某些目录、某些文件系统或者某些文件名；也可以把结果写到指定的文件而不是默认位置。想了解扫描过程时，加上 -v 会把遇到的路径逐个打印出来，输出量通常很大，适合在排查某个目录为什么没被收录时使用。还有一些选项用来覆盖配置文件里的设置，或者控制数据库对文件可见性的处理方式。

需要留意的是，不同系统上的实现并不完全一致，选项名称和默认路径可能存在差异。以本机随附的说明为准，是避免用错选项最稳妥的办法。此外，把根本不存在的路径或写错大小写的名字写进排除列表，不会得到任何提示，排查时要仔细核对拼写。''',
    options: '''- `-f`：在配置已有的排除文件系统列表上，追加新的文件系统类型。后面给出的是以空白分隔的类型列表，例如临时文件系统或网络文件系统，扫描时遇到这些类型就会跳过，不去读取其中的内容。

- `-n`：在配置已有的排除文件名列表上，追加新的文件名。后面是以空白分隔的名称列表，凡是名字与之相同的文件或目录都不会被收录进数据库，常用来排除版本控制目录或缓存目录。

- `-e`：在配置已有的排除路径列表上，追加新的目录路径。后面是以空白分隔的路径列表，这些目录及其中的内容都会被跳过。路径末尾不要带斜杠，否则可能无法被正确识别。

- `-U`：只扫描以指定路径为根的那棵目录树，把结果写入数据库。默认情况下扫描的是整个文件系统，加上这个选项后范围被限定下来，适合建立只针对某个项目目录的私有索引。输出中的路径始终是绝对路径，不包含符号链接。

- `-o`：把生成的数据库写到指定的文件，而不是使用默认的数据库路径。建立私有数据库或者想把索引放在别处时，都要用到这个选项，随后查询时需要让 locate 指向这份数据库。

- `-l`：设置数据库的可见性标记。参数取一或者 yes 时，locate 在报告结果前会检查调用者是否有权限读取相应的父目录；取零或者 no 时则不做这种检查。建立私有数据库给其他用户共享时，通常要显式设成零。

- `-v`：显示处理过程。开启后，命令把扫描到的文件路径逐个输出到标准输出，能直观看到它正在处理哪些目录，输出量很大，一般只在需要确认某个目录是否被扫描到时才用。

- `-V`：显示版本和许可信息并退出。输出中包含命令的版本号以及版权声明，可用于确认当前安装的是哪个版本。

- `-h`：显示选项摘要并退出。帮助信息会列出各个选项及其作用，适合在记不清选项拼写时快速查阅。

- `--prunefs`：直接设定要排除的文件系统类型列表，覆盖配置文件中的对应设置。与 -f 的追加不同，这里给出的列表会完全替换原有配置。

- `--prunenames`：直接设定要排除的文件名列表，覆盖配置文件中的对应设置。给出的列表彻底替换原有配置，而不是在其基础上增加。

- `--prunepaths`：直接设定要排除的目录路径列表，覆盖配置文件中的对应设置。适用于想临时换一套排除规则而不改动配置文件的场合。

- `--prune-bind-mounts`：设定是否跳过绑定挂载的目录，覆盖配置文件中的对应设置。参数取一或零，用于决定挂载到别处的同一份内容要不要重复收录。

- `--debug-pruning`：把有关排除判断的调试信息写到标准错误输出。打开后可以看到每个路径是被收录还是被跳过以及原因，适合排查排除规则是否按预期生效。''',
    examples: '''**更新系统默认数据库**

不带任何选项直接运行，按配置文件里的规则扫描整个文件系统并更新默认数据库。

```bash
sudo updatedb
```

输出：

```
（无输出）
```

命令成功时不打印任何内容，只是在后台完成扫描并覆盖旧的数据库文件。这一步通常需要 root 权限，因为默认扫描范围包含许多普通用户读不到的系统目录。系统里的定时任务每天会自动执行它，手动运行主要用于刚装好系统、刚改动过配置，或者急着让新文件进入索引的场合。

**查看扫描过程**

加上 -v，命令会把遇到的路径一个接一个显示出来。

```bash
sudo updatedb -v
```

输出：

```
/
/etc
/etc/passwd
/etc/group
/home
/home/alice
/home/alice/.bashrc
/home/alice/report.txt
/var
/var/log
```

输出的每一行都是扫描过程中遇到的一个路径，按遍历顺序排列。开头是根目录，随后依次进入 etc、home、var 等分支。注意像 /home/alice/.bashrc 这样的隐藏文件也被收录进来，说明扫描不只针对普通文件。由于实际系统的文件数量庞大，真实输出会有成千上万行，这里只截取开头几行示意。这个选项主要用来确认某个目录有没有被扫描到。

**让新建的文件可以被 locate 找到**

文件刚创建时数据库里还没有它的记录，更新之后才能查到。

```bash
touch /home/alice/newfile_report.txt
locate newfile_report.txt
sudo updatedb
locate newfile_report.txt
```

输出：

```
/home/alice/newfile_report.txt
```

第一条 locate 命令没有输出，说明新文件还没有进入数据库。运行 updatedb 之后，再执行一次同样的查找，就得到了文件的完整路径。这解释了为什么有时候明明文件就在硬盘上，locate 却报告找不到：索引是定期刷新的，新建和删除的变动要等到下次更新才会反映出来。

**只扫描指定的目录树**

用 -U 把范围限定在某个目录，其余部分不纳入索引。

```bash
sudo updatedb -U /home/alice
locate newfile_report.txt
```

输出：

```
/home/alice/newfile_report.txt
```

命令只扫描以 /home/alice 为根的这棵树，生成的数据库里除了这个目录下面的文件，不会有系统其他位置的内容。需要提醒的是，如果不另外指定输出文件，这次的结果仍然会写到默认数据库，也就是把原来的系统索引替换成了只含这一个目录的版本。想保留系统索引，应当同时用 -o 指向另一个文件。

**排除指定的目录**

用 -e 在配置文件的排除列表之外再追加一个目录。

```bash
sudo updatedb -e /home/alice/cache
locate /home/alice/cache/
```

输出：

```
（无输出）
```

更新时，/home/alice/cache 这个目录以及它里面的一切都被跳过，因此随后查找该目录下的内容时什么也找不到。路径末尾没有带斜杠，这样排除规则才能被正确识别。这个选项是在配置文件已有规则的基础上追加，原本被排除的目录仍然保持排除状态。

**建立私有数据库并查询**

用 -o 指定输出位置，用 -U 限定范围，再用 -l 关闭可见性检查。

```bash
updatedb -l 0 -o /home/alice/mydb.db -U /home/alice/projects
locate -d /home/alice/mydb.db report
```

输出：

```
/home/alice/projects/annual_report.pdf
/home/alice/projects/report_draft.md
```

第一条命令以普通用户身份运行，不需要 root 权限，因为扫描范围只是自己的项目目录。它把索引写到自定义的文件里，而不是碰系统数据库。第二行让 locate 指向这份私有数据库进行查找，于是返回了两条路径。这里的 -l 0 关闭了可见性检查，意味着任何能读取该数据库文件的人都能看到其中的全部路径，分享给他人之前要考虑到这一点。

**追加排除文件系统和文件名**

用 -f 和 -n 分别追加要跳过的文件系统类型与文件名。

```bash
sudo updatedb -f tmpfs -n .git,node_modules
locate /home/alice/.git/config
```

输出：

```
（无输出）
```

-f 让命令跳过临时文件系统，这类文件系统里的内容本来也不适合长期收录。-n 追加了两个要排除的名字，分别是版本控制目录和前端依赖目录。因此随后查找 .git 目录下的配置文件时，数据库里根本没有对应记录，结果为空。被排除的文件名只要在路径中出现就会命中，不必写出完整路径。

**用选项直接覆盖配置中的排除路径**

不带前缀的长选项会整体替换配置文件里的对应设置。

```bash
sudo updatedb --prunepaths \u0027/tmp /var/tmp /home/alice/scratch\u0027
locate /home/alice/scratch/
```

输出：

```
（无输出）
```

这里给出的三个路径成为本次扫描唯一的排除列表，配置文件中原有的排除路径被这一份列表取代。因此 /home/alice/scratch 目录被跳过，查找时没有结果。这种写法适合临时换一套规则试试看，而不想真的去改动 /etc/updatedb.conf。注意路径之间用空白分隔，整组参数要用引号包起来作为一个整体传入。

**查看调试信息确认排除规则**

加上调试选项，可以看到每个路径被收录还是被跳过的判断过程。

```bash
sudo updatedb --debug-pruning -e /home/alice/cache 2>&1 | grep cache
```

输出：

```
prune: /home/alice/cache matches PRUNEPATHS entry /home/alice/cache
```

这一行说明 /home/alice/cache 命中了排除路径规则，因此被跳过了。调试信息写往标准错误输出，这里通过重定向把它合并到标准输出再做筛选。当怀疑某条排除规则没有按预期生效，或者某个目录莫名其妙没被收录时，打开这个选项能直接看到判断依据，比逐条比对配置要高效得多。

**查看版本与帮助信息**

用版本选项确认安装情况，用帮助选项查阅完整的选项清单。

```bash
updatedb -V
updatedb -h
```

输出：

```
updatedb 0.26
Copyright (C) 2005, 2007, 2009 Red Hat, Inc.
This is free software; see the source for copying conditions.  There is NO
warranty; not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

Usage: updatedb [OPTION]...
Update a database for mlocate.

  -f, --add-prunefs FS         add FS to PRUNEFS
  -n, --add-prunenames NAMES   add NAMES to PRUNENAMES
  -e, --add-prunepaths PATHS   add PATHS to PRUNEPATHS
  -U, --database-root PATH     store only results of scanning PATH
  -o, --output FILE            write database to FILE
  -v, --verbose                output file names as they are processed
  -l, --require-visibility FLAG  check file visibility before reporting
```

第一段是版本和许可声明，第二段是帮助信息。帮助里每个选项占一行，左边是短选项和长写法，右边是简要作用说明。由于各家发行版的实现可能存在差异，实际显示的版本号和选项列表会以本机安装的版本为准，这里展示的是常见的一款实现。''',
  ),
  LinuxCommand(
    name: 'whatis',
    category: CategoryId.search,
    function: '显示命令手册页的一行简短描述',
    basicUsage: '''```bash
whatis [选项] 名称...
```

whatis 用来快速查看某个名字对应的手册页是干什么的。它不去打开整页手册，而是从一个预先建立好的索引数据库里取出该条目 NAME 段的那一行简介，例如 whatis ls 会输出 `ls (1) - list directory contents`。输出格式固定为三列：条目名、用括号括起来的章节号、连字符后的简短描述。因为只查数据库，它的速度非常快，适合在翻看长手册之前先确认一个命令大致是做什么的。

这些描述来自手册页的 NAME 段，由 mandb 程序扫描系统里的手册文件后写入索引数据库。新安装软件后，如果 whatis 查不到对应条目，通常需要以管理员身份运行 mandb 更新数据库。数据库的内容是随手册页一起变化的，因此 whatis 显示的始终是手册作者写下的那一句话，而不是对命令行为的实时分析。

当同一个名字出现在多个章节时，whatis 会把它们逐行列出来，例如 printf 同时有第 1 章的命令版和第 3 章的库函数版，两行结果能提醒你查看时需要指定章节。

名称参数还可以按模式匹配。-w 把名称当作 shell 风格通配符，要求展开后与整个页面名匹配；-r 把名称当作正则表达式，只要匹配页面名的任意部分即可。使用这两种方式时，通常要给参数加引号或用反斜杠转义，以免 shell 先把星号、括号等字符展开掉。-s 可以把搜索限制在指定章节，-l 则让输出不被终端宽度截断。''',
    options: '''- `-w`, `--wildcard`：把每个名称当作含 shell 风格通配符的模式，展开后必须与整个页面名匹配才算命中。例如 whatis -w \u0027gcc*\u0027 列出所有以 gcc 开头的条目。注意通配符要加引号，否则会被 shell 先展开。

- `-r`, `--regex`：把每个名称当作正则表达式，只要匹配页面名的任意部分即可。例如 whatis -r \u0027^gcc\$\u0027 用锚定符实现精确查找。由于数据库检索的特性，该选项会让查询稍慢一些。

- `-s 列表`, `--sections=列表`, `--section=列表`：只在指定章节中搜索，列表用冒号或逗号分隔。例如 whatis -s 3 printf 只列出第 3 章的结果；若列表项写成 3perl 这样的带扩展名形式，则只匹配该精确章节。

- `-l`, `--long`：不按终端宽度裁剪输出。默认情况下过长的描述会被截断以避免排版难看，加上 -l 后可以看到完整的一行描述。

- `-d`, `--debug`：打印调试信息，用于排查数据库路径或配置读取问题。

- `-v`, `--verbose`：打印更详细的警告信息，便于了解搜索过程中发生的异常。

- `-m 系统[,...]`, `--systems=系统[,...]`：访问其他操作系统的手册页名称数据库，要连带本机数据库时需把 man 写进列表。该选项覆盖环境变量 SYSTEM。

- `-M 路径`, `--manpath=路径`：指定要搜索的手册页层级路径，用冒号分隔多个目录，覆盖环境变量 MANPATH。未设置时 whatis 会依据 PATH 推导合适的路径。

- `-L 区域`, `--locale=区域`：临时覆盖由 setlocale 推断出的区域设置。该设置直到真正开始搜索页面时才生效，帮助信息等仍用初始区域显示。

- `-C 文件`, `--config-file=文件`：使用指定的用户配置文件代替默认的 ~/.manpath。

- `-?`, `--help`：打印帮助信息并退出；`--usage` 打印简短用法信息；`-V`, `--version` 显示版本信息。

关于 `-e` 与 `-a` 的澄清：whatis 本身并没有这两个选项，精确匹配可以用 -w 加完整名字（通配符要求整名匹配）或 -r 加锚定正则来实现；而 -e 与 -a 是 apropos 的选项，分别用于精确匹配和"同时满足所有关键词"。若需要按描述内容搜索，请改用 apropos。

whatis 与 `man -f` 查询的是同一套索引数据库，输出也完全一致，可以把它当作 man -f 的简写形式。

whatis 的退出状态也值得留意：0 表示成功，1 表示用法或配置文件错误，2 表示运行错误，16 表示没有任何条目匹配。脚本里可以据此区分"查不到"和"命令用错了"两种情况。''',
    examples: '''**查询单条命令的简介**

最常用用法，直接给出名字。

```bash
whatis ls
```

输出：

```
ls (1)               - list directory contents
```

`ls` 是条目名，`(1)` 表示位于第 1 章，`list directory contents` 是手册 NAME 段的一句话描述，整行说明输入 ls 用于列出目录内容。

**查看同名条目所在的多个章节**

一个名字可能对应不同章节的手册。

```bash
whatis printf
```

输出：

```
printf (1)               - format and print data
printf (3)               - formatted output conversion
```

第一行是第 1 章的命令行工具，用于格式化并打印数据；第二行是第 3 章的 C 库函数，用于格式化输出转换。要看具体实现请分别使用 `man 1 printf` 和 `man 3 printf`。

**用通配符批量查询**

-w 让名称按 shell 通配符匹配整名。

```bash
whatis -w \u0027gcc*\u0027
```

输出（因系统而异）：

```
gcc (1)                  - GNU C compiler
gcc-11 (1)               - GNU C compiler
```

两行分别对应 gcc 和带版本号的 gcc-11，都是第 1 章的 GNU C 编译器条目；星号必须写在引号里，以免 shell 在当前目录尝试文件名的通配符展开。

**用正则精确匹配**

-r 配合锚定符只取完全相同的名字。

```bash
whatis -r \u0027^gcc\$\u0027
```

输出：

```
gcc (1)                  - GNU C compiler
```

`^` 和 `\$` 分别锚定名字的开头与结尾，避免把 gcc-11 之类一并列出；与 `whatis gcc` 相比，这里明确走的是正则匹配路径。

**限定章节查询**

-s 只返回指定章节的条目。

```bash
whatis -s 3 printf
```

输出：

```
printf (3)               - formatted output conversion
```

只剩第 3 章的库函数条目；若对包含扩展名的章节感兴趣，可以写 `whatis -s 3perl ...` 来精确匹配 3perl 而非整个第 3 章。

**查看未被截断的完整描述**

-l 关闭按终端宽度的裁剪。

```bash
whatis -l ls
```

输出：

```
ls (1)               - list directory contents
```

本例中描述本来就不长，加 -l 后与默认输出相同；当 NAME 段写得特别长时，默认输出会在终端宽度处截断，而 -l 会保留完整句子，便于脚本解析。

**指定手册搜索路径**

-M 覆盖默认的 MANPATH。

```bash
whatis -M /usr/local/share/man mytool
```

whatis 只在 /usr/local/share/man 这个手册层级中查找 mytool 的索引；若该目录下确实装了对应手册，就能查到简介，否则返回查不到的状态。

**临时指定查询语言**

-L 覆盖自动推断的区域设置。

```bash
whatis -L zh_CN.UTF-8 ls
```

若系统安装了中文手册及对应索引，输出的描述会是中文；否则回退到英文。语言是否生效取决于手册翻译包是否已安装。

**使用自定义配置文件**

-C 指定不同于 ~/.manpath 的配置。

```bash
whatis -C ~/.my-manpath ls
```

whatis 读取 ~/.my-manpath 中定义的搜索路径与章节顺序，适合同时维护多套手册环境的用户。

**查看详细警告信息**

-v 让搜索过程中的提示更详细。

```bash
whatis -v ls
```

正常情况下输出与不带 -v 时相同；当数据库有损坏条目或路径不可读时，-v 会打印额外警告，配合 -d 可以进一步定位问题。

**打印调试信息**

-d 用于排查数据库读取问题。

```bash
whatis -d ls
```

输出片段（因系统而异）：

```
using \u0027/etc/manpath.config\u0027 as configuration file
found manpath /usr/share/man
searching in /var/cache/man/index.db
```

逐行解释：第一行说明读取了哪个配置文件，第二行指出解析出的手册搜索路径，第三行显示实际查询的索引数据库文件路径；这些信息在 whatis 查不到条目时非常有用。

**确认与 man -f 等价**

两条命令给出相同结果。

```bash
whatis ls
man -f ls
```

两条命令都输出 `ls (1) - list directory contents`，因为它们查询的是同一套索引数据库。区别仅在于 man -f 是 man 的一个模式，而 whatis 是独立命令，参数写法更简洁。

**查询不存在的名字**

查不到时返回特定退出码。

```bash
whatis nosuchcmd; echo \$?
```

输出（因系统而异）：

```
nosuchcmd: nothing appropriate.
16
```

第一行是错误提示，第二行的 16 是退出状态，表示没有任何条目匹配。若刚安装完软件就出现这种情况，通常以管理员身份运行 mandb 重建索引即可。''',
  ),
  LinuxCommand(
    name: 'whereis',
    category: CategoryId.search,
    function: '定位命令的二进制源码与手册文件',
    basicUsage: '''```bash
whereis [选项] [-BMS 目录... -f] 命令名...
```

whereis 专门回答一个问题：某个命令相关的文件都放在哪里。它一次性查找三类文件，分别是可执行的二进制程序、源代码文件和 man 手册页，并把结果汇总在一行里输出。输出的基本形状是"命令名: 路径 路径..."，冒号前是你查询的名字，冒号后是找到的各个路径，某类文件没找到就干脆省略，不会报错也不会留下占位符。

它的速度非常快，原因是搜索范围被限定在一组预先设定好的标准目录里，典型如 /bin、/usr/bin、/usr/sbin、/usr/share/man、/usr/src 等，同时也会参考 PATH 和 MANPATH 环境变量。它不递归扫描整个磁盘，也不去查询任何数据库，只是到这些约定位置逐一比对文件名。代价是局限性明显：如果某个程序被装在 /opt、家目录或自定义前缀下，whereis 很可能一无所获；它也不关心你当前这个 shell 实际会执行哪一个程序，那是另外工具负责的事。

给进去的命令名会先做一点清理，比如去掉开头的路径部分，以及源代码控制产生的 s. 前缀，然后再去匹配。多个选项可以叠加，比如 -b 和 -m 一起用就是同时找二进制和手册；这些限制是累积的，并且只作用于其后的名字，所以可以在一条命令里给不同名字指定不同的查找类别。同理，-B、-M、-S 改变的是其后名字的搜索路径，改完就一直生效，直到被新的设置覆盖。

用的时候要注意几点。whereis 只比较文件名本身，不会拿模式里的目录部分去匹配，因此给它传路径没有意义。三类文件的顺序大致是二进制、源码、手册，但判断某个路径属于哪一类，最可靠的办法还是看它所在的目录：/usr/share/man 下的是手册，/usr/bin 或 /usr/sbin 下的是可执行文件，/usr/src 下的多半是源码。手册文件常以 .gz 结尾，这是正常的压缩格式，直接运行 man 命令时会自动解压。另外，用 -B、-M、-S 指定目录列表时，必须用 -f 来标记目录结束、文件名开始，否则 whereis 分不清哪些是目录哪些是要查的命令。''',
    options: '''- `-b`：只搜索二进制可执行文件。这是最常用的限制选项，当你只想知道程序装在哪里、不关心手册和源码时使用。它列出的结果里也可能混入与命令同名的目录，需要结合路径位置判断。

- `-m`：只搜索 man 手册页以及 Info 格式的文档。结果通常是 /usr/share/man 下经 gzip 压缩的 .gz 文件，直接用 man 命令查看即可，不必手工解压。

- `-s`：只搜索源代码文件。多数系统默认不安装软件包源码，所以这个选项经常返回空结果；只有装了对应的源码包时才会列出路径。

- `-u`：只显示那些"不正常"的命令，即指定类别的条目不是恰好各有一个的名字。比如配合 -m 使用时，它列出的是根本没有手册页、或者有多个手册页的命令，常用来排查哪些程序缺失文档。

- `-B 目录列表`：把二进制文件的搜索范围限制在给定的目录里，目录之间用空白分隔。它会影响其后的所有查询名字，直到出现新的路径设置。因为目录列表后面要跟命令名，所以必须配合 -f 使用才能正确区分两者。

- `-M 目录列表`：把手册和 Info 文档的搜索范围限制在指定目录，写法与 -B 相同，同样需要 -f 收尾。

- `-S 目录列表`：把源代码的搜索范围限制在指定目录，其他行为与 -B、-M 一致。

- `-f`：结束前面的目录列表，标志着其后开始是要查询的命令名。只要使用了 -B、-M 或 -S 中的任何一个，就必须用 -f 来分隔，否则 whereis 会把命令名也当成目录的一部分。

- `-l`：列出 whereis 实际使用的有效搜索路径，按二进制、手册、源码分类显示。不带 -B、-M、-S 时输出的是系统内建的标准路径，带上之后还能看到路径被替换后的效果。当某个命令怎么也找不到时，先用它确认搜索范围通常能找到原因。

- `-g`：把后面的名字当作 glob 通配模式来解释，而不是精确的命令名。whereis 始终只比较文件名本身，模式里写目录不会起作用，而且模式要用引号包住以免被 shell 提前展开，例如 whereis -g \u0027find*\u0027。

- `-h`、`--help`：显示帮助信息后退出。

- `-V`、`--version`：显示版本信息后退出。''',
    examples: '''**查询一个命令的全部相关文件**

不带选项时同时查找二进制、源码和手册三类文件。

```bash
whereis ls
```

输出：

```
ls: /usr/bin/ls /usr/share/man/man1/ls.1.gz
```

逐字段解释：开头的 ls 是查询的命令名，冒号是固定分隔符。后面的 /usr/bin/ls 是二进制可执行文件的路径，/usr/share/man/man1/ls.1.gz 是压缩过的 man 手册页。这里没有出现源码路径，说明标准源码目录里没有对应的文件，缺失的类别会被直接省略而不是留空。

**查询一个三类文件都齐全的命令**

有些命令能同时列出三类路径，便于逐字段辨认。

```bash
whereis bash
```

输出：

```
bash: /bin/bash /etc/bash.bashrc /usr/share/man/man1/bash.1.gz
```

bash 是命令名，/bin/bash 是可执行文件，/etc/bash.bashrc 是在源码搜索路径下命中的配置文件，/usr/share/man/man1/bash.1.gz 是手册页。可见中间那项并非真正的源代码，判断类别要看它所在的目录而非固定位置。

**只查找二进制文件**

-b 把结果限定为可执行程序。

```bash
whereis -b ping
```

输出：

```
ping: /bin/ping
```

只列出二进制路径，手册页等不再出现。若只想确认程序装在哪，这比查全部来得清爽。

**只查找手册页**

-m 让结果只剩文档文件。

```bash
whereis -m systemctl
```

输出：

```
systemctl: /usr/share/man/man1/systemctl.1.gz
```

看到这个路径就可以用 man systemctl 打开手册。末尾的 .gz 是压缩后缀，查看时无需手工解压。

**只查找源代码文件**

-s 专门找源码，但前提是系统装了对应源码包。

```bash
whereis -s gcc
```

输出：

```
gcc: /usr/src/gcc
```

如果系统没有安装源码包，这行就只会显示 gcc: 而没有任何路径，这并不代表命令本身不存在。

**一次查询多个命令**

命令名可以一次给多个，每个命令单独占一行。

```bash
whereis ls cp mv
```

输出：

```
ls: /usr/bin/ls /usr/share/man/man1/ls.1.gz
cp: /usr/bin/cp /usr/share/man/man1/cp.1.gz
mv: /usr/bin/mv /usr/share/man/man1/mv.1.gz
```

每行对应一个查询对象，结构完全一致，适合批量核对一组工具的安装情况。

**查看 whereis 实际搜索哪些目录**

-l 列出所有生效的搜索路径，排查"找不到"问题时很有用。

```bash
whereis -l | head -8
```

输出：

```
bin: /usr/bin
bin: /usr/sbin
bin: /usr/lib
bin: /usr/lib64
bin: /etc
man: /usr/share/man/man1
man: /usr/share/man/man2
src: /usr/src
```

bin 开头的是二进制搜索目录，man 开头的是手册目录，src 开头的是源码目录。命令若装在这些目录之外，whereis 自然搜不到。

**把二进制搜索限制到指定目录**

-B 配合 -f 只在给定目录里找可执行文件。

```bash
whereis -b -B /bin -f cp
```

输出：

```
cp: /bin/cp
```

-B /bin 把二进制搜索范围缩到 /bin，-f 表示目录列表到此为止，后面的 cp 才是要查的命令。若去掉 -f，cp 就会被误当成目录的一部分。

**把手册搜索限制到指定目录**

-M 同样需要 -f 收尾。

```bash
whereis -m -M /usr/share/man/man1 -f cal
```

输出：

```
cal: /usr/share/man/man1/cal.1.gz
```

这里只在 man1 目录下寻找 cal 的手册页，其他手册目录不再参与搜索。

**把源码搜索限制到指定目录**

-S 把源码查找范围限定在你指定的位置。

```bash
whereis -s -S /usr/local/src -f nginx
```

输出：

```
nginx: /usr/local/src/nginx-1.24.0
```

结果只来自 /usr/local/src，默认的标准源码目录被替换掉了。

**查找缺少文档的命令**

-u 配合 -m 能筛出没有手册页的程序。

```bash
cd /usr/bin && whereis -m -u *
```

输出：

```
customtool:
internal_script:
```

这些命令在标准手册目录里没有对应文档，所以被 -u 判定为条目异常而列出。若某个命令恰好有多个手册页，也会被算作异常一并列出。

**对不同的命令应用不同的查找类别**

-b 和 -m 这类限制是累积的，且只作用于其后的名字，后面出现的新限制会重置之前的设置。

```bash
whereis -bm ls tr -m gcc
```

输出：

```
ls: /usr/bin/ls /usr/share/man/man1/ls.1.gz
tr: /usr/bin/tr /usr/share/man/man1/tr.1.gz
gcc: /usr/share/man/man1/gcc.1.gz
```

ls 和 tr 同时查了二进制和手册，而 -m 出现后，gcc 就只查手册了。理解这种"限制作用于后续名字"的规则，才能正确阅读组合选项的结果。

**用通配符批量匹配命令名**

-g 把名字当作 glob 模式，适合按前缀查找一批命令。

```bash
whereis -g \u0027find*\u0027
```

输出：

```
find: /usr/bin/find /usr/share/man/man1/find.1.gz
findmnt: /usr/bin/findmnt /usr/share/man/man1/findmnt.1.gz
```

模式必须用引号包住，否则 shell 会先拿当前目录的文件名去展开它。whereis 只比较基本名，所以模式里写路径是无效的。

**查询未安装的命令**

命令找不到时，结果只有名字和冒号。

```bash
whereis terraform
```

输出：

```
terraform:
```

冒号后空无一物，表示标准目录里没有这个名字的任何相关文件。它也可能装在家目录或自定义 PATH 里，那种情况需要用其他工具确认。

**确认校验二进制与文档是否成对存在**

同时限定二进制和手册，再配合 -u，可以找出只有程序没有文档的情况。

```bash
cd /usr/bin && whereis -u -bm -f *
```

输出：

```
my_custom_app: /usr/bin/my_custom_app
```

这个命令有二进制但没有手册页，因此条目数不符合"每类恰好一个"的预期，被 -u 列出。这类检查常用于核对一批程序安装的完整性。''',
  ),
  LinuxCommand(
    name: 'which',
    category: CategoryId.search,
    function: '在 PATH 中查找并返回可执行文件的完整路径',
    basicUsage: '''```bash
which [选项] [--] 命令名...
```

which 回答的是一个很具体的问题：当你在终端里敲下某个命令名时，系统到底会去执行哪个文件。它沿着环境变量 PATH 里列出的目录，从左到右依次查找，一旦发现一个同名且拥有执行权限的文件，就把这个文件的完整路径打印出来，然后停止搜索。所以它默认只给出第一个匹配结果，也就是真正会被执行的那一个。

这里有一个关键边界要分清楚：which 只找可执行文件，它不认识 shell 内建命令、别名和函数。像 cd、pwd 这类内建命令，或者你自己定义的别名和函数，which 通常是找不到结果的，因为它们根本不是 PATH 目录里的可执行文件。想知道一个名字究竟是内建命令、别名、函数，还是外部程序，应该改用 type 命令，例如 type -a python 能列出这个名字在所有类别中的定义。正因为在"这个命令是什么"这件事上 type 更全面、更可靠，在脚本里判断命令是否存在也常推荐用 command -v 而不是 which。

典型场景有几个：确认某个软件装没装、装在哪里；当系统上同时存在多个版本时，弄清当前默认调用的是哪一个；排查为什么执行的是意料之外的程序，这往往是 PATH 里目录顺序导致的。which 的退出码也能传达信息，找到返回 0，全部没找到返回非零，因此它可以很自然地用在条件判断里。

使用时要注意几点。PATH 中目录的先后顺序直接决定结果，靠前目录里的同名程序会"遮蔽"后面的版本，所以不同用户、交互式 shell 与脚本里因为 PATH 不同，which 的结果也可能不一样。加上 -a 可以把所有匹配的可执行文件都列出来，便于发现重复安装。如果 PATH 里含有以点开头的相对目录，出于安全考虑通常应跳过，避免误执行当前目录下的同名程序。最后，哪些选项可用取决于你系统上 which 的具体实现：GNU which 支持下面列出的大部分长选项，而 -s 与 -p 这两个短选项主要出现在 BSD、macOS 的 which 以及 zsh 内建的 which 中，GNU 版本并不提供，用之前最好先确认。''',
    options: '''- `-a`、`--all`：打印 PATH 中所有匹配的可执行文件，而不只是第一个。多个版本并存时，用它可以看到完整清单，并据此判断默认执行的是哪一个。

- `-s`：静默模式，不输出路径，只用退出码表示是否找到，找到返回 0，否则返回非零。这个短选项出现在 BSD、macOS 的 which 以及 zsh 内建的 which 中，GNU which 并不提供；在脚本里只想判断存在性时，用 command -v 通常更稳妥。

- `-p`：在 zsh 的 which（即 whence）中，表示强制进行 PATH 搜索，即使目标其实是别名、函数或内建命令，也尝试打印出对应的可执行文件路径。GNU which 没有这个短选项，不要混用两套实现的选项写法。

- `--skip-alias`：忽略 --read-alias 的作用，即使 which 本身被设置成了带 --read-alias 的别名或函数，也只搜索普通的磁盘可执行文件。当你明确想找二进制而不想让别名定义混进结果时很有用。

- `-i`、`--read-alias`：从标准输入读取别名定义，把匹配的别名报告出来。它通常配合一个把 alias 输出通过管道喂给 which 的别名使用，例如 alias which=\u0027alias | which -i\u0027，这样查询时也能看到别名。

- `--read-functions`：从标准输入读取 shell 函数定义并报告匹配的函数，常配合形如 which() { declare -f | which --read-functions "\$@"; } 的函数使用，让 which 也能显示函数。

- `--skip-functions`：忽略 --read-functions 的作用，强制只搜索普通可执行文件，用法意图与 --skip-alias 类似。

- `--skip-dot`：跳过 PATH 中以点开头的目录，例如相对路径 . 或 .local/bin。这能避免误把当前工作目录下的同名程序当成目标，是重要的安全选项。

- `--skip-tilde`：跳过 PATH 中以波浪号开头的目录，以及位于用户家目录中的可执行文件。

- `--show-dot`：当匹配的程序来自以点开头的目录时，打印成 ./程序名 而不是展开后的完整路径，让输出更直观地提示这是个相对路径。

- `--show-tilde`：当目录恰好是用户家目录时，用波浪号代替输出完整的家目录路径，让结果更简洁。以 root 身份调用时该选项会被忽略。

- `--tty-only`：如果当前标准输入不是终端，就停止处理其右侧的选项。它主要用于让交互式场景下友好的别名设置在脚本、管道中自动失效，从而得到干净的完整路径输出。

- `-v`、`-V`、`--version`：打印 which 的版本信息后成功退出。

- `--help`：显示用法说明后成功退出。''',
    examples: '''**查找一个命令的完整路径**

默认找出 PATH 中第一个匹配的可执行文件。

```bash
which ls
```

输出：

```
/usr/bin/ls
```

这行路径就是当前执行 ls 时实际调用的程序。它来自 PATH 中靠前的目录，若 PATH 顺序变化，结果也可能跟着变。

**列出某个命令的所有版本**

-a 把 PATH 里所有同名的可执行文件都列出来。

```bash
which -a python
```

输出：

```
/usr/bin/python
/usr/local/bin/python
```

逐行解释：两行都是名为 python 的可执行文件，按它们在 PATH 中出现的先后顺序排列。第一行 /usr/bin/python 位于靠前的目录，因此是默认会被执行的那个；第二行 /usr/local/bin/python 是另一份安装，只有当 /usr/local/bin 排在 /usr/bin 前面，或前者被改名移走时才会被用到。多版本并存时，理解这个顺序就能解释"为什么跑的不是我想要的版本"。

**同时查找多个命令**

which 接受多个名字，每个结果独立输出。

```bash
which gcc make git
```

输出：

```
/usr/bin/gcc
/usr/bin/make
/usr/bin/git
```

每个名字对应一行路径。只要其中有一个没找到，which 的退出码就是非零，但找到的那些仍会照常打印。

**命令不存在时的表现**

找不到可执行文件时没有输出，退出码非零。

```bash
which nonexistent_command_xyz
echo \$?
```

输出：

```
1
```

第一行 which 没有任何输出，因为 PATH 中没有这个名字；紧接着的 echo \$? 打印上一条命令的退出码 1，据此可以在脚本里判断命令是否可用。

**确认当前默认执行的是哪个版本**

结合 PATH 一起看，可以解释多版本的选择逻辑。

```bash
echo "\$PATH"
which -a java
```

输出：

```
/usr/local/bin:/usr/bin:/bin
/usr/local/bin/java
/usr/bin/java
```

PATH 里 /usr/local/bin 排在 /usr/bin 前面，因此 which 先列出 /usr/local/bin/java，它也是默认执行的版本。调整 PATH 中目录的先后，就能改变实际调用的程序。

**跳过别名只看真实可执行文件**

当 which 被配置成会读取别名的别名时，--skip-alias 让它回归纯文件搜索。

```bash
which --skip-alias ls
```

输出：

```
/usr/bin/ls
```

即使环境里定义了别名，这里也只返回磁盘上的可执行文件，别名定义不会混进结果。

**从标准输入读取别名定义**

-i 配合管道可以让 which 同时报告别名。

```bash
alias | which -i ll
```

输出：

```
alias ll=\u0027ls -alF\u0027
```

这里 which 从 alias 的输出里找到 ll 这个别名并原样报告其定义。它依赖别名通过管道传入，单独的 which -i 不会自动读取当前 shell 的别名。

**静默判断命令是否存在**

在 BSD、macOS 或 zsh 中，-s 只返回退出码不打印路径。

```bash
which -s python && echo "已安装"
```

输出：

```
已安装
```

-s 不产生路径输出，找到时返回 0，于是 && 后面的 echo 得以执行。注意 GNU which 没有 -s，在那种系统上应改用 command -v python >/dev/null 达到同样目的。

**强制进行路径搜索**

在 zsh 中，-p 即使面对别名或函数也尝试给出可执行文件路径。

```bash
which -p ll
```

输出：

```
/usr/bin/ls
```

这里 ll 本身是个别名，但在 -p 作用下，zsh 的 which 会继续找出别名内容里实际用到的可执行程序。GNU which 不支持 -p，这一写法仅在相应实现中有效。

**跳过以点开头的 PATH 目录**

--skip-dot 避免误用当前目录下的同名程序。

```bash
which --skip-dot ls
```

输出：

```
/usr/bin/ls
```

假设当前目录里有一个叫 ls 的可执行文件且 PATH 含 "."，不加 --skip-dot 时它可能排在最前而被优先命中；加上之后这类目录被跳过，结果更可信。

**跳过家目录下的可执行文件**

--skip-tilde 忽略位于用户家目录里的程序。

```bash
which --skip-tilde mytool
```

输出：

```
/usr/local/bin/mytool
```

即使家目录下另有一个 mytool，它也会被跳过，只保留系统目录中的那一份。

**用波浪号简写家目录路径**

--show-tilde 把匹配到的家目录显示成 ~。

```bash
which --show-tilde q2
```

输出：

```
~/bin/q2
```

未加该选项时会显示成 /home/alice/bin/q2 这样的完整路径。以 root 运行时这个选项不生效。

**用点号简写相对目录**

--show-dot 让来自点目录的结果显示为相对形式。

```bash
which --show-dot mytool
```

输出：

```
./mytool
```

它提示这个程序是从 PATH 中的点目录找到的，而不是某个绝对路径目录，便于识别潜在的安全隐患。

**在非终端环境下关闭交互选项**

--tty-only 让写在它右侧的选项只在终端中生效。

```bash
alias which=\u0027which --tty-only --show-dot --show-tilde\u0027
which -a python
```

输出：

```
/usr/bin/python
/usr/local/bin/python
```

当 which 在管道或脚本里运行、标准输入不是终端时，--tty-only 右侧的 --show-dot、--show-tilde 不再处理，于是输出干净的完整路径，便于程序解析。

**查内建命令时的局限**

which 找不到 shell 内建命令，这时该用 type。

```bash
which cd
type cd
```

输出：

```
cd is a shell builtin
```

第一行 which cd 没有任何输出，因为 cd 不是 PATH 里的可执行文件；第二行 type cd 明确指出它是 shell 内建命令。这个对比正好说明了两者的分工。

**用 type 查看一个名字的全部身份**

type -a 能同时列出别名、函数、内建命令和外部文件，比 which 全面。

```bash
type -a python
```

输出：

```
python is /usr/bin/python
python is /usr/local/bin/python
```

这里列出的两个可执行文件路径与 which -a python 的结果一致，但 type 还能显示 which 无法识别的别名、函数和内建命令，因此判断"某个名字到底是什么"时应优先用它。

**在脚本中判断并获取路径**

which 的退出码可直接用于条件判断。

```bash
if command -v git >/dev/null; then
    echo "git 可用，路径是 \$(which git)"
else
    echo "git 不可用"
fi
```

输出：

```
git 可用，路径是 /usr/bin/git
```

先用 command -v 静默判断存在性，确认后再用 which 取路径。这样既利用了 which 给出完整路径的长处，又避免了它在某些环境下找不到命令时的干扰输出。''',
  ),
];
