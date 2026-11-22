import '../models/command.dart';

final List<LinuxCommand> fileCommands = [
  LinuxCommand(
    name: 'basename',
    category: CategoryId.file,
    function: '去掉路径前面的目录只保留最后一段文件名',
    basicUsage: '''```bash
basename 路径 [后缀]
basename -a 路径...
```

basename 做的事情是把一个路径字符串削短：它从右往左看，把最后一段斜杠之前的所有目录部分统统去掉，只留下最后那一小段。比如给它 /etc/passwd，屏幕上就出现 passwd；给它 /var/log/messages，得到 messages。它纯粹在处理你交给它的字符串，并不会真的去磁盘上检查这个文件是不是存在，所以哪怕路径是随口编的，它照样能算出结果来。

路径末尾如果带着斜杠，basename 会先把这些多余的斜杠当成目录分隔符处理掉，再取最后一段。因此 /var/log/ 的结果是 log，而不是空字符串。要是整个路径就只有一个斜杠，也就是根目录，那么结果仍然是这个斜杠本身，因为除了根目录没有更短的最后一段可取了。相对路径同样适用，它只看最后一段，并不关心前面的层级是相对还是绝对。

它还能帮你顺手去掉扩展名。只要在第二个参数位置给出一个后缀字符串，basename 就会检查算出来的最后一段是不是以这个后缀结尾，是的话就把它截掉。例如 basename /etc/hosts.conf .conf 得到 hosts，basename photo.jpg .jpg 得到 photo。这里有个关键细节：后缀必须和结尾完全一致才会被去掉，拿 .zip 去匹配 .tar.gz 是不会有任何变化的，结果会原样保留。这个用法在脚本里特别常见，比如想把一批日志文件统一改成备份文件名时，先用 basename 去掉目录，再去掉 .log 后缀。

在编写 shell 脚本时，basename 几乎总是和命令替换 \$(...) 搭配出现。写 name=\$(basename "\$path") 就能把一个完整路径里的文件名提取出来存进变量，后面再用这个变量做判断、改名或者拼接。处理带空格的路径时记得给变量和参数都加上双引号，否则空格会被 shell 拆成多个参数，basename 收到的就不止一个路径了。

如果需要一次处理好几个路径，可以用 -a 选项，让 basename 把每个参数都当成独立路径分别计算，并且各占一行输出。还有一种更稳妥的场景是文件名里可能包含换行或空格这类奇怪字符，这时可以配合 -z 让每条结果以空字符结尾，再用 xargs -0 安全地接下去处理，避免结果被错误拆分。''',
    options: '''- `-a`：把每一个参数都当成单独的路径来处理，支持一次传入多个路径，结果按输入顺序逐行输出。不加这个选项时 basename 只接受一个路径参数，多给的参数会被当成后缀或报错。

- `-s 后缀`：显式指定要从结果末尾去掉的后缀，效果等同于把后缀写成第二个位置参数，例如 -s .bak 会把结果末尾的 .bak 截掉。在选项和参数顺序容易混淆时，用它来明确表达意图更清晰。

- `-z`：让每条输出以空字符而不是换行符结尾。这样即使文件名里含有空格、制表符甚至换行，也能和 xargs -0 配合安全传递，不会被错误地拆成多个字段。

- `--help`：显示命令的帮助信息后退出，里面列出所有可用的选项和用法说明。

- `--version`：显示 basename 的版本号后退出，用于确认当前使用的工具版本。''',
    examples: '''**取路径的最后一段文件名**

最基本的用法，给一个绝对路径，basename 去掉所有目录部分只留下文件名。

```bash
basename /etc/passwd
```

输出：

```
passwd
```

**处理末尾带斜杠的路径**

路径以斜杠结尾时，basename 先把尾部斜杠当作分隔符处理掉，再取最后一段，不会得到空结果。

```bash
basename /var/log/
```

输出：

```
log
```

**去掉指定的后缀**

给第二个参数作为后缀，basename 会把它从结果末尾截掉，最常用来去掉扩展名。

```bash
basename /etc/hosts.conf .conf
```

输出：

```
hosts
```

**用选项方式去掉后缀**

用 -s 明确指定要去掉的后缀，和写第二个位置参数效果一样，但意图表达得更清楚。

```bash
basename -s .txt /home/user/note.txt
```

输出：

```
note
```

**后缀不匹配时原样保留**

后缀必须和结尾完全一致才会被去掉，下面给的后缀和实际结尾不符，结果不会有任何变化。

```bash
basename archive.tar.gz .zip
```

输出：

```
archive.tar.gz
```

**一次处理多个路径**

用 -a 可以传入多个路径，每条结果单独占一行，顺序和输入顺序保持一致。

```bash
basename -a /etc/passwd /home/user/notes.txt /var/log/messages
```

输出：

```
passwd
notes.txt
messages
```

**处理根目录这种特殊路径**

当路径本身就是根目录时，没有更短的最后一段可取，basename 会把这个斜杠原样返回。

```bash
basename /
```

输出：

```
/
```

**处理带空格的路径**

用双引号把路径包成一个整体参数，basename 只取最后一段，其中的空格会原样保留在结果里。

```bash
basename "/home/user/my documents/report final.txt"
```

输出：

```
report final.txt
```

**在脚本中把文件名存入变量**

命令替换 \$(...) 把 basename 的结果取出来赋值给变量，这是脚本里提取文件名最常见的写法，双引号保护了变量里的空格。

```bash
path="/home/user/photos/summer.jpg"
name=\$(basename "\$path")
echo "文件名是 \$name"
```

输出：

```
文件名是 summer.jpg
```

**用空字符结尾配合管道处理**

用 -z 让结果以空字符分隔，再交给 xargs -0，可以安全处理名字里带空格的文件而不会拆错。

```bash
basename -z -a "/tmp/a b.txt" "/tmp/c d.txt" | xargs -0 -n1 echo "处理"
```

输出：

```
处理 a b.txt
处理 c d.txt
```

**结合两次调用提取主文件名**

先去掉扩展名再取一次最后一段，可以得到既不含目录也不含扩展名的纯主名，适合批量改名的场景。

```bash
basename \$(basename /home/user/docs/readme.md .md)
```

输出：

```
readme
```

**处理相对路径**

相对路径同样适用，basename 只看最后一段，下面两条分别取出了各自路径末尾的文件名。

```bash
basename ./src/main.c
basename ../images/logo.png
```

输出：

```
main.c
logo.png
```''',
  ),
  LinuxCommand(
    name: 'cd',
    category: CategoryId.file,
    function: '切换当前的工作目录',
    basicUsage: '''```bash
cd [目录]
cd [-L|-P] [目录]
```

cd 用来改变你当前所在的目录。给它一个路径，它就切到那个目录去，从此以后你输入的相对路径都以这个新目录为起点来解释。比如你在 /home/user 下输入 cd project，就进入了 /home/user/project，接着敲 ls 看到的就是这个项目目录里的内容。路径可以是绝对路径，从根目录的斜杠写起；也可以是相对路径，相对于你此刻所在的位置来计算。

不带任何参数直接敲 cd，会切换到当前用户的家目录，效果和 cd ~ 一样。给一个点是留在原地，给两个点 cd .. 则退回上一级目录，cd ../.. 连退两级。这些点组成的路径和其他路径没什么不同，照样可以混合使用，比如 cd ../sibling 就是先上一级再进入同级的一个叫 sibling 的目录。切换成功后 cd 默认是安静的，屏幕上不会有任何提示，想确认结果往往要再敲一次 pwd。

有一个特别好用的写法是 cd -，它会在当前目录和上一个目录之间来回切换，并且把切换后的目录路径打印出来。假设你刚在 /etc 待过，现在 /var，输入 cd - 就回到 /etc，同时屏幕显示 /etc；再输入一次 cd - 又回到 /var。这比记住完整路径再敲一遍省事得多，适合在两个目录之间反复奔波。

要分清 cd - 里的减号和波浪号。减号代表的是上一次所在的目录，是个会随你切换而不断变化的位置；波浪号 ~ 代表的是家目录，是个固定的、永远指向当前用户主目录的位置。两者毫无关系，cd ~ 是回家，cd - 是去上一个地方，别把它们弄混。

路径里含有符号链接时，还有 -L 和 -P 的选择。-L 按逻辑路径处理，保留你走进来时经过的符号链接，这是默认行为；-P 按物理路径处理，直接解析到链接真正指向的目录再切过去。两者在没有符号链接的普通路径上结果相同，只有碰到链接才会有区别。如果目标目录不存在或者你没有进入权限，cd 会报错并留在原来的目录，不会真的切过去。路径带空格时记得用引号包起来。''',
    options: '''- `-L`：按逻辑路径处理目标目录，保留路径中的符号链接，把链接本身所在的路径记录为当前目录。这是不写选项时的默认行为。

- `-P`：按物理路径处理目标目录，先把路径里的符号链接解析成实际指向的真实目录再切过去，当前目录里不再保留链接成分。

- `-`：特殊参数，表示切换到上一次所在的目录，并把切换后的目录路径打印到屏幕上。它在当前目录和上一个目录之间来回切换，是快速往返两地的便利写法。

- `~`：特殊参数，代表当前用户的家目录。cd ~ 会切到家目录，不带参数的 cd 也是同样的效果，它和代表上一个目录的减号含义完全不同。

- `--`：表示选项结束，其后的内容都被当作目录名处理。当目录名以减号开头时，用它来避免开头的字符被误认成选项。''',
    examples: '''**切换到绝对路径目录**

给一个从根目录写起的绝对路径，cd 直接切到该目录，再用 pwd 确认结果。

```bash
cd /etc
pwd
```

输出：

```
/etc
```

**切换到相对路径子目录**

在已有目录下用相对路径进入子目录，路径以当前位置为基准解析。

```bash
cd /home/user
cd project
pwd
```

输出：

```
/home/user/project
```

**返回上一级目录**

用两个点代表父目录，cd .. 让当前目录上移一层。

```bash
cd /usr/local/bin
cd ..
pwd
```

输出：

```
/usr/local
```

**不带参数回到家目录**

直接敲 cd 不带任何参数，会切到当前用户的家目录。

```bash
cd /tmp
cd
pwd
```

输出：

```
/home/user
```

**用波浪号回到家目录**

cd ~ 明确表示回到家目录，和上面不带参数的效果一样，这里的波浪号是个固定位置。

```bash
cd /var
cd ~
pwd
```

输出：

```
/home/user
```

**用减号回到上一个目录**

cd - 切回上一次所在的目录，并把切换后的路径打印出来，方便确认。

```bash
cd /etc
cd /var
cd -
```

输出：

```
/etc
```
（屏幕打印 /etc 的同时，当前目录已经从 /var 切回了 /etc。）

**再次用减号往返**

紧接着再执行一次 cd -，又会在两个目录之间切回去，再次打印目标路径。

```bash
cd -
```

输出：

```
/var
```

**分清减号与波浪号的区别**

下面先 cd ~ 回家，再用 cd - 回到上一个目录，可以看到两者指向完全不同的位置。

```bash
cd /home/user/project
cd ~
pwd
cd -
```

输出：

```
/home/user
/home/user/project
```
（第一行是 cd ~ 后的家目录，第二行是 cd - 切回的上一个目录。波浪号始终是家目录，减号则是上一次所在的地方。）

**连退多级父目录**

把两个点连续写并用斜杠隔开，可以一次向上退回多层。

```bash
cd /home/user/project/src
cd ../..
pwd
```

输出：

```
/home/user
```

**逻辑路径与物理路径的区别**

对同一个符号链接目录，用 -L 保留链接、用 -P 解析到真实目录，结果不同。这里假设 /home/user/link 指向 /home/user/project。

```bash
cd -L /home/user/link
pwd
cd -P /home/user/link
pwd
```

输出：

```
/home/user/link
/home/user/project
```
（-L 保留了链接路径，-P 解析成了实际指向的目录。没有符号链接时两者结果相同。）

**切换到不存在的目录**

目标目录不存在时 cd 会报错并留在原目录，不会改变当前位置。

```bash
cd /no/such/directory
```

输出：

```
bash: cd: /no/such/directory: No such file or directory
```''',
  ),
  LinuxCommand(
    name: 'cp',
    category: CategoryId.file,
    function: '把给定的文件或目录复制到指定的位置',
    basicUsage: '''```bash
cp [选项] 源文件 目标文件
cp [选项] 源文件... 目标目录
```

cp 把一个文件的内容搬到另一个文件里，原来的文件保持不动，新产生的一份和它一模一样。最简单的用法是给出两个名字，前面是源，后面是目标，例如 cp a.txt b.txt 会读 a.txt 的内容写进 b.txt。如果目标名字并不存在，cp 就新建它；如果目标已经存在，默认会直接用源的内容把它覆盖掉，而且不会事先打招呼。想复制到某个目录里，只要把目录作为最后一个参数，cp 就会在每个源文件同名地放进那个目录，例如 cp a.txt b.txt backup/。

复制目录要稍微特别注意，因为目录里可能还有子目录和文件。单独用 cp 复制一个目录会被拒绝，它提示你这是一个目录而略过，想连里面的内容一起搬走就要加 -r 或 -R，让 cp 递归地把整棵子目录树都复制过去。递归复制时，目标目录如果已存在，源目录会被放进去成为它的子目录；如果不存在，就新建一个同名的目录作为顶层。

覆盖行为是日常最容易踩坑的地方。因为默认直接覆盖，重要文件可能在不知不觉中被替换。加上 -i 后，遇到同名目标 cp 会先问一句再动手，由你输入 y 确认或 n 取消；反过来 -n 则是坚决不覆盖，已经存在的目标会被跳过。还有 -u 只在新文件比旧文件更新时才复制，适合用它做增量备份，避免把刚改过的目标又用旧的源盖回去。如果因为权限等原因目标写不进去，-f 会把目标删掉再重建。

cp 还能决定复制时附带哪些信息。默认情况下，新建的目标用的是当前用户的身份和 umask 算出来的权限，时间戳也是全新的。加上 -p 可以保留权限、属主和时间戳，-a 更进一步把符号链接、设备文件等几乎所有属性都原样保留，常用于做归档或完整备份。用 --preserve 还能挑着保留指定的几项属性。另外 -l 不真正拷贝内容而是建一个硬链接，-s 则建一个指向源的符号链接，这两个选项产出的并不是独立的副本，改动会互相关联，需要按需求选用。''',
    options: '''- `-r`：递归复制，把指定目录及其下的所有子目录和文件一并复制，用于复制目录本身。
- `-R`：与 -r 作用相同，同样表示递归复制整个目录树，两者可以互换使用。
- `-i`：覆盖已有目标前先交互询问，输入 y 才覆盖，输入 n 则跳过，用来防止误删重要文件。
- `-f`：当目标文件无法正常打开写入时，先删除它再重建，常用于强制覆盖只读文件。
- `-u`：仅当源文件比目标文件更新、或目标不存在时才复制，适合做增量更新。
- `-v`：显示每个复制动作的详细过程，把哪一行源复制到了哪个目标都打印出来。
- `-p`：保留源文件的权限、属主、属组和修改时间，让目标在属性上尽量与源一致。
- `-a`：归档模式，相当于同时启用递归并保留全部属性，包括符号链接等，多用于完整备份。
- `-l`：为源文件创建硬链接而不是复制文件内容，两者指向同一份数据，改动互相可见。
- `-s`：创建一个指向源文件的符号链接而不是复制内容，目标只是一个指向源的快捷方式。
- `-n`：不覆盖任何已经存在的目标文件，遇到同名项直接跳过，与 -i 的询问方式不同。
- `--preserve[=属性列表]`：按指定的属性列表保留源的信息，例如 mode 权限、ownership 属主属组、timestamps 时间戳，不带参数时等同于 -p。
- `-d`：复制时保留符号链接本身，不跟随它指向原文件，通常和 -a 一起发挥作用。
- `-L`：复制时总是跟随源里的符号链接，把链接指向的真实内容复制过来。
- `-P`：复制时绝不跟随源里的符号链接，保留链接本身，这是不显式指定时的默认态度。
- `--backup[=方式]`：覆盖已有目标前先把它备份一份，用 numbered 方式会在原文件名后加 ~1~ 之类的编号。
- `-t 目录`：把其后列出的所有源文件都复制进指定的目录，便于把源文件写在后面统一处理。
- `--`：表示选项结束，其后的参数即使以减号开头也当作文件名处理。''',
    examples: '''下面这些示例假设当前目录里已经有若干普通文本文件和一个名为 srcdir 的目录，里面含有 a.txt 与子目录 sub。

**复制单个文件**

给出源和目标两个文件名，cp 会把源的内容写进目标，目标原先不存在就被创建。

```bash
echo "hello" > source.txt
cp source.txt dest.txt
ls -l source.txt dest.txt
```

输出：

```
-rw-r--r-- 1 user user 6 Nov 22 10:00 dest.txt
-rw-r--r-- 1 user user 6 Nov 22 10:00 source.txt
```

两个文件大小都是 6 字节，因为 echo 写入的 hello 后面还带一个换行符，说明内容被完整复制了过去，源文件仍在原地。

**一次复制多个文件到目录**

把目录作为最后一个参数时，前面列出的每个文件都会以原名进入该目录。

```bash
cp a.txt b.txt c.txt backup/
ls backup/
```

输出：

```
a.txt  b.txt  c.txt
```

三个文件都出现在 backup 目录下，目录必须事先存在，否则 cp 会把最后一个名字当成目标文件名而报错。

**递归复制整个目录**

复制目录必须加 -r，cp 才会把里面的子目录和文件一层层都带上。

```bash
cp -r srcdir dstdir
tree dstdir
```

输出：

```
dstdir
├── a.txt
└── sub
    └── b.txt
```

dstdir 是这次新建的顶层目录，里面既有 srcdir 里的 a.txt，也有子目录 sub 及其中的 b.txt，整棵结构被原样搬了过来。

**覆盖前交互确认**

目标已存在时，加上 -i 会先打印提示询问，由你决定是否覆盖。

```bash
cp -i source.txt dest.txt
```

输出：

```
cp: overwrite \u0027dest.txt\u0027? n
```

提示里的 dest.txt 是即将被覆盖的目标，这里输入 n 表示取消，于是 dest.txt 保持原样不动；若输入 y 则执行覆盖。

**强制覆盖只读文件**

目标文件没有写权限时普通复制会失败，-f 会先把它删除再重新创建。

```bash
chmod 444 dest.txt
cp -f source.txt dest.txt
ls -l dest.txt
```

输出：

```
-rw-r--r-- 1 user user 6 Nov 22 10:05 dest.txt
```

目标原来是只读的 444 权限，被 -f 删除重建后变成了和源文件一致的 644，复制得以成功完成。

**只在源文件更新时复制**

-u 会比较两边的时间戳，只有源更新才动手，常用来避免把目标上较新的修改覆盖掉。

```bash
touch source.txt
cp -uv source.txt dest.txt
cp -uv source.txt dest.txt
```

输出：

```
\u0027source.txt\u0027 -> \u0027dest.txt\u0027
```

第一条 cp 因为 source.txt 刚被 touch 过、时间更新，所以打印了复制过程；第二条 cp 发现目标已经不比源旧，于是什么都不做，也没有输出。

**显示复制的详细过程**

-v 会把每一次源到目标的对应关系打印出来，便于确认到底复制了哪些文件。

```bash
cp -v *.txt backup/
```

输出：

```
\u0027a.txt\u0027 -> \u0027backup/a.txt\u0027
\u0027b.txt\u0027 -> \u0027backup/b.txt\u0027
\u0027c.txt\u0027 -> \u0027backup/c.txt\u0027
```

每一行左边是源文件、右边是复制后的目标位置，通配符展开出的三个文本文件逐一被处理。

**保留权限与时间戳**

-p 让目标继承源的权限和修改时间，适合希望副本与原文件属性一致的场合。

```bash
chmod 755 source.txt
cp -p source.txt dest.txt
stat -c \u0027%a %y %n\u0027 source.txt dest.txt
```

输出：

```
755 2026-11-22 10:00:00 +0800 source.txt
755 2026-11-22 10:00:00 +0800 dest.txt
```

stat 输出依次为权限、修改时间和文件名，两行的权限都是 755、时间戳也完全相同，说明这些属性已被保留下来。

**归档式复制目录**

-a 把递归和保留全部属性组合在一起，适合给整个目录做完整备份。

```bash
cp -a srcdir srcdir_backup
stat -c \u0027%a %y %n\u0027 srcdir srcdir_backup
```

输出：

```
755 2026-11-22 09:30:00 +0800 srcdir
755 2026-11-22 09:30:00 +0800 srcdir_backup
```

srcdir_backup 不仅内容一致，权限和时间戳也和源目录一模一样，目录里的符号链接等特殊条目同样会被保留。

**创建硬链接代替复制**

-l 不拷贝内容，而是让目标成为指向同一份数据的硬链接。

```bash
cp -l source.txt hard.txt
ls -li source.txt hard.txt
```

输出：

```
131073 -rw-r--r-- 2 user user 6 Nov 22 10:00 hard.txt
131073 -rw-r--r-- 2 user user 6 Nov 22 10:00 source.txt
```

ls 的第一列是 inode 号，两行都是 131073，第三列的链接计数都是 2，表明这两个名字指向同一份数据，修改其中任何一个另一个也会跟着变。

**创建符号链接代替复制**

-s 产出的目标只是一个指向源文件的符号链接，并非独立副本。

```bash
cp -s source.txt soft.txt
ls -l soft.txt
```

输出：

```
lrwxrwxrwx 1 user user 10 Nov 22 10:10 soft.txt -> source.txt
```

行首的 l 表示这是符号链接，箭头后的 source.txt 是它指向的目标，一旦源文件被删除，这个链接就会失效。

**不覆盖已存在的文件**

-n 遇到同名目标直接跳过，可以放心地把新文件往一堆旧文件里复制而不担心破坏它们。

```bash
echo "new" > source.txt
cp -n source.txt dest.txt
cat dest.txt
```

输出：

```
hello
```

source.txt 已经被改成 new，但 dest.txt 读出来仍是原来的 hello，说明目标因为已存在而被原样保留了下来。

**只保留指定的属性**

--preserve 可以挑选项保留，这里只保留权限和时间戳，不保留属主信息。

```bash
cp --preserve=mode,timestamps source.txt dest.txt
stat -c \u0027%a %y %n\u0027 source.txt dest.txt
```

输出：

```
644 2026-11-22 10:00:00 +0800 source.txt
644 2026-11-22 10:00:00 +0800 dest.txt
```

两行的权限 644 与时间戳一致，但由于没有把 ownership 列入保留范围，目标的属主会变成执行复制的当前用户，而不是照搬源的属主。

**覆盖前先备份旧文件**

--backup 会在覆盖之前把原有目标留一份，用 numbered 方式自动加上编号后缀。

```bash
cp --backup=numbered source.txt dest.txt
ls -l dest.txt dest.txt.~1~
```

输出：

```
-rw-r--r-- 1 user user 6 Nov 22 10:20 dest.txt
-rw-r--r-- 1 user user 6 Nov 22 10:00 dest.txt.~1~
```

dest.txt 是这次覆盖后的新内容，而 dest.txt.~1~ 就是被替换下来的旧版本，需要时可以从备份里找回。

**用 -t 统一指定目标目录**

-t 把目标目录提前写出来，后面跟的所有参数都被当成源文件，适合源文件较多的场景。

```bash
cp -t backup/ a.txt b.txt
ls backup/
```

输出：

```
a.txt  b.txt
```

a.txt 和 b.txt 都被放进了 backup 目录，这种写法把目标放在前面，读起来更清楚。''',
  ),
  LinuxCommand(
    name: 'dd',
    category: CategoryId.file,
    function: '按指定的块大小复制并可选地转换数据',
    basicUsage: '''```bash
dd [if=输入文件] [of=输出文件] [bs=块大小] [count=块数] [conv=转换方式] [status=级别]
```

dd 的工作是按块读写数据：它从输入位置读出一块，经过可选的转换，再写到输出位置。默认的输入来源是标准输入，默认的输出目标是标准输出，所以你可以只给它转换参数，让它像管道里的一个过滤器那样工作。不过它最常见的形态还是同时指定 if 和 of，前者指明从哪里读，后者指明写到哪里，例如 dd if=source.iso of=/dev/sdb 就是把镜像文件整段写进 U 盘对应的设备。

理解 bs 和 count 的关系是用好 dd 的关键。bs 设定每次读写一块的大小，count 设定一共处理多少块，两者相乘就是预计传输的总字节数。bs 支持 K、M、G 这样的单位，例如 bs=4M count=10 表示每次读写 4 MiB、共 10 次，最终复制 40 MiB。如果只给 bs 不给 count，dd 会一直读到输入结束；如果只给 count 不给 bs，则按默认的 512 字节一块来计算。还有 ibs 和 obs 可以分别指定输入块和输出块的大小，在不相等时由 conv 决定如何补齐。

conv 参数让 dd 在搬运数据之外做转换。toupper 把小写字母转成大写，lcase 把大写字母转成小写，swab 把相邻两个字节两两交换，常用于处理字节序颠倒的数据。notrunc 告诉 dd 不要截断输出文件，这样从头写入一小段内容时后面的部分会保留下来，是做局部覆盖的关键。sync 把不足一块的输入用 NUL 字节补齐到整块，配合固定块大小可以保证每条记录的边界整齐。这些转换值可以用逗号连写，例如 conv=notrunc,sync。skip 让 dd 在读输入时先跳过若干块，seek 让它在写输出时先跳过若干块，两者配合就能只替换一个大文件的中间一段。

必须强调的是 dd 的危险性。它按字节直接操作，不做任何"这看起来是不是磁盘"的确认，一旦 of 指错设备，目标上的数据会在瞬间被不可挽回地覆盖，所以社区里常把它戏称为"磁盘毁灭者"。执行任何以设备为目标的命令前，都要反复核对 of 后面的设备名，确认没有把 sdb 写成 sda。另一个实用建议是加上 status=progress，它会持续刷新已复制字节数、耗时和当前速度，让你随时知道进展，长任务尤其需要这种反馈；而 status=none 则完全关闭统计信息，适合在脚本里只想要干净的数据输出。''',
    options: '''- `if=文件`：指定输入文件，默认从标准输入读取，可以写普通文件、设备文件或 /dev/zero、/dev/urandom 这类特殊设备。
- `of=文件`：指定输出文件，默认写到标准输出，写设备时要格外小心目标名字是否正确。
- `bs=字节数`：同时设定输入块和输出块的大小，支持 K、M、G 等后缀，是控制传输效率最常用的选项。
- `ibs=字节数`：单独设定每次读取的块大小，输入和输出块大小不同时使用。
- `obs=字节数`：单独设定每次写入的块大小，与 ibs 配合可以处理需要补齐的记录格式。
- `count=块数`：限定最多读取多少个输入块，与 bs 相乘就是预计的数据总量。
- `skip=块数`：开始读取之前先跳过指定数量的输入块，用于从文件的中间位置取数据。
- `seek=块数`：开始写入之前先在输出里跳过指定数量的块，用于把数据写到目标文件的指定偏移处。
- `conv=转换列表`：指定一个或多个用逗号分隔的转换方式，常用值有 toupper、lcase、swab、notrunc、sync、excl、noerror。
- `status=级别`：控制统计信息的输出，none 完全不输出，noxfer 不输出最后的传输统计，progress 持续显示进度，default 是常规行为。
- `iflag=标志`：为输入附加标志，例如 direct 使用直接 I/O 绕过缓存，fullblock 尽量读满整块。
- `oflag=标志`：为输出附加标志，例如 sync 使每次写入都同步落盘，direct 绕过系统缓存，append 追加写。
- `--help`：显示简短的帮助信息并退出。
- `--version`：显示版本信息并退出。''',
    examples: '''下面这些示例假设当前目录里有 source.txt、input.txt、image.iso 等文件，系统中还接有一块待写入的 U 盘设备 /dev/sdb，示例中的设备名仅为演示，实际操作时务必按本机情况确认。

**把一个文件完整复制到另一个文件**

最基础的用法是同时给出 if 和 of，dd 按默认的 512 字节块把输入写进输出。

```bash
dd if=source.txt of=dest.txt
```

输出：

```
2+0 records in
2+0 records out
1024 bytes (1.0 kB, 1.0 KiB) copied, 0.000412 s, 2.5 MB/s
```

这里输入文件是 1024 字节，按 512 字节一块正好两块，所以记录数是 2+0。加号前面的数字是完整块数，加号后面是最后不足一块的零头数；若看到 2+1，说明除了两个完整块还有一个残缺块。最后一行给出总字节数、以 kB 和 KiB 两种单位表示的大小、耗时和平均速度。这些统计信息写到标准错误，正常的数据流仍然走输入和输出文件。

**用 bs 与 count 精确控制复制量**

从 /dev/zero 这个不断产出零字节的设备读取，配合 bs 和 count 就能造出指定大小的空文件。

```bash
dd if=/dev/zero of=zerofile.bin bs=1M count=10
```

输出：

```
10+0 records in
10+0 records out
10485760 bytes (10 MB, 10 MiB) copied, 0.008142 s, 1.3 GB/s
```

bs=1M 表示每块 1 MiB 即 1048576 字节，count=10 表示读 10 块，两者相乘得到 10485760 字节，正好是 10 MiB。注意这里的 M 按 1024 进制计算，所以输出同时给出 10 MB 和 10 MiB 两种写法。想生成 100 MiB 就把 count 改成 100，块大小保持 1M 即可。

**把文本全部转成大写**

conv=toupper 在写入前把遇到的 lowercase 字母换成大写，适合与管道配合做快速转换。

```bash
printf \u0027Hello Linux\\n\u0027 | dd conv=toupper status=none
```

输出：

```
HELLO LINUX
```

这里没有指定 if 和 of，dd 从标准输入读、往标准输出写，像一个普通的文本过滤器。status=none 关掉了统计信息，屏幕上只剩转换结果。

**把文本全部转成小写**

conv=lcase 做相反的事，把大写字母变成小写。

```bash
printf \u0027HELLO LINUX\\n\u0027 | dd conv=lcase status=none
```

输出：

```
hello linux
```

**两两交换相邻的字节**

conv=swab 把输入按两个字节一组交换顺序，常用来处理字节序反了的数据文件。

```bash
printf \u0027abcdef\u0027 > a.bin
dd if=a.bin of=b.bin conv=swab status=none
xxd -p b.bin
```

输出：

```
badcfe
```

原始六个字节依次是 a、b、c、d、e、f，两两交换后变成 b、a、d、c、f、e，用十六进制打印就是 badcfe。注意这个转换值的正确拼写是 swab，而不是 swap。

**局部覆盖而不截断目标文件**

默认情况下 dd 一打开输出文件就把它截断成零长度，conv=notrunc 阻止这一行为，让你只改开头的几个字节。

```bash
printf \u0027ABCDEFGHIJ\u0027 > target.bin
printf \u0027xyz\u0027 > patch.bin
dd if=patch.bin of=target.bin conv=notrunc status=none
cat target.bin
```

输出：

```
xyzDEFGHIJ
```

原本的十个字符里只有前三个被替换成 xyz，后面的 DEFGHIJ 原样保留，这正是修改磁盘特定扇区而不破坏其余内容所需要的特性。

**把不足一块的输入补齐**

conv=sync 用 NUL 字节把输入填到整块大小，保证输出的每条记录长度一致。

```bash
printf \u0027abc\u0027 | dd bs=4 conv=sync status=none | xxd
```

输出：

```
00000000: 6162 6300                             abc.
```

输入只有三个字节 abc，指定块大小为 4，于是末尾补上一个值为 0 的字节，十六进制看到 61 62 63 00，右侧 ASCII 栏显示为 abc 加一个点表示不可打印字符。

**跳过输入与输出中的块**

skip 在读的一侧跳过若干块，seek 在写的一侧跳过若干块，两者配合可以把源文件的中间一段搬到目标文件的指定偏移。

```bash
printf \u00270123456789abcdefghij\u0027 > source.bin
dd if=source.bin of=out.bin bs=4 skip=1 seek=2 count=2 status=none
xxd -p out.bin
```

输出：

```
00000000000000003435363738396162
```

源按 4 字节分块，跳过第 0 块后取第 1、2 块，内容是 ASCII 的 4567 和 89ab；目标跳过前 2 块（8 字节）才写入，所以前面是 16 个十六进制零，后面跟着 3435363738396162，即那 8 个 ASCII 字符的十六进制表示。

**让长任务显示实时进度**

status=progress 在复制过程中不断刷新一行进度信息，包含已传输字节数、已用时间和当前速度。

```bash
dd if=image.iso of=/dev/sdb bs=4M status=progress
```

输出（任务结束时屏幕上的最后状态）：

```
1512+0 records in
1512+0 records out
6346328064 bytes (6.3 GB, 5.9 GiB) copied, 25.4 s, 250 MB/s
```

任务运行期间还会看到类似 `1512000000 bytes (1.5 GB, 1.4 GiB) copied, 6.0 s, 252 MB/s` 的行在原位置反复更新，结束时才打印完整的统计。写入设备时务必先确认 /dev/sdb 的确是那块 U 盘，写错名字会毁掉别的磁盘数据。

**备份并恢复硬盘的主引导记录**

主引导记录位于磁盘的第一个 512 字节扇区，用 bs=512 count=1 就能把它单独读出来保存成文件。

```bash
dd if=/dev/sda of=mbr.img bs=512 count=1
```

输出：

```
1+0 records in
1+0 records out
512 bytes (512 B) copied, 0.000734 s, 698 kB/s
```

保存下来的 mbr.img 包含引导代码和分区表。需要恢复时按相反方向写回。

```bash
dd if=mbr.img of=/dev/sda bs=512 count=1
```

输出：

```
1+0 records in
1+0 records out
512 bytes (512 B) copied, 0.000921 s, 556 kB/s
```

恢复操作会把当前分区表整个覆盖成备份里的版本，除非确实知道自己在做什么，否则不要对系统盘执行。

**用镜像文件制作启动 U 盘**

把发行版镜像整段写进 U 盘设备，是 dd 最常见的实际用途之一。

```bash
dd if=ubuntu.iso of=/dev/sdb bs=4M status=progress oflag=sync
```

输出：

```
2048+0 records in
2048+0 records out
2147483648 bytes (2.1 GB, 2.0 GiB) copied, 42.7 s, 50.3 MB/s
```

bs=4M 让每次读写 4 MiB，比默认的 512 字节快得多；status=progress 给出进度；oflag=sync 保证每批数据真正落盘，避免拔出 U 盘时还有数据留在缓存里。注意目标必须是整块设备 /dev/sdb，而不是它上面的某个分区 /dev/sdb1。

**生成指定大小的随机测试数据**

/dev/urandom 提供伪随机字节流，配合 bs 和 count 可以生成用于测试的随机文件。

```bash
dd if=/dev/urandom of=random.bin bs=1M count=5 status=progress
```

输出：

```
5+0 records in
5+0 records out
5242880 bytes (5.2 MB, 5.0 MiB) copied, 0.039 s, 134 MB/s
```

得到的文件正好 5 MiB，内容不可预测，适合填充磁盘、测试压缩率或做擦除前的样本。

**在脚本里只保留干净的数据流**

status=none 关闭所有统计和进度信息，让 dd 的输出能直接被下游命令使用。

```bash
printf \u0027mixed CASE text\u0027 | dd conv=toupper status=none | tr -d \u0027 \u0027
```

输出：

```
MIXEDCASETEXT
```

dd 负责转换大小写，tr 去掉空格，整条管道的输出里没有任何统计行混入，便于脚本继续处理。''',
  ),
  LinuxCommand(
    name: 'dirname',
    category: CategoryId.file,
    function: '去掉路径最后一段只保留前面的目录部分',
    basicUsage: '''```bash
dirname 路径 [路径...]
```

dirname 做的事情是从一个路径字符串里把最后一段摘掉，剩下的部分就是它所在的目录。给它 /etc/passwd，屏幕上出现的是 /etc；给它 /usr/local/bin，得到 /usr/local。整个过程只是在处理你给出的字符串，它不会去磁盘上确认这个路径是否真的存在，所以就算路径是临时拼出来的，dirname 也能照常算出目录部分。

这里的"最后一段"指的是末尾那个非斜杠的名字。dirname 会先忽略结尾多余的斜杠，找到最后一段名字，然后把它连同紧挨在前面的那个斜杠一起删掉。因此 /var/log/ 的结果是 /var，尾部那个斜杠并不会让它多留下一层空目录。要是路径短到只剩一段名字，比如 passwd 或 file.txt，前面根本没有目录，dirname 就用一个点来表示当前目录，输出一个单独的句点符号。相对路径也遵循同样的规则，src/utils/helper.c 会得到 src/utils。

对于以斜杠开头却只有一层目录的路径，比如 /var/，去掉最后的 var 之后只剩根目录本身，所以输出就是一个斜杠。路径本身就是根目录时同样如此，dirname 对单个斜杠的结果还是这个斜杠，因为它后面已经没有可以再删的一段了。这些边界情况看起来特殊，但本质都是同一条规则在起作用：删掉最后一段名字及其前导斜杠，剩下的原样返回。

dirname 可以一次接受多个路径参数，逐个计算出各自的目录部分并分别占一行输出，这在批量处理一组文件路径时很方便。处理带空格的路径时记得加上双引号，让整个路径作为一个参数传进去，否则空格会被 shell 拆开。在脚本里它常常和命令替换 \$(...) 搭配，用来从一个文件路径反推出它所在的目录，再基于这个目录去拼接其他文件。

如果文件名里可能含有空格、换行这类特殊字符，可以加上 -z 让每条结果以空字符结尾，再交给 xargs -0 继续处理，这样就不会因为分隔符的问题把结果拆错。''',
    options: '''- `-z`：让每条输出以空字符而不是换行符结尾，对应的长选项是 --zero。这样即使路径里含有空格、制表符甚至换行，也能和 xargs -0 配合安全地传递，不会被错误地拆成多个字段。

- `--help`：显示命令的帮助信息后退出，里面列出所有可用的选项以及简短的用法说明，忘记某个选项时可以用它快速查阅。

- `--version`：显示 dirname 的版本号后退出，用来确认当前系统里使用的是哪个版本的工具。''',
    examples: '''**取绝对路径的目录部分**

最基本的用法，给一个绝对路径，dirname 返回去掉最后一段之后的目录。

```bash
dirname /etc/passwd
```

输出：

```
/etc
```

**取多层路径的目录部分**

路径有好几层时，dirname 只删掉最末尾那一段，前面的层级全部保留。

```bash
dirname /usr/local/bin
```

输出：

```
/usr/local
```

**处理相对路径中的单文件名**

路径只有一段名字、前面没有目录时，dirname 用单个句点表示当前目录。

```bash
dirname file.txt
```

输出：

```
.
```

**处理末尾带斜杠的路径**

结尾的斜杠会被当作分隔符忽略，dirname 找到最后一段名字再把它删掉。

```bash
dirname /var/log/
```

输出：

```
/var
```

**处理只有一级的绝对路径**

当路径去掉唯一的一层名字后只剩根目录时，结果就是一个斜杠。

```bash
dirname /var/
```

输出：

```
/
```

**处理根目录本身**

路径本身就是根目录时，后面没有可以再删的一段，dirname 原样返回这个斜杠。

```bash
dirname /
```

输出：

```
/
```

**一次处理多个路径**

dirname 接受多个参数，逐个算出目录部分并各占一行，顺序和输入保持一致。

```bash
dirname /etc/passwd /usr/bin/ls /home/user/notes.txt
```

输出：

```
/etc
/usr/bin
/home/user
```

**处理多层相对路径**

相对路径同样按规则处理，只去掉最后一段，保留前面的相对层级。

```bash
dirname src/utils/helper.c
```

输出：

```
src/utils
```

**在脚本中取得脚本所在目录**

命令替换把 dirname 的结果取出来赋值给变量，常用于定位脚本自己所在的目录，再据此拼接其他文件路径，这里假设脚本路径为 /home/user/bin/run.sh。

```bash
script_dir=\$(dirname "\$0")
echo "脚本所在目录是 \$script_dir"
```

输出：

```
脚本所在目录是 /home/user/bin
```

**处理不含目录的单个名字**

再举一个只有名字的例子，无论名字本身看起来多复杂，只要前面没有斜杠，结果都是当前目录。

```bash
dirname passwd
```

输出：

```
.
```

**用空字符结尾配合管道处理**

用 -z 让结果以空字符分隔，再交给 xargs -0，可以安全处理路径里带空格的情况。

```bash
dirname -z "/tmp/a b/file.txt" "/tmp/c d/data.log" | xargs -0 -n1 echo "目录是"
```

输出：

```
目录是 /tmp/a b
目录是 /tmp/c d
```

**处理以点开头的相对路径**

以点开头的路径表示从当前目录出发，dirname 去掉最后一段后仍保留这个起始点。

```bash
dirname ./configure
```

输出：

```
.
```''',
  ),
  LinuxCommand(
    name: 'file',
    category: CategoryId.file,
    function: '检测并报告文件的类型',
    basicUsage: '''```bash
file [选项] 文件名...
```

file 用来回答"这个文件到底是什么"这个问题。它不靠文件名后缀来判断，而是读取文件开头的一小段字节，拿这些字节和一份内置的规则库做比对，从而得出文件的真实类型。这一点很重要：把一个程序改名成 note.txt，后缀看起来像文本，file 依然会认出它其实是可执行程序；反过来一个没有后缀的文件也不会因为"看不出名堂"就被误判。

它的输出格式很固定，每行由"文件名 + 冒号 + 空格 + 类型描述"组成，例如 `example.txt: ASCII text` 表示这是一个纯 ASCII 文本文件。一次给出多个文件名时，它会逐行输出每个文件的检测结果，而且会把冒号对齐，方便快速扫读。类型描述可能很简单，比如 ASCII text、empty、directory；也可能很长，比如可执行程序的描述会依次交代架构、位数、链接方式、解释器和是否被去除符号表等信息。

判断的依据来自 magic 文件，也叫魔力文件。它是一份按规则组织的文本文件，每条规则描述"如果文件开头某些字节符合某个模式，就把它解释成某种类型"。系统自带的规则库通常放在 `/usr/share/misc/magic` 或 `/usr/share/file/magic` 之类的位置，file 启动时把它编译成二进制的 magic.mgc 再使用。规则里既匹配字符串，也匹配特定位置的数值，所以能区分 PNG、JPEG、ELF、gzip 等成百上千种格式。你完全可以自己写一份规则用 -m 交给 file，让工具识别你所在行业特有的文件格式。

有几个细节值得注意。符号链接默认不会被跟随，file 会直接告诉你"这是一个指向某处的符号链接"，想看链接目标的实际类型要加 -L。设备文件、管道、套接字这类特殊文件不能像普通文件那样读取内容，因此需要用 -s 让 file 去查看它们本身的类型信息。压缩文件默认按压缩格式本身报告，加 -z 才会尝试读取压缩包内部的原始内容并判断里面装的是什么。当输出不便于带文件名前缀时，例如要作为其他命令的输入，可以用 -b 只保留类型描述。file 也能从标准输入读数据，把文件名写成单个减号即可，这样它就能接在管道后面使用。''',
    options: '''- `-b`：简短模式，只在输出里给出类型描述，不带文件名和冒号前缀，便于在脚本中直接拿判断结果。
- `-i`：以 MIME 类型格式输出，形如 `text/plain; charset=us-ascii`，由主类型、子类型和字符集三部分组成，常用于网页和邮件系统。
- `-L`：跟随符号链接，检测链接指向的目标文件的类型，而不是检测链接本身。
- `-s`：把参数当作特殊文件看待，读取块设备、字符设备或空文件本身的信息，而不是尝试读出内容。
- `-z`：尝试查看压缩文件内部，解压缩后再判断里面原始内容的类型，支持 gzip、bzip2 等常见压缩格式。
- `-f 列表文件`：从指定文件里逐行读取要检测的文件名，避免命令行参数过长，也便于批量处理。
- `-m magic文件`：使用指定的 magic 文件作为判断规则，而不是系统默认的规则库，可用于自定义格式识别。
- `-k`：在找到第一个匹配规则后继续检查其余规则，把多个都命中的描述一起输出，而不是遇到首个匹配就停下。
- `-c`：检查并打印 magic 文件的规则内容，常用于验证自己写的规则文件有没有语法错误，不检测任何实际文件。
- `-v`：显示版本信息，包括 file 命令版本和默认使用的 magic 文件位置，通常单独使用。
- `--extension`：不输出类型描述，改为输出该类型通常对应的文件扩展名列表，例如 text 类型会给出 txt 等建议后缀。
- `--mime-type`：只输出 MIME 类型中的主类型和子类型，省略 charset 字符集部分。
- `-0`：用 NUL 字符而不是换行分隔多条输出，适合与 find -print0、xargs -0 配合处理含空格的文件名。
- `--`：表示选项结束，其后的参数即使以减号开头也当作文件名处理。''',
    examples: '''下面这些示例假设当前目录里有 example.txt、prog、image.png、script.sh、data.gz、list.txt 等文件，prog 是编译好的 64 位可执行程序，link 是指向 example.txt 的符号链接。

**检测一个普通文本文件**

给 file 一个文件名，它返回该文件的类型描述。

```bash
file example.txt
```

输出：

```
example.txt: ASCII text
```

冒号前面是文件名，后面的 ASCII text 表示内容是纯 ASCII 字符构成的文本，没有二进制数据。

**检测一个可执行程序**

对编译生成的二进制程序，file 会给出相当丰富的信息。

```bash
file prog
```

输出：

```
prog: ELF 64-bit LSB executable, x86-64, version 1 (SYSV), dynamically linked, interpreter /lib64/ld-linux-x86-64.so.2, for GNU/Linux 3.2.0, not stripped
```

逐段解释：
- `ELF` 是可执行与可链接格式，是 Linux 下二进制程序的标准容器格式。
- `64-bit LSB` 表示 64 位、低位字节在前的小端序。
- `executable` 说明这是可直接运行的程序，若是共享库会显示 shared object。
- `x86-64` 是目标 CPU 架构。
- `version 1 (SYSV)` 是 ELF 规范版本与系统 ABI 标识。
- `dynamically linked` 表示运行时需要动态链接器加载共享库，静态链接会显示为 statically linked。
- `interpreter /lib64/ld-linux-x86-64.so.2` 指出负责加载动态库的程序路径。
- `for GNU/Linux 3.2.0` 是编译时针对的内核最低版本要求。
- `not stripped` 表示符号表还在，若被去除则显示 stripped，调试信息会减少。

**只取类型描述不带文件名**

-b 去掉文件名前缀，输出可以直接拿去判断或比较。

```bash
file -b example.txt
```

输出：

```
ASCII text
```

**查看文件的 MIME 类型**

-i 用 MIME 格式描述文件，由类型和字符集组成，网页服务器和邮件程序常用这种表示法。

```bash
file -i example.txt prog image.png script.sh
```

输出：

```
example.txt: text/plain; charset=us-ascii
prog: application/x-executable; charset=binary
image.png: image/png; charset=binary
script.sh: text/x-shellscript; charset=us-ascii
```

每行的 `类型/子类型` 是 MIME 主类型与子类型，分号后面的 charset 说明字符集。文本文件的 charset 是 us-ascii 或 utf-8，二进制文件统一标为 binary，表示不应按文本方式解读。

**一次检测多个文件**

把多个文件名交给 file，它会逐行给出结果并对齐冒号。

```bash
file example.txt image.png script.sh
```

输出：

```
example.txt: ASCII text
image.png:   PNG image data, 800 x 600, 8-bit/color RGB, non-interlaced
script.sh:   Bourne-Again shell script, ASCII text executable
```

image.png 的描述进一步给出了像素尺寸、色彩深度和是否隔行扫描；script.sh 虽然也是文本，但因为首行有解释器声明，file 认出它是可执行的 shell 脚本。

**跟随符号链接查看目标类型**

默认 file 只报告链接本身，加 -L 才去看目标。

```bash
file link
file -L link
```

输出：

```
link: symbolic link to example.txt
link: ASCII text
```

第一行说明 link 是一个指向 example.txt 的符号链接，第二行是跟随到目标后读出的真实类型。

**检测设备文件等特殊情况**

-s 让 file 直接描述特殊文件本身，而不是尝试从里面读取字节。

```bash
file -s /dev/sda1
```

输出：

```
/dev/sda1: Linux rev 1.0 ext4 filesystem data, UUID=8f3c2a1e-4b62-4d0a-9f11-2c7e5d0b6a44, (needs journal recovery) (extents) (large files) (huge files)
```

这里识别出这是一个 ext4 文件系统分区，给出了 UUID 和若干特性标记。不加 -s 去读块设备往往会得到一堆无意义的字节描述，甚至需要特殊权限。

**探测压缩文件内部的真实内容**

-z 先解开压缩再判断，能看到压缩包里装的是什么。

```bash
file data.gz
file -z data.gz
```

输出：

```
data.gz: gzip compressed data, was "report.txt", last modified: Thu Jan 15 10:30:00 2026, from Unix, original size 20480
data.gz: ASCII text (gzip compressed data, was "report.txt", last modified: Thu Jan 15 10:30:00 2026, from Unix, original size 20480)
```

第一条只认出这是 gzip 数据，并附带原始文件名、压缩时间和解压后大小；第二条通过 -z 进一步看出解压后是 ASCII 文本。

**从列表文件批量读取文件名**

要检测的文件很多时，把名字逐行写进一个列表文件，再用 -f 读入，避免命令行参数过长。

```bash
cat list.txt
file -f list.txt
```

输出：

```
example.txt
image.png
example.txt: ASCII text
image.png:   PNG image data, 800 x 600, 8-bit/color RGB, non-interlaced
```

cat 显示列表文件里有两行文件名，随后 file 按这两行依次给出检测结果。

**使用自己编写的 magic 规则**

-m 让 file 按你提供的规则文件判断，下面先写一个最简单的规则再调用它。

```bash
printf \u00270\\tstring\\tMYMAGIC\\t自定义文件格式\\n\u0027 > mymagic
printf \u0027MYMAGIChello\u0027 > sample.dat
file -m mymagic sample.dat
```

输出：

```
sample.dat: 自定义文件格式
```

规则行由四列组成，依次是偏移位置、数据类型、要匹配的字节串和匹配后的描述。这里表示从文件第 0 字节开始匹配字符串 MYMAGIC，命中就报告自定义文件格式。

**列出所有命中的规则**

-k 不把第一个匹配当终点，而是继续往下找并把多个描述都列出来。

```bash
file magic.bin
file -k magic.bin
```

输出：

```
magic.bin: PDF document, version 1.4
magic.bin: PDF document, version 1.4
magic.bin: ASCII text
```

这个文件的开头符合 PDF 规则，但整体内容又都是可打印字符，所以 -k 额外报告了 ASCII text。

**从标准输入接收数据**

把文件名写成单个减号，file 就从管道读数据，此时输出里的文件名显示为 `-`。

```bash
cat image.png | file -
```

输出：

```
-: PNG image data, 800 x 600, 8-bit/color RGB, non-interlaced
```

这种方式适合在一个管道中间插入类型检测，而不必先把数据写成临时文件。''',
  ),
  LinuxCommand(
    name: 'install',
    category: CategoryId.file,
    function: '把文件复制到指定位置并设置其权限和属主',
    basicUsage: '''```bash
install [选项] 源文件 目标文件
install [选项] 源文件... 目标目录
install [选项] -d 目录...
```

install 在把文件放到目标位置的同时，把权限、属主这些属性一并设置好，一步到位。最简单的用法是给出源和目标，它会把源的内容复制过去，并按你指定的模式设置权限，例如 install -m 644 app.conf /etc/myapp/app.conf 会让目标文件具有 644 权限。如果只给文件名不给模式，install 默认使用 755，也就是所有者可读写执行、其他人可读可执行，这对脚本和程序来说通常正合适。目标如果是一个已存在的目录，源文件会以原名被放进去；多个源文件时最后一个参数必须是目录。

它还有两个很实用的本领。一是建目录：加上 -d 后，install 不再复制文件，而是把给出的每个名字都创建成目录，并顺手应用指定的权限，这在安装脚本里用来铺好目录结构非常方便。二是铺路径：-D 会在复制之前把目标路径中缺失的上级目录一层层建出来，再把源文件放到最终位置，省得你先手动 mkdir 一串目录。

属性设置是 install 的核心。-m 用八进制或符号形式指定权限，-o 和 -g 分别指定属主和属组，通常需要管理员权限才能真正改属主。-p 让复制过去的文件保留原来的修改时间。对于编译出来的可执行程序，-s 会在安装时剥掉符号表，让文件体积明显变小。这些属性都能在同一次调用里组合起来，非常适合写进 Makefile 或安装脚本，让软件装好之后权限和结构就是正确的。

覆盖方面，-v 会把每一步操作打印出来便于脚本执行时观察进度；-C 会比较源和目标的差异，内容完全相同就跳过不复制，避免无谓地刷新时间戳；-t 可以把目标目录提前写在选项里，适合源文件较多的场合。整个命令静默完成也不会有任何输出，是否成功可以通过退出码判断。''',
    options: '''- `-m 模式`：用八进制数字或符号形式设置目标文件的权限，例如 644 表示所有者可读写、其他人只读，755 则带执行位。
- `-o 属主`：把目标文件的所有者改成指定的用户，通常需要 root 权限才能把属主改成别人。
- `-g 属组`：把目标文件的所属组改成指定的组，普通用户只能改到自己所属的组。
- `-d`：不复制文件，改为把每个参数都创建成目录，并应用指定的权限和属主属性。
- `-D`：在复制前创建目标路径里除最后一段以外的所有上级目录，再把源文件放到目标位置。
- `-s`：在复制可执行文件时剥掉其中的符号表，让文件体积变小，常用于安装编译好的程序。
- `-t 目录`：提前指定目标目录，其后列出的所有源文件都会被安装到这个目录里。
- `-v`：显示每一步安装操作的详细信息，把源到目标的对应关系打印出来。
- `-C`：安装前比较源和目标，若内容相同就跳过不复制，避免不必要的覆盖和时间戳刷新。
- `-p`：保留源文件的修改时间，让目标的时间戳与源保持一致。
- `-b`：覆盖已有目标前先把旧文件备份一份，默认在文件名后加波浪号作为后缀。
- `-S 后缀`：配合备份选项使用，指定备份文件所使用的后缀，取代默认的波浪号。
- `--`：表示选项结束，其后的参数即使以减号开头也按文件名处理。''',
    examples: '''下面这些示例假设当前目录里有 app.conf、app.sh、a.txt、b.txt 等文件，以及一个已存在的 docs 目录。

**安装文件并设置权限**

用 -m 指定目标的权限，文件被复制到目标位置的同时属性也设置好了。

```bash
install -m 644 app.conf dest.conf
ls -l dest.conf
```

输出：

```
-rw-r--r-- 1 user user 120 Nov 22 10:00 dest.conf
```

ls 输出的 -rw-r--r-- 正是 644 对应的权限，说明 chmod 的效果已经在复制时一并完成，不必再单独改权限。

**安装可执行脚本**

给脚本指定 755 权限，安装后就能直接执行。

```bash
install -m 755 app.sh /usr/local/bin/app.sh
ls -l /usr/local/bin/app.sh
```

输出：

```
-rwxr-xr-x 1 root root 48 Nov 22 10:05 /usr/local/bin/app.sh
```

权限位里的三组 x 表示所有者、属组和其他人都有执行权限，这正是 755 的含义。

**创建目录并指定权限**

-d 让 install 创建目录而不是复制文件，指定的权限会应用到新目录上。

```bash
install -d -m 755 /opt/myapp/logs
ls -ld /opt/myapp/logs
```

输出：

```
drwxr-xr-x 2 user user 4096 Nov 22 10:10 /opt/myapp/logs
```

行首的 d 表示这是目录，drwxr-xr-x 对应 755，目录已经按要求的权限建好。

**一次创建多个目录**

-d 后面可以跟多个目录名，它们会被一一创建并应用相同的属性。

```bash
install -d -m 700 /opt/myapp/bin /opt/myapp/conf /opt/myapp/logs
ls -ld /opt/myapp/bin /opt/myapp/conf /opt/myapp/logs
```

输出：

```
drwx------ 2 user user 4096 Nov 22 10:12 /opt/myapp/bin
drwx------ 2 user user 4096 Nov 22 10:12 /opt/myapp/conf
drwx------ 2 user user 4096 Nov 22 10:12 /opt/myapp/logs
```

三个目录权限都是 700，即只有所有者可以进入和读写，适合放敏感数据的场景。

**安装时自动创建上级目录**

-D 会先把目标路径里缺失的各级目录建好，再把文件放进去。

```bash
install -Dv -m 644 app.conf /opt/myapp/conf/app.conf
```

输出：

```
install: creating directory \u0027/opt/myapp\u0027
install: creating directory \u0027/opt/myapp/conf\u0027
\u0027app.conf\u0027 -> \u0027/opt/myapp/conf/app.conf\u0027
```

前两行是 -v 打印出的目录创建过程，最后一行显示源文件被放到了最终位置，整条路径一次完成，不需要事先手动建目录。

**指定属主和属组**

-o 和 -g 配合 -m 可以在安装时把文件的属主、属组和权限一起定好。

```bash
sudo install -o root -g root -m 644 app.conf /etc/myapp/app.conf
ls -l /etc/myapp/app.conf
```

输出：

```
-rw-r--r-- 1 root root 120 Nov 22 10:20 /etc/myapp/app.conf
```

ls 的第三、第四列显示属主和属组都是 root，这正是 -o 与 -g 指定的结果，改属主通常需要管理员权限。

**安装到指定目录**

-t 把目标目录提前写上，多个源文件会被依次安装进去。

```bash
install -t docs/ -m 644 a.txt b.txt
ls docs/
```

输出：

```
a.txt  b.txt
```

两个文件都以原名进入了 docs 目录，目标目录写在前面的写法在源文件很多时更整齐。

**显示安装过程**

-v 会把每一次源到目标的对应关系打印出来，方便在安装脚本里观察进度。

```bash
install -v -m 644 a.txt b.txt docs/
```

输出：

```
\u0027a.txt\u0027 -> \u0027docs/a.txt\u0027
\u0027b.txt\u0027 -> \u0027docs/b.txt\u0027
```

每行左边是源文件、右边是目标位置，两个文件都被安装完成。

**只在内容不同时才安装**

-C 会比较源和目标，内容一样就跳过，避免无谓地刷新目标的时间戳。

```bash
install -Cv -m 644 app.conf dest.conf
install -Cv -m 644 app.conf dest.conf
```

输出：

```
\u0027app.conf\u0027 -> \u0027dest.conf\u0027
```

第一条命令执行了复制并打印出来，第二条因为目标内容与源完全相同而被跳过，没有任何输出，这正是 -C 起的作用。

**剥离可执行文件的符号表**

-s 会在安装时调用剥符号操作，让编译出的程序体积变小。

```bash
gcc -g -o app main.c
install -s -m 755 app /usr/local/bin/app
file /usr/local/bin/app
```

输出：

```
/usr/local/bin/app: ELF 64-bit LSB executable, x86-64, version 1 (SYSV), dynamically linked, interpreter /lib64/ld-linux-x86-64.so.2, for GNU/Linux 3.2.0, stripped
```

file 输出末尾的 stripped 表明符号表已被剥掉，而原始编译出来的程序通常会显示 with debug_info, not stripped。

**保留源文件的时间戳**

-p 让目标的修改时间与源保持一致，而不是使用安装当刻的时间。

```bash
install -p -m 644 app.conf dest.conf
stat -c \u0027%y %n\u0027 app.conf dest.conf
```

输出：

```
2026-11-20 08:30:00 +0800 app.conf
2026-11-20 08:30:00 +0800 dest.conf
```

两行的修改时间完全相同，说明复制过去的文件继承了源的时间戳，这在需要保持构建时间信息时很有用。

**覆盖前备份旧文件**

-b 在覆盖已有目标之前先把旧版本留一份，默认后缀是波浪号。

```bash
install -b -m 644 app.conf dest.conf
ls -l dest.conf dest.conf~
```

输出：

```
-rw-r--r-- 1 user user 120 Nov 22 10:40 dest.conf
-rw-r--r-- 1 user user  98 Nov 22 10:00 dest.conf~
```

dest.conf 是本次安装的新版本，带波浪号的 dest.conf~ 则是被替换下来的旧文件，需要回退时可以直接用它。''',
  ),
  LinuxCommand(
    name: 'ln',
    category: CategoryId.file,
    function: '为文件创建硬链接或软链接',
    basicUsage: '''```bash
ln [选项] 目标 链接名
ln [选项] 目标
ln [选项] 目标... 目录
ln [选项] -t 目录 目标...
```

ln 做的事情是给一个已经存在的文件再建立一个访问入口。最常见的写法是给出两个名字，前一个是想链接的目标文件，后一个是新建的链接名，执行之后系统里就多了一个指向同一份数据的名字。如果只给一个目标文件而不写链接名，ln 会在当前目录下创建一个和原文件同名的链接；如果最后给出的参数是一个已经存在的目录，它就会把前面所有的目标文件逐个链接到这个目录里，并且保留各自原来的文件名。

默认的链接类型是硬链接。硬链接并不是把文件内容复制一份，而是为同一个文件数据再登记一个目录项，两个名字指向磁盘上完全相同的一份数据，它们共享同一个 inode 号。因此通过任意一个名字读取和修改内容，改动会立刻在另一个名字上体现出来；删掉其中一个名字，数据仍然可以通过另一个名字访问，只有当所有名字都被删除后，文件内容才真正消失。用 ls -l 查看时会发现硬链接的权限、大小和时间都和原文件一致，只有链接计数变成了二，用 ls -li 则能看到两者拥有相同的 inode 号。硬链接有两个重要限制，一是不能跨文件系统，二是通常不允许给目录创建硬链接。

加上 -s 之后创建的则是软链接，也叫符号链接。软链接是一种特殊的文件，它保存的内容只是一段路径字符串，相当于一个指向目标文件的快捷方式。系统在使用软链接时会自动顺着里面记录的路径找到真正的目标，所以读起来和直接用原文件几乎一样。和硬链接相比，软链接能跨越不同的文件系统，可以指向目录，也允许指向一个尚不存在或者后来被删掉的目标，只不过这时链接虽然还在，访问却会失败，形成所谓的断链。用 ls -l 观察软链接时，开头是字母 l，权限位显示成 lrwxrwxrwx，末尾会用箭头指出它指向谁，而链接文件自身的大小就是那段路径字符串的字符数。

软链接里记录的路径可以是绝对路径也可以是相对路径，两者的取舍要留心。绝对路径从根目录开始写，不管把链接移到哪里都能找到目标，但一旦整个目录被搬到别的机器或挂载点，目标就可能失效。相对路径是相对于链接文件所在的目录来解析的，所以在同一棵目录树内移动整个目录时相对关系依然成立，更适合可移植的场景。一个实用的经验是先切换到链接将要放置的目录再创建相对链接，这样补全时看到的路径和最终写进链接里的路径才是一致的。

默认情况下，如果链接名已经存在，ln 会直接报错退出，不会覆盖。想无条件覆盖可以给 -f，想在覆盖前逐条询问可以给 -i，想把被覆盖的原文件保留下来可以给 -b，还可以用 -S 指定备份文件的后缀。当目标参数本身是一个指向目录的软链接时，默认行为是跟随它、把新链接建在这个目录里面，而 -n 可以让你把这个软链接当成一个普通文件来对待，从而替换它本身而不是进入它指向的目录。最后还有一对互相配合的开关 -L 和 -P，它们决定当源目标是软链接时，硬链接究竟指向软链接所指的文件，还是指向软链接这个特殊文件本身，GNU 系统上默认按 -P 处理，并且一旦加上 -s，这两个开关都会被忽略。''',
    options: '''- `-s`：创建符号链接而不是硬链接，这是切换到软链接模式的开关。符号链接保存的是目标路径字符串，可以指向目录、跨越文件系统，也可以指向暂时不存在的路径。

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

- `--version`：显示命令的版本号后退出，用来确认当前使用的工具版本。''',
    examples: '''**创建硬链接**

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
ln: replace \u0027target.txt\u0027? y
```

输入 y 确认后 target.txt 就被替换成硬链接；若输入 n 或其他内容，这次链接会被跳过，原文件保持不变。

**用 -v 显示每一步的结果**

-v 让命令把成功建立的链接打印出来，软链接会带箭头说明指向关系。

```bash
ln -sv report_hard.txt verbose_link.txt
```

输出：

```
\u0027verbose_link.txt\u0027 -> \u0027report_hard.txt\u0027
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
ln: failed to create hard link \u0027dirlink\u0027: File exists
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

链接文件大小为 12，对应路径字符串 no_such_file 的长度；因为目标不存在，读取时 cat 报错。日后如果创建了同名目标，这个链接会自动恢复可用。''',
  ),
  LinuxCommand(
    name: 'ls',
    category: CategoryId.file,
    function: '列出指定目录下的文件和子目录信息',
    basicUsage: '''```bash
ls [选项] [文件或目录...]
```

ls 把目录里的内容摆到屏幕上，让你看清某个位置放着哪些文件和子目录。不带任何参数直接敲 ls，它列出当前工作目录里除隐藏文件以外的所有名字，多个名字之间用空格隔开，按列排布以尽量填满终端的宽度。如果在后面跟上路径，它就列出那个路径下的内容，例如 ls /etc 显示系统配置目录里的条目；跟上多个路径时，它会把每个路径的内容分块显示，并在每块前面加上类似 `/etc:` 的标题行。

最常用的玩法是给它加选项来改变"列出什么"和"怎么列"。-l 让输出变成一行一个条目的详细列表，把权限、链接数、属主、属组、大小、修改时间和名字都摊开给你看；-a 把以点开头的隐藏文件也一起显示出来；-h 把字节数换算成 1K、2.3M 这样人眼容易读的单位。这些选项可以自由组合，例如 ls -lah 就是把详细列表、隐藏文件和易读大小三者合在一起，是日常排查问题时最顺手的一组搭配。

排序也由选项控制。默认按名字的字典顺序排列，-t 改成按修改时间从新到旧，-S 改成按文件大小从大到小，再配合 -r 可以把顺序整个倒过来。于是 ls -ltr 就变成"最旧的排在最前面"，在日志目录里找最早的那份文件时特别有用；ls -lSh 则把最大的文件排在最前，还带上易读大小，定位占空间的大文件很方便。

有几个细节需要留意。目录在详细列表里会用 drwx 开头的文件类型标记区分，符号链接会显示成 `名字 -> 目标` 的形式并以 l 开头。-d 改变的是对待目录的方式：默认情况下 ls 列出的是目录里面的内容，加上 -d 后列出的则是目录自身这一条目，这是查看目录本身权限和时间的关键手段。-R 会一路向下递归，把子目录里的内容也逐层列出来，目录很大时输出会非常长。另外当输出连到终端时，很多发行版会用颜色区分文件类型，颜色是终端显示效果而非文本内容；把结果重定向到文件时颜色通常自动消失，也可以显式用 --color 控制。时间的显示格式则由 --time-style 决定，默认只显示到分钟，跨年份的文件才会把年份补全。''',
    options: '''- `-l`：使用长格式输出，每个条目单独占一行，依次显示文件类型与权限、硬链接数、属主、属组、大小、修改时间和文件名，最后一行之前还会给出 total 统计行。
- `-a`：显示所有条目，包括以点开头的隐藏文件和代表当前目录的 `.` 以及代表上级目录的 `..`。
- `-A`：显示除 `.` 和 `..` 以外的所有条目，其他隐藏文件照样显示，比 -a 少列这两个特殊目录。
- `-h`：与 -l 配合使用，把文件大小换算成 K、M、G 等带单位的易读形式，例如 1024 显示为 1.0K。
- `-r`：反转排序顺序，配合 -t 变成从旧到新，配合 -S 变成从小到大，配合默认的名字排序则变成逆字典序。
- `-t`：按修改时间排序，最新的条目排在最前面，常与 -l 组合使用。
- `-S`：按文件大小排序，最大的条目排在最前面，常与 -l 组合使用。
- `-d`：只列出目录本身这一条目，而不是列出它里面的内容，常与 -l 一起用来查看目录自身的属性。
- `-R`：递归列出所有子目录中的内容，对每个遇到的子目录都重复执行列出操作。
- `-i`：在每个条目前面显示 inode 号码，inode 是文件系统内标识文件的唯一编号，可用于理解硬链接。
- `-F`：在每个条目后面追加一个字符标识其类型，目录加 `/`，可执行文件加 `*`，符号链接加 `@`，套接字加 `=`，管道加 `|`，普通文件不加。
- `-1`：强制每行只显示一个条目，忽略按列铺排的默认行为，便于交给其他命令逐行处理。
- `-n`：用数字形式的 UID 和 GID 代替属主名和属组名显示，在名字解析不可靠的环境里很有用。
- `-m`：把所有条目用逗号分隔横向排成一行，适合生成简洁的清单。
- `-s`：在每个条目前显示分配给该文件所用的磁盘块数，单位是 1K 块，可看出稀疏文件实际占用的空间。
- `--color[=WHEN]`：控制是否用颜色区分文件类型，WHEN 可取 always、auto 或 never，auto 表示仅在输出到终端时着色。
- `--time-style=STYLE`：指定长格式里时间的显示样式，常用值有 full-iso、long-iso、iso 和 `+%Y-%m-%d` 这类自定义格式。
- `--full-time`：完整显示时间，精确到秒并带上时区和小数部分，等价于 --time-style=full-iso。
- `--`：表示选项结束，其后的参数即使以减号开头也当作文件名处理。''',
    examples: '''下面这些示例假设当前目录里有 dir、docs、src 三个目录，以及 example.txt、report.log、script.sh 三个文件，其中 script.sh 有可执行权限，另外还有几个以点开头的隐藏文件。

**列出当前目录的基本内容**

不带参数时按名字顺序列出非隐藏条目，多个名字按列排布。

```bash
ls
```

输出：

```
dir  docs  example.txt  report.log  script.sh  src
```

**用长格式查看详细属性**

-l 是最常用的选项，一行一个条目并给出完整属性。下面假设目录里只有 dir 和 example.txt 两项，先看完整输出。

```bash
ls -l
```

输出：

```
total 24
drwxr-xr-x 2 user user 4096 Jan 15 10:30 dir
-rw-r--r-- 1 user user 1024 Jan 15 10:30 example.txt
```

逐行逐字段解释：
- 第一行 `total 24` 是本目录条目所占磁盘块的总数，以 1K 块为单位，它统计的是占用空间而不是文件字节数之和。
- `drwxr-xr-x` 是文件类型与权限位。开头第一个字符 d 表示这是目录，若是 `-` 表示普通文件，l 表示符号链接，b 表示块设备，c 表示字符设备，p 表示管道，s 表示套接字。后面九个字符分成三组，每组三位，依次是属主、属组、其他人的读 r、写 w、执行 x 权限。`rwxr-xr-x` 表示属主可读写执行，属组可读可执行，其他人可读可执行。
- 紧跟在权限后面的 `2` 是硬链接数。普通文件的硬链接数通常是 1，目录至少为 2（自身的 `.` 和父目录中对它的引用），目录里每多一个子目录这个数字再加一。
- 第一个 `user` 是属主名，表示这个文件归哪个用户所有。
- 第二个 `user` 是属组名，表示这个文件属于哪个用户组。
- `4096` 或 `1024` 是文件大小，单位是字节，对目录来说通常是文件系统分配的固定块大小。
- `Jan 15 10:30` 是最后一次修改时间，最近六个月内的文件显示到分钟，更早的或未来的文件会把年份显示出来。
- 最后一项 `dir` 或 `example.txt` 是文件名符号链接用长格式列出时还会显示成 `link -> target` 的形式。

**显示隐藏文件，并区分 -a 与 -A**

以点开头的文件默认不显示，-a 会把它们连同 `.` 和 `..` 一起列出，-A 则列出隐藏文件但省掉这两个特殊目录。

```bash
ls -a
ls -A
```

输出：

```
.  ..  .bashrc  .config  dir  example.txt

.bashrc  .config  dir  example.txt
```

第一组是 -a 的结果，能看到 `.` 和 `..`；第二组是 -A 的结果，这两个特殊目录消失了。

**用易读单位显示文件大小**

-h 把字节数换算成带 K、M、G 单位的数字，和 -l 搭配使用。

```bash
ls -lh
```

输出：

```
total 36K
drwxr-xr-x 2 user user 4.0K Jan 15 10:30 dir
-rw-r--r-- 1 user user 1.0K Jan 15 10:30 example.txt
-rw-r--r-- 1 user user  20K Jan 14 09:12 report.log
-rwxr-xr-x 1 user user  312 Jan 10 08:05 script.sh
```

原本 4096 字节变成 4.0K，20480 字节变成 20K，script.sh 的 312 字节不足 1K 所以保持原样。

**按修改时间排序**

-t 把最近改过的文件排在最前面，便于找到刚更新的文件。

```bash
ls -lt
```

输出：

```
total 36
drwxr-xr-x 2 user user  4096 Jan 15 10:30 dir
-rw-r--r-- 1 user user  1024 Jan 15 10:30 example.txt
-rw-r--r-- 1 user user 20480 Jan 14 09:12 report.log
-rwxr-xr-x 1 user user   312 Jan 10 08:05 script.sh
```

**按文件大小排序**

-S 把占用空间最大的文件排在最前面，配合 -h 更易读。

```bash
ls -lSh
```

输出：

```
total 36K
-rw-r--r-- 1 user user  20K Jan 14 09:12 report.log
drwxr-xr-x 2 user user 4.0K Jan 15 10:30 dir
-rw-r--r-- 1 user user 1.0K Jan 15 10:30 example.txt
-rwxr-xr-x 1 user user  312 Jan 10 08:05 script.sh
```

**反转排序顺序找出最旧的文件**

-r 把 -t 的结果倒过来，最旧的排在最前，适合在日志目录里定位最早的备份。

```bash
ls -ltr
```

输出：

```
total 36
-rwxr-xr-x 1 user user   312 Jan 10 08:05 script.sh
-rw-r--r-- 1 user user 20480 Jan 14 09:12 report.log
drwxr-xr-x 2 user user  4096 Jan 15 10:30 dir
-rw-r--r-- 1 user user  1024 Jan 15 10:30 example.txt
```

**只列出目录本身的信息**

-d 把目录当成普通条目看待，常与 -l 一起查看目录自身的权限和时间，而不是钻进去列出内容。

```bash
ls -ld dir docs
```

输出：

```
drwxr-xr-x 2 user user 4096 Jan 15 10:30 dir
drwxr-xr-x 3 user user 4096 Jan 14 09:12 docs
```

如果去掉 -d，列出的将是这两个目录里面的文件而不是这两个目录本身。

**递归列出所有层级的内容**

-R 会进入每个子目录继续列，输出中每块的标题以冒号结尾。

```bash
ls -R
```

输出：

```
.:
dir  docs  example.txt  report.log  script.sh  src

./dir:
a.txt  sub

./dir/sub:
b.txt

./docs:
guide.md

./src:
main.c
```

可以看到目录树被逐层展开，`./dir/sub` 这样的标题表示当前处于哪一层。

**查看 inode 号码**

-i 在每个条目前加上 inode 编号，同一文件系统内这个编号唯一。

```bash
ls -i
```

输出：

```
131073 dir   131074 example.txt   131075 report.log   131076 script.sh   131077 src
```

两个文件名如果 inode 相同，说明它们是同一个文件的硬链接。

**用标记字符识别文件类型**

-F 在名字后面追加符号，一眼就能分出目录、可执行文件和链接。

```bash
ls -F
```

输出：

```
dir/  docs/  example.txt  report.log  script.sh*  src/
```

dir、docs、src 后面带斜杠表示目录，script.sh 后面带星号表示有可执行权限。

**每行只列一个条目**

-1 取消按列铺排，结果适合用管道交给 while 或 xargs 逐行处理。

```bash
ls -1
```

输出：

```
dir
docs
example.txt
report.log
script.sh
src
```

**显示数字形式的属主和属组**

-n 用 UID 和 GID 取代名字，避免名字解析失败时显示成未知用户。

```bash
ls -n
```

输出：

```
total 36
drwxr-xr-x 2 1000 1000 4096 Jan 15 10:30 dir
-rw-r--r-- 1 1000 1000 1024 Jan 15 10:30 example.txt
```

这里 1000 既是 UID 也是 GID，对应前面例子里的 user。

**改变时间的显示格式**

--time-style=long-iso 让时间变成完整的年-月-日 时:分形式，跨年度对比更直观。

```bash
ls -l --time-style=long-iso
```

输出：

```
total 36
drwxr-xr-x 2 user user  4096 2026-01-15 10:30 dir
-rw-r--r-- 1 user user  1024 2026-01-15 10:30 example.txt
-rw-r--r-- 1 user user 20480 2026-01-14 09:12 report.log
```

**显示完整到秒的时间**

--full-time 把时间精确到秒并带上时区，需要分辨同分钟内先后时很有用。

```bash
ls -l --full-time example.txt
```

输出：

```
-rw-r--r-- 1 user user 1024 2026-01-15 10:30:00.000000000 +0800 example.txt
```

末尾的 +0800 表示东八区时区。

**列名字面以减号开头的文件**

-- 结束选项解析，后面的内容都被当作文件名处理。

```bash
ls -- - strangename
```

输出：

```
-  strangename
```

如果没有 --，开头那个单独的减号会被 ls 误认为是选项。''',
  ),
  LinuxCommand(
    name: 'mkdir',
    category: CategoryId.file,
    function: '创建一个或多个指定名称的目录',
    basicUsage: '''```bash
mkdir [选项] 目录名...
```

mkdir 做的事情是在文件系统的某个位置新建一个目录。最简单的方式是给它一个名字，比如 mkdir photos，它就在当前目录下建出一个名为 photos 的空目录，成功后不打印任何内容，安静地返回。它也可以一次接收多个名字，mkdir photos music videos 会把三个目录一起建出来，省去你重复敲三次命令的麻烦。给出的名字里如果带有路径，目录就会建到那个路径下；但前提是路径上的各级父目录都已经存在，否则 mkdir 不会替你补齐中间层级，而是直接报出没有那个文件或目录的错误。

日常操作中更常用的是 -p 这个选项，它把"创建目录"变成了"确保这条路走得通"。加上 -p 后，mkdir 会沿着给定的路径把缺失的父目录一级一级建出来，例如 mkdir -p project/src/lib 会依次建出 project、project/src 和 project/src/lib，哪怕中间任何一层原本不存在也没关系。更贴心的是，如果路径上的某个目录早就存在，-p 不会把它当成错误，而是跳过继续往下走，因此同一条 mkdir -p 命令重复执行多少次结果都一样，这一点让它在脚本里格外好用，你可以放心地用它来初始化目录结构而不必先判断目录是否存在。

权限方面，新目录默认的权限由系统的 umask 决定，通常是七五五或七七〇这类值。想精确控制权限，可以用 -m 直接指定，比如 mkdir -m 700 secret 建出的目录只有属主本人能读写进入，适合放私密资料。-m 接受八进制数字，也接受类似 u=rwx,g=rx,o= 这样的符号写法，后者读起来更直观。需要注意的是，用了 -p 时 -m 只作用于最后一级目录，中间自动补出来的那些父目录仍然按默认权限创建，想让整条路径都统一权限，得在建立后再用 chmod 单独调整。此外 -Z 可以在启用安全增强的系统上为新目录设置安全上下文标签，让目录一创建出来就带上正确的访问属性。

如果想知道命令到底做了什么，可以加上 -v，它会为每一个真正新建出来的目录打印一行提示，把过程变成看得见的反馈。这在递归创建时尤其清楚，你能看到路径上的每一层依次被建立。不带 -v 时 mkdir 只在出错时说话，成功即沉默，这符合 Unix 工具"没有消息就是好消息"的惯例。最后要留意目录名以减号开头的情况，这时候它可能被误读成选项，用 -- 结束选项解析就能把它当作普通名字处理。''',
    options: '''- `-p`、`--parents`：沿着给定路径递归创建所有缺失的父目录，即使最后一级的某个目录已经存在也不报错。正因为这个"存在即跳过"的特性，同一条命令可以安全地重复执行，非常适合用在脚本里初始化目录结构。

- `-m 模式`、`--mode=模式`：把最后创建出来的目录权限设置成指定的模式，可以用 700 这样的八进制数字，也可以用 u=rwx,g=rx,o= 这样的符号写法。它不是在默认权限上做加减，而是直接指定结果，因此不受 umask 影响；配合 -p 时只作用于最末一级目录。

- `-v`、`--verbose`：每成功创建一个目录就打印一行提示信息，把创建过程显示出来。递归创建时能清楚看到路径上每层目录依次被建立，便于确认命令执行到了哪一步。

- `-Z 上下文`、`--context=上下文`：在启用安全增强机制的系统上，为新目录设置指定的安全上下文标签，使目录创建后即带有正确的安全属性；若只给出星号则由系统按默认规则自动选择。

- `--`：表示选项到此结束，其后的参数即使以减号开头也一律当作目录名处理，用来创建名字比较特殊的目录。

- `--help`：显示命令的帮助信息后退出，其中列出所有选项的简要说明。

- `--version`：显示命令的版本号后退出，用来确认当前使用的工具版本。''',
    examples: '''**创建单个目录**

给 mkdir 一个名字，它就在当前位置建出对应的空目录，成功时没有任何输出。这里用 ls 验证一下目录确实出现了。

```bash
mkdir photos
ls -ld photos
```

输出：

```
drwxr-xr-x 2 user user 4096 Nov 22 10:00 photos
```

开头的 d 表示这是目录，后面的字段依次是权限、硬链接数、属主、属组、大小和创建时间。

**一次创建多个目录**

把多个名字排在一行，mkdir 会一次性把它们全部建出来。

```bash
mkdir music videos downloads
ls -d music videos downloads
```

输出：

```
music videos downloads
```

三个名字都能被列出，说明三个目录都建好了。

**递归创建多层目录**

用 -p 可以把一整条不存在的路径补齐，不必先手动创建各级父目录。

```bash
mkdir -p project/src/lib
find project -type d | sort
```

输出：

```
project
project/src
project/src/lib
```

find 列出了 project 下的所有目录，可以看到中间两级和最终一级都被自动创建了出来。

**目标已存在时安静跳过**

不带 -p 时创建已存在的目录会报错，而 -p 遇到已存在的目录会安静跳过，因此重复执行不会失败。

```bash
mkdir -p project/src/lib
echo "退出码=\$?"
```

输出：

```
退出码=0
```

第二次执行同一条命令依然成功返回，这正是 -p 适合放进脚本的原因。

**显示创建过程**

加上 -v 后，每建出一个目录都会打印一行提示，让操作结果一目了然。

```bash
mkdir -v report cache
```

输出：

```
mkdir: created directory \u0027report\u0027
mkdir: created directory \u0027cache\u0027
```

每一行对应一个被创建出来的目录，目录名用单引号括起。

**递归创建时显示每一层**

把 -p 和 -v 合起来用，路径上每一级目录被创建时都会各打印一行。

```bash
mkdir -pv logs/2026/11
```

输出：

```
mkdir: created directory \u0027logs\u0027
mkdir: created directory \u0027logs/2026\u0027
mkdir: created directory \u0027logs/2026/11\u0027
```

三行提示的顺序反映了创建的先后，先父目录再子目录，一级一级往下走。

**创建时指定权限**

用 -m 加八进制数字，可以让新目录一创建出来就具备指定权限，而不受默认 umask 的左右。

```bash
mkdir -m 700 secret
stat -c \u0027%a %A %n\u0027 secret
```

输出：

```
700 drwx------ secret
```

%a 给出八进制权限 700，%A 给出对应的符号形式 drwx------，表示只有属主拥有读、写和进入的权限。

**用符号方式指定权限**

-m 也接受符号写法，用 u、g、o 分别代表属主、属组和其他人，读起来比数字更直观。

```bash
mkdir -m u=rwx,g=rx,o= team
stat -c \u0027%a %A %n\u0027 team
```

输出：

```
750 drwxr-x--- team
```

属主拥有全部权限，属组可以读和进入，其他人没有任何权限，最终换算成八进制就是 750。

**确认 -m 不受 umask 影响**

先设置一个严格的 umask，再用 -m 指定较宽的权限，可以看到最终权限以 -m 给出的为准。

```bash
umask 077
mkdir -m 755 shared
stat -c \u0027%a %n\u0027 shared
```

输出：

```
755 shared
```

尽管 umask 把新文件的权限收得很紧，-m 指定的 755 仍然原样生效，说明两者的作用顺序是 umask 在前、-m 在后覆盖。

**目录已存在时的报错**

不带 -p 时，如果同名目录已经存在，mkdir 会明确报错并返回失败状态。

```bash
mkdir project
```

输出：

```
mkdir: cannot create directory \u0027project\u0027: File exists
```

错误分为两部分，前半句说明是哪个路径创建失败，后半句 File exists 给出原因，此时命令的退出码为非零值。

**设置安全上下文标签**

在启用了安全增强机制的系统中，-Z 可以为新目录直接打上指定的安全上下文，下面结合 -v 查看结果。

```bash
mkdir -Z user_u:object_r:tmp_t:s0 -v sandbox
ls -Zd sandbox
```

输出：

```
mkdir: created directory \u0027sandbox\u0027
user_u:object_r:tmp_t:s0 sandbox
```

ls -Z 显示出的标签与 -Z 参数给出的值一致，说明目录创建时就已经带上了正确的安全属性；未启用该机制的系统会忽略或提示这一选项。''',
  ),
  LinuxCommand(
    name: 'mktemp',
    category: CategoryId.file,
    function: '安全地创建临时文件或临时目录并把路径打印出来',
    basicUsage: '''```bash
mktemp [选项] [模板]
```

mktemp 专门用来解决"我需要一个临时落脚处"的问题。给它一个模板，它会把模板里最后一段路径中连续的大写 X 替换成随机字符，从而生成一个独一无二的名字，把这个文件或目录真正创建出来，然后把完整的路径打印到标准输出。举个例子，模板 note.XXXXXX 可能生成 note.a7Bk2Q，每次运行得到的名字都不一样。打印出来的路径可以存进变量，供后续命令接着使用，这样脚本就不必担心名字和别人撞车。

模板里 X 的个数决定了随机性的强弱，至少要有三个连续的 X 才行，通常给出六个，因为每多一个 X 就多一层随机组合，别人就越难猜中。如果调用时不给模板，mktemp 会采用内置的默认模板 tmp.XXXXXXXXXX，并在系统临时目录里创建。模板可以带路径，也可以只给一个文件名；想控制创建位置，可以用 -p 指定一个目录，或者用 --tmpdir 达到类似效果，此时模板里的路径部分会被忽略，只保留最后一段作为名字的基础。

安全性是 mktemp 存在的核心价值。它创建文件时使用独占的方式，如果目标名字已经被别人抢先占用，它会重新换一个随机组合再试，而不是覆盖已有文件，因此不会出现两个进程拿到同一个名字、互相踩踏的尴尬。这种"名字不可预测且创建过程原子化"的保证，让它在脚本和多用户环境里远比自己拼一个带进程号的文件名可靠。

有几个选项会改变默认行为。-d 让 mktemp 创建目录而不是普通文件，新目录的权限通常是七〇〇，只有属主本人能进入。-q 让它在出错时保持沉默，适合你打算自己处理失败情况的场合。--suffix 可以给生成的名字追加一个后缀，比如让临时文件带上 .txt 扩展名。而 -u 则要格外当心，它只把名字打印出来却不真正创建文件，这样就丢掉了独占创建这层保护：从打印出名字到你实际去使用之间有一个时间差，别的进程完全可能趁这个空档把同名文件建出来，引发竞争问题，所以除非你非常清楚自己在做什么，否则不要用它。''',
    options: '''- `-d`、`--directory`：创建临时目录而不是普通文件。新目录的权限通常是 700，只有属主本人可以读写和进入，适合放一组相关的临时文件。

- `-u`、`--dry-run`：只按模板生成一个名字打印出来，并不真正创建文件或目录。由于丢掉了独占创建的保护，名字在生成之后可能被其他进程抢先占用，存在竞争风险，一般不推荐使用。

- `-q`、`--quiet`：安静模式，发生错误时不向标准错误输出诊断信息，只通过退出码反映成败，适合由脚本自行判断和处理失败。

- `-t`：把模板当作单独的一段名字处理，并一律放到系统临时目录里创建。这个写法来自早期习惯，现在更推荐用 --tmpdir 来完成同样的事情。

- `--suffix=后缀`：在生成名字的末尾追加指定的后缀，例如 .txt 或 .log，让临时文件的用途一眼可辨。后缀里不能包含斜杠，否则会被拒绝。

- `-p 目录`、`--tmpdir[=目录]`：在指定的目录下创建临时文件或目录。给定目录时模板里的路径部分会被忽略，只取最后一段作为命名基础；省略目录则使用系统默认的临时目录。

- `--help`：显示命令的帮助信息后退出，其中列出所有选项的简要说明。

- `--version`：显示命令的版本号后退出，用来确认当前使用的工具版本。''',
    examples: '''**用默认模板创建临时文件**

不带任何参数时，mktemp 使用内置模板在系统临时目录里创建一个文件，并把完整路径打印出来。下面各例中的随机名称每次运行都会不同，这里只展示一次典型的输出。

```bash
mktemp
```

输出：

```
/tmp/tmp.aB3xYzK9pQ
```

路径落在系统临时目录下，文件名以 tmp. 开头，后面是随机生成的字符。

**用自定义模板在当前目录创建**

给出一个带六个 X 的模板，mktemp 就在当前目录生成对应文件，方便本地脚本就近使用。

```bash
mktemp myapp.XXXXXX
```

输出：

```
myapp.7Kp2Qx
```

myapp. 是模板里固定的前缀，后面六个字符由随机值替换而来。

**创建临时目录**

加上 -d 后生成的是目录而不是文件，可以用 ls 查看它的权限。

```bash
tmpdir=\$(mktemp -d tmpdir.XXXXXX)
echo "\$tmpdir"
ls -ld "\$tmpdir"
```

输出：

```
tmpdir.xR4mVn
drwx------ 2 user user 4096 Nov 22 10:00 tmpdir.xR4mVn
```

权限 drwx------ 换算成数字是 700，表示只有属主能进入和读写，其他人无法访问。

**随机部分的长度可以调整**

X 写得越多，随机组合的空间越大，名字越不容易被猜到。

```bash
mktemp short.XXX
mktemp long.XXXXXXXXXX
```

输出：

```
short.9k2
long.dE4pLm7Qb2Ys
```

第一行只有三个 X，是允许的最小长度；第二行有十个 X，随机性显著增强。

**只生成名字而不创建**

-u 会把名字打印出来却不落地创建文件，下面用 ls 验证这一点。

```bash
name=\$(mktemp -u myfile.XXXXXX)
echo "\$name"
ls "\$name"
```

输出：

```
myfile.qW8eRt
ls: cannot access \u0027myfile.qW8eRt\u0027: No such file or directory
```

名字被打印了出来，但文件并不存在。要特别注意，从拿到这个名字到真正使用它之间存在时间差，别的进程可能趁机占用同名文件，因此除非有特殊把握，否则不要依赖 -u 的结果来写文件。

**安静模式抑制错误**

模板里 X 少于三个时 mktemp 会报错，加 -q 后错误被隐藏，只通过退出码体现。

```bash
mktemp abc
echo "退出码=\$?"
mktemp -q abc
echo "退出码=\$?"
```

输出：

```
mktemp: too few X\u0027s in template \u0027abc\u0027
退出码=1
退出码=1
```

第一次运行给出了明确错误，说明模板 abc 里没有足够的 X；第二次加了 -q 后错误消失，但退出码仍为 1，表明操作同样失败了。

**在指定目录里创建**

用 -p 可以把临时文件建到指定位置，这里放到 /var/tmp 下。

```bash
mktemp -p /var/tmp job.XXXXXX
```

输出：

```
/var/tmp/job.3FgHjK
```

打印出的路径以 /var/tmp 开头，说明文件确实创建在指定的目录里。

**用 --tmpdir 指定目录**

--tmpdir 的作用与 -p 类似，也能把临时文件放到指定目录，写全名时语义更清楚。

```bash
mktemp --tmpdir=/var/tmp report.XXXXXX
```

输出：

```
/var/tmp/report.8NvM2L
```

文件同样创建在 /var/tmp 下，模板里的 report. 前缀被保留，X 被替换成随机字符。

**给临时文件加后缀**

--suffix 可以在随机名字后面追加扩展名，让文件的用途更直观。

```bash
mktemp --suffix=.txt notes.XXXXXX
```

输出：

```
notes.a1B2c3.txt
```

随机部分之后多出了 .txt 后缀，这类文件可以直接交给按扩展名识别格式的程序处理。

**在系统临时目录里创建带前缀的名字**

用 -t 时模板被当成单段名字并放到系统临时目录，适合需要一个好记前缀的场景。

```bash
mktemp -t backup.XXXXXXXXXX
```

输出：

```
/tmp/backup.aB3xYzK9pQ
```

名字由 backup. 前缀加十个随机字符组成，并落在系统临时目录下。这个写法属于早期习惯，新脚本更推荐用 --tmpdir 来达到相同效果。

**在脚本中保存路径并使用**

实际使用时通常把生成的路径存进变量，再用它写入内容，最后回收临时文件。

```bash
tmp=\$(mktemp)
echo "临时数据" > "\$tmp"
cat "\$tmp"
rm -f "\$tmp"
```

输出：

```
临时数据
```

mktemp 先给出唯一的路径，脚本借它安全落盘并读取，最后把文件删掉，整个过程不会与其他进程冲突。''',
  ),
  LinuxCommand(
    name: 'mv',
    category: CategoryId.file,
    function: '把文件或目录移动到指定的位置或重新命名',
    basicUsage: '''```bash
mv [选项] 源文件 目标文件
mv [选项] 源文件... 目标目录
```

mv 把一个文件或目录换个地方，也可以只是换个名字。当源和目标在同一目录下时，它做的就是改名，例如 mv old.txt new.txt 之后原来的文件叫 new.txt，内容一点没变。当目标是一个已经存在的目录时，mv 会把源文件原封不动地搬进这个目录，并保持原来的文件名，例如 mv report.txt docs/ 结束后 report.txt 就躺在 docs 目录里。如果一次给出多个源文件，那么最后一个参数必须是目录，前面的文件都会被移进去。

移动目录同样简单，不需要像复制那样加递归选项，mv 会把目录连同里面的全部内容一起搬走。要留意目标目录是否已经存在：如果目标名字还不存在，源目录会被直接改名为这个新名字；如果目标名字已经是一个目录，源目录就会被放进去成为它的子目录，结果和直觉可能不一样。需要严格按改名处理、拒绝把源塞进目标目录时，可以借助 -T 明确告诉 mv 把目标当普通目标看待。

同名覆盖是另一个需要留心的地方。默认情况下，目标已经存在时 mv 会直接把旧文件替换掉，不给任何提示。加上 -i 后它会先询问，由你回答 y 或 n 来决定是否覆盖；-n 则一律不覆盖，遇到同名项就跳过；-f 用于强制覆盖那些因为权限写不进去的目标，先删除再重建。和 cp 一样，-u 只在源比目标更新时才动手，-v 会把每一步移动动作打印出来便于核对，-t 允许把目标目录写在前面，--backup 能在覆盖前把旧文件留存一份。

还有一个隐藏在背后的细节：在同一个文件系统内移动，mv 只是改一下目录里的记录，速度极快，文件的 inode 不变；一旦跨越了不同的文件系统，它就退化成先复制再删除原文件，inode 会变，耗时也和文件大小有关。无论哪种情况，移动成功后原来的位置就不再有这个文件了，这和复制后原文件仍在是不同的。''',
    options: '''- `-i`：覆盖已有目标前先交互询问，回答 y 才覆盖，回答 n 则跳过，用来避免误删目标文件。
- `-f`：当目标因为权限等原因无法覆盖时，先把它删除再重建，达到强制移动的效果。
- `-n`：不覆盖任何已经存在的目标，遇到同名项直接跳过，即便不加提示也不会改动目标。
- `-v`：显示每一步移动的详细过程，把源被重命名成了什么目标都打印出来。
- `-u`：仅当源文件比目标更新、或目标不存在时才移动，用来做有选择性的更新。
- `-t 目录`：把目标目录写在选项里提前指定，后面列出的所有源都被移动进去。
- `-b`：类似 --backup，覆盖前给旧目标留一个备份，默认在文件名后加波浪号后缀。
- `--backup[=方式]`：覆盖前备份已有目标，numbered 方式会用 ~1~、~2~ 这样的编号区分多份备份。
- `-S 后缀`：配合备份选项使用，指定备份文件结尾的后缀，取代默认的波浪号。
- `-T`：把目标名严格当作普通文件看待，即使它是目录也不把源移进去，用于明确要求改名。
- `--`：表示选项结束，其后的参数即使以减号开头也按文件名处理。''',
    examples: '''下面这些示例假设当前目录里有 a.txt、b.txt、c.txt、new.txt 等文件，以及一个 docs 目录和一个 srcdir 目录。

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
mv: overwrite \u0027docs/new.txt\u0027? y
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
renamed \u0027a.txt\u0027 -> \u0027backup/a.txt\u0027
renamed \u0027b.txt\u0027 -> \u0027backup/b.txt\u0027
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
renamed \u0027a.txt\u0027 -> \u0027backup/a.txt\u0027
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
stat -c \u0027%i %n\u0027 bigfile.iso
mv -v bigfile.iso /mnt/data/
stat -c \u0027%i %n\u0027 /mnt/data/bigfile.iso
```

输出：

```
524291 bigfile.iso
renamed \u0027bigfile.iso\u0027 -> \u0027/mnt/data/bigfile.iso\u0027
618112 /mnt/data/bigfile.iso
```

移动前后的 inode 从 524291 变成 618112，说明文件是跨文件系统复制过去的，原位置的文件已被删除；如果是在同一文件系统内移动，这个编号会保持不变。''',
  ),
  LinuxCommand(
    name: 'pwd',
    category: CategoryId.file,
    function: '显示当前工作目录的绝对路径',
    basicUsage: '''```bash
pwd [-L|-P]
```

pwd 用来告诉你"现在在哪"。每当你在终端里切换了一阵子目录，想确认自己当前站在文件系统的哪个位置，输入 pwd 回车，它就会从根目录开始一路拼出完整的绝对路径，比如 /home/user/project。这个路径总是以最外层的斜杠开头，中间用斜杠把每一级目录名连起来，因此无论你之前是用相对路径还是绝对路径走到这里的，看到的都是同一个从根出发的完整位置。

不带任何选项时，pwd 显示的是逻辑工作目录。所谓逻辑，指的是它保留你进入目录时所经过的符号链接，而不是把这些链接换成它们真正指向的地方。大多数时候逻辑路径和物理路径看不出区别，因为路径里根本没有符号链接。只有当你 cd 进入一个符号链接目录时，差异才会显现：逻辑路径会显示这个链接本身所在的路径，物理路径则会顺着链接解析到它实际指向的真实目录。

-L 和 -P 这两个选项就是专门用来在这两种口径间切换的。-L 明确要求显示逻辑路径，这也是不写选项时的默认行为；-P 要求显示物理路径，它会把路径中遇到的所有符号链接都解析开，给出不带任何链接的干净真实路径。举例说，如果 /home/user/link 是一个指向 /home/user/project 的符号链接，你 cd 进入 link 之后，pwd 和 pwd -L 都会显示 /home/user/link，而 pwd -P 会显示 /home/user/project。要不要用 -P，取决于你关心的是"我是从哪条路进来的"还是"这里实际是哪里"。

在 shell 脚本里，pwd 常常被命令替换 \$(...) 包起来，用来取得当前目录并赋值给变量，例如 current=\$(pwd)，之后脚本就能基于这个绝对位置去拼接其他文件路径。因为它给的是绝对路径而非相对路径，所以即使脚本中途切换了目录，事先存下的这个位置依然能准确指回原来的地方。另外要留意环境变量 PWD 通常也保存着当前目录，不过它记录的是逻辑路径，和默认行为一致，在涉及符号链接的场合不一定等于物理路径。

还有一个细节值得注意：pwd 输出的路径里不会出现多余的重复斜杠，也不会保留表示当前目录的点或表示上一级的两个点，它给出的总是一条规整的、可以直接拿去定位的绝对路径。正因如此，把它的结果拼到别的路径前面通常都很安全，不必担心出现连着的斜杠或往上跳转的成分把路径含义弄模糊。''',
    options: '''- `-L`：显示逻辑工作目录，也就是保留路径中的符号链接，按你进入时经过的路线原样输出。这是不指定选项时的默认行为，显式写出来主要用于在脚本里强调意图，避免依赖默认值。

- `-P`：显示物理工作目录，它会把路径里所有的符号链接都解析成实际指向的目录，给出一个不含链接的真实绝对路径。当当前路径中没有符号链接时，它和 -L 的结果完全一致。

- `--help`：显示命令的帮助信息后退出，列出可用选项和说明，方便快速查阅用法。

- `--version`：显示 pwd 的版本号后退出，用来确认当前使用的是哪个版本的工具。''',
    examples: '''**显示当前所在目录**

最直接的用法，不加任何参数，pwd 输出当前目录的完整绝对路径。

```bash
pwd
```

输出：

```
/home/user/project
```

**进入子目录后确认位置**

切换到一个目录后再执行 pwd，可以看到新的绝对路径，中间层级完整呈现。

```bash
cd /etc
pwd
```

输出：

```
/etc
```

**通过符号链接进入后的逻辑路径**

假设 /home/user/link 是指向 /home/user/project 的符号链接，cd 进去后默认的 pwd 显示链接本身的路径，也就是逻辑路径。

```bash
cd /home/user/link
pwd
```

输出：

```
/home/user/link
```

**查看符号链接背后的物理路径**

同样站在刚才那个符号链接目录里，加上 -P 就会解析链接，给出实际指向的真实目录。

```bash
cd /home/user/link
pwd -P
```

输出：

```
/home/user/project
```

**用选项显式指定逻辑路径**

用 -L 明确要求显示逻辑路径，结果和不加选项时相同，保留你进入时经过的符号链接。

```bash
cd /home/user/link
pwd -L
```

输出：

```
/home/user/link
```

**回到家目录后查看**

切换到当前用户的家目录再查看，路径会展开成家目录的绝对位置。

```bash
cd ~
pwd
```

输出：

```
/home/user
```

**在根目录下查看**

根目录已经是路径的最顶层，pwd 输出的就是一个单独的斜杠。

```bash
cd /
pwd
```

输出：

```
/
```

**逐级返回后的路径**

连续用 cd .. 返回上一级，pwd 显示回退之后所处的新位置。

```bash
cd /usr/local/bin
cd ..
pwd
```

输出：

```
/usr/local
```

**在脚本中保存当前目录**

用命令替换把 pwd 的结果存进变量，脚本后续就能基于这个绝对路径拼接其他文件位置。

```bash
current=\$(pwd)
echo "当前目录是 \$current"
cat "\$current/config.ini"
```

输出：

```
当前目录是 /home/user/project
```
（随后会读取并显示 /home/user/project/config.ini 的内容。）

**查看环境变量记录的逻辑路径**

环境变量 PWD 也保存着当前目录，它记录的是逻辑路径，在符号链接场景下与默认的 pwd 一致。

```bash
cd /home/user/link
echo "\$PWD"
```

输出：

```
/home/user/link
```

**以物理方式进入目录后再查看**

用 cd -P 进入符号链接目录，shell 会直接切到解析后的真实目录，此时 pwd 看到的就是物理路径。

```bash
cd -P /home/user/link
pwd
```

输出：

```
/home/user/project
```''',
  ),
  LinuxCommand(
    name: 'readlink',
    category: CategoryId.file,
    function: '读取符号链接所指向的目标路径',
    basicUsage: '''```bash
readlink [选项] 文件...
```

readlink 的工作是把符号链接里保存的那段路径字符串原样打印出来。默认情况下它只做这一件事：给它一个符号链接，屏幕上就出现这个链接指向哪里。比如某个链接记录了 report.txt，readlink 就输出 report.txt，不多也不少。这里有个关键细节，它只是读取链接自身保存的文字，并不会去检查那个目标到底存不存在，也不会把相对路径补全成绝对路径，看到什么就输出什么。如果传给它的不是一个符号链接，而是一个普通文件或者目录，它不会产生任何输出，并以非零状态退出，你可以据此在脚本里判断一个路径是不是符号链接。

当参数不止一个时，readlink 会按给定的顺序逐个处理，每个结果单独占一行。需要注意的是，默认的读取模式并不保证输出末尾一定带换行这一行为在所有版本里都一致，而且它不会自动帮你过滤读取失败的项目，所以批量处理时要留意退出状态。

加上 -f、-e 或 -m 之后，readlink 会切换到规范化模式，做的工作就完全不同了。这时它不再满足于打印链接里那一段字符串，而是把路径里出现的符号链接逐层展开，把当前目录点和上级目录点这样的成分消掉，把重复的斜杠合并，最后给出一个绝对路径。这三种模式的区别在于对路径成分是否存在的要求：-f 要求除最后一段之外的所有成分都存在，最后一段允许不存在；-e 要求所有成分都存在，任何一个缺失就失败；-m 则完全不要求存在，遇到不存在的成分就当作目录继续推算。

还有一些细节影响实际使用。默认输出以换行结束，用 -n 可以去掉这个结尾换行，让结果后面接上别的文字时不另起一行。用 -z 则把结尾改成空字符，这样即使目标路径里含有空格或换行，也能安全地交给 xargs -0 这类工具继续处理。出错信息默认大多被抑制，加上 -v 才会显示，而 -q 和 -s 则明确要求保持安静，只靠退出状态反映成败。''',
    options: '''- `-f`：启用规范化模式，递归展开路径中每一段的符号链接，消除当前目录点和上级目录点，合并重复斜杠，输出绝对路径。要求除最后一段以外的所有路径成分都存在，最后一段可以不存在。

- `-e`：启用规范化模式，要求路径中的所有成分都必须真实存在。任何一段缺失或不可访问就没有任何输出并以非零状态退出；如果路径以斜杠结尾，还要求最终解析结果是一个目录。

- `-m`：启用规范化模式，但对路径成分是否存在没有任何要求，遇到不存在的部分就当作目录继续推算。适合用来算出某个尚未创建的路径最终会落在哪里。

- `-n`：输出结果后面不打印结尾的换行符。它只在只指定一个文件时生效，如果给了多个文件会给出警告，因为多个结果之间仍然需要分隔。

- `-v`：报告错误信息。默认情况下多数错误消息被抑制，加上它之后读取失败的原因会显示在标准错误上，便于排查。

- `-q`：抑制多数错误信息，效果等同于 -s。读取失败时保持安静，只用非零退出状态告诉你发生了问题。

- `-s`：与 -q 同义，抑制多数错误信息，让命令在失败时不输出诊断文字。

- `-z`：用空字符而不是换行符结束每一条输出。这样即便目标路径中含有空格或换行，也能被 xargs -0 等工具正确切分，不会被错误地拆成多个字段。

- `--help`：显示命令的帮助信息后退出，其中列出所有可用选项的简要说明。

- `--version`：显示命令的版本号后退出，用来确认当前使用的工具版本。''',
    examples: '''**读取符号链接的目标**

最基本的用法，直接打印链接里记录的路径字符串。

```bash
ln -s report.txt report_link.txt
readlink report_link.txt
```

输出：

```
report.txt
```

这里输出的是链接保存的原始字符串 report.txt，是一个相对路径，readlink 并没有把它补全成绝对路径。

**对普通文件不会产生输出**

如果参数不是符号链接，readlink 不打印任何内容，并返回非零退出状态。

```bash
readlink report.txt
echo \$?
```

输出：

```
1
```

第一行没有任何输出，因为 report.txt 是普通文件；第二行的 1 是退出状态，非零表示这次读取没有成功。

**一次读取多个符号链接**

给出多个参数时，每个链接的目标各占一行，顺序与输入一致。

```bash
ln -s data.csv data_link
ln -s notes.txt notes_link
readlink data_link notes_link
```

输出：

```
data.csv
notes.txt
```

两行分别对应 data_link 和 notes_link，输出的先后顺序和命令行上给出的顺序相同。

**用 -f 解析出最终的绝对路径**

-f 会顺着符号链接一路展开，得到去掉所有点和上级目录点之后的绝对路径。

```bash
mkdir -p /home/user/project
ln -s report.txt /home/user/project/current
ln -s project/current /home/user/work
readlink -f /home/user/work
```

输出：

```
/home/user/project/report.txt
```

work 指向 project/current，而 current 又指向 report.txt，-f 把这两层链接都解开，直接给出最终文件的绝对路径。

**用 -e 要求所有成分都存在**

-e 比 -f 更严格，只要路径中任何一段不存在就失败。

```bash
readlink -e /home/user/work
ln -s nowhere broken_link
readlink -e broken_link
echo \$?
```

输出：

```
/home/user/project/report.txt
1
```

第一条对 work 的解析成功，因为整条路径上的文件都在；broken_link 指向的 nowhere 不存在，所以 -e 没有任何输出，退出状态为 1。

**用 -f 与 -e 处理断链的区别**

-f 允许最后一段不存在，而 -e 不允许，这是两者最常见的分歧点。

```bash
ln -s missing_file dangling_link
readlink -f dangling_link
readlink -e dangling_link
echo \$?
```

输出：

```
/home/user/missing_file
1
```

-f 接受最后一段 missing_file 不存在，仍给出规范化路径；-e 因为最后一段缺失而失败，没有输出，退出状态为 1。

**用 -m 推算尚不存在的路径**

-m 完全不检查路径是否存在，适合算出将来创建的文件会落在哪里。

```bash
readlink -m /home/user/newdir/subdir/file.txt
```

输出：

```
/home/user/newdir/subdir/file.txt
```

尽管 newdir 和 subdir 都还不存在，-m 仍把它们当作目录逐级推算，给出规整后的绝对路径。

**消除点成分和重复斜杠**

规范化模式会把当前目录点、上级目录点和重复斜杠都清理掉。

```bash
readlink -m /home/user/docs//../report.txt
```

输出：

```
/home/user/report.txt
```

重复的斜杠被合并，docs 与其后的上级目录点相互抵消，最终结果简洁地指向 /home/user/report.txt。

**用 -n 去掉结尾换行**

-n 让结果后面紧跟的文字留在同一行，方便拼接提示语。

```bash
readlink -n report_link.txt
echo " <-结尾"
```

输出：

```
report.txt <-结尾
```

因为 -n 去掉了换行，echo 输出的内容直接接在 report.txt 后面，而不是另起一行。

**默认读取与递归解析的差别**

不带选项时只解开一层链接，-f 则一路解析到最终目标。

```bash
ln -s report_link.txt second_link
readlink second_link
readlink -f second_link
```

输出：

```
report_link.txt
/home/user/report.txt
```

默认读取只返回 second_link 里保存的 report_link.txt，而 -f 继续往下解析，得到最终文件的绝对路径。

**相对路径链接的两种表现**

同一个相对链接，默认输出保留原始写法，-f 给出解析后的绝对路径。

```bash
cd /tmp
ln -s ../home/user/report.txt tmp_link
readlink tmp_link
readlink -f tmp_link
```

输出：

```
../home/user/report.txt
/home/user/report.txt
```

第一行是链接里原样保存的相对路径，第二行是把它相对于链接所在目录解析后得到的绝对路径。

**用 -v 显示错误信息**

读取一个不存在的链接时，-v 会把失败原因打印出来。

```bash
readlink -v no_such_link
echo \$?
```

输出：

```
readlink: failed to readlink \u0027no_such_link\u0027: No such file or directory
1
```

错误说明指出 readlink 操作失败及原因是文件不存在，随后的 1 表示命令没有成功。

**用 -q 抑制错误信息**

-q 让失败的命令保持安静，只通过退出状态反映结果。

```bash
readlink -q no_such_link
echo \$?
```

输出：

```
1
```

这次没有出现任何错误文字，只有退出状态 1 表明读取失败，在脚本里可以用它做静默判断。

**用 -z 安全处理含空格的目标**

-z 把每条结果以空字符结尾，配合 xargs -0 就能正确处理带空格的路径。

```bash
ln -s "my report.txt" space_link
readlink -z space_link | xargs -0 -I{} echo "目标为 {}"
```

输出：

```
目标为 my report.txt
```

目标路径 my report.txt 中含有空格，若用换行分隔可能被拆成两段，而空字符分隔让 xargs -0 把它作为一个完整参数交给后面的命令。''',
  ),
  LinuxCommand(
    name: 'realpath',
    category: CategoryId.file,
    function: '返回路径的规范化绝对路径',
    basicUsage: '''```bash
realpath [选项] 文件...
```

realpath 的工作是把你给它的路径整理成一份规整的绝对路径。所谓规整，指的是结果里不再有多余的重复斜杠，不再有表示当前目录的点和表示上级目录的点，也不再残留任何符号链接。给它一个相对路径，它会相对当前工作目录把完整路径算出来；给它一串夹杂着点、上级目录点和符号链接的路径，它会逐段展开，最后给出一个干净的绝对路径。这个结果可以直接交给别的程序使用，不必担心路径里藏着会让程序误解的成分。

默认情况下，只要除最后一段之外的所有路径成分都是已经存在的目录，realpath 就算成功，最后一段本身可以不存在。这意味着你可以拿它去查询一个还没创建的文件最终会落在什么位置，而不必先把文件建出来。路径末尾如果带着斜杠，只要不是开头那种根目录斜杠，会被自动忽略。如果一次给出多个路径，realpath 会按顺序逐行输出每个结果，方便批量处理。

对符号链接的处理有两种顺序，由 -P 和 -L 决定。默认采用 -P，也就是先把路径中遇到的符号链接解开，再去处理其后的上级目录点；-L 则反过来，先按字面处理完上级目录点，最后才解析符号链接。当路径里出现“符号链接后紧跟上级目录点”这种写法时，两种顺序会得出完全不同的结果，需要根据实际想要的是链接目标的上一级还是路径字面上看起来的上一级来选择。

还有几个开关调整存在性检查和行为边界。-e 要求所有路径成分都真实存在，任何一个缺失就失败；-m 则相反，遇到不存在的成分一律当作目录继续推算，完全不做存在性检查。-s 让 realpath 不去解析符号链接，只清理点、上级目录点和重复斜杠，和 -m 一起用时甚至可以纯粹在字符串层面运算而不碰磁盘。另外，-q 用来抑制诊断信息，-z 把每条结果以空字符结尾以便安全传给 xargs -0 这类工具。

最后是一对生成相对路径的选项。--relative-to 指定一个参照目录，让结果变成相对于这个目录的路径，非常适合生成配置文件里那种可移植的相对路径。--relative-base 指定一个基准目录，只有当文件确实位于这个基准目录之下时才输出相对路径，否则保留绝对路径。两者可以配合使用，此时位于基准目录之下的文件按相对于参照目录的形式输出，其余文件仍输出绝对路径。''',
    options: '''- `-e`：要求给定路径的所有成分都必须真实存在，任何一个缺失或不可访问就失败。路径以斜杠结尾时，还要求最终解析结果是一个目录。

- `-m`：对路径成分不作存在性要求，遇到缺失的成分就当作目录继续推算。适合在文件尚未创建时算出它规范化后的绝对路径。

- `-s`：不解析符号链接，只消除当前目录点、上级目录点和重复斜杠。和 -m 一起使用时，realpath 只处理文件名本身，完全不访问磁盘。

- `-E`：不因为指定的文件不存在就报错，这是 GNU realpath 的默认行为。为了在不同系统上保持一致，需要这种宽松行为时可以显式写出来。

- `-L`：按逻辑方式处理，路径中的符号链接会被解析，但解析发生在随后的上级目录点处理完之后。它和 -P 相对，用于决定“符号链接后跟上级目录点”时到底回退到哪一层。

- `-P`：按物理方式处理，先解析路径中的符号链接，再处理其后的上级目录点。这是默认的运作模式。

- `-q`：抑制针对指定文件名的诊断信息，失败时保持安静，只靠退出状态反映结果。

- `-z`：用空字符而不是换行符结束每条输出。这样即使路径中含有空格或换行，也能被 xargs -0 等工具正确切分，不会被拆成多个字段。

- `--relative-to=目录`：把解析后的文件名输出成相对于指定目录的形式。它遵循 -m 和 -e 对文件存在性的要求。

- `--relative-base=目录`：当文件位于指定基准目录之下时输出相对路径，否则输出绝对路径。它同样遵循 -m 和 -e 对存在性的要求。

- `--help`：显示命令的帮助信息后退出，其中列出所有可用选项的简要说明。

- `--version`：显示命令的版本号后退出，用来确认当前使用的工具版本。''',
    examples: '''**规范化带重复斜杠和点成分的路径**

realpath 会把多余的斜杠合并，把当前目录点和上级目录点消掉。

```bash
cd /home/user
realpath /usr/bin/ ///tmp/.//foo
```

输出：

```
/usr/bin
/tmp/foo
```

第一行把 /usr/bin/ 末尾的斜杠去掉；第二行里三个斜杠合并成一个，中间的当前目录点被消除，得到 /tmp/foo。

**把相对路径转成绝对路径**

给定的相对路径会相对于当前工作目录补全成绝对路径。

```bash
cd /home/user
realpath docs/../report.txt
```

输出：

```
/home/user/report.txt
```

docs 与其后的上级目录点相互抵消，剩下的 report.txt 被拼到当前目录 /home/user 之后，得到完整绝对路径。

**解析路径中的符号链接**

realpath 会把符号替换成它指向的真实位置。

```bash
ln -s /home/user/project/report.txt link
realpath link
```

输出：

```
/home/user/project/report.txt
```

link 本身是个符号链接，realpath 解开它后直接给出最终文件的绝对路径。

**默认允许最后一段不存在**

除最后一段外的目录都存在时，即便文件还没建出来也能算出路径。

```bash
realpath /home/user/newdir/newfile.txt
```

输出：

```
/home/user/newdir/newfile.txt
```

newdir 已经存在而 newfile.txt 尚未创建，默认行为允许最后一段缺失，因此正常输出结果。

**用 -e 要求所有成分都存在**

-e 比默认行为严格，最后一段缺失也会失败。

```bash
realpath -e /home/user/newdir/newfile.txt
echo \$?
```

输出：

```
realpath: /home/user/newdir/newfile.txt: No such file or directory
1
```

因为 newfile.txt 不存在，-e 给出错误说明，退出状态为 1，没有任何路径输出。

**用 -m 把不存在的成分当目录**

-m 完全跳过存在性检查，纯按路径字符串推算结果。

```bash
realpath -m /home/user/a/b/../c.txt
```

输出：

```
/home/user/a/c.txt
```

即使 a 和 b 都不存在，-m 仍把 b 与上级目录点抵消，得到规整后的绝对路径。

**用 -s 只清理路径而不解析链接**

-s 让 realpath 停留在字符串层面，不跟随符号链接。

```bash
ln -s /tmp/targetdir /home/user/link
realpath -s /home/user/link/../report.txt
realpath /home/user/link/../report.txt
```

输出：

```
/home/user/report.txt
/tmp/report.txt
```

第一行加 -s 后只按字面把 link/.. 消掉，得到 /home/user/report.txt；第二行默认先解析 link 为 /tmp/targetdir，再回退一级得到 /tmp/report.txt。

**-P 与 -L 解析顺序的差别**

当符号链接后面紧跟上级目录点时，两种顺序会得到不同结果。

```bash
mkdir -p /home/user/dir /tmp/targetdir
ln -s /tmp/targetdir /home/user/link
realpath -P /home/user/link/../file
realpath -L /home/user/link/../file
```

输出：

```
/tmp/file
/home/user/file
```

-P 先把 link 解析为 /tmp/targetdir，再退一级得到 /tmp/file；-L 先按字面处理 link/.. 回到 /home/user，得到 /home/user/file。

**用 --relative-to 生成相对路径**

指定参照目录后，结果变成相对于它的路径。

```bash
cd /home/user
realpath --relative-to=/home/user /home/user/docs/report.txt
realpath --relative-to=/home/user /tmp/foo.txt
```

输出：

```
docs/report.txt
../../tmp/foo.txt
```

第一个文件在参照目录之下，输出简洁的 docs/report.txt；第二个在参照目录之外，需要从 /home/user 上退两级才能到达 /tmp，所以是 ../../tmp/foo.txt。

**用 --relative-base 限定相对路径的范围**

只有位于基准目录下的文件才转成相对路径，其余保留绝对路径。

```bash
realpath --relative-base=/home/user /home/user/docs/report.txt /tmp/foo.txt
```

输出：

```
docs/report.txt
/tmp/foo.txt
```

report.txt 位于 /home/user 之下，因此输出相对于它的 docs/report.txt；foo.txt 不在基准目录里，保持绝对路径不变。

**同时使用 --relative-to 和 --relative-base**

两个选项配合时可以精确控制哪些文件转相对、相对谁。

```bash
realpath --relative-to=/home/user/docs --relative-base=/home/user \\
         /home/user/docs/report.txt /tmp/foo.txt
```

输出：

```
report.txt
/tmp/foo.txt
```

位于基准目录 /home/user 之下的 report.txt 按相对于 /home/user/docs 的形式输出为 report.txt；不在基准目录中的 foo.txt 仍输出绝对路径。

**一次处理多个路径**

realpath 会按给定顺序逐行输出每个规范化结果。

```bash
cd /home/user
realpath ./docs// /usr/bin/ /no/such/path
```

输出：

```
/home/user/docs
/usr/bin
/no/such/path
```

三行依次对应三个输入，末尾的 /no/such/path 虽然不存在，但因为只有最后一段缺失，默认仍正常输出。

**用 -q 抑制错误信息**

-q 让失败的命令保持安静，只通过退出状态反映结果。

```bash
realpath -q -e /no/such/path
echo \$?
```

输出：

```
1
```

这次没有出现错误文字，只有退出状态 1 表明因为 -e 的要求没有得到满足而失败。

**用 -z 安全处理含空格的路径**

-z 以空字符结尾输出，配合 xargs -0 能正确处理带空格的路径。

```bash
mkdir -p "/home/user/my docs"
realpath -z "/home/user/my docs/report.txt" | xargs -0 -I{} echo "路径为 {}"
```

输出：

```
路径为 /home/user/my docs/report.txt
```

路径中含有空格，若按换行切分会被拆成两段，而空字符分隔让 xargs -0 把它当作一个完整参数传给后续命令。''',
  ),
  LinuxCommand(
    name: 'rename',
    category: CategoryId.file,
    function: '按给定的规则批量修改文件名',
    basicUsage: '''```bash
rename [选项] \u0027替换表达式\u0027 文件...
rename [选项] 原字符串 新字符串 文件...
```

rename 按一条规则给一批文件改名，比一个一个敲 mv 省事得多。常见的一种形态把第一个参数当作 Perl 风格的替换表达式，例如 rename \u0027s/\\.txt\$/\\.md/\u0027 *.txt 会把所有以 txt 结尾的文件名改成以 md 结尾。表达式作用在文件名上，只有名字真的被它改变的文件才会被重命名，没匹配上的文件保持原样不动。如果不把文件名写在命令行上，rename 还会从标准输入读取待处理的文件名，方便和 find 这类命令配合。

替换表达式里最常用的是 s/// 替换和 y/// 字符转换。s/旧/新/ 把匹配到的部分换成新内容，加上末尾的 g 表示全局替换，否则只换第一处；锚点 ^ 和 \$ 分别代表名字的开头和结尾，点号这类特殊字符要用反斜杠转义。y/大写/小写/ 则按位置逐字符转换，适合做大小写统一。表达式里还能用括号捕获片段，在替换部分用 \$1、\$2 引用，从而重新拼装文件名，甚至用 /e 修饰符执行一段代码来生成编号。

因为批量改名一旦写错表达式影响范围很大，实际动手前几乎总要先用 -n 预览。这个模式只打印它打算怎么做，并不真的改文件，输出形如 rename(旧名, 新名)，确认无误后再去掉 -n 执行。执行时加上 -v 可以看到每个文件被改成了什么。默认情况下如果新名字已经存在，rename 会跳过并提示冲突，加上 -f 才允许覆盖。

还有一种形态的 rename 不认识替换表达式，而是接收两个字符串，把文件名里出现的第一个原字符串换成新字符串，例如把 .jpeg 换成 .jpg。它更简单直观，但表达能力和前者相差很远。两种形态的命令行写法和输出格式都不同，使用前需要先弄清楚当前系统提供的是哪一种，本文以第一种为主，并在示例最后给出第二种的样子。''',
    options: '''- `-n`：只预览不执行，把每个文件将要发生的改名打印成 rename(旧名, 新名) 的形式，方便先确认规则是否正确。
- `-v`：显示实际改名的详细过程，把每个成功改名的旧名和新名打印出来。
- `-f`：强制覆盖，遇到新文件名已经存在时不再跳过而是直接覆盖，用于确实想替换掉旧文件的场合。
- `-d`：只处理路径里的文件名部分，不改动它前面的目录部分，避免表达式中的规则误改了目录名。
- `-e 表达式`：把代码作为一段表达式来处理文件名，可以多次给出，按顺序依次应用，适合把复杂规则拆成几步。
- `-E 语句`：与 -e 类似，但把给出的内容当作一条完整的 Perl 语句，末尾会自动补上分号。
- `-0`：从标准输入读取文件名时以空字符作为分隔，用来正确接收 find -print0 输出、包含空格或换行的名字。
- `-h`：显示简短的帮助信息后退出，列出可用的选项。
- `-m`：显示完整的手册页后退出，包含表达式写法的进一步说明。
- `-V`：显示版本号后退出，可用来确认当前rename的形态与版本。
- `--`：表示选项结束，其后的参数即使以减号开头也按文件名处理。''',
    examples: '''下面这些示例假设当前目录里有 a.txt、b.txt、report_v1.log、report_v2.log、IMG_001.JPG、my photo 1.jpg、notes.bak 等文件，另有一个 scripts 目录，里面是 reports.py 和 toc.sh。

**预览批量修改扩展名**

用 -n 先看看规则会把哪些文件改成什么名字，此时磁盘上的文件没有任何变化。

```bash
rename -n \u0027s/\\.txt\$/\\.md/\u0027 *.txt
```

输出：

```
rename(a.txt, a.md)
rename(b.txt, b.md)
```

每一行都是 rename(旧名, 新名) 的形式，表达式里的 \\.txt\$ 只在文件名末尾匹配 txt，所以中间出现的点不会被误改。

**实际修改扩展名并显示过程**

确认预览结果无误后去掉 -n，加上 -v 就能看到每个文件真正改名的情况。

```bash
rename -v \u0027s/\\.txt\$/\\.md/\u0027 *.txt
ls
```

输出：

```
a.txt renamed as a.md
b.txt renamed as b.md
a.md  b.md
```

前两行是 -v 打印的改名过程，最后的 ls 结果证实目录里已经是 a.md 和 b.md，原来的 txt 文件不再存在。

**统一文件名的大小写**

y/// 按位置逐字符转换，这里把大写文件名整体转成小写，连扩展名一起变。

```bash
rename -n \u0027y/A-Z/a-z/\u0027 *.JPG
```

输出：

```
rename(IMG_001.JPG, img_001.jpg)
```

A 到 Z 的每个大写字母都被映射成对应的小写字母，因此 IMG_001.JPG 变成了 img_001.jpg。

**给一批文件名加前缀**

用 ^ 锚定名字开头，在前面插入一段固定文字。

```bash
rename -n \u0027s/^/backup_/\u0027 *.log
```

输出：

```
rename(report_v1.log, backup_report_v1.log)
rename(report_v2.log, backup_report_v2.log)
```

替换部分为空匹配加上固定前缀，于是两个日志文件都被加上了 backup_ 开头。

**去掉文件名里的某段文字**

把要删除的部分匹配出来，替换部分留空即可删除它。

```bash
rename -n \u0027s/\\.bak\$//\u0027 *.bak
```

输出：

```
rename(notes.bak, notes)
```

表达式匹配结尾的 .bak 并替换成空，文件名就只剩 notes，这里的点同样需要转义。

**用捕获组重新拼装文件名**

括号捕获的内容可以用 \$1、\$2 在替换部分引用，从而调整文件名的结构。

```bash
touch report1.txt report2.txt
rename -n \u0027s/^report(\\d+)\\.txt\$/\$1_report.txt/\u0027 report*.txt
```

输出：

```
rename(report1.txt, 1_report.txt)
rename(report2.txt, 2_report.txt)
```

\\d+ 捕获到的数字存进 \$1，替换时把它放到前面并接上 _report.txt，于是编号从名字中间移到了开头。

**把空格替换成下划线**

加上 g 修饰符让替换作用于名字里的每一处空格，而不是只改第一处。

```bash
rename -n \u0027s/\\s+/_/g\u0027 *.jpg
```

输出：

```
rename(my photo 1.jpg, my_photo_1.jpg)
```

两个空格都被替换成了下划线，得到适合脚本处理的无空格文件名。

**新名字已存在时默认跳过**

rename 不会在无人确认的情况下覆盖同名文件，遇到冲突会报告并跳过。

```bash
rename \u0027s/v1/v2/\u0027 report_v1.log report_v2.log
```

输出：

```
report_v1.log not renamed: report_v2.log already exists
```

report_v2.log 本来就存在，所以 report_v1.log 没有改名，两个文件都保持原状。

**强制覆盖同名文件**

确实需要用新名字替换已有文件时，加上 -f 就允许覆盖。

```bash
rename -fv \u0027s/v1/v2/\u0027 report_v1.log
```

输出：

```
report_v1.log renamed as report_v2.log
```

这一次改名成功执行，原有的 report_v2.log 被 report_v1.log 覆盖，只剩下改过来的这一个文件。

**只改文件名不改目录部分**

传入带路径的文件名时，-d 把规则限制在最后一段文件名上，目录名不受影响。

```bash
rename -n -d \u0027s/./\\u\$&/\u0027 scripts/*
```

输出：

```
rename(scripts/reports.py, scripts/Reports.py)
rename(scripts/toc.sh, scripts/Toc.sh)
```

\\u 把首字母转成大写，路径里的 scripts 保持不变；如果不加 -d，规则会先命中路径开头的 s，变成 Scripts/reports.py 那样把目录也改掉。

**用表达式生成递增编号**

借助 /e 修饰符执行代码，可以让一批文件名自动带上三位数的序号。

```bash
touch 1.png 2.png 3.png
rename -n \u0027s/\\d+/sprintf "%03d", ++\$a/e\u0027 *.png
```

输出：

```
rename(1.png, 001.png)
rename(2.png, 002.png)
rename(3.png, 003.png)
```

sprintf 把递增的计数格式化成三位数，于是三个文件分别得到 001、002、003 的前导零编号。

**按字面字符串替换的另一种形态**

另一种 rename 接收两个字符串，把文件名里第一次出现的旧串换成新串，不认识正则规则。

```bash
touch photo1.jpeg photo2.jpeg
rename -nv .jpeg .jpg *.jpeg
```

输出：

```
`photo1.jpeg\u0027 -> `photo1.jpg\u0027
`photo2.jpeg\u0027 -> `photo2.jpg\u0027
```

这种形态用两个参数分别给出要查找和要替换的文字，输出是用箭头连接的旧名与新名，与前面的 rename(旧名, 新名) 明显不同；在一些系统上它以 rename.ul 的名字提供，使用前可以用 rename --version 确认自己面对的是哪一种。''',
  ),
  LinuxCommand(
    name: 'rm',
    category: CategoryId.file,
    function: '删除指定的文件或目录',
    basicUsage: '''```bash
rm [选项] 文件或目录...
```

rm 把指定的文件从文件系统里删除，释放它占用的空间。最常见的用法就是直接跟一个文件名，例如 rm note.txt，执行后这个文件就不在了，屏幕上不会有任何提示——Unix 风格的命令习惯"成功时保持沉默"。你也可以一次给多个文件名，它们会被一并删除。

删除目录需要额外说明，因为目录里可能还装着别的东西。单独的 rm 无法删除非空目录，它会报出"是一个目录"的错误并跳过。加上 -r 或 -R 之后，rm 会递归地进入目录，把里面的文件、子目录以及子目录里的东西全部删光，最后再删掉目录本身。这个能力非常强，风险也非常高，尤其是 -r 和 -f 一起用时，几乎没有反悔的余地，因为普通用户删除的文件通常不经过回收站，而是直接失去。

-i 是防止误删的重要选项。开启后，rm 在删除每一个文件之前都会先问一句，你输入 y 或 yes 才真正动手，输入其他任何内容都跳过这个文件。当要删除的文件很多、逐个确认太麻烦时，-I 更合适：它只在真正开始删除之前问一次，之后一口气删完。两者都给你留下重新审视目标的机会，在批量清理时强烈建议使用。-v 则让 rm 每删掉一个就打印一行，适合确认到底删了哪些东西。

-f 的作用和危险都要认清。它让 rm 忽略不存在的文件而不报错，也能绕过确认提示，把只读文件强行删除。这在做自动化清理时很方便，但同时也意味着一旦路径写错，rm 不会给你任何拦阻，问题文件会在无声无息中消失。另一个容易踩坑的地方是特殊文件名：以减号开头的文件会被当成选项，需要用 -- 结束选项解析，例如 rm -- -temp.txt；包含空格或 \$、* 这类字符的文件名要加引号或用反斜杠转义，否则会被 shell 拆开或展开成别的名字。

还有几个与安全相关的细节。--one-file-system 在递归删除时不会跨越挂载点，避免你本想清一个目录却把另外挂载进来的磁盘也删掉。--preserve-root 是默认开启的保护，它拒绝递归删除根目录，防止一条写错的命令毁掉整个系统。功能上 rm 与 rmdir 有明确分工：rmdir 只能删除空目录，遇到里面有内容就会失败；rm 加上 -r 后可以删除非空目录，也能删除普通文件，因此适用面更广但也更需要谨慎。''',
    options: '''- `-r`：递归删除，把指定目录及其下所有子目录和文件一并删除，用于删除非空目录。
- `-R`：与 -r 完全等价，同样表示递归删除整个目录树，两者可以互换使用。
- `-f`：强制删除，忽略不存在的文件而不报错，也跳过权限相关的确认提示，风险很高。
- `-i`：删除每一个文件前都交互询问，输入 y 或 yes 才删除，输入其他内容则跳过该文件。
- `-I`：在开始删除前只询问一次，适用于删除三个以上文件或递归删除的情况，比 -i 更省事。
- `-v`：显示详细过程，每删除一个文件或目录就打印一行 removed 提示。
- `-d`：删除空目录，其行为类似 rmdir，遇到非空目录会失败而不是继续删除内容。
- `--one-file-system`：递归删除时停留在同一个文件系统内，遇到挂载到其他文件系统的目录就跳过。
- `--preserve-root`：拒绝递归删除根目录，这是默认行为，属于重要的安全护栏。
- `--no-preserve-root`：关闭对根目录的保护，允许递归删除根目录，除非完全清楚后果否则绝不使用。
- `--interactive[=WHEN]`：按条件启用交互，WHEN 可取 never、once 或 always，once 对应 -I，always 对应 -i。
- `--help`：显示帮助信息并退出。
- `--version`：显示版本信息并退出。
- `--`：表示选项结束，其后的所有参数都当作文件或目录名处理，即使以减号开头也不会被误认为选项。''',
    examples: '''下面这些示例假设当前目录里有 note.txt、a.txt、b.txt、olddir、emptydir 等条目，olddir 里还有子目录 sub 和文件 data.log，另外有一个以减号开头的 -temp.txt 文件和一个带空格的 my file.txt 文件。

**删除单个文件**

直接给出文件名，删除成功后没有任何输出。

```bash
rm note.txt
ls note.txt
```

输出：

```
ls: cannot access \u0027note.txt\u0027: No such file or directory
```

ls 找不到这个文件，说明 rm 已经把它删掉了。删除成功时 rm 本身不打印任何内容。

**删除前逐个确认**

-i 会对每个目标询问一次，只有回答 y 才执行删除。

```bash
rm -i a.txt
```

输出：

```
rm: remove regular file \u0027a.txt\u0027? y
```

输入 y 并回车后文件被删除，若输入 n 则跳过。下面的例子演示回答 n 的结果。

```bash
rm -i b.txt
ls b.txt
```

输出：

```
rm: remove regular file \u0027b.txt\u0027? n
b.txt
```

回答 n 后 b.txt 保留了下来，ls 仍能列出它。

**批量删除时只确认一次**

要删的文件较多时，-I 只在动手前问一次，之后统一处理。

```bash
rm -I a.txt b.txt note.txt oldlog.txt
```

输出：

```
rm: remove 4 arguments? y
```

回答 y 之后四个文件一起被删除，不必逐个确认。当参数个数不超过三个或没有使用 -r 时，-I 不会触发提示。

**强制删除不存在或只读的文件**

-f 让不存在的文件不报错，也能删掉只读文件而不询问。

```bash
rm -f readonly.txt
rm -f notexist.txt
```

输出：

```
（无输出，命令成功结束）
```

第一行删除了一个只读文件，第二行删的文件本来就不存在，但 -f 让两种情况都安静通过，返回码都是 0。

**递归删除非空目录**

-r 进入目录把内容全部删掉，再删除目录本身。

```bash
rm -r olddir
ls olddir
```

输出：

```
ls: cannot access \u0027olddir\u0027: No such file or directory
```

原本 olddir 里有 sub 子目录和 data.log，加上 -r 后这些都被一并清掉。执行前最好先用 ls -R olddir 看清里面有什么。

**显示删除了哪些内容**

-v 每删一项就打印一行，便于核对实际发生的操作。

```bash
rm -rv olddir
```

输出：

```
removed \u0027olddir/data.log\u0027
removed \u0027olddir/sub\u0027
removed \u0027olddir\u0027
```

可以看到 rm 先处理目录里的文件，再删子目录，最后删顶层目录本身。

**删除空目录**

-d 只删除空目录，遇到里面有内容就会失败。

```bash
rm -d emptydir
rm -d olddir
```

输出：

```
rm: failed to remove \u0027olddir\u0027: Directory not empty
```

空的 emptydir 被成功删除；olddir 非空，于是 rm 报错并保留它。要删非空目录得改用 -r。

**删除以减号开头的文件**

-- 结束选项解析，让后面的减号开头名字被当成文件名。

```bash
rm -- -temp.txt
```

输出：

```
（无输出，文件已被删除）
```

没有 -- 的话，rm 会把 -temp.txt 当作一组选项去解析，通常报出无效选项的错误，文件反而删不掉。

**删除名字含空格或特殊字符的文件**

用引号把整个文件名包起来，避免 shell 把它拆成多个参数或展开其中的特殊字符。

```bash
rm "my file.txt"
rm \u0027file\$name.txt\u0027
```

输出：

```
（无输出，两个文件均被删除）
```

双引号和单引号在这里都能把内容作为一个完整的文件名传递。单引号更严格，里面的 \$ 和反斜杠都不会被展开。

**递归删除时停留在同一文件系统**

--one-file-system 防止递归删除跨越挂载点，适合清理含有外部挂载的目录。

```bash
rm -rf --one-file-system /mnt/data/*
```

输出：

```
（无输出，未跨越挂载点的条目被删除）
```

假设 /mnt/data/backup 是另一块单独挂载的磁盘，这个选项会让 rm 跳过它及其内容，只删除真正属于 /mnt/data 所在文件系统的条目，避免误伤别的存储。

**保护根目录的安全护栏**

--preserve-root 默认开启，它让递归删除根目录的操作直接失败。

```bash
rm -rf / --preserve-root
```

输出：

```
rm: it is dangerous to operate recursively on \u0027/\u0027
rm: use --no-preserve-root to override this failsafe
```

rm 拒绝执行并给出提示。只有 --no-preserve-root 才能越过这道保护，而那条命令会摧毁整个系统，绝不应该尝试。

**与 rmdir 的功能区别**

rmdir 专门删除空目录，目录里只要还有内容就删不掉。

```bash
rmdir emptydir
rmdir olddir
```

输出：

```
rmdir: failed to remove \u0027olddir\u0027: Directory not empty
```

emptydir 为空，被成功删除；olddir 里有文件，rmdir 报错退出。rm 则不同：不带 -r 时删除文件，带 -r 时能删除非空目录，因此功能范围更广，但也更需要谨慎使用。

**危险组合的提醒**

-rf 是流传最广也最容易闯祸的组合，因为它既不询问也不报错。

```bash
rm -rf /mnt/data/old*
```

输出：

```
（无输出，匹配到的所有条目被直接删除）
```

通配符 old* 在这里会先被 shell 展开成实际的文件名，一旦展开结果包含意料之外的路径，rm -f 不会给出任何拦截。执行这类命令前，先用 echo /mnt/data/old* 看看展开后的结果，确认无误再真正删除，是值得养成的习惯。''',
  ),
  LinuxCommand(
    name: 'rmdir',
    category: CategoryId.file,
    function: '删除指定的空目录',
    basicUsage: '''```bash
rmdir [选项] 目录名...
```

rmdir 的用途很专一：把一个空的目录从文件系统里移除。它成功的前提只有一条，就是这个目录里必须什么都没有，既不能有普通文件，也不能有子目录。只要目录里还剩任何条目，它就会拒绝执行并给出目录非空的错误，原有的内容一个都不会被动到。这种"只认空目录"的约束其实是一种保护，它确保你不会因为敲错一个命令就把还装着资料的目录连根删掉，因此 rmdir 用起来让人放心。

和创建目录时一样，rmdir 也可以一次接收多个目录名，例如 rmdir cache temp backup 会尝试逐个删除，只要这几个目录都是空的就都能成功。如果其中某个不为空，它只会对那一个报错，其余空的目录照删不误，命令整体的退出码会反映是否出现过失败。想看清每一步的结果，可以加上 -v，它会在每次真正移除一个目录后打印一行确认信息，让你知道命令执行到了哪里。

真正体现 rmdir 特色的是 -p 这个选项。加上它之后，rmdir 在删掉指定的目录后，会顺带检查它的各级父目录，如果父目录因为这次删除而变空了，就继续向上删除，直到遇到还有内容的目录或到达路径顶端为止。例如 rmdir -p a/b/c 会先删 c，再删变空的 b，最后删变空的 a，一步就把整条空目录链清理干净。这个选项配合 -v 使用时，能把每一层的删除过程都显示出来，遇到某一层非空而停住时你也能从提示中看出是在哪一级停下的。

还有一个容易忽略的细节是 --ignore-fail-on-non-empty。默认情况下遇到非空目录，rmdir 会报错并返回失败，而加上这个选项后，它对这些非空目录就"装作没看见"，不报错也不算失败，只把能删的空目录删掉。这在批量清理的脚本里很有用，因为你往往不关心哪些目录因为还有内容而被留下，只希望整个流程平顺走完。需要注意的是，它改变的是对失败的报告方式，并不会强行删除非空目录里的内容。

最后，对于不存在的路径或者根本不是目录的文件，rmdir 会给出对应的错误，比如没有那个文件或目录、不是目录等。理解这些提示能帮你快速判断是路径写错了，还是对象类型不对。''',
    options: '''- `-p`、`--parents`：删除指定目录后，继续向上检查并删除它的各级父目录，前提是这些父目录在删除后已经变空。遇到还有内容的父目录就停下，常用于一次清理整条空目录链。

- `-v`、`--verbose`：每成功移除一个目录就打印一行提示信息，把删除过程显示出来。配合 -p 时能看到每一级父目录是否也被删掉，便于定位是在哪一层停下的。

- `--ignore-fail-on-non-empty`：对非空目录不再报告错误，也不因此让命令整体失败，只安静地跳过它们并继续处理其他目录。它不改变删除行为，非空目录里的内容不会被删除。

- `--`：表示选项到此结束，其后的参数即使以减号开头也一律当作目录名处理，用来删除名字比较特殊的目录。

- `--help`：显示命令的帮助信息后退出，其中列出所有选项的简要说明。

- `--version`：显示命令的版本号后退出，用来确认当前使用的工具版本。''',
    examples: '''**删除一个空目录**

用 -v 可以在删除的同时看到一条确认信息，明确知道目录已经被移除。

```bash
rmdir -v emptydir
```

输出：

```
rmdir: removing directory, \u0027emptydir\u0027
```

这一行表示 emptydir 已被成功删除，目录名用单引号括起。

**一次删除多个空目录**

把多个目录名排在一行，rmdir 会逐个处理，用的都是空的就能全部删掉。

```bash
mkdir cache temp backup
rmdir -v cache temp backup
```

输出：

```
rmdir: removing directory, \u0027cache\u0027
rmdir: removing directory, \u0027temp\u0027
rmdir: removing directory, \u0027backup\u0027
```

三行提示对应三个被删掉的目录，顺序与命令行给出的顺序一致。

**删除非空目录会失败**

只要目录里还有文件或子目录，rmdir 就拒绝删除，并且原有内容完全不受影响。

```bash
mkdir data
touch data/keep.txt
rmdir data
```

输出：

```
rmdir: failed to remove \u0027data\u0027: Directory not empty
```

错误分为两部分，前半句指出哪个目录删除失败，后半句 Directory not empty 说明原因是目录非空，此时命令的退出码为非零值。

**递归删除整条空目录链**

用 -p 可以在删掉目标目录后顺着父目录一路向上清理，把变空的上级目录一并移除。

```bash
mkdir -p a/b/c
rmdir -pv a/b/c
```

输出：

```
rmdir: removing directory, \u0027a/b/c\u0027
rmdir: removing directory, \u0027a/b\u0027
rmdir: removing directory, \u0027a\u0027
```

三行提示反映了自下而上的删除顺序，先是最深的 c，再是变空的 b，最后是变空的 a。

**父目录非空时在上层停下**

-p 只删那些变空的父目录，一旦某一层还有别的内容就停在那里，不会继续向上强删。

```bash
mkdir -p a/b/c
touch a/other.txt
rmdir -pv a/b/c
```

输出：

```
rmdir: removing directory, \u0027a/b/c\u0027
rmdir: removing directory, \u0027a/b\u0027
rmdir: failed to remove \u0027a\u0027: Directory not empty
```

c 和 b 被成功删掉，但 a 里还留着 other.txt，所以删除在 a 这一层失败并停止，a 目录本身被保留下来。

**忽略非空目录的失败**

加上 --ignore-fail-on-non-empty 后，遇到非空目录时不再报错、也不算整体失败，可以安静地跳过。

```bash
mkdir data
touch data/keep.txt
rmdir --ignore-fail-on-non-empty data
echo "退出码=\$?"
```

输出：

```
退出码=0
```

命令以成功状态返回，没有任何错误输出，但 data 目录连同里面的 keep.txt 依然还在，因为这个选项并不会真的删除非空目录。

**删除不存在的目录**

目标路径不存在时，rmdir 会明确告诉你找不到这个目录。

```bash
rmdir nosuchdir
```

输出：

```
rmdir: failed to remove \u0027nosuchdir\u0027: No such file or directory
```

No such file or directory 说明路径本身不存在，常见原因是名字拼错或者已经被删掉了。

**对普通文件使用会报错**

rmdir 只接受目录，如果给的是一个普通文件，它会提示这不是目录。

```bash
touch note.txt
rmdir note.txt
```

输出：

```
rmdir: failed to remove \u0027note.txt\u0027: Not a directory
```

Not a directory 说明参数指向的不是目录，想删除普通文件应该用专门移除文件的做法。

**配合 find 批量清理空目录**

想在目录树里一次性清掉所有空目录，可以让 find 找出空目录再交给 rmdir 逐个删除，-depth 保证先处理深层目录。

```bash
find . -depth -type d -empty -exec rmdir {} \\;
find . -type d | sort
```

输出：

```
.
./keep
```

第一个 find 把空目录都删掉了，第二个 find 显示只剩下当前目录和一个仍非空或被保留的 keep 目录，说明清理已经生效。

**只删空目录与递归删除的功能区别**

rmdir 的职责仅限于空目录，它遇到装了内容的目录会停手，这一点和能够连内容一起递归移除的工具形成鲜明对照：前者保守安全，适合确认目录确实空了再清理；后者功能更强，但也意味着一次误操作就可能连带删掉里面的资料。

```bash
mkdir data
touch data/keep.txt
rmdir data
rm -r data
ls -d data
```

输出：

```
rmdir: failed to remove \u0027data\u0027: Directory not empty
ls: cannot access \u0027data\u0027: No such file or directory
```

第一条命令因为目录非空而失败，data 被保留；换成能递归移除的 rm -r 后，data 连同 keep.txt 一起消失，所以最后 ls 报告找不到该目录。两者的差异不在历史而在功能边界：只处理空目录意味着多一道确认，递归处理则能一步到位但需要你自行承担内容被删的后果。''',
  ),
  LinuxCommand(
    name: 'split',
    category: CategoryId.file,
    function: '把大文件按行或按字节切分成若干个小文件',
    basicUsage: '''```bash
split [选项] [输入文件 [输出前缀]]
```

split 把一个大文件拆成多个小文件，原文件保持不动。它逐段读取输入，为每一段创建一个新的输出文件，文件名由前缀加上顺序后缀组成。默认前缀是 x，默认后缀是两个字母，于是最先产生的三个文件依次叫 xaa、xab、xac；后缀按字典顺序递增，所以把切出来的文件按名字排序再拼接回去，顺序不会乱。你不指定输入文件时，split 从标准输入读取；不指定前缀时，就用默认的 x。

切分方式由几个互斥的选项决定。-l 按行数切，每凑够指定行数就换一个新文件；-b 按字节数切，每读满指定字节就换一个；-C 也是按字节控制，但它保证不把一行从中间砍断，因此每个文件的实际大小可能略小于你给的值。-n 则换个思路，你先说要分成几份，split 自行计算每份多大。不带任何选项时按默认的每 1000 行切一次。

后缀的形态可以调整。-a 指定后缀长度，例如 -a 3 得到 xaaa、xaab；-d 把字母后缀换成数字后缀，得到 x00、x01；--numeric-suffixes=1 让编号从 1 开始；--additional-suffix 在每个文件名末尾追加固定的扩展名，便于切分后直接被识别为文本或日志。给出自定义前缀时，后缀会接在前缀后面，例如 part_aa、part_01。

有几个实用的细节。因为输出文件是按顺序创建的，可以用 cat x* 把它们重新拼回原文件，再用 cmp 或 md5sum 校验一致性，这是验证切分是否正确最直接的办法。--filter 让 split 不直接写文件，而是把每块数据通过管道交给指定命令处理，常用于切完立即压缩。处理超大文件时，-b 和 -C 的区别要分清：二进制数据可以放心按字节切，文本日志则优先用 -C 或 -l，否则一条完整记录可能被拆到两个文件里。-p 提供一些实现中才有，它按匹配正则表达式的行来切分，命中的那一行会成为下一个文件的开头。''',
    options: '''- `-l 行数`：按行数切分，每个输出文件最多包含指定的行数，最后一个文件可能不足这个数。
- `-b 字节数`：按字节数切分，每个输出文件最多包含指定的字节数，数字后可跟 K、M、G 单位，最后一个文件可能不满。
- `-C 字节数`：按字节数切分但保持行的完整，不会把一行拆到两个文件里，因此单个输出文件的大小可能略小于指定值。
- `-a 位数`：指定顺序后缀的长度，默认两位，例如取 3 时后缀为 aaa、aab、aac。
- `-d`：使用数字后缀替代字母后缀，默认从 00 开始，产生 x00、x01、x02 这样的文件名。
- `--numeric-suffixes[=起始值]`：使用数字后缀并指定起始编号，默认是 0；指定起始值时通常与 -a 搭配以确定后缀宽度。
- `--additional-suffix=后缀`：在每个输出文件名的末尾追加固定后缀，例如指定 .log 后得到 xaa.log、xab.log。
- `-p 正则表达式`：按行匹配切分，每当某行匹配表达式就开始一个新文件，且匹配的那一行作为新文件的第一行，此选项在 BSD 风格的实现中提供，与 -b 和 -l 互斥。
- `-n 份数`：把输入均匀分成指定数量的输出文件，每份大小尽量接近，最后一份收纳余数。
- `--filter=命令`：把每块数据通过管道交给指定的 shell 命令，而不是直接写入文件，命令里用 \$FILE 引用本应写入的文件名。
- `--verbose`：每创建或打开一个输出文件就打印一行提示，便于观察大任务的进度。
- `-t 分隔符`：用指定的单字节字符代替换行作为行的分隔标志，处理以特殊符号分界的记录时有用。
- `--help`：显示帮助信息并退出。
- `--version`：显示版本信息并退出。''',
    examples: '''下面这些示例假设当前目录里有 access.log、big.bin、report.log、data.txt 等文件，其中 access.log 共 255 行，data.txt 共 10 行且每行一个短单词。

**按行数切分日志**

-l 指定每个输出文件放多少行，默认前缀是 x。

```bash
split -l 100 access.log
ls
wc -l xaa xab xac
```

输出：

```
access.log  xaa  xab  xac
  100 xaa
  100 xab
   55 xac
  255 total
```

255 行按每份 100 行切开，得到两个满 100 行的文件和一个装剩余 55 行的文件，三份行数相加正好等于原文件的 255 行。

**按字节数切分二进制文件**

-b 按固定字节数切开，适合没有"行"概念的二进制数据。

```bash
split -b 1M big.bin
ls -lh xaa xab xac
```

输出：

```
-rw-r--r-- 1 user user 1.0M Nov 22 10:00 xaa
-rw-r--r-- 1 user user 1.0M Nov 22 10:00 xab
-rw-r--r-- 1 user user 356K Nov 22 10:00 xac
```

前两个文件各占满 1 MiB 即 1048576 字节，最后一个装剩余部分，所以只有 356K。这里的 M 按 1024 进制计算。

**切分文本但不切断行**

-C 限制字节数，同时保证一行不会被拆开，更适合切日志和配置文件。

```bash
split -C 1M report.log
ls -l xaa xab xac
```

输出：

```
-rw-r--r-- 1 user user 1048560 Nov 22 10:00 xaa
-rw-r--r-- 1 user user 1048572 Nov 22 10:00 xab
-rw-r--r-- 1 user user  342100 Nov 22 10:00 xac
```

每个文件的大小都不超过 1M，但都没有严格等于 1048576 字节，因为 split 必须等到一整行写完才换文件，剩余空间不够放下一行时就提前收尾。

**使用数字后缀并指定宽度**

-d 把后缀换成数字，-a 3 让后缀固定为三位。

```bash
split -d -a 3 -l 4 data.txt part_
ls part_*
```

输出：

```
part_000  part_001  part_002
```

data.txt 的 10 行按每份 4 行切开，得到装满 4 行的 part_000、装满 4 行的 part_001，以及只剩 2 行的 part_002。数字后缀的好处是排序直观，part_010 一定排在 part_009 后面，文件很多时也不会出现字母后缀跨位排序错乱的问题。

**让编号从指定数字开始**

--numeric-suffixes 可以改变数字后缀的起点。

```bash
split -l 2 --numeric-suffixes=1 -a 2 data.txt q_
ls q_*
```

输出：

```
q_01  q_02  q_03  q_04  q_05
```

10 行按每份 2 行切成 5 个文件，编号从 1 开始而不是从 0 开始，-a 2 保证编号不足两位时前面补零。

**给切出的文件加上扩展名**

--additional-suffix 在后缀末尾追加固定文字，切完的文件可以直接被相应程序识别。

```bash
split -l 3 --additional-suffix=.txt data.txt seg_
ls seg_*
```

输出：

```
seg_aa.txt  seg_ab.txt  seg_ac.txt  seg_ad.txt
```

每个文件名由自定义前缀 seg_、顺序后缀 aa 到 ad，以及追加的 .txt 三部分组成。

**按内容中的分隔行切分**

某些实现提供的 -p 按正则匹配切分，匹配行成为下一块的开头。假设 sections.log 内容如下。

```bash
cat sections.log
split -p \u0027^=== \u0027 sections.log sec_
ls sec_*
```

输出：

```
head
=== A
one
two
=== B
three
sec_aa  sec_ab  sec_ac
```

继续查看每块的内容。

```bash
cat sec_aa
cat sec_ab
cat sec_ac
```

输出：

```
head
=== A
one
two
=== B
three
```

以 === 开头的两行各自触发一次切分，因此第一块只有标题前的 head，第二块从 === A 开始，第三块从 === B 开始。注意第一行的前面永远不会切分。

**合并切分后的文件并校验**

用 cat 按名字顺序拼接，再用 cmp 和 md5sum 确认与原文件完全一致。

```bash
cat xaa xab xac > merged.log
cmp access.log merged.log
echo \$?
md5sum access.log merged.log
```

输出：

```
0
9e107d9d372bb6826bd81d3542a419d6  access.log
9e107d9d372bb6826bd81d3542a419d6  merged.log
```

cmp 没有任何输出且返回码为 0，表示两个文件逐字节相同；两个 md5 摘要一致进一步印证了这一点。这是判断切分有没有丢字节的可靠方法。

**均匀分成固定份数**

-n 让你直接指定要几份，而不必自己算每份多大。

```bash
split -n 4 data.txt chunk_
wc -l chunk_*
```

输出：

```
  3 chunk_aa
  3 chunk_ab
  2 chunk_ac
  2 chunk_ad
 10 total
```

10 行分成 4 份，前两份各 3 行，后两份各 2 行，尽量均匀。对二进制文件，-n 按字节近似等分；对文本还可以用 -n l/4 要求不切断行。

**切分时直接压缩每一块**

--filter 让每块数据不落盘为普通文件，而是交给指定命令，这里用 gzip 压缩。

```bash
split -l 2 --filter=\u0027gzip > \$FILE.gz\u0027 data.txt part_
ls part_*
```

输出：

```
part_aa.gz  part_ab.gz  part_ac.gz  part_ad.gz  part_ae.gz
```

split 每切出一块就把内容送到 gzip 的标准输入，\$FILE 在命令执行时会被替换成本应使用的文件名 part_aa、part_ab 等，于是得到五个压缩文件，省去了先切后压的中间步骤。

**从标准输入读取数据**

文件或参数写成单个减号时，split 从管道读，适合放在其他命令后面。

```bash
seq 1 5 | split -l 2 - block_
ls block_*
```

输出：

```
block_aa  block_ab  block_ac
```

seq 产生 1 到 5 共 5 行数字，split 按每份 2 行切成三个文件，最后一块只有一行。''',
  ),
  LinuxCommand(
    name: 'stat',
    category: CategoryId.file,
    function: '显示文件或文件系统的详细状态信息',
    basicUsage: '''```bash
stat [选项] 文件...
```

stat 的工作是把一个文件背后记录的各种属性一次性铺开给你看。它不只告诉你文件名和大小，还会给出文件类型、权限的八进制与符号两种写法、属主和属组的编号与名称、占用的磁盘块数、inode 编号、硬链接数量，以及访问、修改、状态和创建这四个时间点。不加任何选项时，它会为每一个给定的文件输出一整块固定格式的信息，字段按行排列，适合人工阅读。

理解这些字段的关键在于分清几种“时间”和“大小”的含义。访问时间记录的是文件最后一次被读取的时刻，修改时间记录的是文件内容最后一次被改动的时刻，而状态改变时间记录的是文件属性或权限最后一次变动的时刻，即使内容没动，只要改了权限它也会更新。创建时间在一些文件系统上无法获得，这时显示为短横线。大小字段给出文件内容实际占用的字节数，而占用块数字段按每块五百一十二字节计算，两者配合 IO 块大小就能看出文件在磁盘上的实际占用情况。

如果只关心其中某几个字段，可以用 -c 或 --format 给定格式串，里面用百分号加字母的占位符代表各个属性，例如 %s 代表大小、%A 代表符号权限、%n 代表文件名。格式串输出后会自动补一个换行，所以处理多个文件时每个文件占一行。--printf 的用法几乎一样，区别在于它会解释反斜杠转义并且不会自动补换行，想要换行就得自己写 \\n，因此在需要精确控制输出格式时更顺手。占位符还可以配合宽度和精度写法，比如限定时间戳输出几位小数。

另外有几个改变视角的开关。-L 让 stat 顺着符号链接去看它指向的那个文件，而不是只看链接本身，这在比较链接文件和真实文件的大小与 inode 时很有用。-f 把视角从文件切换到文件所在的 filesystem，输出的是总块数、空闲块数、可用块数、inode 数量和块大小等容量信息，它隐含了 -L 的效果。-t 则把所有信息压缩成一行空白分隔的字段，便于交给脚本按位置提取。多个文件可以一次列出，stat 会逐个输出它们的状态。''',
    options: '''- `-c 格式`：用自定义格式代替默认输出，格式用百分号加字母的占位符表示各个属性，例如 %a 是八进制权限、%A 是符号权限、%s 是大小、%n 是文件名。格式串会自动以换行结束，处理多个文件时每个文件一行。

- `--printf=格式`：和 -c 类似地用自定义格式输出，但它会解释反斜杠转义，而且不会自动补上结尾换行。需要换行时要显式写 \\n，适合精确拼接输出内容。

- `-f`：报告给定文件所在文件系统的信息，而不是文件本身的信息，输出包括块总数、空闲块、可用块、inode 数量和块大小等。这个选项隐含了 -L 的效果。

- `-L`：让 stat 作用于符号链接所指向的文件，而不是链接本身。加上它之后，看到的大小、inode 和类型都属于真实目标文件。

- `-t`：以简洁形式输出，所有字段排成一行并用空白分隔，顺序固定，便于其他程序按位置解析。

- `--help`：显示命令的帮助信息后退出，其中列出所有可用选项和格式占位符的说明。

- `--version`：显示命令的版本号后退出，用来确认当前使用的工具版本。''',
    examples: '''**查看文件的完整默认状态信息**

不带选项时 stat 输出一整块固定格式的信息，下面以 example.txt 为例逐字段解释。

```bash
stat example.txt
```

输出：

```
  File: example.txt
  Size: 4096      	Blocks: 8          IO Block: 4096   regular file
Device: 801h/2049d	Inode: 131074     Links: 1
Access: (0644/-rw-r--r--)  Uid: ( 1000/    user)   Gid: ( 1000/    user)
Access: 2024-01-15 10:30:00.000000000 +0800
Modify: 2024-01-15 10:30:00.000000000 +0800
Change: 2024-01-15 10:30:00.000000000 +0800
 Birth: -
```

逐行逐字段解释：

- File 是文件名 example.txt。

- Size 是文件内容大小，这里为 4096 字节。

- Blocks 是占用的磁盘块数 8，每块按五百一十二字节计，八块正好对应四千零九十六字节。

- IO Block 是文件系统建议的最优输入输出块大小 4096 字节。

- regular file 是文件类型，表示这是一个普通文件。

- Device 是文件所在设备的编号，801h 是十六进制写法，斜杠后的 2049d 是对应的十进制写法。

- Inode 是文件的 inode 编号 131074，它是文件在文件系统内部的唯一标识。

- Links 是指向这份数据的硬链接数量，这里为 1。

- Access 括号里的 0644 是权限的八进制写法，横杠后是符号写法 -rw-r--r--，表示属主可读写、属组和其他人只读。

- Uid 是属主的编号和名称，括号里 1000 是编号，user 是名称。

- Gid 是属组的编号和名称，同样是 1000 和 user。

- 接下来三个 Access、Modify、Change 行分别是最后一次访问、最后一次内容修改和最后一次状态改变的时间，精确到纳秒并带时区偏移。

- Birth 是文件的创建时间，这里显示为短横线，说明该文件系统没有提供这个信息。

**用 -c 查看权限与属主**

%a 给出八进制权限，%A 给出符号权限，%U 和 %G 给出属主与属组的名称。

```bash
stat -c \u0027权限八进制=%a 权限字符=%A 属主=%U 属组=%G\u0027 example.txt
```

输出：

```
权限八进制=644 权限字符=-rw-r--r-- 属主=user 属组=user
```

四个占位符依次替换成对应值，格式串末尾自动补了换行。

**用 -c 查看大小与 inode**

%s 是字节大小，%b 是占用块数，%B 是每块字节数，%i 是 inode 编号。

```bash
stat -c \u0027大小=%s 占用块=%b 每块字节=%B inode=%i\u0027 example.txt
```

输出：

```
大小=4096 占用块=8 每块字节=512 inode=131074
```

注意占用块按五百一十二字节计算，所以八块对应四千零九十六字节，这与默认输出里的 IO Block 不是同一个概念。

**用 -c 查看三种时间的可读形式**

%x、%y、%z 分别给出访问、修改和状态改变时间的可读形式。

```bash
stat -c \u0027访问=%x | 修改=%y | 变更=%z\u0027 example.txt
```

输出：

```
访问=2024-01-15 10:30:00.000000000 +0800 | 修改=2024-01-15 10:30:00.000000000 +0800 | 变更=2024-01-15 10:30:00.000000000 +0800
```

三个时间排在同一行，用竖线分隔。-c 不会解释反斜杠转义，所以这里用普通符号做分隔；想让结果分行，可以改用 --printf 并在格式串里写 \\n。

**用 --printf 输出不自动换行的自定义内容**

--printf 解释反斜杠转义且不自动补换行，想换行就写 \\n。

```bash
stat --printf=\u0027文件 %n 大小 %s 字节\\n权限 %A\\n\u0027 example.txt
```

输出：

```
文件 example.txt 大小 4096 字节
权限 -rw-r--r--
```

两行文字来自格式串里显式写出的 \\n，如果换用 -c，反斜杠就会被当成普通字符原样打印。

**查看时间戳的秒数形式**

大写开头的 %X、%Y、%Z 把时间表示成距离纪元的秒数，便于计算。

```bash
stat -c \u0027访问=%X 修改=%Y 变更=%Z 创建=%W\u0027 example.txt
```

输出：

```
访问=1705285800 修改=1705285800 变更=1705285800 创建=0
```

%W 是创建时间的秒数形式，创建时间未知时返回 0，与默认输出里的短横线对应。

**区分 %n 与 %N 显示文件名**

%n 只给文件名，%N 会加引号并在符号链接时显示箭头指向。

```bash
ln -s example.txt link_to_example
stat -c \u0027文件名=%n 带解析=%N\u0027 link_to_example
```

输出：

```
文件名=link_to_example 带解析=\u0027link_to_example\u0027 -> \u0027example.txt\u0027
```

%N 的表述更适合人类阅读，而 %n 不带额外修饰，适合程序直接使用。

**用 -L 查看符号链接指向的文件**

不带 -L 时看到的是链接本身，加上 -L 后看到的是真实目标的大小和 inode。

```bash
stat -c \u0027%n 大小=%s inode=%i 类型=%F\u0027 link_to_example
stat -L -c \u0027%n 大小=%s inode=%i 类型=%F\u0027 link_to_example
```

输出：

```
link_to_example 大小=11 inode=131075 类型=symbolic link
link_to_example 大小=4096 inode=131074 类型=regular file
```

第一行属于链接自身，大小十一字节正好是路径字符串 example.txt 的长度；第二行属于目标文件，大小、inode 和类型都变成了真实文件的。

**用 -t 生成简洁的一行输出**

-t 按固定顺序把所有字段压缩成一行，方便脚本按位置读取。

```bash
stat -t example.txt
```

输出：

```
example.txt 4096 8 81a4 1000 1000 801 131074 1 0 0 1705285800 1705285800 1705285800 0 4096
```

这些字段依次是文件名、大小、占用块数、十六进制原始模式、属主编号、属组编号、十六进制设备号、inode、硬链接数、主设备类型、次设备类型、访问时间、修改时间、状态改变时间、创建时间秒数和最优输入输出块大小。

**查看文件系统的整体信息**

-f 把视角切到文件所在的 filesystem，输出容量和 inode 概况。

```bash
stat -f /
```

输出：

```
  File: "/"
    ID: 9041984e8b0f6de3 Namelen: 255     Type: ext2/ext3
Block size: 4096       Fundamental block size: 4096
Blocks: Total: 25721344   Free: 19660917   Available: 18467891
Inodes: Total: 16384000   Free: 16273367
```

File 是所查询的路径，ID 是文件系统的十六进制标识，Namelen 是文件名的最大长度，Type 是文件系统类型；Block size 是传输块大小，Fundamental block size 是计数用的基本块大小；Blocks 一行依次给出总块数、空闲块数和普通用户可用块数，Inodes 一行给出 inode 总数和空闲数。

**用 -f 配合 -c 提取容量字段**

文件系统模式下有一组专属占位符，%b 是总块数，%f 是空闲块，%a 是可用块，%c 是总 inode，%d 是空闲 inode，%S 是基本块大小。

```bash
stat -f -c \u0027总块=%b 空闲=%f 可用=%a 总节点=%c 空闲节点=%d 块大小=%S\u0027 /
```

输出：

```
总块=25721344 空闲=19660917 可用=18467891 总节点=16384000 空闲节点=16273367 块大小=4096
```

可用块数通常小于空闲块数，因为文件系统会为超级用户预留一部分空间。

**一次查看多个文件的指定字段**

多个文件放在命令末尾，stat 会为每个文件按同一格式输出一行。

```bash
stat -c \u0027%n -> %s 字节，%h 个链接\u0027 example.txt link_to_example
```

输出：

```
example.txt -> 4096 字节，1 个链接
link_to_example -> 11 字节，1 个链接
```

%h 给出硬链接数，这里两个文件各有一个名字指向自己的数据；如果换成硬链接，这个数字会相应变大。

**用 %F 和 %f 判断文件类型**

%F 给出可读的类型名称，%f 给出十六进制的原始模式。

```bash
stat -c \u0027%n 类型=%F 原始模式=%f\u0027 example.txt /tmp link_to_example
```

输出：

```
example.txt 类型=regular file 原始模式=81a4
/tmp 类型=directory 原始模式=41ed
link_to_example 类型=symbolic link 原始模式=a1ff
```

三种类型分别对应普通文件、目录和符号链接，原始模式的高位就编码了文件类型信息。

**查看创建时间字段**

%w 给出可读的创建时间，%W 给出对应的秒数，两者在信息不可用时分别显示短横线和 0。

```bash
stat -c \u0027文件名=%n 创建时间=%w 时间戳=%W\u0027 example.txt
```

输出：

```
文件名=example.txt 创建时间=- 时间戳=0
```

这说明当前文件系统没有记录该文件的创建时间，因此两个占位符都返回了表示未知的值。''',
  ),
  LinuxCommand(
    name: 'touch',
    category: CategoryId.file,
    function: '创建空文件或者更新已有文件的时间戳',
    basicUsage: '''```bash
touch [选项] 文件...
```

touch 的名字很好记，它的本义就是"轻轻碰一下"，而这个动作带来的效果有两个方面。如果给出的文件路径并不存在，touch 会顺手把它创建出来，形成一个大小为零的空文件，这是它在脚本里最常见的用途之一，比如先用 touch 建出日志文件，后续的程序再往里追加内容。如果文件已经存在，touch 不会改动文件里的任何一个字节，而是把它的时间戳推到当前时刻，相当于告诉系统"这个文件我刚动过"。正因为这种只碰元数据不动内容的特性，它可以安全地用来更新文件时间而不必担心破坏数据。

要真正用好 touch，得先分清文件身上记录的几种时间。访问时间 atime 记录的是文件最后一次被读取的时刻，修改时间 mtime 记录的是文件内容最后一次被改动的时刻，状态改变时间 ctime 记录的则是文件属性或权限最后一次变化的时刻。touch 在不加任何选项时，会把 atime 和 mtime 都更新成当前时间；而 ctime 没办法由用户直接指定，每当文件的元数据发生变化，内核都会自动把 ctime 更新到当下，所以你用 touch 改完时间之后再去看 ctime，它往往变成了刚刚执行的那一刻。这一区别在排查问题时很关键：内容变了 mtime 一定跟着变，但 mtime 变了不代表内容真的变了，有可能只是被 touch 碰过。

选项让你能精确地控制碰哪些时间。-a 只更新访问时间，-m 只更新修改时间，两者可以单独使用也可以一起给出。需要注意的是，无论你只是动 atime 还是只动 mtime，ctime 都会因为元数据被改动而自动更新，这是 ctime 的定义决定的，touch 无法绕过。如果你不希望文件不存在时被凭空创建出来，可以加 -c 或者 --no-create，这样遇到不存在的文件它就直接跳过，既不会建文件也不报错。

除了用当前时间，touch 还允许你指定一个具体的时间点。-d 后面跟一段人类能读懂的日期时间描述，例如某年某月某日的某个时刻，甚至是"两天前"这样的相对说法，用起来很灵活。-t 则要求一种紧凑的数字格式，形如年份月份日期时分，可以精确到秒。-r 更省事，它直接把另一个参考文件的时间戳搬过来，让两个文件的时间变得一模一样。多个文件可以一次列出，touch 会按同样的规则逐个处理。最后要留意，时间戳的显示会带上时区信息，核对时确认两边时区一致才不会看错。''',
    options: '''- `-a`：只更新文件的访问时间 atime，不改变修改时间 mtime。常用于标记文件已被读取，或者单纯把访问时间推到当前时刻。

- `-m`：只更新文件的修改时间 mtime，不改变访问时间 atime。常用来表示文件内容被改动过，即使实际上内容没变。

- `-c`、`--no-create`：当指定的文件不存在时不创建它，直接跳过。这样 touch 就只更新已有文件的时间，不会在磁盘上凭空多出空文件。

- `-d 时间字符串`、`--date=时间字符串`：用一段可读的日期时间描述来设置时间，可以是完整的年月日时分秒，也可以是"两天前""昨天"这样的相对说法，比 -t 的数字格式更直观。

- `-t 时间格式`：用紧凑的数字格式指定时间，形式为 `[[世纪]年]月日时分[.秒]`，例如 202401151030.30 表示二〇二四年一月十五日十点三十分三十秒，可精确到秒。

- `-r 参考文件`、`--reference=参考文件`：把参考文件的访问时间和修改时间复制到目标文件上，让两者时间一致，适合需要批量对齐时间戳的场景。

- `--no-create`：与 -c 完全等价，强调不创建新文件，写全名时可读性更好。

- `--`：表示选项到此结束，其后的参数即使以减号开头也一律当作文件名处理。

- `--help`：显示命令的帮助信息后退出，其中列出所有选项的简要说明。

- `--version`：显示命令的版本号后退出，用来确认当前使用的工具版本。''',
    examples: '''**创建一个空文件**

给 touch 一个不存在的文件名，它会建出一个大小为零的空文件，成功时没有任何输出。这里用 ls 看一下结果。

```bash
touch newfile
ls -l newfile
```

输出：

```
-rw-r--r-- 1 user user 0 Nov 22 10:00 newfile
```

大小字段为 0，说明这是一个空文件，权限则由默认的 umask 决定。

**一次创建多个空文件**

把多个文件名排在一行，touch 会一次把它们全部建出来。

```bash
touch a b c
ls -l a b c
```

输出：

```
-rw-r--r-- 1 user user 0 Nov 22 10:00 a
-rw-r--r-- 1 user user 0 Nov 22 10:00 b
-rw-r--r-- 1 user user 0 Nov 22 10:00 c
```

三个文件都被创建，大小都是零字节。

**更新已有文件的时间但不改内容**

对已经存在的文件使用 touch，只更新时间戳，文件内容和大小都不会变。

```bash
echo "hello" > existing
touch existing
stat -c \u0027修改时间=%y 大小=%s\u0027 existing
```

输出：

```
修改时间=2026-11-22 10:30:00.000000000 +0800 大小=6
```

修改时间变成了命令执行的当下，而大小仍是六个字节，说明内容没有被改动。

**只更新访问时间**

用 -a 时只有 atime 变化，mtime 保持在原先的值。这里先用 -d 把两个时间都固定到二〇二〇年，再看 -a 的效果。

```bash
touch -d \u00272020-01-01 00:00:00\u0027 file
stat -c \u0027访问=%x 修改=%y\u0027 file
touch -a file
stat -c \u0027访问=%x 修改=%y\u0027 file
```

输出：

```
访问=2020-01-01 00:00:00.000000000 +0800 修改=2020-01-01 00:00:00.000000000 +0800
访问=2026-11-22 10:30:00.000000000 +0800 修改=2020-01-01 00:00:00.000000000 +0800
```

第一行是操作前的状态，两个时间都被固定在二〇二〇年；第二行是操作后，访问时间更新到了当前时刻，修改时间仍是原值。

**只更新修改时间**

用 -m 时只有 mtime 变化，atime 保持原样，正好和 -a 相反。

```bash
touch -d \u00272020-01-01 00:00:00\u0027 file
stat -c \u0027访问=%x 修改=%y\u0027 file
touch -m file
stat -c \u0027访问=%x 修改=%y\u0027 file
```

输出：

```
访问=2020-01-01 00:00:00.000000000 +0800 修改=2020-01-01 00:00:00.000000000 +0800
访问=2020-01-01 00:00:00.000000000 +0800 修改=2026-11-22 10:30:00.000000000 +0800
```

操作后修改时间更新到了当前时刻，访问时间没有变化。

**不创建不存在的文件**

加上 -c 后，touch 遇到不存在的文件不会新建，而是安静跳过。

```bash
touch -c nofile
ls nofile
```

输出：

```
ls: cannot access \u0027nofile\u0027: No such file or directory
```

ls 报告找不到该文件，说明 touch -c 确实没有把它创建出来。

**用可读日期设置时间**

用 -d 加一段日期时间描述，可以把 atime 和 mtime 一起设成指定的时刻。

```bash
touch -d \u00272024-01-15 10:30:00\u0027 file
stat -c \u0027访问=%x 修改=%y 变更=%z\u0027 file
```

输出：

```
访问=2024-01-15 10:30:00.000000000 +0800 修改=2024-01-15 10:30:00.000000000 +0800 变更=2026-11-22 10:30:00.000000000 +0800
```

访问时间和修改时间被设成了指定的二〇二四年一月十五日，而变更时间自动记录为命令执行的当下，这正是 ctime 无法直接指定的体现。

**用 -t 指定精确时间**

-t 使用紧凑的数字格式，这里把时间设到秒，格式为年月日时分秒连写。

```bash
touch -t 202401151030.30 file
stat -c \u0027修改时间=%y\u0027 file
```

输出：

```
修改时间=2024-01-15 10:30:30.000000000 +0800
```

末尾的 .30 被解释成三十秒，因此修改时间精确地落在十点三十分三十秒。

**用相对日期设置时间**

-d 不仅接受绝对日期，也接受"两天前"这类相对说法，系统会自动换算成具体时刻。

```bash
touch -d \u00272 days ago\u0027 file
stat -c \u0027修改时间=%y\u0027 file
```

输出：

```
修改时间=2026-11-20 10:30:00.000000000 +0800
```

文件时间被设成了当前时间的两天之前，相对写法在需要回溯一段时间的场景里很方便。

**复制参考文件的时间戳**

用 -r 把参考文件的时间搬到目标文件上，两个文件的时间就会一致。

```bash
touch -d \u00272023-06-01 08:00:00\u0027 ref.txt
touch -r ref.txt target.txt
stat -c \u0027%n %y\u0027 ref.txt target.txt
```

输出：

```
ref.txt 2023-06-01 08:00:00.000000000 +0800
target.txt 2023-06-01 08:00:00.000000000 +0800
```

两行的修改时间完全相同，说明 target.txt 成功复制了 ref.txt 的时间戳，访问时间也会被一并复制。

**观察三种时间的区别**

下面连续做几次操作，把 atime、mtime 和 ctime 放在一起对比，就能看清各自在什么时机变化。

```bash
echo "content" > demo
sleep 1
cat demo
sleep 1
chmod 600 demo
stat -c \u0027访问=%x 修改=%y 变更=%z\u0027 demo
```

输出：

```
访问=2026-11-22 10:30:02.000000000 +0800 修改=2026-11-22 10:30:00.000000000 +0800 变更=2026-11-22 10:30:04.000000000 +0800
```

逐字段看：修改时间停在文件写入内容的那一刻，因为后续没有再改内容；访问时间更新到 cat 读取文件的时刻；变更时间最晚，因为 chmod 改动了权限这一元数据。三者分别对应内容变化、被读取和属性变化，互不混淆。''',
  ),
  LinuxCommand(
    name: 'tree',
    category: CategoryId.file,
    function: '以树状图递归列出目录的内容',
    basicUsage: '''```bash
tree [选项] [目录]
```

tree 把一个目录的结构画成一棵倒挂的树打印出来，层级关系一眼就能看清。它从你指定的目录出发，递归地往里走，把每一级的子目录和文件都用线条连起来展示。不带参数时列出当前目录，给它一个目录路径就从那个目录开始列。相比一层一层敲命令去翻目录，tree 把所有层级一次性铺在屏幕上，适合快速摸清一个项目或目录树长什么样。

那些由竖线和短横组成的字符是它表达层级的方式：├── 表示这一项后面还有同级的兄弟节点，└── 表示这一项是本级最后一个，│ 竖线表示上一层还有后续内容、需要继续往下延伸，没有竖线的位置说明上层已经到头。顺着这些线条从上往下读，就能看出谁是谁的子目录、谁和谁是并列关系。在树形内容之后，tree 会用一行统计信息告诉你一共列出了多少个目录和多少个文件。

它提供了不少选项来控制显示的范围和内容。你可以用 -L 限制往下展开多少层，避免深层目录刷屏；用 -d 只看目录不看文件；用 -a 把以点开头的隐藏文件也显示出来；用 -I 按通配符排除不关心的条目；用 -o 把结果写进文件而不是打印在屏幕上。还有一组选项用来给每个条目附加信息，比如 -h 显示人类可读的大小、-p 显示权限、-F 给不同类型加标识符号、-f 显示完整路径。这些选项可以组合使用，按需要拼出一份信息量刚好的清单。

默认情况下，以点开头的隐藏文件不会列出，统计行也会照常显示。路径中带空格的目录名直接用引号包起来传给它即可。输出是纯文本的树形图，可以直接重定向保存，也可以交给分页工具慢慢查看。''',
    options: '''- `-L 层数`：只展开到指定的目录深度，超过这一层的子目录和文件不再往下显示，用来限制输出规模。例如 -L 1 只看当前目录的直接子项。

- `-d`：只显示目录，不列出普通文件，适合在文件很多时专门查看目录骨架。

- `-f`：在每个条目后面显示它的完整路径，而不只是名字，方便知道每一项在文件系统里的确切位置。

- `-a`：显示所有条目，包括默认被隐藏的以点开头的文件和目录，例如各种点点配置文件。

- `-h`：以人类可读的方式显示每个条目的大小，会自动换算成带 K、M 等单位的写法，比原始字节数直观。

- `-I 模式`：排除名称匹配指定通配符模式的条目，模式要用引号包起来。例如 -I "*.log" 会把所有日志文件从结果中去掉。

- `-o 文件`：把树形结果写入指定文件而不是输出到终端，屏幕上不会打印内容，适合先生成清单再慢慢查看。

- `-p`：在每个条目前面显示它的权限位，例如 -rw-r--r-- 或 drwxr-xr-x，首位的横线代表普通文件、d 代表目录。

- `-F`：给条目附加类型标识，目录后面加斜杠，可执行文件后面加星号，符号链接后面加 @，这样不用额外信息也能分辨类型。

- `-s`：显示每个条目的大小，单位是字节，和 -h 的人类可读形式相对，适合需要精确数字的场合。

- `--noreport`：省略末尾的目录和文件统计行，只保留树形内容本身。

- `--help`：显示帮助信息后退出，列出所有可用选项的说明。

- `--version`：显示版本号后退出，用来确认当前使用的工具版本。''',
    examples: '''下面这些示例基于同一个目录结构，列出的第一份完整树形图就是后续示例的基准。

**列出当前目录的树状结构**

不带任何参数时，tree 从当前目录开始递归列出所有内容，并在末尾给出统计。这里假设当前目录里有若干文件和三个子目录。

```bash
tree
```

输出：

```
.
├── README.md
├── app.sh
├── data
│   ├── config.json
│   └── notes.txt
├── dir
│   └── file.txt
└── docs
    └── guide.md

3 directories, 6 files
```

逐项看这棵树：开头的点代表当前目录本身；├── 表示该项后面还有同级内容，└── 表示该项是同级最后一个；带 │ 的竖线说明父级下面还有后续条目。最后的统计行 3 directories, 6 files 表示列出了 3 个目录和 6 个文件，当前目录这个根本身不计入统计。

**限制显示的目录深度**

用 -L 1 只展开一层，子目录里的文件不再往下显示，适合先大致看看有哪些顶层条目。

```bash
tree -L 1
```

输出：

```
.
├── README.md
├── app.sh
├── data
├── dir
└── docs

3 directories, 2 files
```

这里 data、dir、docs 作为目录被列出但没有展开，所以文件只剩 README.md 和 app.sh 两个。

**只显示目录**

加上 -d 后普通文件被过滤掉，只留下目录层级，用来查看目录骨架。

```bash
tree -d
```

输出：

```
.
├── data
├── dir
└── docs

3 directories
```

三个子目录都被列出，因为它们内部没有其他子目录，所以没有更深层级。

**显示隐藏文件**

默认不列出的以点开头的隐藏文件，用 -a 后也会出现在树里，并且排在最前面。

```bash
tree -a
```

输出：

```
.
├── .gitignore
├── README.md
├── app.sh
├── data
│   ├── config.json
│   └── notes.txt
├── dir
│   └── file.txt
└── docs
    └── guide.md

3 directories, 7 files
```

多出来的 .gitignore 就是隐藏文件，文件总数也从 6 增加到 7。

**显示每个条目的完整路径**

用 -f 后，每个条目后面都跟着从当前目录算起的完整路径，而不只是名字。

```bash
tree -f
```

输出：

```
.
├── ./README.md
├── ./app.sh
├── ./data
│   ├── ./data/config.json
│   └── ./data/notes.txt
├── ./dir
│   └── ./dir/file.txt
└── ./docs
    └── ./docs/guide.md

3 directories, 6 files
```

例如 ./data/config.json 表明这个文件位于当前目录下的 data 子目录里。

**以人类可读方式显示大小**

用 -h 后每个条目前面会显示大小，超过一定数值自动换算成带 K 的单位，更便于阅读。

```bash
tree -h
```

输出：

```
.
├── [1.2K]  README.md
├── [ 345]  app.sh
├── [  83]  data
│   ├── [ 256]  config.json
│   └── [1.1K]  notes.txt
├── [  40]  dir
│   └── [  12]  file.txt
└── [  60]  docs
    └── [ 890]  guide.md

3 directories, 6 files
```

方括号里的就是大小，1.2K 和 1.1K 是换算后的写法，345、256 这些则是不足一千字节时直接显示的字节数，目录同样会显示自身大小。

**显示每个条目的权限**

用 -p 后每个条目前面会带上权限位，开头的短横线表示普通文件，d 表示目录。

```bash
tree -p
```

输出：

```
.
├── [-rw-r--r--]  README.md
├── [-rwxr-xr-x]  app.sh
├── [drwxr-xr-x]  data
│   ├── [-rw-r--r--]  config.json
│   └── [-rw-r--r--]  notes.txt
├── [drwxr-xr-x]  dir
│   └── [-rw-r--r--]  file.txt
└── [drwxr-xr-x]  docs
    └── [-rw-r--r--]  guide.md

3 directories, 6 files
```

app.sh 的权限是 -rwxr-xr-x，开头带 x 说明它可执行；data、dir、docs 开头的 d 说明它们是目录。

**给条目加类型标识**

用 -F 后不同类型会带不同的后缀，目录后面加斜杠，可执行文件后面加星号。

```bash
tree -F
```

输出：

```
.
├── README.md
├── app.sh*
├── data/
│   ├── config.json
│   └── notes.txt
├── dir/
│   └── file.txt
└── docs/
    └── guide.md

3 directories, 6 files
```

app.sh* 末尾的星号表示它可执行，data/、dir/、docs/ 末尾的斜杠表示它们是目录。

**排除匹配的文件**

用 -I 加通配符模式可以把不想看的条目排除掉，这里排除所有以 .txt 结尾的文件。

```bash
tree -I "*.txt"
```

输出：

```
.
├── README.md
├── app.sh
├── data
│   └── config.json
├── dir
└── docs
    └── guide.md

3 directories, 4 files
```

notes.txt 和 file.txt 被排除，所以文件数从 6 降到 4，而 dir 目录本身仍在，只是变成了空目录显示。

**把结果写入文件**

用 -o 把树形结果保存到文件，终端上不会打印任何内容，之后再用其他方式查看这个文件。

```bash
tree -o tree.txt
cat tree.txt
```

输出：

```
.
├── README.md
├── app.sh
├── data
│   ├── config.json
│   └── notes.txt
├── dir
│   └── file.txt
└── docs
    └── guide.md

3 directories, 6 files
```

第一行命令静默执行并把内容写进 tree.txt，cat 读出的正是刚才那份完整树形图。

**组合使用只显示目录与完整路径**

选项可以叠加，-d 加 -f 就只列目录并且带上各自路径。

```bash
tree -d -f
```

输出：

```
.
├── ./data
├── ./dir
└── ./docs

3 directories
```

既过滤掉了文件，又给每个目录显示了完整路径。''',
  ),
  LinuxCommand(
    name: 'truncate',
    category: CategoryId.file,
    function: '把文件缩减或扩展到指定的大小',
    basicUsage: '''```bash
truncate [选项] 文件...
```

truncate 的作用是把一个文件的长度调整到你指定的数值，它直接改动文件元数据里记录的大小，而不是像编辑文本那样逐字节去重写内容。如果新长度比原来小，文件尾部超出部分就被截掉，那些数据找不回来；如果新长度比原来大，文件就被拉长，新增的部分读出来全是零字节。整个过程不依赖文件原本是什么类型，普通文件、日志、镜像文件都能处理，而且即便文件正在被别的程序打开，调整也能生效。

指定大小主要靠 -s。直接给一个数字表示字节数，例如 -s 100 就是把文件定为一百字节。数字后面可以带单位，K、M、G 分别表示一千零二十四、一百零四万八千五百七十六、十亿多字节，写成 KB、MB、GB 则按一千进制换算，写大小写时心里要有这根弦。如果数字前带加号或减号，含义就变成相对调整，+10 表示在当前长度上再加十字节，-10 表示缩短十字节，这比先算好目标值再填进去省事。文件不存在时 truncate 会把它创建出来，除非你加了 -c，那样它遇到不存在的文件就放弃处理。

扩展文件时有一个很容易被忽略的重要细节：新增的那一段并不会真的在磁盘上铺满零，而是形成一个稀疏文件。文件系统只是记录"从这里到那里都是零"，实际数据块并没有分配，只有当你往里面真正写入内容时才会占用磁盘空间。所以一个用 -s 1G 撑出来的文件，用 ls 看大小是十亿字节，用 du 看占用却可能是零。这种特性让创建大容量占位文件变得又快又省空间，非常适合用来做镜像、测试或预分配。

另外两个选项改变了大小的解释方式。-r 让你指定一个参考文件，truncate 会把目标文件的大小设成和参考文件一样，省去手动查大小的步骤。-o 则把 -s 后面的数字理解成输入输出块的数量而不是字节数，每块的大小取决于文件系统的块大小，常见是四千零九十六字节，所以两个块就是八千一百九十二字节。理解这两点之后，配合 stat 或 ls 查看结果，就能准确地把文件调整到任何需要的长度。''',
    options: '''- `-s 大小`、`--size=大小`：设置文件的目标大小。可以直接给字节数，也可以带 K、M、G 等单位；数字前加 + 或 - 表示在当前长度上增减，例如 +10 为增加十字节、-10 为减少十字节。这是最核心的选项。

- `-o`、`--io-blocks`：把 -s 后面的大小按输入输出块的个数来解释，而不是按字节。每块的字节数由文件系统决定，常见为 4096，因此 -o -s 2 在常见环境下得到 8192 字节。

- `-r 参考文件`、`--reference=参考文件`：把目标文件的大小设成参考文件的大小，适合需要让若干文件长度一致的场景，不必先手动查出具体数值。

- `-c`、`--no-create`：当目标文件不存在时不创建它，直接跳过。这样 truncate 只调整已有文件，不会在磁盘上凭空生成一个新文件。

- `--`：表示选项到此结束，其后的参数即使以减号开头也一律当作文件名处理。

- `--help`：显示命令的帮助信息后退出，其中列出所有选项的简要说明。

- `--version`：显示命令的版本号后退出，用来确认当前使用的工具版本。''',
    examples: '''**把文件设为指定的字节数**

先写一行文字，再用 -s 把文件缩短到五个字节，多出来的部分被截掉。

```bash
echo "hello world" > sample
truncate -s 5 sample
cat sample
```

输出：

```
hello
```

原内容是 hello 加一个空格再加 world，共十二字节，截断到五字节后只剩下 hello。

**清空文件内容**

把大小设为 0 是清空文件最利落的做法，文件本身还在，只是长度归零。

```bash
echo "some data" > log.txt
truncate -s 0 log.txt
stat -c \u0027%n %s\u0027 log.txt
```

输出：

```
log.txt 0
```

大小字段为 0，说明内容已被清空，但日志文件这个路径依然存在，可以继续往里写。

**按相对量扩展文件**

-s 后面的数字带加号时表示在当前长度上增加，不必先算出目标长度。

```bash
echo "12345" > num
truncate -s +10 num
stat -c \u0027%s\u0027 num
```

输出：

```
15
```

文件原有五个字节，增加十字节后变成十五字节，新增的十字节读出来都是零。

**按相对量缩减文件**

减号表示从当前长度里扣掉指定字节数。

```bash
truncate -s 15 num
truncate -s -5 num
stat -c \u0027%s\u0027 num
```

输出：

```
10
```

先把文件定为十五字节，再减少五字节，最终长度为十字节。

**使用 K 和 M 单位**

-s 支持带单位的写法，这里用 M 直接把文件大小设成一兆。

```bash
truncate -s 1M big
ls -lh big
```

输出：

```
-rw-r--r-- 1 user user 1.0M Nov 22 10:00 big
```

ls -h 把字节数换算成易读的 1.0M，对应的实际大小是一百零四万八千五百七十六字节。

**扩展产生的是稀疏文件**

这是理解 truncate 的关键例子：用 ls 看文件大小很大，用 du 看实际占用却几乎为零。

```bash
truncate -s 1G sparse.bin
ls -lh sparse.bin
du -h sparse.bin
```

输出：

```
-rw-r--r-- 1 user user 1.0G Nov 22 10:00 sparse.bin
0	sparse.bin
```

逐行看：ls 报告的是文件表面的长度，达到十亿字节左右；du 报告的却是真正占用的磁盘块，这里几乎为零。两者相差如此之大，是因为扩展出来的部分并没有分配数据块，文件系统只记录了这段区间应当读作零，只有当你真的往里写入数据时才会逐渐占用空间。

**按输入输出块数指定大小**

-o 让 -s 的数字以块为单位计算，块大小随文件系统而定，常见是 4096 字节。

```bash
truncate -o -s 2 blockfile
stat -c \u0027%s\u0027 blockfile
```

输出：

```
8192
```

在每块四千零九十六字节的环境下，两个块正好是八千一百九十二字节；若文件系统块大小不同，结果会按比例变化。

**用参考文件设定大小**

-r 把目标文件的大小直接对齐到参考文件，无需手工查出具体字节数。

```bash
truncate -s 4321 reference.bin
truncate -r reference.bin target.bin
stat -c \u0027%n %s\u0027 reference.bin target.bin
```

输出：

```
reference.bin 4321
target.bin 4321
```

两个文件的大小完全一致，说明 target.bin 成功复制了参考文件的长度。

**不创建不存在的文件**

-c 让 truncate 遇到不存在的文件时放弃处理，而不是新建一个。

```bash
truncate -c -s 100 missing.bin
echo "退出码=\$?"
ls missing.bin
```

输出：

```
退出码=1
ls: cannot access \u0027missing.bin\u0027: No such file or directory
```

命令以失败状态返回，且文件没有被创建，ls 报告找不到它。

**文件不存在时自动创建**

不加 -c 时，指定的文件如果不存在就会被自动建出来，并设定到目标大小。

```bash
truncate -s 100 new.bin
ls -l new.bin
```

输出：

```
-rw-r--r-- 1 user user 100 Nov 22 10:00 new.bin
```

新文件被创建，大小恰好是一百字节，内容均为零。

**缩减会丢失尾部数据**

截断是不可逆的操作，超出新长度的尾部内容会被直接丢弃。

```bash
echo "abcdefghij" > text
truncate -s 4 text
cat text
```

输出：

```
abcd
```

原有十字节，截到四字节后只剩前四个字符，后面的内容无法恢复。

**与逐字节写入方式的功能区别**

truncate 与按字节写出数据的工具在"扩展文件"这件事上走的是两条路：前者只改长度元数据，扩展出的部分是稀疏的、几乎不占磁盘；后者会真的把数据一个个写进去，磁盘空间随之实打实地被消耗。来看同一目标大小的两种结果。

```bash
truncate -s 10M a.bin
dd if=/dev/zero of=b.bin bs=1M count=10 status=none
du -h a.bin b.bin
```

输出：

```
0	a.bin
10M	b.bin
```

两个文件表面大小都是十兆，但 du 显示 a.bin 几乎不占空间，而 b.bin 实打实占满十兆。差别来自功能本身：truncate 只把长度记成十兆、并未填充数据，dd 则把十兆的零真正写了进去。需要快速占位的场景用 truncate 更省时省空间，需要内容确实落盘的场景才用写入的方式，这一点只关乎功能取舍，与工具的来历无关。''',
  ),
];
