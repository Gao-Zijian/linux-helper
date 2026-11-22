# chgrp

## 功能

改变文件所属的用户组

## 基本用法

```bash
chgrp [选项] 属组 文件...
chgrp [选项] --reference=参考文件 文件...
```

chgrp 的职责非常专一：它只修改文件所属的用户组，绝不碰文件的属主，也不改动读、写、执行权限位。最直接的用法是 `chgrp 组名 文件`，执行后再用 `ls -l` 查看，输出的第四列（属组字段）就变成了新组名，而第三列属主保持原样。它一次可以接收多个文件，配合通配符也能批量处理，例如 `chgrp developers *.c` 会把当前目录下所有 C 源文件的属组改成 developers。属组名必须已经存在于系统中，可以用 `getent group 组名` 确认它是否可用；直接写数字 GID 也能被接受，但除非确实清楚编号对应关系，否则用组名更稳妥。

谁能成功执行是有严格限制的。普通用户必须同时满足两个条件：自己是文件的属主，并且已经是目标组的成员，才能把文件归到那个组。root 则不受这些限制，可以把任意文件的属组改成系统里存在的任意组。如果普通用户不是文件属主，或者虽然拥有文件却不属于目标组，命令会报 Operation not permitted。这种"只动组、权限有限"的设定，让 chgrp 成为普通用户在自己文件上做归属调整的安全手段。

处理目录树时加上 -R 可以递归操作，把目录本身以及其中所有文件和子目录的属组一起改掉，这在把整个项目目录交给某个工作组时很常见。因为递归会深入每一层，执行之前最好先用 `ls -lR` 看清范围，免得把不该动的文件也改了。想看到每个文件的处理结果用 -v，只想看到真正发生变化的用 -c，希望错误信息保持安静则用 -f，这几个选项经常和 -R 搭配使用。

如果不想手写组名，可以用 `--reference=参考文件` 让目标文件的属组照抄参考文件；`--from=旧属主:旧属组` 则提供条件式修改，只有当前归属与指定值匹配时才动手，这在脚本里做幂等操作很实用。符号链接方面，默认 chgrp 作用于链接指向的目标文件（等同于 --dereference），加 -h（--no-dereference）才会改链接自身的属组，而且只有在底层文件系统支持修改符号链接属组时才有效。递归遍历时还可以用 -H、-L、-P 控制是否跟随指向目录的符号链接，其中 -P 是默认行为。最后要记住，改属组本身不会改变任何权限位，如果组成员仍需要读写文件，可能还得相应调整权限或用 ACL 授权。

## 常用选项

- `-R`，`--recursive`：递归操作，把指定目录及其下所有文件、子目录的属组一起修改。用于整棵目录树换归属，例如把项目目录交给一个工作组。注意递归范围，必要时先用 -H、-L、-P 控制符号链接的处理方式。

- `-v`，`--verbose`：详细模式，对处理到的每一个文件都输出一行诊断信息，说明属组从什么改成了什么。适合在批量操作时确认命令确实覆盖了预期文件。

- `-c`，`--changes`：只报告实际发生了改动的文件，行为类似 -v 但更安静。当目标文件的属组本来就已经正确时不会有任何输出，特别适合脚本里减少噪音。

- `-f`，`--silent`，`--quiet`：抑制大多数错误信息。遇到不存在的文件或权限不足时不再打印报错，但命令的退出状态仍会反映失败，脚本中应据此判断结果。

- `-h`，`--no-dereference`：作用于符号链接本身，而不是它指向的文件。只在支持修改符号链接属组的系统上有效；与 -R 一起用可以避免改动链接目标那边的文件。

- `--dereference`：作用于每个符号链接指向的目标文件，而不是链接本身，这是默认行为。显式写出来主要用于抵消之前出现的 -h。

- `--reference=参考文件`：不指定组名，而是把每个目标文件的属组设成参考文件的属组。参考文件即使是符号链接也总会被解引用。适合批量对齐到某个样板文件。

- `--from=当前属主:当前属组`：只有当文件的当前属主和属组与这里给出的值匹配时才修改，某一项省略就表示该项不做匹配。用于精确限定改动范围，避免误伤归属已经变化的文件。

