# mv

## 功能

把文件或目录移动到指定的位置或重新命名

## 基本用法

```bash
mv [选项] 源文件 目标文件
mv [选项] 源文件... 目标目录
```

mv 把一个文件或目录换个地方，也可以只是换个名字。当源和目标在同一目录下时，它做的就是改名，例如 mv old.txt new.txt 之后原来的文件叫 new.txt，内容一点没变。当目标是一个已经存在的目录时，mv 会把源文件原封不动地搬进这个目录，并保持原来的文件名，例如 mv report.txt docs/ 结束后 report.txt 就躺在 docs 目录里。如果一次给出多个源文件，那么最后一个参数必须是目录，前面的文件都会被移进去。

移动目录同样简单，不需要像复制那样加递归选项，mv 会把目录连同里面的全部内容一起搬走。要留意目标目录是否已经存在：如果目标名字还不存在，源目录会被直接改名为这个新名字；如果目标名字已经是一个目录，源目录就会被放进去成为它的子目录，结果和直觉可能不一样。需要严格按改名处理、拒绝把源塞进目标目录时，可以借助 -T 明确告诉 mv 把目标当普通目标看待。

同名覆盖是另一个需要留心的地方。默认情况下，目标已经存在时 mv 会直接把旧文件替换掉，不给任何提示。加上 -i 后它会先询问，由你回答 y 或 n 来决定是否覆盖；-n 则一律不覆盖，遇到同名项就跳过；-f 用于强制覆盖那些因为权限写不进去的目标，先删除再重建。和 cp 一样，-u 只在源比目标更新时才动手，-v 会把每一步移动动作打印出来便于核对，-t 允许把目标目录写在前面，--backup 能在覆盖前把旧文件留存一份。

还有一个隐藏在背后的细节：在同一个文件系统内移动，mv 只是改一下目录里的记录，速度极快，文件的 inode 不变；一旦跨越了不同的文件系统，它就退化成先复制再删除原文件，inode 会变，耗时也和文件大小有关。无论哪种情况，移动成功后原来的位置就不再有这个文件了，这和复制后原文件仍在是不同的。

## 常用选项

- `-i`：覆盖已有目标前先交互询问，回答 y 才覆盖，回答 n 则跳过，用来避免误删目标文件。
- `-f`：当目标因为权限等原因无法覆盖时，先把它删除再重建，达到强制移动的效果。
- `-n`：不覆盖任何已经存在的目标，遇到同名项直接跳过，即便不加提示也不会改动目标。
- `-v`：显示每一步移动的详细过程，把源被重命名成了什么目标都打印出来。
- `-u`：仅当源文件比目标更新、或目标不存在时才移动，用来做有选择性的更新。
- `-t 目录`：把目标目录写在选项里提前指定，后面列出的所有源都被移动进去。
- `-b`：类似 --backup，覆盖前给旧目标留一个备份，默认在文件名后加波浪号后缀。
- `--backup[=方式]`：覆盖前备份已有目标，numbered 方式会用 ~1~、~2~ 这样的编号区分多份备份。
- `-S 后缀`：配合备份选项使用，指定备份文件结尾的后缀，取代默认的波浪号。
- `-T`：把目标名严格当作普通文件看待，即使它是目录也不把源移进去，用于明确要求改名。
- `--`：表示选项结束，其后的参数即使以减号开头也按文件名处理。

## 常用用法示例

下面这些示例假设当前目录里有 a.txt、b.txt、c.txt、new.txt 等文件，以及一个 docs 目录和一个 srcdir 目录。

**在同一目录内重命名文件**

源和目标在同一目录时，mv 的效果就是改名，文件内容完全不变。

```bash
echo "hello" > old.txt
mv old.txt new.txt
ls -l new.txt
```

输出：

```
-rw-r--r-- 1 user user 6 Nov 22 10:00 new.txt
```

新名字 new.txt 出现在目录里，文件大小仍是 6 字节，原来的 old.txt 已经不再存在。

**把文件移动到目录里**

目标是一个已存在的目录时，文件会被搬进去并保留原名。

```bash
mv new.txt docs/
ls docs/
```

输出：

```
new.txt
```

docs 目录下出现了 new.txt，当前目录里的同名文件则被移走，这就是"移动"与"复制"的区别。

**一次移动多个文件到目录**

给出多个源文件时，最后一个参数必须是目录，所有源都会进入该目录。

```bash
mv a.txt b.txt c.txt backup/
ls backup/
```

输出：

```
a.txt  b.txt  c.txt
```

