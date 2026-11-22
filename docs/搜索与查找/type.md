# type

## 功能

判断命令在当前 shell 中的类型

## 基本用法

```bash
type [选项] 名称...
```

type 用来回答一个看似简单却很实用的问题：当你在命令行输入某个名字并回车时，shell 到底会把它当成什么来执行。它给出的结果可能是别名 alias、shell 保留字 keyword、shell 函数 function、shell 内建命令 builtin，或者磁盘上的可执行文件 file。例如 type wc 通常输出 `wc is /usr/bin/wc`，说明输入 wc 时执行的是那个路径下的程序。

理解这些分类很有必要。别名会先把命令替换成另一串文本，保留字是 if、for 这类语法结构，函数是一段在当前 shell 中定义的代码，内建命令由 shell 自己直接处理，可执行文件则是磁盘上的程序。type 还能显示命令是否被 shell 缓存，输出中带 hashed 字样表示 shell 已经记住了它的完整路径，以后执行时不再重新搜索 PATH。

不带选项时，type 会给出一段完整描述：对别名显示它展开成什么，对函数显示函数体，对文件显示路径。加 -t 则只输出一个表示类型的单词，便于在脚本里做条件判断。加 -a 会列出同名的所有定义，因为一个名字完全可能同时是内建命令、函数和可执行文件，而 shell 实际执行时是有优先顺序的。

type 还可以一次检查多个名字，只要在命令后依次列出即可。若某个名字找不到，type 会给出错误提示并返回非 0 状态；全部找到则返回 0。由于 type 是 shell 内建命令，它反映的是当前这个 shell 会话的真实状态，包括本次会话里刚定义的别名和函数，这一点与外部工具只看磁盘文件完全不同。

## 常用选项

- `-a`：列出所有名字相同的命令定义，包括别名、保留字、函数、内建命令和磁盘上的可执行文件，按 shell 的解析顺序列出。想弄清为什么输入一个名字得到的不是预期结果时，这个选项最有用。

- `-t`：只输出一个表示类型的单词，取值是 alias、keyword、function、builtin 或 file 之一；找不到名字时什么也不输出并返回失败状态。适合在脚本中用条件语句判断命令属于哪一类。

- `-p`：仅当名字会被解析为磁盘上的可执行文件时，输出它的路径，其余情况什么也不输出。与 -a 同用时，type 不再查询哈希表，只按 PATH 顺序搜索文件。

- `-P`：强制对每个名字执行 PATH 搜索，即使它本来是内建命令或函数。例如对 pwd 使用 -P 可以得到磁盘上 pwd 程序的路径。若名字在哈希表中，-p 和 -P 会输出缓存的路径，它未必是 PATH 中第一个匹配项。

- `-f`：查找时不考虑 shell 函数，效果类似 command 内建命令。当一个函数遮蔽了同名命令、而你想知道去掉函数后会执行什么时，用这个选项。

type 的返回状态规则是：所有名字都找到时为 0，只要有一个找不到就非 0。哈希表的存在解释了为什么有时安装了新版本命令却仍被忽略：shell 记住了旧路径，直到执行 hash -r 清空缓存，或用 `type -ap 名字` 绕过缓存按 PATH 重新搜索。

## 常用用法示例

**查看某条命令的类型**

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

可能的取值只有 alias、keyword、function、builtin、file 五种，找不到名字时该命令不输出任何内容并返回非 0，因此可写成 `if [ "$(type -t name)" = file ]; then ...` 这样的脚本判断。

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
ls is aliased to `ls --color=auto'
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
grep is aliased to `grep --color=auto'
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

每行是一个在 PATH 中找到的可执行文件路径，按 PATH 中的目录顺序排列；与 -a 单独使用时不同，这里不会列出别名、函数或内建命令，也不会读取哈希表中的缓存路径。
