# source

## 功能

在当前 shell 中读取并执行脚本文件

## 基本用法

```bash
source [-p 路径] 文件名 [参数...]
```

source 把指定文件里的每一行都当作 shell 命令来读取并执行，而且执行就发生在当前的 shell 环境里，不会另起一个进程。这一点带来一个很重要的结果：文件里定义的变量、函数、别名，以及 cd 改变的工作目录、set 设置的选项，在文件执行完毕后依然留在当前会话中，后续命令可以直接使用。因此它最常见的用途就是加载配置文件、函数库和环境变量定义，让这些设置立刻对当前 shell 生效。

文件名里如果带有斜杠，source 就按这个路径去找文件；如果不带斜杠，它会在 PATH 列出的目录里搜索，在非 POSIX 模式下找不到时还会顺带查找当前目录。加 -p 并给出一个以冒号分隔的目录列表时，source 会改到这个列表里找文件，而不再看 PATH，也不会回退到当前目录。要加载的文件不需要有执行权限，只要有可读权限就够了，因为它是由当前 shell 逐行读取的，而不是被当作程序启动。

文件名之后还可以跟若干参数，这些参数会成为执行该文件期间的位置参数 $1、$2 等；不传参数时，原有的位置参数保持不变。source 执行完以后，返回值是文件里最后一条命令的退出状态，如果文件是空的则返回 0；找不到文件或文件不可读时返回非 0 状态。由于 source 是直接执行文件内容，对它加载的文件要保持谨慎，只加载自己信任的内容。

## 常用选项

- `-p 路径`：把"路径"当作以冒号分隔的目录列表，在这个列表里查找文件名，而不是使用 PATH。它同时取消了在当前目录中的回退查找。这个选项需要较新的 Bash 版本（5.3 及以上）支持，老版本会报无效选项。

- 文件名与参数：第一个非选项参数是文件名，其余参数在文件执行期间充当位置参数 $1、$2……；source 本身没有其他短选项或长选项。

- 与直接执行脚本的区别：直接运行 ./脚本.sh 或 bash 脚本.sh 会启动一个新进程，脚本里的变量、函数和 cd 的效果都随进程结束而消失；source 不创建新进程，所有改动都留在当前 shell。因此在脚本里想让设置对调用者生效必须用 source，而想隔离影响时应当直接执行。

- 与点命令的关系：点号写法 . 文件名 与 source 文件名 功能等价，点号是 POSIX 标准形式，source 是 Bash 提供的同义写法；两者的返回值规则一致。

- 返回值：等于文件中最后一条命令的状态，空文件返回 0，文件找不到或不可读返回非 0。需要判断加载是否成功时，紧跟 echo $? 检查。

- 搜索行为：文件名带斜杠时直接按路径读取；不带斜杠时默认按 PATH（以及非 POSIX 模式下的当前目录）查找，可用 shopt 的 sourcepath 选项关闭 PATH 搜索。

## 常用用法示例

**加载脚本让变量保留在当前 shell**

source 在当前 shell 执行文件，所以里面定义的变量在命令结束后仍然存在。

```bash
cat > vars.sh <<'EOF'
name="张三"
EOF
source vars.sh
echo "姓名=$name"
```

输出：

```
姓名=张三
```

**直接执行脚本时变量不会保留**

同一份脚本用 bash 执行时，变量只存在于子进程，回到外层就取不到值。

```bash
cat > city.sh <<'EOF'
city="北京"
EOF
bash city.sh
echo "直接执行后：[$city]"
source city.sh
echo "source 后：[$city]"
```

输出：

```
直接执行后：[]
source 后：[北京]
```

**用点号代替 source**

点号写法与 source 完全等价，同样在当前 shell 执行文件。

```bash
. ./vars.sh
echo "$name"
```

输出：

```
张三
```

**向被加载的脚本传递参数**

文件名后面的参数会成为脚本执行期间的位置参数。

```bash
cat > args.sh <<'EOF'
echo "第一个参数=$1"
echo "参数个数=$#"
EOF
source args.sh 苹果 香蕉
```

输出：

```
第一个参数=苹果
参数个数=2
```

**source 结束后原来的位置参数会恢复**

加载期间使用的是临时位置参数，source 完成后外层的 $1 和 $# 回到原样。

```bash
set -- 甲 乙
source args.sh 苹果 香蕉
echo "回到外层：$1 $#"
```

输出：

```
第一个参数=苹果
参数个数=2
回到外层：甲 2
```

**文件中切换目录会影响当前 shell**

因为就在当前 shell 执行，cd 的效果会保留下来。

```bash
cat > godir.sh <<'EOF'
cd /tmp
EOF
source godir.sh
pwd
```

输出：

```
/tmp
```

**返回值等于文件里最后一条命令的状态**

文件最后执行的是 false，所以 source 返回 1。

```bash
cat > status.sh <<'EOF'
false
EOF
source status.sh; echo "返回值=$?"
```

输出：

```
返回值=1
```

**文件不存在时返回非 0**

找不到文件时 source 报错并返回非 0，提示文字因环境而异。

```bash
source 不存在的文件.sh; echo "返回值=$?"
```

输出：

```
bash: 不存在的文件.sh: No such file or directory
返回值=1
```

**加载没有执行权限的文件**

只要文件可读就能被加载，不需要可执行权限。

```bash
printf 'echo 无需执行权限\n' > noexec.sh
chmod -x noexec.sh
source ./noexec.sh
```

输出：

```
无需执行权限
```

**用 -p 从指定目录查找文件**

Bash 5.3 及以上可用 -p 指定搜索路径，不必改动当前 shell 的 PATH。

```bash
mkdir -p /tmp/libdir
printf 'echo 来自自定义路径\n' > /tmp/libdir/lib.sh
source -p /tmp/libdir lib.sh
```

输出：

```
来自自定义路径
```

**加载脚本中定义的函数**

函数定义会留在当前 shell，加载后可以直接调用。

```bash
cat > funcs.sh <<'EOF'
greet() { echo "你好，$1"; }
EOF
source funcs.sh
greet 世界
```

输出：

```
你好，世界
```

**用 return 提前结束并指定返回值**

在被加载的文件里，return 会结束 source 并把指定状态带回来，后续行不再执行。

```bash
cat > early.sh <<'EOF'
echo 开始
return 42
echo 这行不会执行
EOF
source early.sh; echo "返回值=$?"
```

输出：

```
开始
返回值=42
```
