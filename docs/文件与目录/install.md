# install

## 功能

把文件复制到指定位置并设置其权限和属主

## 基本用法

```bash
install [选项] 源文件 目标文件
install [选项] 源文件... 目标目录
install [选项] -d 目录...
```

install 在把文件放到目标位置的同时，把权限、属主这些属性一并设置好，一步到位。最简单的用法是给出源和目标，它会把源的内容复制过去，并按你指定的模式设置权限，例如 install -m 644 app.conf /etc/myapp/app.conf 会让目标文件具有 644 权限。如果只给文件名不给模式，install 默认使用 755，也就是所有者可读写执行、其他人可读可执行，这对脚本和程序来说通常正合适。目标如果是一个已存在的目录，源文件会以原名被放进去；多个源文件时最后一个参数必须是目录。

它还有两个很实用的本领。一是建目录：加上 -d 后，install 不再复制文件，而是把给出的每个名字都创建成目录，并顺手应用指定的权限，这在安装脚本里用来铺好目录结构非常方便。二是铺路径：-D 会在复制之前把目标路径中缺失的上级目录一层层建出来，再把源文件放到最终位置，省得你先手动 mkdir 一串目录。

属性设置是 install 的核心。-m 用八进制或符号形式指定权限，-o 和 -g 分别指定属主和属组，通常需要管理员权限才能真正改属主。-p 让复制过去的文件保留原来的修改时间。对于编译出来的可执行程序，-s 会在安装时剥掉符号表，让文件体积明显变小。这些属性都能在同一次调用里组合起来，非常适合写进 Makefile 或安装脚本，让软件装好之后权限和结构就是正确的。

覆盖方面，-v 会把每一步操作打印出来便于脚本执行时观察进度；-C 会比较源和目标的差异，内容完全相同就跳过不复制，避免无谓地刷新时间戳；-t 可以把目标目录提前写在选项里，适合源文件较多的场合。整个命令静默完成也不会有任何输出，是否成功可以通过退出码判断。

## 常用选项

- `-m 模式`：用八进制数字或符号形式设置目标文件的权限，例如 644 表示所有者可读写、其他人只读，755 则带执行位。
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
- `--`：表示选项结束，其后的参数即使以减号开头也按文件名处理。

## 常用用法示例

下面这些示例假设当前目录里有 app.conf、app.sh、a.txt、b.txt 等文件，以及一个已存在的 docs 目录。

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
install: creating directory '/opt/myapp'
install: creating directory '/opt/myapp/conf'
'app.conf' -> '/opt/myapp/conf/app.conf'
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
'a.txt' -> 'docs/a.txt'
'b.txt' -> 'docs/b.txt'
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
'app.conf' -> 'dest.conf'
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
stat -c '%y %n' app.conf dest.conf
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

dest.conf 是本次安装的新版本，带波浪号的 dest.conf~ 则是被替换下来的旧文件，需要回退时可以直接用它。
