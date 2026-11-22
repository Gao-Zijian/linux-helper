# ln

## 功能

为文件创建硬链接或软链接

## 基本用法

```bash
ln [选项] 目标 链接名
ln [选项] 目标
ln [选项] 目标... 目录
ln [选项] -t 目录 目标...
```

ln 做的事情是给一个已经存在的文件再建立一个访问入口。最常见的写法是给出两个名字，前一个是想链接的目标文件，后一个是新建的链接名，执行之后系统里就多了一个指向同一份数据的名字。如果只给一个目标文件而不写链接名，ln 会在当前目录下创建一个和原文件同名的链接；如果最后给出的参数是一个已经存在的目录，它就会把前面所有的目标文件逐个链接到这个目录里，并且保留各自原来的文件名。

默认的链接类型是硬链接。硬链接并不是把文件内容复制一份，而是为同一个文件数据再登记一个目录项，两个名字指向磁盘上完全相同的一份数据，它们共享同一个 inode 号。因此通过任意一个名字读取和修改内容，改动会立刻在另一个名字上体现出来；删掉其中一个名字，数据仍然可以通过另一个名字访问，只有当所有名字都被删除后，文件内容才真正消失。用 ls -l 查看时会发现硬链接的权限、大小和时间都和原文件一致，只有链接计数变成了二，用 ls -li 则能看到两者拥有相同的 inode 号。硬链接有两个重要限制，一是不能跨文件系统，二是通常不允许给目录创建硬链接。

加上 -s 之后创建的则是软链接，也叫符号链接。软链接是一种特殊的文件，它保存的内容只是一段路径字符串，相当于一个指向目标文件的快捷方式。系统在使用软链接时会自动顺着里面记录的路径找到真正的目标，所以读起来和直接用原文件几乎一样。和硬链接相比，软链接能跨越不同的文件系统，可以指向目录，也允许指向一个尚不存在或者后来被删掉的目标，只不过这时链接虽然还在，访问却会失败，形成所谓的断链。用 ls -l 观察软链接时，开头是字母 l，权限位显示成 lrwxrwxrwx，末尾会用箭头指出它指向谁，而链接文件自身的大小就是那段路径字符串的字符数。

软链接里记录的路径可以是绝对路径也可以是相对路径，两者的取舍要留心。绝对路径从根目录开始写，不管把链接移到哪里都能找到目标，但一旦整个目录被搬到别的机器或挂载点，目标就可能失效。相对路径是相对于链接文件所在的目录来解析的，所以在同一棵目录树内移动整个目录时相对关系依然成立，更适合可移植的场景。一个实用的经验是先切换到链接将要放置的目录再创建相对链接，这样补全时看到的路径和最终写进链接里的路径才是一致的。

默认情况下，如果链接名已经存在，ln 会直接报错退出，不会覆盖。想无条件覆盖可以给 -f，想在覆盖前逐条询问可以给 -i，想把被覆盖的原文件保留下来可以给 -b，还可以用 -S 指定备份文件的后缀。当目标参数本身是一个指向目录的软链接时，默认行为是跟随它、把新链接建在这个目录里面，而 -n 可以让你把这个软链接当成一个普通文件来对待，从而替换它本身而不是进入它指向的目录。最后还有一对互相配合的开关 -L 和 -P，它们决定当源目标是软链接时，硬链接究竟指向软链接所指的文件，还是指向软链接这个特殊文件本身，GNU 系统上默认按 -P 处理，并且一旦加上 -s，这两个开关都会被忽略。

## 常用选项

- `-s`：创建符号链接而不是硬链接，这是切换到软链接模式的开关。符号链接保存的是目标路径字符串，可以指向目录、跨越文件系统，也可以指向暂时不存在的路径。

- `-f`：强制覆盖已经存在的目标文件，不再询问也不报错。需要批量重建链接时很方便，但因为它会直接删掉原有文件，操作前要确认那些内容确实可以丢弃。

- `-i`：覆盖已有文件之前先向用户询问，回答以 y 或 yes 开头才继续，其他回答都跳过这次链接。它和 -f 同时出现时通常只选其中一个使用，避免语义冲突。

- `-n`：当最后一个操作数是“指向目录的符号链接”时，不按目录处理它，而是当成普通文件。这样配合 -f 就能替换这个符号链接本身，而不是把新链接建到它所指向的目录里去。

- `-v`：每成功建立一个链接就把结果打印出来，软链接会显示成“链接名 -> 目标”的形式，方便在脚本里确认每一步的执行情况。

- `-b`：对那些将要被覆盖或删除的目标文件先做备份再建立链接。默认备份后缀是波浪号，备份文件和被覆盖文件同名只是多了后缀。

- `-S 后缀`：指定使用 -b 做备份时附加在备份文件名末尾的后缀，例如给出 .bak 就会生成名为 原文件名.bak 的备份，用来替代默认的波浪号后缀。

- `-P`：当源目标是符号链接时，直接对这个符号链接本身建立硬链接，得到的仍是符号链接的一个名字。它和 -L 相对，在 GNU 系统上是默认值，但加上 -s 后会被忽略。

