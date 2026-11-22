# set

## 功能

设置 shell 选项与位置参数

## 基本用法

```bash
set [-abefhkmnptuvxBCEHPT] [-o option-name] [arg ...]
set +[-abefhkmnptuvxBCEHPT] [+o option-name] [arg ...]
set
set -o
```

set 的用途相当集中，主要做三件事：开关 shell 的各种行为、设置位置参数、以及在不带任何参数时列出当前 shell 的全部变量。前两种是它的核心，脚本里出现的那些 `set -e`、`set -x`、`set --` 都属于这两类。

先说选项的开关规则。以减号开头的表示打开某项行为，以加号开头的表示关闭同一项行为，两者成对出现。比如 `set -e` 打开"出错即退出"，`set +e` 就把它关掉。这种设计让脚本可以临时改变行为再恢复：进入某段代码前用 `set +e` 暂时容忍错误，出来后用 `set -e` 恢复严格。选项名有两种写法，一种是单字母的短写法如 -e、-x、-u，另一种是 `-o` 后面跟一个完整的名字，例如 `set -o pipefail`。很多短选项都有对应的长名字，两者作用完全相同，可以混用，例如 `set -e` 和 `set -o errexit` 是一回事。单独运行 `set -o` 会列出所有选项及其当前是开还是关，加上选项名则打开对应选项，`set +o` 不带选项名时会输出一份可以重新执行、用来恢复选项状态的文本。

再说位置参数。set 后面如果不是选项，这些参数就会被设置为脚本或函数的位置参数 $1、$2、$3……，同时 $# 变成参数的个数。`--` 在这里扮演关键角色：它宣告选项部分结束，其后的所有内容一律按位置参数处理，即使以减号开头也不会被误当成开关。这一点在接收以 `-` 开头的参数时非常重要。如果只写 `set --` 而不给任何参数，位置参数就被全部清空。

至于实际场景，最典型的是在脚本开头写 `set -euo pipefail`，让脚本在命令失败、引用未定义变量、管道中任一环节失败时立刻停下，避免带病运行；调试脚本时用 `set -x` 把每条实际执行的命令打印出来，看清执行流程；只想检查脚本语法而完全不执行时，用 `set -n`；需要让重定向不许覆盖已有文件时用 `set -C`。这些开关既可以在命令行临时使用，也可以写进脚本，是编写稳健脚本的基础工具。

## 常用选项

- 无参数：单独运行 set，按名称和值列出当前 shell 中所有的 shell 变量，通常按名字排序。它和 export 的区别在于这里列出的是全部 shell 变量，而不只是导出的环境变量。

- `-e`（errexit）：任何简单命令返回非零状态时立即退出 shell。这让脚本一旦出错就停下来，不会继续执行后面的命令。注意有几类情况不触发：作为 if、while、until 条件的一部分，出现在 && 或 || 列表中除最后一项外的位置，以及命令返回值被 `!` 取反时。管道失败是否算数还取决于是否同时打开了 pipefail。用 `set +e` 关闭。

- `-u`（nounset）：引用未设置的变量（除 $@ 和 $* 外）时，shell 立即报错并退出。它能在变量拼写错误或忘记赋值时尽早暴露问题，常和 -e 一起用。用 `set +u` 关闭。

- `-x`（xtrace）：每执行一条命令之前，先把展开后的命令行打印到标准错误，并在前面加上一个 + 号。这是最常用的调试手段，能看清变量展开后的真实命令和执行顺序。用 `set +x` 关闭。

- `-v`（verbose）：在读取每一行输入时就把它原样打印出来，出现在命令执行之前。与 -x 打印展开后的命令不同，-v 打印的是未经展开的原始输入。用 `set +v` 关闭。

- `-n`（noexec）：只读取并解析命令而不实际执行。用它做语法检查非常方便，例如 `bash -n script.sh` 可以检查脚本有无语法错误而不产生任何副作用。在交互式 shell 中打开后，输入的内容只被解析不被执行，用 `set +n` 关闭。

- `-o`：带选项名时打开对应的命名选项，例如 `set -o pipefail`、`set -o noglob`；用 `set +o 选项名` 关闭。不带选项名单独运行时，列出全部选项及当前状态。常见的命名选项有 errexit（同 -e）、nounset（同 -u）、xtrace（同 -x）、verbose（同 -v）、noexec（同 -n）、noglob（同 -f）、noclobber（同 -C）、allexport（同 -a）、braceexpand（同 -B）、histexpand（同 -H）、monitor（同 -m）、hashall（同 -h）、notify（同 -b）、privileged（同 -p）、onecmd（同 -t）、keyword（同 -k）、physical（同 -P）、errtrace（同 -E）、functrace（同 -T）、pipefail（管道中任一命令失败则整条管道失败）、ignoreeof（不能用 Ctrl-D 退出 shell）、history（启用命令历史）、posix（让行为更符合 POSIX 标准）等。`set +o` 不带参数时输出的是形如 `set -o 选项名` 的可执行文本，存下来以后 source 回去即可恢复整套选项。

