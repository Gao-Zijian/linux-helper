# make

## 功能

根据 Makefile 的规则自动构建和更新目标文件

## 基本用法

```bash
make [选项] [目标...]
```

make 是一个根据描述文件自动决定"该重新生成什么"的构建工具。它在当前目录寻找名为 Makefile（或 makefile、GNUmakefile）的文件，读取里面写好的规则，然后判断哪些产物过期了，只重新构建那些需要更新的部分。最常见的场景就是编译项目：改动了一个源文件后执行 `make`，它只重新编译受影响的文件并链接，而不是把所有东西从头做一遍。

Makefile 的核心是一条条规则，写法是"目标: 依赖"，下一行用一个 Tab 缩进写出要执行的命令。目标通常是最终要生成的文件（如可执行文件或 .o），依赖是生成它所需要的源文件或其他目标，命令则解释如何由依赖得到目标。比如 `hello: hello.c` 表示 hello 依赖 hello.c，下面缩进行写 `gcc hello.c -o hello`。注意命令行必须以 Tab 开头，用空格代替会报错，这是刚接触 make 时最容易踩的坑。

make 决定是否重建的关键是比较时间戳。它会检查每个目标是否比它的所有依赖都新：如果目标不存在，或者某个依赖的修改时间比目标还晚，就认定目标过期，执行对应命令把它更新；如果目标比所有依赖都新，就认为"已是最新"而跳过。正是这个机制让增量构建成为可能——没改动的部分不会重新编译。执行 make 时，它会先把要运行的命令原样打印到终端再交给 shell 执行，所以你在屏幕上看到的命令行就是它实际做的事。

默认情况下，make 构建 Makefile 里的第一个目标；也可以通过参数显式指定要构建哪个目标，例如 `make clean` 执行清理。还可以通过变量让规则更易维护，用 `$@` 代表当前目标、`$^` 代表所有依赖、`$<` 代表第一个依赖。大型项目里常用 `make -j` 并行跑多个任务来加快构建，用 `make -n` 先看它打算做什么而不真正执行。写 Makefile 时把"不生成真实文件"的动作（如 clean）声明为伪目标，能避免目录里恰好有同名文件时被误判为已最新。

## 常用选项

- `-f 文件`：指定要读取的 Makefile 文件名，代替默认的 GNUmakefile、makefile、Makefile。当规则写在自定义文件（如 Makefile.linux）里时用 `-f Makefile.linux` 指明。

- `-n`：空运行，只把本该执行的命令打印出来，并不真正执行。适合先确认 make 的计划是否正确，例如 `make -n` 看看会重编哪些文件。

- `-B`：强制重建所有目标，不管时间戳是否最新。当你想绕过时间戳判断、完整重新生成一遍所有产物时使用。

- `-j [N]`：并行执行，允许 N 个命令同时运行。写 `make -j4` 表示最多 4 个任务并行，能显著缩短多文件项目的构建时间；不写数字时通常不限制并发数。并行构建要求 Makefile 里的依赖关系写正确，否则可能出现竞争。

- `-s`：静默模式，执行时不打印命令本身，只显示命令产生的输出。想让构建过程更干净时用。

- `-k`：出错后继续。某个目标构建失败时，make 默认会停下；加上 `-k` 后它会跳过依赖该目标的部分，继续构建其他无关目标，便于一次收集多个错误。

## 常用用法示例

**最简单的 Makefile**

只有一个目标，把 hello.c 编译成 hello。

Makefile 内容：

```
hello: hello.c
	gcc hello.c -o hello
```

执行 `make` 输出：

```
gcc hello.c -o hello
```

注意命令行必须以一个 Tab 开头，不能用空格。make 先把命令打印出来再执行，编译成功本身没有其他输出。再次执行 `make` 时，由于 hello 比 hello.c 新，会提示 `make: 'hello' is up to date.` 而不再编译。

**多个目标与默认目标**

用一个 all 目标把多个产物组织起来。

Makefile 内容：