- `--no-preserve-root`：不把根目录 / 当作特例对待，这是默认情况。一般不要使用，除非你明确需要对 / 做递归操作。

- `--preserve-root`：对 / 进行递归操作时直接拒绝执行。虽然默认已经受保护，显式写出可以在脚本中强调这一安全约束，防止误写成 `chgrp -R 组 /`。

- `-H`：仅当命令行参数本身是指向目录的符号链接时才跟随它，递归时遇到的其他符号链接不跟随。和 -R 配合使用。

- `-L`：递归时跟随遇到的每一个指向目录的符号链接。范围最广，也可能因此改动链接目标处的文件，使用前要清楚链接指向哪里。

- `-P`：递归时不跟随任何符号链接，这是默认行为。最保守，通常也是最安全的选择。

- `--help`：显示命令的帮助信息并退出。

- `--version`：显示命令的版本信息并退出。

## 常用用法示例

**把单个文件的属组改成 staff 并用 ls -l 前后对比**

这是最基本的操作，注意属组字段（第四列）的变化，而属主字段（第三列）保持不动。

```bash
ls -l report.txt
chgrp staff report.txt
ls -l report.txt
```

输出：

```
-rw-r--r-- 1 alice dev   0 11月 22 10:00 report.txt
-rw-r--r-- 1 alice staff 0 11月 22 10:00 report.txt
```

第一行是修改前，第二行是修改后。逐字段看 `-rw-r--r-- 1 alice staff 0 ... report.txt`：首字符 `-` 表示普通文件，`rw-r--r--` 是权限，硬链接数为 1，`alice` 是属主，`staff` 是新的属组，`0` 是文件大小，最后是时间戳和文件名。可以看到只有属组由 dev 变成 staff，其余字段都没变。

**普通用户把自己文件的属组改到自己所属的组**

普通用户 alice 属于 developers 组，且拥有 note.txt，因此可以成功修改。

```bash
id
ls -l note.txt
chgrp developers note.txt
ls -l note.txt
```

输出：

```
uid=1000(alice) gid=1000(alice) 组=1000(alice),1001(developers)
-rw-rw-r-- 1 alice alice     12 11月 22 10:05 note.txt
-rw-rw-r-- 1 alice developers 12 11月 22 10:05 note.txt
```

id 的输出确认 alice 属于 developers，所以 chgrp 成功，属组从 alice 变成 developers。权限位 `rw-rw-r--` 和大小 12 都没有变化。

**普通用户不是目标组成员时修改失败**

alice 不是 root 组的成员，即使拥有文件也不能把属组改成 root。

```bash
chgrp root note.txt
```

输出：

```
chgrp: changing group of 'note.txt': Operation not permitted
```

这说明普通用户只能在自己所属的组之间转移属组，不能把文件交给自己不属于的组；root 则不受此限制。

**递归修改整个目录树的属组**

-R 会把目录本身和所有子文件、子目录一起改掉。

```bash
chgrp -R developers /srv/project
ls -ld /srv/project
ls -l /srv/project/src/main.c
```

输出：

```
drwxr-xr-x 2 alice developers 4096 11月 22 10:10 /srv/project
-rw-r--r-- 1 alice developers  120 11月 22 10:10 /srv/project/src/main.c
```

目录和其中的源文件属组都变成了 developers。递归操作影响范围大，执行前确认路径正确。

**用 -v 查看每个文件的处理过程**

-v 会逐个文件输出改动详情，适合确认批量操作覆盖了哪些文件。

```bash
chgrp -v staff report.txt note.txt
```

输出：

```
changed group of 'report.txt' from dev to staff
changed group of 'note.txt' from alice to staff
```

每一行说明文件名以及属组从什么改成什么。

**用 -c 只报告真正发生变化的文件**

如果属组本来就已正确，-c 不会产生任何输出，便于脚本安静运行。

```bash
chgrp -c staff report.txt
chgrp -c staff report.txt
```

输出：

```
changed group of 'report.txt' from dev to staff
```

只有第一次真正改动时输出了一行，第二次因为属组已经是 staff 所以没有输出。

**用 -f 静默处理不存在的目标**

-f 会压掉大部分错误信息，但退出码仍然反映失败。

```bash
chgrp -f staff nosuchfile.txt
echo $?
```