- `-f`（noglob）：禁用文件名生成，也就是关闭通配符展开。打开后 `echo *` 会原样输出星号，而不是展开成当前目录的文件列表。需要把 `*`、?、[] 当作普通字符处理时很有用。用 `set +f` 恢复。

- `-C`（noclobber）：防止重定向覆盖已经存在的文件。打开后 `> 文件` 若目标已存在会报错，从而保护已有数据。确实想覆盖时可以写成 `>| 文件`，这种写法即使打开了 noclobber 也会强制截断。用 `set +C` 关闭。

- `-a`（allexport）：自动导出。打开后所有新赋值或新修改的变量都会被自动加上导出属性，不必再逐个写 export。适合需要一次性把大量变量传给子进程的场合。用 `set +a` 关闭。

- `-b`（notify）：立即报告后台作业的状态变化，而不必等到下一个提示符出现。开启 monitor 模式后通常会隐含这一行为。用 `set +b` 关闭。

- `-B`（braceexpand）：启用花括号展开，例如 `{1..3}` 展开为 `1 2 3`，`{a,b}` 展开为 `a b`。这是 bash 的默认行为，需要关闭时用 `set +B`。

- `-H`（histexpand）：启用历史展开，也就是用 `!` 引用历史命令的功能，交互式 shell 默认打开。在需要把 `!` 当作普通字符对待的脚本或场合，用 `set +H` 关闭它。

- `-m`（monitor）：启用作业控制模式。打开后 shell 会把每个作业放在独立的进程组，支持前后台切换（jobs、fg、bg），交互式 shell 通常默认开启。用 `set +m` 关闭。

- `-h`（hashall）：记住每条命令的完整路径并缓存起来，避免每次执行都重新搜索 PATH。这是默认行为，用 `set +h` 关闭后，每次查找命令都会重新搜索 PATH。

- `-k`（keyword）：把命令行上形如 `名字=值` 的赋值全部当作环境变量传递给命令，不论它出现在命令名之前还是之后。这个选项已经过时，很少使用。用 `set +k` 关闭。

- `-p`（privileged）：打开特权模式。在这种模式下，shell 不读取用户的环境配置文件，环境变量的继承受到限制（只继承少数几个如 SHELL、PATH、USER 等），常用于需要更干净、更可控环境的脚本。一旦打开，普通方式无法关闭。

- `-t`（onecmd）：读取并执行一条命令之后就退出 shell。适合只想让 shell 执行单条命令后就结束的场合。用 `set +t` 关闭。

- `-E`（errtrace）：让 ERR 类型的 trap 被 shell 函数、命令替换以及子 shell 中的命令继承。通常在 trap ERR 处理错误时使用，确保深层调用里出错也能触发同一处理器。用 `set +E` 关闭。

- `-P`（physical）：执行 cd、pwd 等与目录相关的操作时使用实际的物理路径，而不是保留符号链接的逻辑路径。用 `set +P` 关闭，回到默认的逻辑路径行为。

- `-T`（functrace）：让 DEBUG 和 RETURN 类型的 trap 被 shell 函数、命令替换以及子 shell 中的命令继承，常与调试跟踪配合使用。用 `set +T` 关闭。

- `+` 号关闭选项：只要在任意短选项或命名选项前把减号换成加号，就关闭对应的行为，例如 `set +e` 关闭 errexit、`set +o pipefail` 关闭 pipefail、`set +x` 停止跟踪。这是与打开选项完全对称的操作，脚本里常用来临时放宽限制，完成任务后再打开。

- `--`：标志选项结束，其后的所有参数都被当作位置参数，即使以减号开头也不再被解释为选项。当脚本需要接收 `-l`、`--verbose` 这类以减号开头的实参时，必须靠它来正确传参。

- 位置参数：set 后面非选项的参数会成为 $1、$2、$3……，$# 等于它们的个数，$@ 和 $* 代表全部位置参数。不带参数只写 `set --` 则清空所有位置参数，这在函数里重置参数或脚本重新分配参数时很常用。

## 常用用法示例

**不带参数查看所有 shell 变量**

单独运行 set 会列出当前 shell 的全部变量，这里用 grep 只看 HOME 一行。

```bash
set | grep '^HOME='
```

输出：

```
HOME=/root
```

**命令出错时立即退出**

打开 errexit 后，false 返回非零导致 shell 立即结束，后面的 echo 不会执行。这里用子 bash 演示，避免影响当前 shell。

```bash
bash -c 'set -e; echo "开始"; false; echo "结束"'
```

输出：

```
开始
```

"结束"没有出现，且整条命令的退出码为非零。

**临时关闭出错即退出**

用 +e 关掉 errexit 后，即使命令失败也会继续执行。

```bash
bash -c 'set -e; set +e; false; echo "仍在执行"'
```

输出：

```
仍在执行
```

**引用未定义变量时报错**

打开 nounset 后，引用没有赋值的变量会导致报错退出。

```bash
bash -c 'set -u; echo "$UNDEFINED_VAR"'
```

输出：

```
bash: UNDEFINED_VAR: unbound variable
```