```
all: prog1 prog2

prog1: prog1.c
	gcc prog1.c -o prog1

prog2: prog2.c
	gcc prog2.c -o prog2
```

执行 `make` 输出：

```
gcc prog1.c -o prog1
gcc prog2.c -o prog2
```

make 默认构建第一个目标 all，而 all 依赖 prog1 和 prog2，于是两者依次被构建。把 all 放在文件第一行作为默认目标是常见约定。也可以用 `make prog2` 只构建其中一个。

**使用变量与自动变量**

用变量集中管理编译器和选项，用自动变量简化命令。

Makefile 内容：

```
CC = gcc
CFLAGS = -Wall -O2

app: main.o foo.o
	$(CC) $(CFLAGS) $^ -o $@

%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@
```

执行 `make` 输出：

```
gcc -Wall -O2 -c main.c -o main.o
gcc -Wall -O2 -c foo.c -o foo.o
gcc -Wall -O2 main.o foo.o -o app
```

这里 `$(CC)` 和 `$(CFLAGS)` 是变量引用；`$@` 代表当前目标，`$^` 代表所有依赖，`$<` 代表第一个依赖。`%.o: %.c` 是模式规则，表示任意 .o 都由同名 .c 生成。这样新增源文件时不必重复写编译命令。

**伪目标 clean**

用 .PHONY 声明清理目标，避免被同名文件干扰。

Makefile 内容：

```
.PHONY: clean
clean:
	rm -f *.o app
```

执行 `make clean` 输出：

```
rm -f *.o app
```

`.PHONY: clean` 告诉 make 的 clean 是个伪目标，不对应真实文件。这样即使当前目录里恰好有叫 clean 的文件，make 也不会认为"它已存在且最新"而跳过，而是照常执行删除命令。清理、测试这类不产文件的动作通常都这样声明。

**并行编译**

用 -j 同时构建多个目标，加快编译速度。

```bash
make -j4
```

输出（命令顺序可能因并行而交错）：

```
gcc -Wall -O2 -c main.c -o main.o
gcc -Wall -O2 -c foo.c -o foo.o
gcc -Wall -O2 -c bar.c -o bar.o
gcc -Wall -O2 main.o foo.o bar.o -o app
```

`-j4` 表示最多 4 个任务并行。注意并行时命令输出顺序不再是严格的书写顺序，这是正常现象。享受并行加速的前提是 Makefile 里的依赖关系写完整、写正确，否则某个目标可能在它依赖的产物还没生成时就开始构建。

**空跑查看执行计划**

用 -n 让 make 只打印命令不执行。

```bash
make -n
```

输出：

```
gcc -Wall -O2 -c main.c -o main.o
gcc -Wall -O2 -c foo.c -o foo.o
gcc -Wall -O2 main.o foo.o -o app
```

这些命令只是被打印出来，文件并没有真正改动。在真正构建前用它确认 make 会做什么，尤其是改动过 Makefile 之后，能避免误删或误编文件。

**强制重建所有目标**

用 -B 忽略时间戳，全部重新生成。

```bash
make -B
```

输出会再次出现所有构建命令：

```
gcc -Wall -O2 -c main.c -o main.o
gcc -Wall -O2 -c foo.c -o foo.o
gcc -Wall -O2 main.o foo.o -o app
```

即使目标文件比依赖新，也会被重新构建。当你怀疑时间戳异常、或者想彻底刷新一遍构建产物时使用它。

**出错后继续构建其他目标**

用 -k 在一个目标失败时继续其他无关任务。

```bash
make -k
```

输出类似（具体报错因编译器和 make 版本而异）：

```
gcc -c bad.c -o bad.o
bad.c: In function 'main':
bad.c:2:1: error: expected ';' before '}' token
make: *** [<builtin>: bad.o] Error 1
gcc -c good.c -o good.o
```

bad.o 构建失败后，make 没有立即停止，而是继续构建了不依赖它的 good.o。这样一次运行就能暴露多处问题，而不是修一个错才能看到下一个。
