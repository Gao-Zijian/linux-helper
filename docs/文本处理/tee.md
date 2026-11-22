# tee

## 功能

将标准输入同时写入文件和标准输出

## 基本用法

```bash
tee [-a] [-i] [文件...]
```

tee 从标准输入读取数据，把内容同时写入命令行指定的一个或多个文件以及标准输出，实现"既看到输出又保存到文件"的效果。tee 会覆盖已有文件的内容，加 -a 选项则改为追加到文件末尾。tee 在管道中间使用时可以一边把数据传递给下一个命令，一边把当前数据存档，也可以一次写入多个文件做备份。

tee 常用于需要同时显示和记录输出的场合，比如安装日志的保存、命令输出的实时查看与留档、在管道中途提取中间结果，以及脚本中需要把输出复制到多处的场景。

## 常用选项

- `-a` / `--append`：追加到文件末尾而不是覆盖文件原有内容。
- `-i` / `--ignore-interrupts`：忽略中断信号（SIGINT），即使按 Ctrl+C 中断也不会中断 tee 写文件的过程。
- `--help`：显示帮助信息并退出。
- `--version`：显示版本信息并退出。

## 常用用法示例

**同时显示输出并保存到文件**

```bash
echo 'hello tee' | tee out.txt
```

输出：

```text
hello tee
```

命令把 `hello tee` 写入 out.txt 文件的同时也在终端显示出来：终端上看到的 `hello tee` 是标准输出，out.txt 文件的内容也是 `hello tee`。tee 的核心作用就是让一份输入同时流向文件和标准输出两个方向。

**追加而不是覆盖文件**

```bash
echo 'first line' | tee log.txt
echo 'second line' | tee -a log.txt
cat log.txt
```

输出：

```text
first line
second line
```

第一条命令用 tee 创建并写入 log.txt，第二条命令用 `tee -a` 把 `second line` 追加到文件末尾而不是覆盖原有内容。如果不加 -a，第二条命令会把 log.txt 原有的 `first line` 覆盖掉。

**同时写入多个文件**

```bash
echo 'backup content' | tee file1.txt file2.txt
```

输出：

```text
backup content
```

tee 可以接受多个文件名，把同一份输入同时写入 file1.txt 和 file2.txt，终端也照常显示。这个特性适合做简单备份，一次写入生成多份相同内容的文件。

**在管道中途提取中间结果**

```bash
echo -e 'a\nb\nc\nd' | grep -v c | tee filtered.txt | tr a-z A-Z
cat filtered.txt
```

输出：

```text
A
B
D
```

tee 在管道中间把 grep 过滤后的结果（不含 c 的行）存入 filtered.txt，同时继续传递给后面的 tr 转换为大写。终端最终显示的是 tr 的输出（大写），filtered.txt 保存的是 tee 位置的中间结果（小写）。

**保存命令输出并查看**

```bash
ls | tee ls_output.txt
```

输出：

```text
demo.txt
filtered.txt
file1.txt
file2.txt
log.txt
ls_output.txt
out.txt
```

ls 的输出在终端显示的同时被存入 ls_output.txt，方便后续查看或留档。tee 在这里相当于"显示 + 重定向"的合并写法，比 `ls > file` 后再 cat 更快捷。

**记录安装或构建日志**

```bash
echo 'installing package...' | tee install.log
```

输出：

```text
installing package...
```

把安装过程的输出同时显示和写入 install.log，用户能实时看到进度，日志文件也完整保留以备排查问题。配合 `2>&1` 可以连同错误信息一起记录。

**忽略中断信号持续写入**

```bash
echo 'important data' | tee -i important.txt
```

输出：

```text
important data
```

`-i` 让 tee 忽略 Ctrl+C 产生的中断信号，即使终端被中断，tee 仍会把已读到的数据写完文件。在长时间写入或网络传输中记录数据时，这个选项能防止数据因意外中断而丢失。

**与 sudo 配合写入受限文件**

```bash
echo 'config line' | sudo tee /etc/example.conf
```

输出：

```text
config line
```

普通用户无法用 `>` 直接写入 /etc 下的文件（权限不足），但可以通过 sudo 提权执行 tee 来写入。这是 tee 在系统管理中最常见的用法之一，解决了管道中提权写文件的问题。

**追加多行内容到日志文件**

```bash
printf 'error: disk full\nwarning: low memory\n' | tee -a system.log
```

输出：

```text
error: disk full
warning: low memory
```

用 printf 生成两行日志并追加到 system.log，终端同时显示这两行内容。`tee -a` 特别适合日志收集场景，可以多次运行不断追加新的日志记录。

**静默写入不显示输出**

```bash
echo 'silent write' | tee file.txt > /dev/null
cat file.txt
```

输出：

```text
silent write
```

tee 的标准输出被重定向到 /dev/null 丢弃，但文件写入照常进行，所以终端不显示内容而文件里有数据。这个组合相当于纯粹的重定向写文件，但保留了 tee 写多文件的能力。

**配合脚本变量记录执行过程**

```bash
echo 'step 1: check disk' | tee -a run.log
echo 'step 2: install dep' | tee -a run.log
cat run.log
```

输出：

```text
step 1: check disk
step 2: install dep
```

脚本的每个执行步骤都用 `tee -a` 记录到 run.log 并显示，形成完整的执行轨迹。与直接重定向相比，这种写法在调试时能看到实时输出，运行结束后也有完整日志可查。

**同时写入两个文件并追加**

```bash
echo 'dual write' | tee -a primary.txt secondary.txt
```

输出：

```text
dual write
```

`tee -a` 支持多文件追加，把 `dual write` 同时追加到 primary.txt 和 secondary.txt 两个文件，终端也照常显示。多文件与追加选项可以自由组合使用。