echo 没有机会执行，错误信息写到了标准错误。

**跟踪命令的执行过程**

打开 xtrace 后，每条命令执行前都会先在标准错误上打印出来，前面带一个 + 号。

```bash
bash -c 'set -x; x=5; echo "x=$x"'
```

输出（其中前两行来自标准错误）：

```
+ x=5
+ echo x=5
x=5
```

可以看到变量先被展开成 5，再执行 echo。

**显示读入的原始命令行**

打开 verbose 后，脚本里读取到的每一行会先原样打印，再被执行。这里先写好一个小脚本再运行它。

```bash
echo 'echo "你好"' > demo.sh
bash -v demo.sh
```

输出（原始行打印到标准错误，echo 的结果在标准输出）：

```
echo "你好"
你好
```

第一行是 verbose 打印出的原始命令行，第二行是 echo 真正产生的结果。

**只做语法检查而不执行**

打开 noexec 后，命令只被解析不被执行，因此没有任何输出。

```bash
bash -c 'set -n; echo "这行不会执行"'
```

输出为空。若脚本本身有语法错误，这一阶段就会报出来，正是 `bash -n 脚本` 检查语法的原理。

**让管道中任何命令失败都算失败**

默认只按管道最后一条命令的返回值判断成败，打开 pipefail 后，任意一环失败整条管道就算失败。

```bash
bash -c 'false | true; echo "默认状态: $?"'
bash -c 'set -o pipefail; false | true; echo "pipefail 状态: $?"'
```

输出：

```
默认状态: 0
pipefail 状态: 1
```

默认情况下 true 的成功掩盖了 false 的失败，打开 pipefail 后失败被正确暴露。

**禁用通配符展开**

打开 noglob 后，`*` 不再展开成文件名列表，而是作为字面字符。

```bash
bash -c 'set -f; echo *'
```

输出：

```
*
```

**恢复通配符展开**

用 +f 关闭 noglob 后，`*` 重新展开为当前目录的文件名。

```bash
bash -c 'set -f; set +f; echo *'
```

输出是当前目录下的文件名列表，因所在目录而异，例如：

```
docs src README.md
```

**防止重定向覆盖已有文件**

打开 noclobber 后，向已存在的文件用 `>` 写入会被拒绝，保护原内容。

```bash
echo "旧内容" > protected.txt
bash -c 'set -C; echo "新内容" > protected.txt'
cat protected.txt
```

输出：

```
bash: protected.txt: cannot overwrite existing file
旧内容
```

报错写到标准错误，原文件内容保持不变。

**即使开启保护也强制覆盖**

用 `>|` 可以突破 noclobber 的限制，强制截断并写入。

```bash
echo "旧" > f.txt
bash -c 'set -C; echo "新" >| f.txt'
cat f.txt
```

输出：

```
新
```

**自动导出所有变量**

打开 allexport 后，新赋值的变量自动获得导出属性，无需再写 export。

```bash
bash -c 'set -a; VAR="自动"; env | grep "^VAR="'
```

输出：

```
VAR=自动
```

**花括号展开的开关**

-B 是默认打开的，所以 `{1..3}` 会展开；用 +B 关闭后就按字面输出。

```bash
bash -c 'set -B; echo {1..3}'
bash -c 'set +B; echo {1..3}'
```

输出：

```
1 2 3
{1..3}
```

**关闭历史展开中的叹号**

交互 shell 默认打开 histexpand，用 +H 关闭后 `!` 会按普通字符处理。

```bash
bash -c 'set +H; echo "!not_history"'
```

输出：

```
!not_history
```

**查看选项的当前状态**

`set -o` 列出所有选项及开关状态，这里只看三个常见的。

```bash
set -o | grep -E 'errexit|nounset|pipefail'
```

输出：

```
errexit         off
nounset         off
pipefail        off
```

**设置位置参数**

set 后面的参数会成为 $1、$2、$3，$# 是它们的个数。

```bash
set -- alpha beta gamma
echo "$1 / $2 / $3  共 $# 个"
```

输出：

```
alpha / beta / gamma  共 3 个
```

**用 -- 传递以减号开头的参数**

-- 之后的减号不再被当作选项，而被当成普通的位置参数。

```bash
set -- -l -a file
echo "1=[$1] 2=[$2] 3=[$3]"
```

输出：

```
1=[-l] 2=[-a] 3=[file]
```

**清空所有位置参数**

只写 `set --` 而不带参数，会把位置参数全部清掉。

```bash
set -- one two
set --
echo "剩余 $# 个位置参数"
```

输出：

```
剩余 0 个位置参数
```

**脚本开头的严格模式组合**

`-euo pipefail` 是常见的健壮性写法，一次打开出错退出、未定义变量报错和管道失败检测。

```bash
bash -c 'set -euo pipefail; echo "严格模式已开启"; set -o | grep -E "^(errexit|nounset|pipefail)"'
```

输出：

```
严格模式已开启
errexit         on
nounset         on
pipefail        on
```

三个选项都处于打开状态，脚本里的错误会更早、更明确地暴露出来。
