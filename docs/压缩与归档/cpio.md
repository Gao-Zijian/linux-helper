# cpio

## 功能

从标准输入读取文件列表生成归档或把归档中的文件提取到目标位置

## 基本用法

```bash
cpio -o [选项] < 文件列表 > 归档文件
cpio -i [选项] < 归档文件
cpio -p [选项] 目标目录 < 文件列表
```

cpio 的核心是按三种模式工作，模式由 -o、-i、-p 三个选项之一决定。-o 是复制出，它从标准输入一行一行读取文件名，把每个文件连同其属性写进归档，归档本身送到标准输出，所以用重定向接住结果。归档不是简单把文件内容首尾相连，而是由一串条目组成，每个条目先是一段头部记录，写明文件名、权限、属主、大小、时间等信息，紧接着才是文件的实际内容，解包时靠这些头部信息还原目录结构和属性。-i 是复制入，从标准输入读归档，把里面的成员按头部记录还原到磁盘。-p 是直通模式，它把文件列表里的东西直接复制到另一个目录，过程中并不真正生成归档文件。

因为复制出模式从标准输入读文件名，最自然的搭档就是 find。先用 find 找出想要的文件，再用管道把结果交给 cpio。直接用 find -print 时文件名以换行分隔，一旦文件名本身含空格或换行就会出错，稳妥的做法是改用 find -print0 让文件名以空字符结尾，同时给 cpio 加上 -0 按同样规则读取。两个选项要成对出现，否则解析出的文件名是错的。

复制入模式默认只解出文件而不创建中间目录，归档里若有 src/main.c 这样的路径，而 src 目录不存在，就会解包失败，因此通常要加 -d 让它按需建目录。它也不会主动覆盖已存在的同名文件，想强制替换要加 -u。不带任何模式参数时会解出全部成员；在 -i 后面跟一个用引号包住的通配符模式，则只解出名字匹配的那些，例如 "*.c" 只取 C 源文件。

归档放哪里也有讲究。默认复制出写到标准输出、复制入从标准输入读，用 -F 可以让它直接读写指定的归档文件，省去重定向；-I 和 -O 则分别只替换输入或输出的一端。格式用 -H 指定，常见的有 newc 和 crc，复制入默认能自动识别格式，复制出若不指定则使用较老的 bin 格式。下面两条命令演示了从建立归档到还原的典型流程。

```bash
find . -depth -print0 | cpio -0ov -F backup.cpio
cpio -0idmv -F backup.cpio
```

## 常用选项

- `-o`：进入复制出模式，从标准输入读取文件名列表，把文件和属性写成归档送到标准输出。它通常和 find 通过管道配合使用。

- `-i`：进入复制入模式，从标准输入读取归档并解出文件。后面跟通配符模式时只解出匹配的成员，不带模式则解出全部。

- `-p`：进入直通模式，从标准输入读取文件列表，把它们直接复制到命令行给出的目标目录，过程中不生成归档文件。

- `-t`：打印归档的内容清单，只列出成员而不解出文件。与 -v 一起使用时，输出类似 ls -l 的详细列表。

- `-v`：显示正在处理的文件名，便于确认进度。和 -t 合用时给出带权限、属主、大小、时间的详细清单。

- `-d`：在需要时创建路径中缺失的上级目录。复制入归档里含子目录的文件时必须加上它，否则会因目录不存在而失败。

- `-m`：创建文件时保留原来的修改时间。不加它时，解出或复制出的文件修改时间会变成当前时间。

- `-u`：无条件替换已有文件，不再询问，也允许用较旧的文件覆盖较新的同名文件。不加它时同名文件默认被跳过。

- `-H 格式`：指定归档格式，常见取值有 bin、odc、newc、crc、tar、ustar。复制入能自动识别格式，复制出默认是较老的 bin，需要可移植性时通常指定 newc 或 crc。

- `-B`：把读写归档时的输入块大小设为 5120 字节，默认的块大小是 512 字节。块调大能减少系统调用、提升处理大量文件的效率。

- `-F 归档文件`：用指定的归档文件代替标准输入或标准输出，复制出和复制入两种模式都适用，比手工重定向更直接。

- `-0`：按空字符分隔读取文件名，与 find -print0 配套使用，能正确处理文件名中包含空格或换行的情况。

