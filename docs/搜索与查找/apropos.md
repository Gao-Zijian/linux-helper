# apropos

## 功能

按关键词在手册描述中搜索相关条目

## 基本用法

```bash
apropos [选项] 关键词...
```

apropos 解决的是"我知道功能，但忘了命令叫什么"这类问题。它不去翻某一页手册，而是在所有手册页的简短描述中查找关键词，把命中的条目连同章节号和一句话描述列出来。例如 apropos printf 会列出 printf、fprintf、snprintf 等一大批相关条目，每行格式与 whatis 相同，都是"名字 章节 - 描述"。因为只检索索引数据库，查询速度很快。

关键词默认按正则表达式解释，且可以匹配页面名或描述中的任意位置。若给出多个关键词，默认只要命中其中任意一个就算匹配，属于"或"的关系；加上 -a 后则要求同时命中所有关键词，变成"与"的关系。加上 -e 会把关键词当作精确匹配，-w 则改用 shell 风格通配符。使用正则或通配符时，通常要给关键词加引号，以免 shell 先把特殊字符解释掉。

检索所用的数据库由 mandb 程序根据系统里的手册页建立，新装软件后若 apropos 查不到结果，以管理员身份运行 mandb 更新索引即可。与 whatis 只按名字查找不同，apropos 的核心是按描述内容查找，因此结果往往不止一条，同一概念可能同时出现在用户命令、库函数和配置文件的说明里。

还可以用 -s 把结果限制在某个章节，用 -l 避免长描述被终端宽度截断，从而更精确地筛选需要的条目。

## 常用选项

- `-e`, `--exact`：把每个关键词当作精确匹配，只对页面名或描述完全等于关键词的条目成立。例如 apropos -e printf 只列出名字或描述恰好是 printf 的条目，而不会带出 fprintf 之类。

- `-a`, `--and`：只显示同时匹配所有关键词的条目，默认是只要匹配任意一个关键词就显示。例如 apropos -a copy file 找出描述里同时包含 copy 和 file 的命令。

- `-s 列表`, `--sections=列表`, `--section=列表`：只在指定章节中搜索，列表用冒号或逗号分隔。例如 apropos -s 1 'list directory' 只查第 1 章的用户命令；列表项写成 3perl 这类带扩展名的形式时，只匹配该精确章节。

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

apropos 的退出状态与 whatis 一致：0 表示成功，1 表示用法或配置文件错误，2 表示运行错误，16 表示没有任何条目匹配。若设置了环境变量 POSIXLY_CORRECT，默认的搜索方式也是扩展正则，与现在的行为一致。

## 常用用法示例

**按关键词搜索描述**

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
apropos -r '^gcc$'
```

输出：

```
gcc (1)                  - GNU C compiler
```

`^` 与 `$` 把关键词锚定为完整单词，避免把 gcc-11 等一并列出；关键词要加引号，防止 shell 对括号等字符做解释。

**用通配符匹配**

-w 使用 shell 风格通配符。

```bash
apropos -w 'gcc*'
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
using '/etc/manpath.config' as configuration file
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
apropos zzzzznotfound; echo $?
```

输出（因系统而异）：

```
zzzzznotfound: nothing appropriate.
16
```

退出状态 16 表示没有任何条目匹配。若本应存在的条目查不到，通常是索引未更新，以管理员身份运行 mandb 后重试。