三个文件都从当前目录消失，出现在 backup 目录中，目录需要事先建好。

**移动并重命名目录**

目标名字不存在时，目录会被直接改成新名字，里面的内容一并跟过去。

```bash
mv srcdir project
ls project
```

输出：

```
a.txt  sub
```

srcdir 变成了 project，里面的 a.txt 和子目录 sub 都还在。要注意如果 project 原本已经是一个目录，srcdir 会被放进去变成 project/srcdir，而不是改名。

**把目录移入另一个目录**

当目标目录已经存在时，源目录会作为子目录被放进去。

```bash
mv srcdir docs/
tree docs/
```

输出：

```
docs
├── new.txt
└── srcdir
    ├── a.txt
    └── sub
        └── b.txt
```

srcdir 成为 docs 的子目录，原有的 a.txt 和 sub 结构完整保留，docs 里之前的内容也不受影响。

**覆盖前交互确认**

目标同名时加上 -i，mv 会先打印提示，由你决定是否替换。

```bash
mv -i new.txt docs/new.txt
```

输出：

```
mv: overwrite 'docs/new.txt'? y
```

提示中的 docs/new.txt 是即将被覆盖的目标，这里回答 y 表示确认覆盖，若回答 n 则保留原目标不动。

**不覆盖已有文件**

-n 让 mv 遇到同名目标时直接跳过，适合把新文件往一堆旧文件里归并又不想破坏它们。

```bash
echo "changed" > new.txt
mv -n new.txt docs/new.txt
cat docs/new.txt
```

输出：

```
hello
```

源文件已经被改成 changed，但 docs/new.txt 读出来还是原来的 hello，说明目标因为已存在而被完整保留。

**强制覆盖只读目标**

目标没有写权限时普通移动会失败，-f 会先删除目标再重建，从而完成覆盖。

```bash
chmod 444 docs/new.txt
mv -f new.txt docs/new.txt
ls -l docs/new.txt
```

输出：

```
-rw-r--r-- 1 user user 8 Nov 22 10:15 docs/new.txt
```

目标原本是只读的 444 权限，被删除重建后变成 644，内容也换成了源文件的 changed。

**显示移动的详细过程**

-v 会把每一次源到目标的对应关系打印出来，方便确认移动结果。

```bash
mv -v a.txt b.txt backup/
```

输出：

```
renamed 'a.txt' -> 'backup/a.txt'
renamed 'b.txt' -> 'backup/b.txt'
```

每行用箭头连接源和目标，这里两个文件都被移进了 backup 目录。

**只在源文件更新时移动**

-u 比较时间戳，只有源比目标新才移动，否则保留目标不动。

```bash
touch a.txt
mv -uv a.txt backup/a.txt
mv -uv a.txt backup/a.txt
```

输出：

```
renamed 'a.txt' -> 'backup/a.txt'
```

第一条命令因为 a.txt 刚被 touch、时间更新而执行了移动；第二条发现目标已经不比源旧，于是什么都不做也没有输出。

**用 -t 提前指定目标目录**

-t 把目标目录写在前面，后面所有参数都作为源文件，源较多时更清晰。

```bash
mv -t backup/ a.txt b.txt
ls backup/
```

输出：

```
a.txt  b.txt
```

a.txt 和 b.txt 都被移进了 backup 目录，写法上把目标集中放在前面，一目了然。

**覆盖前备份旧文件**

--backup 配合 numbered 会在覆盖前把旧目标另存为带编号的备份。

```bash
mv --backup=numbered new.txt docs/new.txt
ls -l docs/new.txt docs/new.txt.~1~
```

输出：

```
-rw-r--r-- 1 user user 8 Nov 22 10:30 docs/new.txt
-rw-r--r-- 1 user user 6 Nov 22 10:15 docs/new.txt.~1~
```

docs/new.txt 是本次移动后的新内容，docs/new.txt.~1~ 则是被替换下来的旧版本，需要时可从备份恢复。

**跨文件系统移动的细节**

同一文件系统内移动只改目录记录，跨文件系统则要先复制再删除，inode 会发生变化。

```bash
stat -c '%i %n' bigfile.iso
mv -v bigfile.iso /mnt/data/
stat -c '%i %n' /mnt/data/bigfile.iso
```

输出：

```
524291 bigfile.iso
renamed 'bigfile.iso' -> '/mnt/data/bigfile.iso'
618112 /mnt/data/bigfile.iso
```

移动前后的 inode 从 524291 变成 618112，说明文件是跨文件系统复制过去的，原位置的文件已被删除；如果是在同一文件系统内移动，这个编号会保持不变。