- `-L`：当源目标是符号链接时，先解引用它，再对真正的文件建立硬链接。这样得到的是普通文件的另一个名字，而不是符号链接的副本，同样在 -s 存在时不起作用。

- `-R`：递归地建立链接，一次性把整个目录及其子目录里的文件都链接过去，而不是只处理顶层条目。它通常和 -s 配合，用来给一整棵目录树建立对应的链接结构。

- `-r`：与 -R 含义相同，创建指向目录层级中各个文件的链接，适合一次处理整个目录树。

- `-t 目录`：显式指定放置链接的目标目录，这样就把所有源文件写在前面、目录写在选项里，适合源文件很多或者文件名可能和目录混淆的场合。

- `-T`：始终把最后一个操作数当成普通的链接名，即使它恰好是一个目录或指向目录的符号链接也不进入其中。它比 -n 更严格，用来杜绝把链接建进目录的歧义。

- `--help`：显示命令的帮助信息后退出，其中列出所有可用选项的简要说明。

- `--version`：显示命令的版本号后退出，用来确认当前使用的工具版本。

## 常用用法示例

**创建硬链接**

给已有文件再建一个硬链接，用 ls -li 查看可以看到两个名字拥有相同的 inode 号，链接计数变成二。

```bash
echo "hello" > report.txt
ln report.txt report_hard.txt
ls -li report.txt report_hard.txt
```

输出：

```
131074 -rw-r--r-- 2 user user 6 Nov 22 10:00 report_hard.txt
131074 -rw-r--r-- 2 user user 6 Nov 22 10:00 report.txt
```

逐字段解释：最前面的 131074 是 inode 号，两个文件完全相同，说明它们其实是同一份数据；接下来 -rw-r--r-- 是权限位；数字 2 是硬链接计数；user user 分别是属主和属组；6 是文件大小，对应 hello 加一个换行共六个字节；后面是修改时间和文件名。

**创建软链接**

用 -s 给文件建立一个符号链接，ls -l 会显示类型 l 以及末尾的箭头。

```bash
ln -s report.txt report_soft.txt
ls -l report.txt report_soft.txt
```

输出：

```
-rw-r--r-- 1 user user 6 Nov 22 10:00 report.txt
lrwxrwxrwx 1 user user 10 Nov 22 10:05 report_soft.txt -> report.txt
```

逐字段解释：软链接这一行开头是 l，权限位固定显示为 lrwxrwxrwx；文件大小 10 正好是路径字符串 report.txt 的字符数；末尾的箭头指出它指向 report.txt。

**删除原文件后观察两种链接的差别**

删掉原文件后，硬链接依然能读到内容，软链接则因为目标消失而失效。

```bash
rm report.txt
cat report_hard.txt
cat report_soft.txt
```

输出：

```
hello
cat: report_soft.txt: No such file or directory
```

第一行 hello 来自硬链接，说明数据仍然完好；第二行是 cat 报错，说明软链接记录的目标名字已经不存在，成了断链。

**创建指向目录的软链接**

软链接可以指向目录，访问时就像进入那个目录一样。

```bash
mkdir -p project/src
ln -s project/src src_link
ls -ld src_link project/src
```

输出：

```
drwxr-xr-x 2 user user 4096 Nov 22 10:10 project/src
lrwxrwxrwx 1 user user 11 Nov 22 10:10 src_link -> project/src
```

这里给 ls 加 -d 是为了显示链接本身而不是目录内容。软链接的大小 11 等于路径字符串 project/src 的长度，箭头指向相对路径 project/src。

**一次把多个文件链接到目录**

最后一个参数是已有目录时，前面每个文件都会以原名链接进去。

```bash
mkdir backup
ln report_hard.txt notes.txt backup
ls -l backup
```

输出：

```
total 8
-rw-r--r-- 2 user user 6 Nov 22 10:00 notes.txt
-rw-r--r-- 2 user user 6 Nov 22 10:00 report_hard.txt
```

两个文件的链接计数都是二，因为它们在 backup 目录里各多了一个名字。total 8 表示该目录占用的磁盘块总数。

**用 -f 强制覆盖已有文件**

-f 会先删除已有的目标再建立链接，结果两个名字指向同一个 inode。

```bash
ln -f report_hard.txt notes.txt
ls -li report_hard.txt notes.txt
```

输出：

```
131074 -rw-r--r-- 2 user user 6 Nov 22 10:00 notes.txt
131074 -rw-r--r-- 2 user user 6 Nov 22 10:00 report_hard.txt
```

两个名字的 inode 都是 131074，链接计数为二，说明原来那个内容为 new 的普通文件已经被替换成了硬链接。

**用 -i 在覆盖前确认**

-i 会在覆盖已有文件时逐条询问，只有得到肯定回答才继续。

```bash
echo "old" > target.txt
ln -i report_hard.txt target.txt
```

输出：

```
ln: replace 'target.txt'? y
```