- `-n`：与 -v 配合时显示数字的 UID 和 GID，而不是解析成用户名和组名，便于在脚本中稳定比较。

- `-R 用户[:组]`：在复制出和直通模式中，把生成文件的属主和属组设为指定值，只有超级用户才有权限更改文件所有者。

- `-L`：复制符号链接指向的实际文件，而不是复制链接本身。需要保留链接时不要加它。

- `-l`：在可能的情况下创建硬链接而不是复制文件内容，用于节省空间和复制时间。

- `-a`：读取文件之后把它的访问时间恢复原样，让文件看起来没有被读取过。

- `-I 归档文件`：用指定归档文件代替标准输入，只在读取端生效，适合复制入模式。

- `-O 归档文件`：用指定归档文件代替标准输出，只在写入端生效，适合复制出模式。

- `-f`：只复制不匹配给定模式的文件，与按模式挑选成员的行为正好相反。

- `--quiet`：抑制处理过程中输出的块数等统计信息，让脚本运行得更安静。

## 常用用法示例

**用 find 和 cpio 创建归档**

这是最典型的复制出用法。find 列出当前目录的文件，cpio -ov 把它们写成归档，重定向保存到 tree.cpio。末尾的 blocks 是 cpio 报告写入的块数，按 512 字节一块计算。

```bash
find . -depth -print | cpio -ov > tree.cpio
```

输出：

```
.
./README.md
./config.ini
./src
./src/main.c
./src/util.c
./docs
./docs/guide.txt
17 blocks
```

每个文件名按顺序打印，目录也在其中。这里的层级以 ./ 开头，因为 find 从当前目录开始遍历；-depth 让子项先于父目录出现，能减少解包时因目录权限带来的麻烦。

**列出归档中的文件**

用 -t 只查看清单而不解包，归档内容一览无余。

```bash
cpio -it < tree.cpio
```

输出：

```
.
./README.md
./config.ini
./src
./src/main.c
./src/util.c
./docs
./docs/guide.txt
17 blocks
```

归档里的成员名保留了 find 输出的原样，都带前导的 ./，复制入时会按这些相对路径还原。末行仍是块数统计。

**查看带属性的详细清单**

给 -t 加上 -v，输出变成类似 ls -l 的详细列表，能直接看到归档里保存的权限和时间。

```bash
cpio -itv < tree.cpio
```

输出：

```
drwxr-xr-x   1 user     user            0 Jan 15 10:30 .
-rw-r--r--   1 user     user         1234 Jan 15 10:30 ./README.md
-rw-r--r--   1 user     user          256 Jan 15 10:30 ./config.ini
drwxr-xr-x   1 user     user            0 Jan 15 10:30 ./src
-rw-r--r--   1 user     user         2048 Jan 15 10:30 ./src/main.c
-rw-r--r--   1 user     user          512 Jan 15 10:30 ./src/util.c
drwxr-xr-x   1 user     user            0 Jan 15 10:30 ./docs
-rw-r--r--   1 user     user          890 Jan 15 10:30 ./docs/guide.txt
17 blocks
```

每行依次是权限串、硬链接数、属主、属组、字节大小、修改时间和成员名。开头的 d 表示目录，- 表示普通文件。这些属性来自归档头部记录，正是 cpio 能还原文件原貌的依据。

**用 ls -l 验证归档里的属性**

cpio 保存的是文件创建时的属性，拿当前文件对照可以确认清单里的信息确实来自磁盘上的真实文件。

```bash
ls -l README.md src/main.c
```

输出：

```
-rw-r--r-- 1 user user 1234 Jan 15 10:30 README.md
-rw-r--r-- 1 user user 2048 Jan 15 10:30 src/main.c
```

对照上一例，README.md 的 1234 字节、main.c 的 2048 字节以及 10:30 的时间都一致，说明清单内容是准确的。

**把归档解出到当前目录**

复制入模式用 -i，-d 负责必要时创建 src、docs 这样的子目录，-v 显示解出的每个文件。

```bash
cpio -idv < tree.cpio
```

输出：

```
.
./README.md
./config.ini
./src
./src/main.c
./src/util.c
./docs
./docs/guide.txt
17 blocks
```

