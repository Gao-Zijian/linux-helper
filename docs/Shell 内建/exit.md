# exit

## 功能

让当前 shell 以指定退出码结束

## 基本用法

```bash
exit [退出码]
```

exit 用来结束当前 shell 或脚本，并把一个退出码交给调用它的父进程。给出退出码时，shell 就以这个数字作为状态结束；不给退出码时，则把最近一条命令的退出状态当作自己的结果，所以 exit 经常接在一段处理逻辑之后，把成败情况原样传递出去。调用方可以用特殊变量 $? 取到这个状态，据此判断脚本是成功还是失败。

退出码只能取 0 到 255 之间的整数，0 表示成功，非 0 表示某种失败。如果给出的数字超出范围，shell 会按 256 取模后再使用，例如 300 会变成 44，256 会变成 0，负数 -1 会变成 255，因此写大数时要格外小心，别让本想表示失败的数字模成了 0。传入的不是整数时，exit 会报 numeric argument required 并以状态 2 结束。脚本设置了 EXIT 陷阱的话，在真正退出之前还会先执行陷阱里安排的清理工作。

exit 一旦执行就不会返回，写在它后面的命令都没有机会运行，所以它常被放在脚本的末尾、错误分支里，或者用来提前终止整个流程。需要结束的只是某个函数或被 source 的文件时，应当改用 return，因为 exit 会把整个 shell 一起关掉。

## 常用选项

exit 没有短选项或长选项，它只接受一个可选的整数参数，写法和含义如下：

- `退出码`：可选整数，指定 shell 结束时的状态，有效范围是 0 到 255；省略时采用最后一条命令的退出状态。可写成 exit 0 表示成功，exit 1 表示一般失败。

- `退出码范围`：超过 255 或为负数时按 256 取模，例如 exit 300 得到 44，exit -1 得到 255；非整数参数会被拒绝，报 numeric argument required，退出状态为 2。

- `与 return 的区别`：exit 结束的是整个 shell 或脚本，执行后不会再回到调用处；return 只从当前函数或被 source 的文件中返回，可以继续其后的代码。在脚本顶层直接写 return 会报错，在函数中用 exit 则会连整个脚本一起结束。

- `EXIT 陷阱`：设置了 trap ... EXIT 时，无论正常退出还是出错退出，陷阱都会在 shell 终止前执行，适合做资源清理和临时文件删除。

- `无参数形式`：单独写 exit 等价于 exit $?，把上一条命令的状态透传出去，常用于脚本的收尾行。

## 常用用法示例

**以指定退出码结束脚本**

exit 之后的命令不再执行，外层通过 $? 拿到 3。

```bash
cat > demo.sh <<'EOF'
echo 开始
exit 3
echo 这行不会执行
EOF
bash demo.sh; echo "脚本退出码=$?"
```

输出：

```
开始
脚本退出码=3
```

**不带参数时沿用上一条命令的状态**

前面的 false 返回 1，所以无参数的 exit 也让 shell 以 1 结束。

```bash
bash -c 'false; exit'; echo "退出码=$?"
```

输出：

```
退出码=1
```

**上一条命令成功时退出码为 0**

把 false 换成 true，退出状态随之变成 0。

```bash
bash -c 'true; exit'; echo "退出码=$?"
```

输出：

```
退出码=0
```

**把上一条命令的状态原样透传出去**

用 $? 把内部命令的失败状态直接作为退出码返回。

```bash
bash -c '不存在的命令xyz 2>/dev/null; exit $?'; echo "退出码=$?"
```

输出：

```
退出码=127
```

**退出码超过 255 时按 256 取模**

300 对 256 取模得 44，256 取模后变成 0，可能把失败误报成成功。

```bash
bash -c 'exit 300'; echo "300 的退出码=$?"
bash -c 'exit 256'; echo "256 的退出码=$?"
```

输出：

```
300 的退出码=44
256 的退出码=0
```

**负数退出码同样取模**

-1 按 256 取模得到 255。

```bash
bash -c 'exit -1'; echo "退出码=$?"
```

输出：

```
退出码=255
```

**非整数参数被拒绝**

传入 abc 时报错，并以状态 2 结束，提示文字因环境而异。

```bash
bash -c 'exit abc'; echo "退出码=$?"
```

输出：

```
bash: line 1: exit: abc: numeric argument required
退出码=2
```

**退出前触发 EXIT 陷阱**

陷阱里的清理动作在 shell 真正结束前执行。

```bash
bash -c 'trap "echo 执行清理" EXIT; echo 主流程; exit 0'; echo "退出码=$?"
```

输出：

```
主流程
执行清理
退出码=0
```

**脚本顶层使用 return 会报错**

return 只能用在函数或被 source 的文件里，直接写在脚本顶层会失败。

```bash
cat > badreturn.sh <<'EOF'
return 5
EOF
bash badreturn.sh; echo "退出码=$?"
```

输出：

```
badreturn.sh: line 1: return: can only `return' from a function or sourced script
退出码=2
```

**函数里的 return 只结束函数，exit 结束整个脚本**

用 return 时脚本继续往下走，换成 exit 则整个脚本结束。

```bash
cat > func.sh <<'EOF'
f() { echo 函数内; return 7; }
f
echo 函数返回后仍继续
exit 9
EOF
bash func.sh; echo "退出码=$?"
```

输出：

```
函数内
函数返回后仍继续
退出码=9
```

**在错误分支中提前退出**

条件不满足时打印提示并以状态 1 结束，满足时正常往下走。

```bash
cat > check.sh <<'EOF'
[ -f "$1" ] || { echo "文件不存在"; exit 1; }
echo "文件存在"
EOF
touch demo.txt
bash check.sh demo.txt; bash check.sh /不存在的路径; echo "最后退出码=$?"
```

输出：

```
文件存在
文件不存在
最后退出码=1
```