输出：

```
1
```

屏幕上没有报错，但退出状态为 1 说明操作失败，脚本里应当检查这个返回值。

**用 -h 只改符号链接自身的属组**

默认情况下改的是链接指向的目标，-h 才会作用于链接本身。

```bash
ls -l link.txt
chgrp -h staff link.txt
ls -l link.txt
```

输出：

```
lrwxrwxrwx 1 alice alice 9 11月 22 10:12 link.txt -> target.txt
lrwxrwxrwx 1 alice staff 9 11月 22 10:12 link.txt -> target.txt
```

首字符 `l` 表示符号链接，改后链接自身的属组变成 staff，而 target.txt 的属组不受影响。此行为依赖文件系统是否支持修改符号链接属组。

**用 --reference 照抄参考文件的属组**

不需要写出组名，直接让目标文件与样板文件保持一致。

```bash
ls -l template.txt
chgrp --reference=template.txt report.txt
ls -l report.txt
```

输出：

```
-rw-r--r-- 1 alice staff 0 11月 22 10:15 template.txt
-rw-r--r-- 1 alice staff 0 11月 22 10:00 report.txt
```

参考文件 template.txt 的属组是 staff，于是 report.txt 的属组也被设成 staff。

**用 --from 做条件式修改**

只有当前属组匹配时才会改动，避免误伤其他文件。

```bash
chgrp --from=:dev staff report.txt
ls -l report.txt
```

输出：

```
changed group of 'report.txt' from dev to staff
-rw-r--r-- 1 alice staff 0 11月 22 10:00 report.txt
```

--from=:dev 表示属主任意、属组必须是 dev 才改。这里匹配成功，所以属组被改成 staff；若属组不是 dev 则什么都不做。

**一次修改多个文件的属组**

chgrp 可以接收多个文件参数，也可以用通配符展开。

```bash
chgrp staff a.txt b.txt c.txt
ls -l a.txt b.txt c.txt
```

输出：

```
-rw-r--r-- 1 alice staff 0 11月 22 10:20 a.txt
-rw-r--r-- 1 alice staff 0 11月 22 10:20 b.txt
-rw-r--r-- 1 alice staff 0 11月 22 10:20 c.txt
```

三个文件的属组都变成了 staff。

**用数字 GID 指定属组**

属组也可以用数字形式的 GID，系统会把它解析成对应的组名。

```bash
chgrp 1001 note.txt
ls -l note.txt
```

输出：

```
-rw-rw-r-- 1 alice developers 12 11月 22 10:05 note.txt
```

GID 1001 对应 developers 组，所以 ls -l 显示为 developers。若该 GID 没有对应组名，这里会直接显示数字 1001。

**递归时跟随符号链接目录（-L）**

-L 会跟随遇到的所有指向目录的符号链接，范围最广。

```bash
chgrp -RL developers /srv/project
```

这条命令会连符号链接目录指向的实际位置一起改，执行前务必确认这些链接指向何处，以免改动预期之外的文件。相对地，-P（默认）不跟随任何符号链接，-H 只在参数本身是符号链接目录时才跟随。

**用 --preserve-root 显式保护根目录**

该选项禁止对 / 做递归修改，虽然默认已受保护，显式写出更清晰。

```bash
chgrp -R --preserve-root staff /
```

输出：

```
chgrp: refusing to operate recursively on '/'
```

命令拒绝执行，避免了把整个系统的属组都改掉的灾难性后果。

**指定不存在的组名会失败**

属组必须事先存在于系统中，否则命令报错。

```bash
chgrp nosuchgroup note.txt
```

输出：

```
chgrp: invalid group: 'nosuchgroup'
```

遇到这种错误时，先用 `getent group 组名` 确认组是否存在，必要时由管理员创建该组。

**递归与详细模式结合使用**

-R 与 -v 搭配可以看到整棵目录树里每个文件的改动。

```bash
chgrp -Rv staff /srv/project
```

输出（节选）：

```
changed group of '/srv/project' from alice to staff
changed group of '/srv/project/src' from alice to staff
changed group of '/srv/project/src/main.c' from alice to staff
```

每一行对应一个被处理的文件或目录，便于核对递归操作是否覆盖了全部目标。