输入 y 确认后 target.txt 就被替换成硬链接；若输入 n 或其他内容，这次链接会被跳过，原文件保持不变。

**用 -v 显示每一步的结果**

-v 让命令把成功建立的链接打印出来，软链接会带箭头说明指向关系。

```bash
ln -sv report_hard.txt verbose_link.txt
```

输出：

```
'verbose_link.txt' -> 'report_hard.txt'
```

这一行说明名为 verbose_link.txt 的符号链接已经指向 report_hard.txt，在批量操作时用它核对结果很方便。

**用 -b 备份被覆盖的文件**

-b 会先把将被覆盖的文件改名保存，默认后缀是波浪号。

```bash
echo "old" > conf.txt
ln -sb report_hard.txt conf.txt
ls -l conf.txt conf.txt~
```

输出：

```
-rw-r--r-- 1 user user 4 Nov 22 10:30 conf.txt~
lrwxrwxrwx 1 user user 15 Nov 22 10:30 conf.txt -> report_hard.txt
```

conf.txt~ 是原来的普通文件，大小为四字节对应 old 加换行；新的 conf.txt 是符号链接，大小 15 正好是路径字符串 report_hard.txt 的字符数。

**用 -S 指定备份后缀**

配合 -b 使用时，-S 可以把默认的波浪号后缀换成自定义后缀。

```bash
echo "old2" > conf2.txt
ln -sbS .bak report_hard.txt conf2.txt
ls -l conf2.txt conf2.txt.bak
```

输出：

```
-rw-r--r-- 1 user user 5 Nov 22 10:32 conf2.txt.bak
lrwxrwxrwx 1 user user 15 Nov 22 10:32 conf2.txt -> report_hard.txt
```

备份文件变成了 conf2.txt.bak，大小五字节对应 old2 加换行，而 conf2.txt 已经是指向 report_hard.txt 的符号链接。

**用 -n 把指向目录的软链接当成普通文件**

当目标是一个指向目录的软链接时，默认会进入那个目录创建链接，-n 则把它视为普通文件，从而可以替换链接本身。

```bash
mkdir -p realdir
ln -s realdir dirlink
ln -n report_hard.txt dirlink
```

输出：

```
ln: failed to create hard link 'dirlink': File exists
```

因为 -n 让 dirlink 被当成已存在的普通文件，又没有 -f，所以报出文件已存在的错误而不进入 realdir；若改成 ln -fn 则会直接把 dirlink 这个符号链接替换掉。

**相对路径与绝对路径的软链接**

记录相对路径和绝对路径的软链接在目录移动时表现不同。

```bash
ln -s /home/user/report_hard.txt abs_link.txt
ln -s report_hard.txt rel_link.txt
ls -l abs_link.txt rel_link.txt
```

输出：

```
lrwxrwxrwx 1 user user 21 Nov 22 10:40 abs_link.txt -> /home/user/report_hard.txt
lrwxrwxrwx 1 user user 15 Nov 22 10:40 rel_link.txt -> report_hard.txt
```

绝对路径链接的大小是 21，等于字符串 /home/user/report_hard.txt 的长度；相对路径链接的大小是 15。前者无论链接被移到哪里都指向同一绝对路径，后者则相对于链接所在目录解析，更适合随目录整体搬迁。

**用 -L 与 -P 决定硬链接指向谁**

当源目标是符号链接时，-L 让硬链接指向真正的文件，-P 则让硬链接指向符号链接本身。

```bash
echo "data" > src.txt
ln -s src.txt src_sym.txt
ln -P src_sym.txt hard_to_sym.txt
ln -L src_sym.txt hard_to_target.txt
ls -li src.txt src_sym.txt hard_to_sym.txt hard_to_target.txt
```

输出：

```
131100 -rw-r--r-- 1 user user 5 Nov 22 10:50 hard_to_sym.txt
131074 -rw-r--r-- 2 user user 5 Nov 22 10:50 hard_to_target.txt
131100 lrwxrwxrwx 1 user user 7 Nov 22 10:50 src_sym.txt -> src.txt
131074 -rw-r--r-- 2 user user 5 Nov 22 10:50 src.txt
```

逐字段解释：hard_to_sym.txt 的 inode 是 131100，与 src_sym.txt 相同且本身也是符号链接，这是 -P 的效果；hard_to_target.txt 的 inode 是 131074，与 src.txt 相同且是普通文件，这是 -L 解引用后的效果。src.txt 的链接计数为二，正是因为 hard_to_target.txt 成了它的另一个硬链接。

**创建指向不存在目标的软链接**

软链接允许指向当前还不存在的路径，此时它仍然存在但访问会失败。

```bash
ln -s no_such_file dangling.txt
ls -l dangling.txt
cat dangling.txt
```

输出：

```
lrwxrwxrwx 1 user user 12 Nov 22 10:45 dangling.txt -> no_such_file
cat: dangling.txt: No such file or directory
```

链接文件大小为 12，对应路径字符串 no_such_file 的长度；因为目标不存在，读取时 cat 报错。日后如果创建了同名目标，这个链接会自动恢复可用。