解包完成后目录结构被还原。若不加 -d，遇到 src/main.c 而 src 目录不存在时就会报错，这个选项在还原整棵目录树时几乎是必需的。

**用 -F 直接读写归档文件**

-F 让 cpio 直接读写指定归档，不必再用大于号或小于号重定向，写起来更直观。

```bash
find . -depth -print | cpio -ov -F backup.cpio
cpio -itv -F backup.cpio | head -3
```

输出：

```
drwxr-xr-x   1 user     user            0 Jan 15 10:30 .
-rw-r--r--   1 user     user         1234 Jan 15 10:30 ./README.md
-rw-r--r--   1 user     user          256 Jan 15 10:30 ./config.ini
```

归档 backup.cpio 被直接创建，随后又用 -F 读取它并取前三条记录显示。

**处理文件名中含空格的文件**

find -print0 用空字符分隔名字，cpio 的 -0 按同样规则读取，两者配合才能正确处理特殊的文件名。

```bash
echo hello > "my file.txt"
find . -name "my file.txt" -print0 | cpio -0ov > space.cpio
cpio -it < space.cpio
```

输出：

```
./my file.txt
1 block
```

归档里记录的成员名是 ./my file.txt，其中的空格没有被拆成两个名字，文件被完整保留下来。若改用 -print 而不加 -0，cpio 会把它当成 my 和 file.txt 两个条目，导致找不到文件。

**按模式只解出部分文件**

在 -i 后面用引号给出通配符模式，就能从归档里挑出符合条件的文件，这里只取 C 源文件。

```bash
mkdir -p /tmp/onlyc && cd /tmp/onlyc
cpio -idv "*.c" < ~/tree.cpio
find . -type f
```

输出：

```
./src/main.c
./src/util.c
5 blocks
./src/main.c
./src/util.c
```

前面几行是解包时 cpio 打印的名字，最后两行来自 find，确认当前目录下只有两个 .c 文件。注意模式要用引号包住，防止 shell 先把它展开。

**用直通模式复制目录树**

-p 把文件从一处复制到另一处而不生成归档，相当于把复制出和复制入连起来做。这里把当前目录的内容复制到 /tmp/target。

```bash
find . -depth -print | cpio -pdv /tmp/target
find /tmp/target -type f
```

输出：

```
.
./README.md
./config.ini
./src
./src/main.c
./src/util.c
./docs
./docs/guide.txt
17 blocks
/tmp/target/README.md
/tmp/target/config.ini
/tmp/target/src/main.c
/tmp/target/src/util.c
/tmp/target/docs/guide.txt
```

前半段是复制时打印的文件名，后半段是 find 的结果，表明整棵目录树已经在目标位置重建。

**指定可移植的归档格式**

用 -H newc 指定较新的可移植格式，避免默认 bin 格式在 inode 号较大或有其他系统上的兼容问题。生成后可用 file 命令确认格式。

```bash
find . -depth -print | cpio -ov -H newc > portable.cpio
file portable.cpio
```

输出：

```
./README.md
./config.ini
./src
./src/main.c
./src/util.c
./docs
./docs/guide.txt
17 blocks
portable.cpio: ASCII cpio archive (SVR4 with no CRC)
```

最后一行是 file 的识别结果，SVR4 with no CRC 正是 newc 格式的特征。若换成 -H crc，这里会显示 SVR4 with CRC。

**解包时保留修改时间**

加上 -m 后，解出的文件会沿用归档中记录的修改时间，而不是被设成解包当下的时间，便于校验和备份。

```bash
cpio -idmv < tree.cpio
ls -l README.md
```

输出：

```
README.md
1 block
-rw-r--r-- 1 user user 1234 Jan 15 10:30 README.md
```

ls 显示 README.md 的时间仍是 10:30，与归档记录一致。若不加 -m，这里的时间通常会变成执行解包时的当前时间。

**无条件覆盖已有文件**

复制入默认跳过已存在的同名文件，加上 -u 才会用归档里的版本替换它。

```bash
echo "old data" > README.md
cpio -idu < tree.cpio
cat README.md
```

输出：

```
Project Demo
This is a demo project for cpio examples.
```

cat 显示 README.md 已经变回归档中的原始内容，而不是先前写入的 old data，说明 -u 让覆盖真正发生了。不加 -u 时原文件会保持 old data 不变。
