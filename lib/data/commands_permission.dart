import '../models/command.dart';

final List<LinuxCommand> permissionCommands = [
  LinuxCommand(
    name: 'chgrp',
    category: CategoryId.permission,
    function: '改变文件所属的用户组',
    basicUsage: '''```bash
chgrp [选项] 属组 文件...
chgrp [选项] --reference=参考文件 文件...
```

chgrp 的职责非常专一：它只修改文件所属的用户组，绝不碰文件的属主，也不改动读、写、执行权限位。最直接的用法是 `chgrp 组名 文件`，执行后再用 `ls -l` 查看，输出的第四列（属组字段）就变成了新组名，而第三列属主保持原样。它一次可以接收多个文件，配合通配符也能批量处理，例如 `chgrp developers *.c` 会把当前目录下所有 C 源文件的属组改成 developers。属组名必须已经存在于系统中，可以用 `getent group 组名` 确认它是否可用；直接写数字 GID 也能被接受，但除非确实清楚编号对应关系，否则用组名更稳妥。

谁能成功执行是有严格限制的。普通用户必须同时满足两个条件：自己是文件的属主，并且已经是目标组的成员，才能把文件归到那个组。root 则不受这些限制，可以把任意文件的属组改成系统里存在的任意组。如果普通用户不是文件属主，或者虽然拥有文件却不属于目标组，命令会报 Operation not permitted。这种"只动组、权限有限"的设定，让 chgrp 成为普通用户在自己文件上做归属调整的安全手段。

处理目录树时加上 -R 可以递归操作，把目录本身以及其中所有文件和子目录的属组一起改掉，这在把整个项目目录交给某个工作组时很常见。因为递归会深入每一层，执行之前最好先用 `ls -lR` 看清范围，免得把不该动的文件也改了。想看到每个文件的处理结果用 -v，只想看到真正发生变化的用 -c，希望错误信息保持安静则用 -f，这几个选项经常和 -R 搭配使用。

如果不想手写组名，可以用 `--reference=参考文件` 让目标文件的属组照抄参考文件；`--from=旧属主:旧属组` 则提供条件式修改，只有当前归属与指定值匹配时才动手，这在脚本里做幂等操作很实用。符号链接方面，默认 chgrp 作用于链接指向的目标文件（等同于 --dereference），加 -h（--no-dereference）才会改链接自身的属组，而且只有在底层文件系统支持修改符号链接属组时才有效。递归遍历时还可以用 -H、-L、-P 控制是否跟随指向目录的符号链接，其中 -P 是默认行为。最后要记住，改属组本身不会改变任何权限位，如果组成员仍需要读写文件，可能还得相应调整权限或用 ACL 授权。''',
    options: '''- `-R`，`--recursive`：递归操作，把指定目录及其下所有文件、子目录的属组一起修改。用于整棵目录树换归属，例如把项目目录交给一个工作组。注意递归范围，必要时先用 -H、-L、-P 控制符号链接的处理方式。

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

- `--version`：显示命令的版本信息并退出。''',
    examples: '''**把单个文件的属组改成 staff 并用 ls -l 前后对比**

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
chgrp: changing group of \u0027note.txt\u0027: Operation not permitted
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
changed group of \u0027report.txt\u0027 from dev to staff
changed group of \u0027note.txt\u0027 from alice to staff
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
changed group of \u0027report.txt\u0027 from dev to staff
```

只有第一次真正改动时输出了一行，第二次因为属组已经是 staff 所以没有输出。

**用 -f 静默处理不存在的目标**

-f 会压掉大部分错误信息，但退出码仍然反映失败。

```bash
chgrp -f staff nosuchfile.txt
echo \$?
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
changed group of \u0027report.txt\u0027 from dev to staff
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
chgrp: refusing to operate recursively on \u0027/\u0027
```

命令拒绝执行，避免了把整个系统的属组都改掉的灾难性后果。

**指定不存在的组名会失败**

属组必须事先存在于系统中，否则命令报错。

```bash
chgrp nosuchgroup note.txt
```

输出：

```
chgrp: invalid group: \u0027nosuchgroup\u0027
```

遇到这种错误时，先用 `getent group 组名` 确认组是否存在，必要时由管理员创建该组。

**递归与详细模式结合使用**

-R 与 -v 搭配可以看到整棵目录树里每个文件的改动。

```bash
chgrp -Rv staff /srv/project
```

输出（节选）：

```
changed group of \u0027/srv/project\u0027 from alice to staff
changed group of \u0027/srv/project/src\u0027 from alice to staff
changed group of \u0027/srv/project/src/main.c\u0027 from alice to staff
```

每一行对应一个被处理的文件或目录，便于核对递归操作是否覆盖了全部目标。''',
  ),
  LinuxCommand(
    name: 'chmod',
    category: CategoryId.permission,
    function: '改变文件的访问权限位',
    basicUsage: '''```bash
chmod [选项] 符号模式 文件...
chmod [选项] 八进制模式 文件...
chmod [选项] --reference=参考文件 文件...
```

chmod 用来改变文件的访问权限位，也就是决定谁可以读、写、执行某个文件或进入某个目录。它有两种表达模式的方式。符号模式的写法是 `[谁][操作符][权限]`：`谁` 用 u（属主）、g（同组用户）、o（其他用户）、a（所有用户，即 u+g+o）表示；操作符 `+` 表示在原有基础上添加权限，`-` 表示去掉权限，`=` 表示精确设置为指定权限并清掉没写出来的位；权限用 r（读）、w（写）、x（执行或对目录的搜索）、X（仅当对象是目录或已经有人有执行权时才加执行位）、s（setuid 或 setgid）、t（sticky）表示。多个改动可以用逗号隔开一次完成，例如 `chmod u+x,go-w file`。权限部分还可以只写一个 u、g 或 o，表示把另一类用户的权限复制过来，比如 `chmod g=u file` 让同组用户获得与属主相同的权限。如果省略"谁"，效果相当于对 a 操作，但 umask 中屏蔽掉的位不受影响。

数字模式用一个到四个八进制数字表示权限，每个位由 4（读）、2（写）、1（执行）相加得到。最常用的是三位数字，依次对应属主、同组、其他用户，例如 755 表示属主 rwx、同组 r-x、其他 r-x，644 表示属主 rw-、同组 r--、其他 r--。四位数字时，最前面那一位表示三个特殊权限：setuid 记为 4，setgid 记为 2，sticky 记为 1，所以 4755、2755、1755 分别是在 755 的基础上加上对应的特殊位。写三位数字时高位会按 0 处理，也就是不会设置特殊位；要显式清掉目录已有的 setuid/setgid 位，需写成四位如 0755，或用符号方式 `u-s,g-s`。

三个特殊权限的作用值得专门说明。setuid 位（符号 `u+s`，数字 4）设在可执行文件上时，程序运行时会以文件属主的身份执行，而不是以启动它的用户身份，典型的例子是 /usr/bin/passwd，普通用户运行它时临时获得 root 权限来改自己的密码；这个位一旦用在有漏洞或来路不明的程序上，会让攻击者借权属主提权，因此非常危险。setgid 位（符号 `g+s`，数字 2）设在可执行文件上时，程序以文件所属组的身份运行；设在目录上时，目录中新建的文件会自动继承目录的属组，而不是创建者的主组，这在多人协作共享目录里很方便，但也要注意组内成员都能写目录，可能互相覆盖文件。sticky 位（符号 `o+t`，数字 1）设在目录上时，即对目录有写权限的用户，也只能删除或改名自己拥有的文件，不能删别人的文件，/tmp 就是典型例子（权限 1777，显示为 drwxrwxrwt），它防止用户在公共目录里恶意删除他人文件；若其他用户没有执行位，sticky 会显示为大写 T。

理解 `ls -l` 的输出是用好 chmod 的基础。权限串一共 10 个字符：第 1 个字符表示文件类型，`-` 是普通文件、`d` 是目录、`l` 是符号链接、`c` 是字符设备、`b` 是块设备、`p` 是命名管道、`s` 是套接字；后面 9 个字符每 3 个一组，依次是属主、同组、其他用户的 r、w、x 权限，缺失的位置用 `-` 占位。例如 `-rwxr-xr--` 中首字符 `-` 表示普通文件，`rwx` 表示属主可读可写可执行，`r-x` 表示同组可读可执行但不可写，`r--` 表示其他用户只读。特殊位会占用相应组里 x 的位置：属主组的 x 变成 s 表示 setuid，同组的 x 变成 s 表示 setgid，其他组的 x 变成 t 表示 sticky。chmod 默认不会改变符号链接本身的权限，因为多数系统的 chmod 调用无法修改链接权限，而且符号链接的权限通常被忽略；命令行上明确列出的符号链接，chmod 会作用于它指向的文件，但递归遍历时遇到的符号链接会被跳过。''',
    options: '''- `-c`，`--changes`：只报告实际发生改动的文件，类似 -v 但更安静。权限本来就符合要求的文件不输出任何内容，适合脚本里减少噪音。

- `-f`，`--silent`，`--quiet`：抑制大多数错误信息。遇到不存在的文件或权限不足时不再打印报错，但退出状态仍反映失败，脚本中应据此判断结果。

- `-v`，`--verbose`：详细模式，对处理的每个文件输出一行信息，说明权限从什么改成了什么。适合在批量操作时核对覆盖范围。

- `--dereference`：作用于每个符号链接指向的目标文件，而不是链接本身。命令行上显式给出的符号链接默认就是按目标处理的，显式写出可使意图更明确。

- `-h`，`--no-dereference`：作用于符号链接本身，而不是它指向的目标。chmod 通常无法真正改变链接权限，此选项主要用于明确不改变目标文件的权限。

- `--no-preserve-root`：不把根目录 / 当作特例对待，这是默认情况。不要轻易使用，除非明确需要对 / 做递归操作。

- `--preserve-root`：对 / 递归操作时直接拒绝执行。虽然默认已受保护，显式写出可在脚本中强调这一安全约束。

- `--reference=参考文件`：不写出具体权限模式，而是把每个目标文件的权限设成参考文件的权限。参考文件即使是符号链接也总会被解引用，适合批量对齐到样板文件。

- `-R`，`--recursive`：递归操作，把指定目录及其下所有文件、子目录的权限一起修改。用于整棵目录树统一权限，执行前确认路径正确。

- `-H`：仅当命令行参数本身是指向目录的符号链接时才跟随它，递归中遇到的其他符号链接不跟随。这是 chmod 递归时的默认行为。

- `-L`：递归时跟随遇到的每一个指向目录的符号链接。范围最广，可能改动链接目标处的文件，使用前要清楚链接指向哪里。

- `-P`：递归时不跟随任何符号链接。最保守，适合只想改动真实目录结构的场合。

- `--help`：显示命令的帮助信息并退出。

- `--version`：显示命令的版本信息并退出。''',
    examples: '''**查看并逐位理解 ls -l 的权限串**

先看清权限串的每一位，才能准确写出 chmod 的模式。

```bash
ls -l script.sh
```

输出：

```
-rwxr-xr-- 1 alice developers 120 11月 22 10:00 script.sh
```

逐位解释 `-rwxr-xr--` 这 10 个字符：第 1 位 `-` 是文件类型，表示普通文件（目录是 d，符号链接是 l）；第 2 到 4 位 `rwx` 是属主 alice 的权限，可读、可写、可执行；第 5 到 7 位 `r-x` 是同组 developers 的权限，可读、可执行、不可写（写的位置是 `-`）；第 8 到 10 位 `r--` 是其他用户的权限，只读，不能写也不能执行。后面的 1 是硬链接数，alice 与 developers 是属主和属组，120 是字节数，最后是修改时间和文件名。

**用三位八进制数字设置基本权限**

755 是最常见的可执行程序权限。

```bash
chmod 755 script.sh
ls -l script.sh
```

输出：

```
-rwxr-xr-x 1 alice developers 120 11月 22 10:00 script.sh
```

755 拆开是 7、5、5：属主 7=4+2+1 即 rwx，同组 5=4+1 即 r-x，其他 5=4+1 即 r-x，所以权限串变成 rwxr-xr-x。

**用数字模式设置普通数据文件的权限**

644 适合不希望别人修改的普通文件。

```bash
chmod 644 note.txt
ls -l note.txt
```

输出：

```
-rw-r--r-- 1 alice developers 56 11月 22 10:02 note.txt
```

644 拆开是 6、4、4：属主 6=4+2 即 rw-，同组 4 即 r--，其他 4 即 r--，对应权限串 rw-r--r--。

**给所有用户增加执行权限**

符号模式里的 a 代表所有用户，`+x` 表示在原有基础上加执行位。

```bash
chmod a+x script.sh
ls -l script.sh
```

输出：

```
-rwxr-xr-x 1 alice developers 120 11月 22 10:00 script.sh
```

不管原来的执行位是什么状态，`a+x` 都会给属主、同组和其他用户都加上 x。

**只给属主添加执行权限**

用 u 限定只改属主。

```bash
chmod u+x note.txt
ls -l note.txt
```

输出：

```
-rwxr--r-- 1 alice developers 56 11月 22 10:02 note.txt
```

只有属主组多了 x，权限由 rw-r--r-- 变成 rwxr--r--，同组和其他用户不受影响。

**去掉同组和其他用户的写权限**

`go-w` 表示从 g 和 o 两类用户上去掉写权限。

```bash
chmod go-w shared.txt
ls -l shared.txt
```

输出：

```
-rw-r--r-- 1 alice developers 56 11月 22 10:04 shared.txt
```

原本可能是 rw-rw-rw-，去掉 g 和 o 的 w 后变成 rw-r--r--，属主的写权限保留。

**用等号精确设置权限**

`=` 会清除没写出来的位，适合把权限一次性定死。

```bash
chmod u=rwx,g=rx,o=r script.sh
ls -l script.sh
```

输出：

```
-rwxr-xr-- 1 alice developers 120 11月 22 10:00 script.sh
```

三个赋值用逗号分隔，结果严格等于 u=rwx、g=r-x、o=r--，没有列出的位（如 o 的 w 和 x）都被去掉。

**用等号去掉某类用户的全部权限**

等号后面不写任何权限，就表示清空该类用户的所有权限。

```bash
chmod o= secret.txt
ls -l secret.txt
```

输出：

```
-rw-r----- 1 alice developers 33 11月 22 10:06 secret.txt
```

其他用户三位全是 `-`，权限串变成 rw-r-----，只有属主和同组还能访问。

**复制某类用户的权限给另一类用户**

权限部分只写一个 u、g 或 o，表示复制该类用户的权限。

```bash
ls -l config.ini
chmod g=u config.ini
ls -l config.ini
```

输出：

```
-rw-r--r-- 1 alice developers 88 11月 22 10:08 config.ini
-rw-rw-r-- 1 alice developers 88 11月 22 10:08 config.ini
```

执行前属主权限是 rw-、同组是 r--，执行 g=u 后同组变成了与属主相同的 rw-，所以权限串由 rw-r--r-- 变成 rw-rw-r--。

**用大写 X 按条件添加执行权限**

X 只对目录或已经有人拥有执行位的文件添加执行权限，比小写 x 更安全。

```bash
chmod -R a+X /srv/project
```

执行后，目录都会被加上执行位（这样才能进入），而普通文本文件因为没有任何 x 位，不会被误加上执行权限；只有本来就可执行的文件才会让所有用户获得执行位。这比 `chmod -R a+x` 安全得多，后者会把目录下每个文件都变成可执行文件。

**用 setuid 位让程序以属主身份运行**

数字模式 4755 的首位 4 就是 setuid，符号模式写作 u+s。

```bash
chmod 4755 /usr/local/bin/mytool
ls -l /usr/local/bin/mytool
```

输出：

```
-rwsr-xr-x 1 root root 24680 11月 22 10:10 /usr/local/bin/mytool
```

权限串属主组的 x 位置变成了小写 s，表示 setuid 已生效，程序运行时会以属主 root 的身份执行。setuid 程序一旦有安全漏洞就可能被用来提权，务必只对自己编写或可信的程序设置，并定期审查系统中的 setuid 文件。

**用 setgid 位设置可执行文件的组身份**

数字模式 2755 的首位 2 是 setgid，符号模式写作 g+s。

```bash
chmod 2755 /usr/local/bin/teamtool
ls -l /usr/local/bin/teamtool
```

输出：

```
-rwxr-sr-x 1 alice developers 12000 11月 22 10:12 /usr/local/bin/teamtool
```

同组组的 x 位置变成 s，表示程序运行时以文件所属组 developers 的身份访问资源，常用于需要共享组权限的程序。若文件属主组不在用户的有效组或附加组中，chmod 可能会自动清除该位。

**给目录设置 setgid 位实现组继承**

目录上的 setgid 让新建文件自动继承目录的属组。

```bash
chmod g+s /srv/shared
ls -ld /srv/shared
```

输出：

```
drwxr-sr-x 2 alice developers 4096 11月 22 10:14 /srv/shared
```

权限串是 drwxr-sr-x，同组组的 x 位置变成 s。此后在这个目录里新建的文件属组会自动成为 developers，而不是创建者的主组，方便团队协作。注意所有组成员都能在目录里写文件，可能互相覆盖，需结合权限和 umask 一并考虑。

**给公共目录设置 sticky 位防止互删**

sticky 位让目录中用户只能删除自己的文件，/tmp 就是典型例子。

```bash
chmod 1777 /srv/public
ls -ld /srv/public
ls -ld /tmp
```

输出：

```
drwxrwxrwt 2 root root 4096 11月 22 10:16 /srv/public
drwxrwxrwt 1 root root 4096 11月 22 10:16 /tmp
```

权限串末位的小写 t 表示 sticky 已生效且其他用户有执行位。这样即使所有用户都能在目录里创建文件，也不能删除或改名属于别人的文件。若其他用户没有执行位，末位会显示为大写 T。

**三位数字与四位数字的特殊位对照**

同一个基础权限 755 加上不同特殊位会得到不同结果。

```bash
chmod 4755 file_a
chmod 2755 file_b
chmod 1755 file_c
ls -l file_a file_b file_c
```

输出：

```
-rwsr-xr-x 1 alice alice 0 11月 22 10:18 file_a
-rwxr-sr-x 1 alice alice 0 11月 22 10:18 file_b
-rwxr-xr-t 1 alice alice 0 11月 22 10:18 file_c
```

file_a 的属主 x 变成 s（setuid=4），file_b 的同组 x 变成 s（setgid=2），file_c 的其他 x 变成 t（sticky=1）。符号模式分别对应 u+s、g+s、o+t。

**清除已有的特殊位**

要清掉目录的 setuid/setgid，需用四位数字或符号方式显式去除。

```bash
chmod 0755 /srv/shared
ls -ld /srv/shared
```

输出：

```
drwxr-xr-x 2 alice developers 4096 11月 22 10:14 /srv/shared
```

对于目录，三位数字 755 可能保留原有的特殊位，所以这里写成四位 0755 明确清除；也可以用 `chmod u-s,g-s /srv/shared` 达到同样效果。

**递归修改整棵目录树的权限**

-R 会同时改动目录本身和其中的所有文件与子目录。

```bash
chmod -R 755 /srv/project
ls -ld /srv/project
ls -l /srv/project/src/main.c
```

输出：

```
drwxr-xr-x 2 alice developers 4096 11月 22 10:20 /srv/project
-rwxr-xr-x 1 alice developers  120 11月 22 10:20 /srv/project/src/main.c
```

目录和源文件都变成了 755。要更精细地只给目录加执行位、不给普通文件加，应配合大写 X 使用，如 `chmod -R a+X /srv/project`。

**用 -v 和 -c 观察改动**

-v 逐个输出，-c 只在真正变化时输出。

```bash
chmod -v 644 note.txt
chmod -c 644 note.txt
```

输出：

```
mode of \u0027note.txt\u0027 changed from 0755 (rwxr-xr-x) to 0644 (rw-r--r--)
```

第一行来自 -v，显示了权限从 0755 变成 0644；第二次用 -c 执行时因为权限已经是 0644，没有产生输出。

**用 --reference 对齐到参考文件的权限**

不用自己写模式，直接照抄样板文件。

```bash
ls -l template.txt
chmod --reference=template.txt config.ini
ls -l config.ini
```

输出：

```
-rw-r--r-- 1 alice staff 88 11月 22 10:22 template.txt
-rw-r--r-- 1 alice staff 88 11月 22 10:08 config.ini
```

参考文件 template.txt 的权限是 644，于是 config.ini 的权限也被设成 644。注意 --reference 只复制权限位，不复制属主和属组。

**用 -h 避免改动符号链接指向的目标**

默认处理命令行上的符号链接时会作用于它指向的文件，-h 则只针对链接本身。

```bash
ls -l link.txt
chmod -h 700 link.txt
ls -l link.txt
ls -l target.txt
```

输出：

```
lrwxrwxrwx 1 alice alice 9 11月 22 10:24 link.txt -> target.txt
lrwxrwxrwx 1 alice alice 9 11月 22 10:24 link.txt -> target.txt
-rw-r--r-- 1 alice alice 20 11月 22 10:24 target.txt
```

符号链接的权限位在多数系统上无法真正改变，所以 link.txt 显示为 lrwxrwxrwx，重要的是 target.txt 的权限保持 rw-r--r-- 没有被改动。''',
  ),
  LinuxCommand(
    name: 'chown',
    category: CategoryId.permission,
    function: '改变文件的属主和属组',
    basicUsage: '''```bash
chown [选项] [属主][:[属组]] 文件...
chown [选项] --reference=参考文件 文件...
```

chown 用来修改文件的属主，也可以顺带修改属组。它的核心写法围绕"属主:属组"这个组合展开：只写属主（如 `chown alice file`）就只改属主、属组不变；写成 `chown alice:staff file` 则属主和属组一起改；写成 `chown :staff file` 时属主留空、只改属组，效果等同于 chgrp；写成 `chown alice: file` 表示把属主改成 alice，同时把属组改成 alice 的登录组。冒号前后不能有空格，否则会被当成两个独立参数而出错。属主和属组既可以用名字，也可以用数字形式的 UID 和 GID，这在脚本里按编号处理文件时很方便。改动之后用 `ls -l` 查看，第三列是属主、第四列是属组，两列的变化一目了然。

权限限制是 chown 与 chgrp 最关键的区别：只有 root 能改变文件的属主。普通用户即使拥有文件，也不能把文件送给别人，因为这等于把自己的磁盘配额和责任转嫁出去；系统把这项能力保留给管理员。普通用户能做的只是用 chgrp 在自身所属的组之间调整属组。因此当普通用户执行带属主的 chown 时，通常会得到 Operation not permitted。只有 root（或通过 sudo 提权）才能执行 `chown alice file` 这类操作。

-R 选项让 chown 递归地修改目录及其下所有文件和子目录，这在迁移用户数据、重置项目归属时很常用。但它的风险也最大：一旦路径写错，比如把 /etc 或整个根目录树递归改掉，可能让系统服务因为文件属主异常而无法启动，造成难以恢复的破坏。执行前务必用 `ls -ld` 确认目标路径，并考虑先用 -v 在小范围试运行。与 chgrp 一样，-v 显示每个文件的处理过程，-c 只报告实际改动，-f 抑制大部分错误输出，这些选项常与 -R 搭配以便观察和排错。

符号链接方面，chown 默认作用于链接指向的目标文件（--dereference），加 -h（--no-dereference）才改链接自身，且只在文件系统支持时生效。递归时还可用 -H、-L、-P 决定是否跟随指向目录的符号链接，默认是 -P 不跟随。不方便写出具体属主属组时，可以用 `--reference=参考文件` 让目标照抄参考文件的归属；`--from=旧属主:旧属组` 则提供条件式修改，只有当前归属匹配才动手，适合脚本做幂等操作。还要注意，改变属主或属组本身不会改动权限位，如果需要控制访问，仍要配合 chmod 或 ACL。''',
    options: '''- `-R`，`--recursive`：递归操作，把指定目录及其下所有文件、子目录的属主和属组一起修改。用于整棵目录树换归属，风险较大，执行前确认路径正确，并可用 -H、-L、-P 控制符号链接的处理。

- `-v`，`--verbose`：详细模式，对处理的每个文件输出一行信息，说明属主和属组从什么改成了什么。适合在批量操作时核对覆盖范围。

- `-c`，`--changes`：只报告真正发生改动的文件，类似 -v 但更安静。目标归属本来就正确时不输出任何内容，适合脚本里减少噪音。

- `-f`，`--silent`，`--quiet`：抑制大多数错误信息。遇到不存在的文件或权限不足时不再打印报错，但退出状态仍反映失败，脚本中应据此判断结果。

- `-h`，`--no-dereference`：作用于符号链接本身而非其指向的目标。只在支持修改符号链接归属的系统上有效；与 -R 一起用可避免改动链接目标处的文件。

- `--dereference`：作用于符号链接指向的目标文件，而不是链接本身，这是默认行为。显式写出主要用于抵消之前的 -h。

- `--from=当前属主:当前属组`：只有文件的当前属主和属组与这里给出的值匹配时才修改，任一项省略就表示该项不做匹配。用于精确限定改动范围，避免误伤归属已变化的文件。

- `--reference=参考文件`：不写出具体属主属组，而是把每个目标文件的归属设成参考文件的归属。参考文件即使是符号链接也总会被解引用，适合批量对齐到样板文件。

- `--no-preserve-root`：不把根目录 / 当作特例对待，这是默认情况。不要轻易使用，除非明确需要对 / 做递归操作。

- `--preserve-root`：对 / 递归操作时直接拒绝执行。虽然默认已受保护，显式写出可在脚本中强调这一安全约束。

- `-H`：仅当命令行参数本身是指向目录的符号链接时才跟随它，递归中遇到的其他符号链接不跟随。和 -R 配合使用。

- `-L`：递归时跟随遇到的每一个指向目录的符号链接。范围最广，可能改动链接目标处的文件，使用前要清楚链接指向哪里。

- `-P`：递归时不跟随任何符号链接，这是默认行为。最保守，通常也是最安全的选择。

- `--help`：显示命令的帮助信息并退出。

- `--version`：显示命令的版本信息并退出。''',
    examples: '''**只改文件的属主，并用 ls -l 对比**

只写属主时，属组保持不变。注意 ls -l 第三列（属主）的变化。

```bash
ls -l app.conf
chown alice app.conf
ls -l app.conf
```

输出：

```
-rw-r--r-- 1 root root 0 11月 22 10:00 app.conf
-rw-r--r-- 1 alice root 0 11月 22 10:00 app.conf
```

第一行是修改前，第二行是修改后。逐字段看 `-rw-r--r-- 1 alice root 0 ... app.conf`：首字符 `-` 表示普通文件，`rw-r--r--` 是权限，硬链接数为 1，`alice` 是新的属主，`root` 是保持不变的属组，`0` 是文件大小，之后是时间戳和文件名。可以看到只有属主从 root 变成 alice，属组仍是 root。

**同时修改属主和属组**

用"属主:属组"的写法一次改掉两项。

```bash
chown alice:staff app.conf
ls -l app.conf
```

输出：

```
-rw-r--r-- 1 alice staff 0 11月 22 10:00 app.conf
```

属主字段（第三列）是 alice，属组字段（第四列）是 staff，两项都按指定值改变，权限位 `rw-r--r--` 不受影响。

**只改属组（等同于 chgrp）**

冒号前留空就只改属组，属主不变。

```bash
chown :dev app.conf
ls -l app.conf
```

输出：

```
-rw-r--r-- 1 alice dev 0 11月 22 10:00 app.conf
```

属主仍是 alice，属组变成了 dev，效果与 `chgrp dev app.conf` 相同。

**属主后带冒号表示改用该用户的登录组**

写成"属主:"（冒号后为空）会把属组设成该属主的登录组。

```bash
chown bob: report.txt
ls -l report.txt
```

输出：

```
-rw-r--r-- 1 bob bob 0 11月 22 10:03 report.txt
```

bob 的登录组是 bob，所以属主和属组都变成了 bob。这比手写 `bob:bob` 更不容易出错。

**用数字 UID 和 GID 指定归属**

属主和属组都可以用数字编号，适合脚本按 ID 处理。

```bash
chown 1000:1001 data.txt
ls -l data.txt
```

输出：

```
-rw-r--r-- 1 alice developers 0 11月 22 10:05 data.txt
```

UID 1000 对应 alice、GID 1001 对应 developers，所以 ls -l 显示为 alice developers。若某个编号没有对应的名字，该列会直接显示数字。

**普通用户不能改变文件属主**

只有 root 能改属主，普通用户即使拥有文件也会失败。

```bash
chown bob report.txt
```

输出：

```
chown: changing ownership of \u0027report.txt\u0027: Operation not permitted
```

这条命令通常需要 root 或 sudo 执行，例如 `sudo chown bob report.txt`。

**普通用户不能把文件送给别人**

即使文件是自己的，普通用户也不能把它转给其他用户。

```bash
chown bob ~/myfile.txt
```

输出：

```
chown: changing ownership of \u0027/home/alice/myfile.txt\u0027: Operation not permitted
```

系统不允许普通用户转出文件，这是为了防止逃避磁盘配额和责任归属；普通用户只能改用 chgrp 在所属组之间调整。

**递归修改目录树的归属及其风险**

-R 会改动目录下所有内容，用途广但风险高。

```bash
chown -R alice:developers /srv/project
ls -ld /srv/project
ls -l /srv/project/src/main.c
```

输出：

```
drwxr-xr-x 2 alice developers 4096 11月 22 10:10 /srv/project
-rw-r--r-- 1 alice developers  120 11月 22 10:10 /srv/project/src/main.c
```

目录和其中的文件都改成了 alice:developers。务必确认路径，绝不要对 /etc、/usr 或 / 这样的系统目录草率执行 -R，否则可能导致系统服务异常。

**用 -v 查看每个文件的改动**

-v 逐个输出处理结果，便于核对批量操作。

```bash
chown -v alice:staff app.conf
```

输出：

```
changed ownership of \u0027app.conf\u0027 from root:root to alice:staff
```

一行说明文件名以及归属从什么改成了什么。

**用 -c 只报告真正变化的文件**

归属本来就正确时，-c 不产生输出，适合脚本安静运行。

```bash
chown -c alice:staff app.conf
chown -c alice:staff app.conf
```

输出：

```
changed ownership of \u0027app.conf\u0027 from root:root to alice:staff
```

只有第一次真正改动时输出一行，第二次没有变化所以静默。

**用 -f 静默处理错误**

-f 压掉大部分报错，但退出码仍反映结果。

```bash
chown -f alice nosuchfile.txt
echo \$?
```

输出：

```
1
```

屏幕没有报错，但退出状态为 1 表明操作失败，脚本应检查返回值。

**用 -h 只改符号链接自身**

默认改的是链接目标，-h 才作用于链接本身。

```bash
ls -l link.txt
chown -h alice:staff link.txt
ls -l link.txt
```

输出：

```
lrwxrwxrwx 1 root  root  9 11月 22 10:12 link.txt -> target.txt
lrwxrwxrwx 1 alice staff 9 11月 22 10:12 link.txt -> target.txt
```

首字符 `l` 表示符号链接，改后链接自身归属变成 alice:staff，而 target.txt 不受影响。此行为依赖文件系统是否支持修改符号链接归属。

**用 --reference 照抄参考文件的归属**

不用手写属主属组，直接对齐到样板文件。

```bash
ls -l template.txt
chown --reference=template.txt app.conf
ls -l app.conf
```

输出：

```
-rw-r--r-- 1 alice staff 0 11月 22 10:15 template.txt
-rw-r--r-- 1 alice staff 0 11月 22 10:00 app.conf
```

参考文件 template.txt 的归属是 alice:staff，于是 app.conf 的归属也被设成 alice:staff。

**用 --from 做条件式修改**

只有当前归属匹配时才改动，避免误伤其他文件。

```bash
chown --from=root:root alice:staff app.conf
ls -l app.conf
```

输出：

```
changed ownership of \u0027app.conf\u0027 from root:root to alice:staff
-rw-r--r-- 1 alice staff 0 11月 22 10:00 app.conf
```

--from=root:root 要求当前属主为 root、属组为 root 才改。这里匹配成功；若归属已不是 root:root 则什么都不做。

**用 --preserve-root 显式保护根目录**

禁止对 / 递归修改，虽然默认已保护，显式写出更清晰。

```bash
chown -R --preserve-root alice /
```

输出：

```
chown: refusing to operate recursively on \u0027/\u0027
```

命令拒绝执行，避免把整个系统的文件归属都改成 alice 的灾难性后果。

**一次修改多个文件的归属**

chown 可接收多个文件参数，也可用通配符展开。

```bash
chown alice:staff a.txt b.txt c.txt
ls -l a.txt b.txt c.txt
```

输出：

```
-rw-r--r-- 1 alice staff 0 11月 22 10:20 a.txt
-rw-r--r-- 1 alice staff 0 11月 22 10:20 b.txt
-rw-r--r-- 1 alice staff 0 11月 22 10:20 c.txt
```

三个文件的属主和属组都统一改成了 alice:staff。递归时若需决定是否跟随符号链接目录，可加上 -H、-L 或 -P（默认 -P 不跟随）。''',
  ),
  LinuxCommand(
    name: 'chroot',
    category: CategoryId.permission,
    function: '把进程的根目录切换到指定目录',
    basicUsage: '''```bash
chroot [选项] 新根目录 [命令 [参数 ...]]
```

chroot 把一条命令的运行环境"搬进"指定目录，让这个目录在命令眼中变成整个文件系统的根，也就是 /。最常见的写法是 chroot /mnt/sysroot /bin/bash：命令里的 /bin/bash 不再是宿主系统上的 /bin/bash，而是 /mnt/sysroot/bin/bash，进来之后你敲 ls / 看到的是 /mnt/sysroot 里面的内容，完全看不到外面系统的文件。如果不指定命令，chroot 会尝试运行目标环境里的 /bin/sh -i，也就是一个交互式 shell。

它有两个典型用途。一是在一个隔离的目录树里构建或测试环境，比如在 /mnt/sysroot 中装好一套最小系统，进去安装软件、验证配置，而不会污染正在运行的系统。二是系统出故障无法启动时，用 Live 光盘把硬盘上的系统挂载到 /mnt/sysroot，再 chroot 进去修复引导程序、重设密码或回滚配置。

要让它成功，目标目录必须是一套"能独立运行"的环境：至少要有要执行的程序，以及这个程序依赖的动态链接库、必要的配置文件和设备节点。只建一个空目录然后 chroot 进去运行 bash，几乎一定失败，因为 bash 本身和它依赖的库都不在里面。这也是为什么 chroot 常和包管理器的"安装到指定根目录"功能配合使用，先用包管理器把基础系统装进目标目录，再进去操作。

执行 chroot 需要 root 权限，普通用户会得到 Operation not permitted 的错误。进入以后用 exit 或 Ctrl+D 就能回到原来的环境。退出码也值得留意：chroot 自身失败返回 125，命令找到了但无法调用返回 126，命令根本找不到返回 127，其他情况返回命令自己的退出状态。''',
    options: '''- `--groups=组列表`：指定命令运行时的附加组，多个组用逗号分隔，例如 --groups=1001,1002。组可以用名称或数字 GID 表示，名称必须能在当前系统的用户数据库中解析。

- `--userspec=用户:组`：指定运行命令时使用的用户和组，两者都可以用名称或数字 ID，中间用冒号分隔，例如 --userspec=1000:1000 或 --userspec=nobody:nogroup。省略组时使用该用户的主组。名称的解析在进入 chroot 之前完成。

- `--skip-chdir`：默认切换根目录后会把工作目录改成新的 /，加上该选项则跳过这一步，保留原来的工作目录。当新根目录恰好就是当前目录时，可以避免不必要的目录切换。

- `--help`：显示帮助信息并退出。

- `--version`：显示版本信息并退出。

chroot 改变的是进程视野中的根目录，并不是一个安全边界。留下来的 root 权限仍然在目标环境里有效，理论上可以设法逃出 chroot 并访问外面的文件系统，例如通过打开的文件描述符、挂载操作或特定 ioctl 来完成；因此绝不能把 chroot 当作隔离不可信代码的手段。它与容器和虚拟机有本质区别：容器在 chroot 式根目录隔离之外还组合了命名空间、控制组、能力限制和 seccomp 等多层机制，虚拟机则进一步隔离内核；chroot 只换了根目录这一项，进程仍然共享宿主的内核、网络、进程空间、用户权限和系统调用接口。需要真正隔离时应使用容器或虚拟机技术，而不是单纯的 chroot。''',
    examples: '''**进入目标目录构成的隔离环境**

最常见的用法是把一个目录当作新的根系统，并在其中启动 bash。

```bash
sudo chroot /mnt/sysroot /bin/bash
```

输出：

```
root@host:/#
```

提示符中的路径变成 /，说明在命令眼中 /mnt/sysroot 已经成为根目录；此后所有的路径都从这个新根开始解析。退出时用 exit 或 Ctrl+D。

**失败：目标环境里没有要执行的命令**

如果目录是空的或程序没有安装进去，chroot 本身能切换根目录，但 exec 命令会失败。

```bash
sudo chroot /mnt/sysroot /bin/bash
```

输出：

```
chroot: failed to run command \u0027/bin/bash\u0027: No such file or directory
```

退出码是 127，表示命令找不到。解决方法是用包管理器把基础系统和 bash 安装到 /mnt/sysroot 中，确认 /mnt/sysroot/bin/bash 确实存在再试。

**失败：程序在但依赖的动态库缺失**

即使二进制文件存在，目标环境缺少它链接的共享库时也无法运行。

```bash
sudo chroot /mnt/sysroot /bin/bash
```

输出：

```
/bin/bash: error while loading shared libraries: libtinfo.so.6: cannot open shared object file: No such file or directory
```

退出码同样是 127，但错误来自动态链接器而不是 chroot。需要把缺失的库及其依赖一同复制到目标环境的 /lib 或 /lib64 中，可用 ldd 在宿主上查看 bash 依赖哪些库。

**不指定命令时运行默认 shell**

省略命令时，chroot 会尝试执行目标环境中的 /bin/sh -i。

```bash
sudo chroot /mnt/sysroot
```

若目标环境里有 /bin/sh，会直接进入交互式 shell；若没有，则输出 chroot: failed to run command \u0027/bin/sh\u0027: No such file or directory，退出码为 127。

**在隔离环境中执行单条命令**

不需要交互时可以直接给出命令和参数，执行完自动返回原环境。

```bash
sudo chroot /mnt/sysroot /bin/echo hello
```

输出：

```
hello
```

echo 来自目标环境而不是宿主系统；输出的 hello 说明命令在隔离环境中正常运行。

**确认根目录已经改变**

进入后用 pwd 和 ls 观察，可以直观看到现在处于新环境中。

```bash
sudo chroot /mnt/sysroot /bin/sh -c \u0027pwd; ls /\u0027
```

输出：

```
/
bin
dev
etc
home
lib
proc
sys
usr
```

第一行 / 是当前工作目录，也是新的根；后面各行是目标环境根目录下实际存在的条目，看不到宿主系统的目录，证明隔离已经生效。

**指定运行命令的用户和组**

用 --userspec 可以让命令在隔离环境中以非 root 身份运行。

```bash
sudo chroot --userspec=1000:1000 /mnt/sysroot /bin/sh -c \u0027id\u0027
```

输出：

```
uid=1000 gid=1000 groups=1000
```

uid 和 gid 都是 1000，说明身份已按 --userspec 指定。这里用数字 ID 避免解析问题；写名称时须保证该用户能在当前系统中解析到，因为解析发生在 chroot 之前。

**为命令指定附加组**

用 --groups 在 --userspec 之外追加多个附加组，组之间用逗号分隔。

```bash
sudo chroot --userspec=1000:1000 --groups=1001,1002 /mnt/sysroot /bin/sh -c \u0027id\u0027
```

输出：

```
uid=1000 gid=1000 groups=1000,1001,1002
```

groups 字段列出了主组 1000 以及通过 --groups 加入的 1001 和 1002；若名称在目标环境中不存在，id 只能显示数字而不显示组名。

**跳过切换工作目录**

--skip-chdir 让 chroot 之后保留原工作目录，适合新根目录就是当前目录的场景。

```bash
cd /mnt/sysroot
sudo chroot --skip-chdir . /bin/true
```

该命令没有输出，退出码为 0。/bin/true 来自目标环境，说明命令已在新根下执行；由于指定了 --skip-chdir，chroot 没有额外执行切换到 / 的动作。

**查看帮助信息**

-h 的替代选项 --help 会列出 chroot 支持的全部选项。

```bash
chroot --help
```

输出包括用法行和 --groups、--userspec、--skip-chdir、--help、--version 的说明，末尾还会提示 chroot 的退出码含义：125 表示自身失败，126 表示命令无法调用，127 表示命令找不到。

**查看版本信息**

--version 显示程序版本，可用于确认不同发行版上的行为差异。

```bash
chroot --version
```

输出：

```
chroot (GNU coreutils) 9.1
```

第一行是程序和版本；后面通常还有版权声明和许可证信息，因版本而异。

**普通用户执行被拒绝**

chroot 系统调用要求相应权限，普通用户无法成功。

```bash
chroot /mnt/sysroot /bin/bash
```

输出：

```
chroot: cannot change root directory to \u0027/mnt/sysroot\u0027: Operation not permitted
```

退出码是 125，表示 chroot 命令本身失败。需要以 root 身份或通过 sudo 执行。

**用退出码区分失败原因**

根据退出码可以快速判断问题出在切换根目录还是命令本身。

```bash
sudo chroot /no/such/dir /bin/bash; echo \$?
```

输出：

```
chroot: cannot change root directory to \u0027/no/such/dir\u0027: No such file or directory
125
```

125 说明失败发生在 chroot 切换根目录这一步，原因是目录不存在；若是 126 则说明命令找到了但没有执行权限或格式不对，若是 127 则是命令或依赖库找不到。

**利用 chroot 修复无法启动的系统**

系统引导损坏时，可以从 Live 环境挂载原系统再进入修复。

```bash
sudo mount /dev/sda1 /mnt/sysroot
sudo chroot /mnt/sysroot /bin/bash
passwd root
grub-install /dev/sda
exit
```

mount 把原系统根目录挂到 /mnt/sysroot，chroot 进入其中，后续两条命令作用于原系统本身而不是 Live 环境，最后 exit 返回。由于 chroot 不是安全边界，这种操作完全继承宿主内核的能力，务必确认挂载的是目标系统而不是错误的磁盘。

**退出隔离环境**

在交互式 chroot shell 中用 exit 返回原来的环境。

```bash
sudo chroot /mnt/sysroot /bin/bash
exit
whoami
```

输出：

```
root@host:/# exit
exit
alice
```

最后一行 alice 说明已经回到原用户。如果 chroot 时用了 --userspec 指定其他用户，返回的仍然是发起 chroot 的原用户，因为 chroot 只改变了子进程的根目录。''',
  ),
  LinuxCommand(
    name: 'getfacl',
    category: CategoryId.permission,
    function: '显示文件的访问控制列表 ACL',
    basicUsage: '''```bash
getfacl [-aceEsRLPtpndvh] 文件...
```

getfacl 用来查看某个文件或目录上设置的访问控制列表。传统的 Unix 权限只有属主、所属组、其他人三组，而 ACL 能在此基础上为指定的某个用户或某个组单独设定权限，getfacl 就是把这些更细致的权限设置完整地展示出来。你只要把文件路径交给它，例如 getfacl project，屏幕上就会列出这个文件的名称、属主、所属组，以及一条条权限条目。

它读取到的内容不只是"谁能读、谁能写"这么简单。输出里既包含对应传统权限的属主、属组、其他人这三个基本条目，也包含为具体用户和具体组额外添加的命名条目，还会单独列出一个叫 mask 的有效权限掩码。getfacl 默认会把名义权限和实际生效权限都呈现出来：当某条命名权限被 mask 压低时，它会在该行末尾用 #effective: 注释标出真正有效的权限，让你一眼看出设置的权限和最终能用的权限之间的差别。

对于目录，getfacl 还能显示默认 ACL。默认 ACL 不直接决定这个目录本身的访问，而是规定以后在这个目录里新建的文件和子目录该继承什么样的权限。带有 default: 前缀的条目就是默认 ACL，这在搭建多人协作共享目录时特别有用——你只需在父目录上设置一次，之后新建的文件自动带上合适的权限。要注意只有目录才能拥有默认 ACL，普通文件永远没有。

getfacl 的输出被设计成可以直接作为 setfacl 的输入，因此它常被用来做权限备份和迁移：先用 getfacl -R 把整个目录树的权限导出到文件，需要时在另一台机器上用 setfacl --restore 原样恢复。查看时也能按需筛选，比如只看访问 ACL、只看默认 ACL、隐藏表头、用数字代替用户名、递归列出子目录等等。如果所在文件系统不支持 ACL，getfacl 就退化成只显示传统权限位对应的那三条基本条目。还有一个前提是进程要对文件所在目录有搜索（执行）权限，才能读取到它的 ACL。''',
    options: '''- `-a`, `--access`：只显示文件的访问 ACL，也就是直接控制当前对象访问的那些条目。默认情况下 getfacl 会把访问 ACL 和默认 ACL 一起显示，加上这个选项后就只保留访问部分，默认 ACL 不再出现。

- `-d`, `--default`：只显示默认 ACL。默认 ACL 只有目录才有，它决定该目录下新建对象继承到的权限。如果对一个普通文件使用这个选项，因为普通文件没有默认 ACL，通常得不到默认条目。

- `-c`, `--omit-header`：省略注释表头，也就是每个文件输出开头那三行以 # 开头的 # file、# owner、# group 信息。当只需要纯粹的 ACL 条目、或者要把输出交给其他工具处理时，用它可以让结果更干净。

- `-e`, `--all-effective`：打印所有条目的有效权限注释，即使某条目的实际权限和它定义的权限完全相同也照常显示 #effective:。默认情况下只有两者不一致时才显示注释，这个选项用于强制把每一条的有效权限都标注出来。

- `-E`, `--no-effective`：完全不打印有效权限注释。当你只关心设置本身、不想看到 #effective: 这类补充说明时用它让输出更简洁，效果与 -e 正好相反。

- `-s`, `--skip-base`：跳过那些只有基本 ACL 条目的文件，也就是权限设置没有超出属主、属组、其他人这三组、没有任何扩展条目的文件。在递归查看一棵目录树时，用它可以只看真正做过 ACL 设置的对象。

- `-R`, `--recursive`：递归显示，把指定目录下所有文件和子目录的 ACL 都列出来，每个文件的输出之间用空行分隔。查看整个目录树的权限状况、或者做权限备份时经常配合重定向使用。

- `-L`, `--logical`：逻辑遍历，跟随指向目录的符号链接。默认行为是跟随命令行上直接给出的符号链接，但跳过在子目录中遇到的符号链接。这个选项只在配合 -R 递归时起作用，让递归过程把符号链接指向的内容也算进来。

- `-P`, `--physical`：物理遍历，不跟随符号链接，命令行上给出的符号链接参数也会被拒绝。对于路径参数，这个选项只作用于路径的最后一段，前面的路径成分仍然可能是符号链接。同样只在配合 -R 时有意义，与 -L 相互对立。

- `-t`, `--tabular`：改用表格形式输出，把访问 ACL 和默认 ACL 并排显示。因为被 mask 屏蔽而无效的权限会用大写字母显示，属主和属组条目的标签也会大写，便于快速定位受掩码影响的条目和基本的属主属组条目。

- `-p`, `--absolute-names`：保留文件名开头的斜杠，不把前导的 / 去掉。getfacl 默认会剥掉文件名前面的斜杠，当你要把输出原样交给 setfacl 恢复、需要保留完整绝对路径时就用它，这是 --absolute-names 的作用；在较早的版本里这一功能也曾以 --no-strip 的名字出现。

- `-n`, `--numeric`：以数字形式列出用户和组的 ID，而不是显示用户名和组名。当系统里没有对应的用户名、或者你需要看到确切的 UID/GID 数值时，用它可以避免名称解析带来的歧义。

- `-v`, `--version`：打印 getfacl 的版本号并退出，用于确认当前使用的工具版本。

- `-h`, `--help`：打印命令行选项的帮助说明后退出，忘记某个选项写法时可以查看。

- `--`：表示选项结束，其后的所有参数都被当作文件名处理，即使以减号开头也不会被误认成选项。需要查看名字以 - 开头的文件时用它消除歧义。

- `-`：如果文件名参数单独是一个减号，getfacl 会从标准输入读取文件列表，一行一个文件名。这样可以和 find 这类命令通过管道组合，批量查看一大批文件的 ACL。''',
    examples: '''**查看普通文件的基本 ACL**

对一个没有额外设置 ACL 的普通文件，输出只含三条基本条目，没有 mask 也没有注释。

```bash
getfacl notes.txt
```

输出：

```
# file: notes.txt
# owner: alice
# group: staff
user::rw-
group::r--
other::r--
```

这里属主 alice 可读写，staff 组成员和其他用户都只能读，对应传统的 644 权限。

**查看目录的完整 ACL 并逐行理解**

这是最典型的完整输出，包含命名用户、命名组、mask、有效权限注释和默认 ACL。

```bash
getfacl project/
```

输出：

```
# file: project/
# owner: alice
# group: dev
user::rwx
user:bob:rwx                #effective:r-x
group::r-x
group:guest:r-x
mask::r-x
other::r-x
default:user::rwx
default:user:bob:rwx        #effective:r-x
default:group::r-x
default:mask::r-x
default:other::---
```

逐行解释各字段的含义：

`# file: project/` 是文件（这里是目录）的名称，结尾的斜杠表明它是个目录。

`# owner: alice` 说明属主是 alice，即文件的所有者。

`# group: dev` 说明文件的所属组是 dev。

`user::rwx` 是属主条目，两个冒号之间为空表示它面向属主，alice 拥有读、写、执行全部权限。属主权限不受 mask 影响。

`user:bob:rwx #effective:r-x` 是为指定用户 bob 单独设置的条目。冒号之间写着 bob，说明它不是属主而是额外指定的用户。这里名义权限是 rwx，但行尾的 #effective:r-x 注释说明，经过 mask 限制后 bob 实际只能读和执行，写权限并没有真正生效。

`group::r-x` 是所属组的基本条目，dev 组成员拥有读和执行权限。

`group:guest:r-x` 是为指定组 guest 设置的条目，guest 组成员可读可执行。

`mask::r-x` 是有效权限掩码，它是所有命名用户、命名组以及属主组这些条目权限的上限，这些条目最终生效的权限要和一个个和 mask 取交集。正因为 mask 只有 r-x，bob 名义上的 w 权限被挡掉了，才出现了上面那行 #effective:r-x 注释。属主 user:: 和 other:: 这两类条目不受 mask 约束。如果 mask 设成 rwx，所有命名条目都不受限制，也就不会出现 effective 注释。

`other::r-x` 是其他人条目，既不是属主、也不属于上述组的用户可读可执行。

`default:user::rwx`、`default:user:bob:rwx #effective:r-x`、`default:group::r-x`、`default:mask::r-x`、`default:other::---` 这一组带 default: 前缀的条目构成默认 ACL。它们不直接影响当前目录的访问，而是规定以后在这个目录里新建的子文件和子目录要继承的权限：新建对象会拿到这里定义的属主、属组、指定用户 bob、掩码和其他人权限。其中 default:user:bob:rwx 同样被 default:mask::r-x 压低，所以也带 #effective:r-x 注释；default:other::--- 表示新建对象默认不给其他人任何权限。只有目录才能有默认 ACL，普通文件不会有这些行。

需要注意 #effective: 类注释只在该条目的实际权限与定义权限不同时才出现，这是 getfacl 的默认行为。

**省略表头只看条目**

用 -c 去掉开头三行注释，输出直接从 ACL 条目开始。

```bash
getfacl -c notes.txt
```

输出：

```
user::rw-
group::r--
other::r--
```

**只查看访问 ACL**

用 -a 明确只显示控制当前对象访问的条目，默认 ACL 被排除在外。

```bash
getfacl -a project/
```

输出：

```
# file: project/
# owner: alice
# group: dev
user::rwx
user:bob:rwx                #effective:r-x
group::r-x
mask::r-x
other::r-x
```

**只查看默认 ACL**

用 -d 只显示目录上设置的默认 ACL，便于确认新建文件会继承到什么权限。

```bash
getfacl -d project/
```

输出：

```
# file: project/
# owner: alice
# group: dev
default:user::rwx
default:user:bob:rwx        #effective:r-x
default:group::r-x
default:mask::r-x
default:other::---
```

**不显示有效权限注释**

用 -E 把 #effective: 这类注释全部去掉，只看条目本身定义的权限。

```bash
getfacl -E project/
```

输出：

```
# file: project/
# owner: alice
# group: dev
user::rwx
user:bob:rwx
group::r-x
group:guest:r-x
mask::r-x
other::r-x
default:user::rwx
default:user:bob:rwx
default:group::r-x
default:mask::r-x
default:other::---
```

对比前面的输出可以看到 bob 那行的 #effective:r-x 注释消失了，但权限实际上仍受 mask 限制，这个选项只是不显示说明而已。

**显示所有条目的有效权限**

用 -e 强制给每条都加上有效权限注释，即使它没有受到 mask 限制也会标注。

```bash
getfacl -e notes.txt
```

输出：

```
# file: notes.txt
# owner: alice
# group: staff
user::rwx               #effective:rwx
group::r--              #effective:r--
other::r--              #effective:r--
```

这里每个条目都被标注了 effective 值，没有差异的也照常显示，和默认的"仅在有差异时显示"形成对比。

**用数字 UID 和 GID 显示**

用 -n 把用户名和组名换成数值 ID，适合在用户数据库不一致或需要精确核对身份时使用。

```bash
getfacl -n notes.txt
```

输出：

```
# file: notes.txt
# owner: 1000
# group: 100
user::rw-
group::r--
other::r--
```

原来显示 alice 和 staff 的位置变成了 UID 1000 和 GID 100。

**保留绝对路径的前导斜杠**

默认情况下 getfacl 会去掉文件名开头的 /，用 -p（即 --absolute-names）可以保留完整绝对路径。

```bash
getfacl -p /etc/hosts
```

输出：

```
# file: /etc/hosts
# owner: root
# group: root
user::rw-
group::r--
other::r--
```

对比不带 -p 时第一行会是 `# file: etc/hosts`。在需要把输出原样交给 setfacl 恢复绝对路径时，保留前导斜杠很重要。

**递归查看整个目录树**

用 -R 列出目录及其所有子目录和文件的 ACL，各文件输出之间用空行分隔。

```bash
getfacl -R project/
```

输出（节选）：

```
# file: project/
# owner: alice
# group: dev
user::rwx
group::r-x
other::r-x

# file: project/report.txt
# owner: alice
# group: dev
user::rw-
user:bob:rw-
group::r--
mask::rw-
other::r--
```

输出中每个文件自成一段，中间隔一个空行；可以用重定向把整棵树的权限保存下来做备份。

**以表格形式并排显示**

用 -t 把访问 ACL 和默认 ACL 并排显示，被 mask 屏蔽的权限用大写标出，便于对照。

```bash
getfacl -t project/
```

输出大致如下：

```
# file: project/
# owner: alice
# group: dev
USER   rwx     user:bob rwx      GROUP  r-x     group:guest r-x     mask::r-x    other::r-x
USER   rwx     user:bob rwx      GROUP  r-x                         mask::r-x    other::---
```

受 mask 影响而无效的写权限会以大写形式提示，属主条目 USER 和属组条目 GROUP 也用大写显示，方便快速定位基本条目。实际排版会按终端宽度对齐。

**跳过只有基本 ACL 的文件**

在递归查看时用 -s 过滤掉没有做过 ACL 设置、只有三条基本条目的文件，让结果聚焦于真正扩展过的对象。

```bash
getfacl -R -s project/
```

输出中只会保留那些带命名用户、命名组或默认 ACL 的文件，普通的 644、755 文件被省略。

**递归时跟随符号链接**

用 -L 让递归过程跟随指向目录的符号链接，把链接指向的内容也纳入查看范围。

```bash
getfacl -R -L project/
```

这样子目录中遇到的符号链接所指目录也会被递归读取；不加该选项时这些链接会被跳过。

**递归时不跟随符号链接**

用 -P 让递归过程完全不跟随符号链接，命令行上直接给出的符号链接参数也会被拒绝。

```bash
getfacl -R -P project/
```

这与 -L 的行为相反，适合只想查看真实目录结构、避免顺着链接跑出去的场景。

**从标准输入批量读取文件列表**

文件名参数写成单独的减号时，getfacl 从标准输入逐行读取要查看的文件，可以和 find 组合使用。

```bash
find . -name "*.txt" | getfacl -
```

find 找到的每个 txt 文件路径都会传给 getfacl，依次输出各自的 ACL，段与段之间用空行分隔。当文件数量很多、无法一次列在命令行上时很实用。

**备份整棵目录树的权限**

把递归输出重定向到文件，就得到一份可以用 setfacl --restore 原样恢复的权限备份。

```bash
getfacl -R project/ > project.acl
```

生成的 project.acl 记录了每个文件的属主、所属组、权限和特殊位。日后执行 `setfacl --restore=project.acl` 即可把整套权限恢复回来，迁移目录或做灾备时非常有用；若需要保留绝对路径，记得加上 -p。''',
  ),
  LinuxCommand(
    name: 'setfacl',
    category: CategoryId.permission,
    function: '设置文件的访问控制列表 ACL',
    basicUsage: '''```bash
setfacl [-bkndRLPvh] [{-m|-x} acl_spec] [{-M|-X} acl_file] 文件...
```

setfacl 用来给文件和目录设置访问控制列表。传统权限只能区分属主、所属组和其他人，而 ACL 允许你在这个基础上为任意指定的用户或组单独授予或收回权限，setfacl 就是完成这种精细设置工具。最常用的写法是 setfacl -m 加上一条 ACL 规则再跟上文件名，例如 setfacl -m u:lisa:r file，意思是在 file 上给 lisa 增加读权限。

ACL 规则有固定的写法。u:用户名:权限 表示指定某个用户，u::权限 表示属主，g:组名:权限 表示指定某个组，g::权限 表示所属组，o:权限 表示其他人，m:权限 表示有效权限掩码。权限可以用 rwx 这样的字母组合，也可以用 4、2、1 相加得到的数字。规则里的用户名和组名也能写成对应的数字 ID，大写 X 表示仅当目标本身是目录、或已经对某个用户具有执行权限时才赋予执行位，这样批量处理时能避免给普通文件乱加执行权限。

修改和设置有两种层次。setfacl -m 只修改你提到的那些条目，其他已有的 ACL 条目保持不动，这是日常最安全、最常用的方式。而 --set 和 --set-file 是用一整套新规则整体替换原有 ACL，原有的扩展条目会被清掉，所以使用时要写全所有需要的条目。要删除某些条目用 -x，它只去掉指定的条目而保留其余；-b 则一次性删除所有扩展条目，只留下属主、属组、其他人这三条基本条目；-k 专门删除目录的默认 ACL。

默认 ACL 是 setfacl 的一个重要能力。加上 -d 后，所有操作都作用于默认 ACL，普通规则会被提升为默认规则，使得在该目录下新建的文件和子目录自动继承这些权限。典型做法是 setfacl -d -m u:lisa:rwx dir，让以后在 dir 里创建的东西都给 lisa 相应权限。注意只有目录才有默认 ACL，对普通文件设置默认规则是不允许的。

有一个贯穿始终的概念是 mask 掩码。只要 ACL 里出现了命名用户或命名组条目，就必须有一个 mask 来限定这些条目的权限上限。默认情况下 setfacl 会自动重算 mask，把它设为属主组、所有命名用户和命名组权限的并集；如果显式给出了 mask，就以给出的为准，除非再加 --mask 强制重算。加 -n 则不重算。理解这一点很关键：当你给某用户设置 rwx，随后又发现实际权限只有 r-x，多半就是 mask 在起作用，可以用 getfacl 查看被 #effective: 标注的真实权限。

使用 setfacl 有几个前提条件。所在文件系统必须支持 ACL，否则 setfacl 只能尽量用传统权限位去近似表示 ACL，并报错退出。只有文件属主和具有相应能力的进程（root）才能修改 ACL。另外，用 ls -l 查看时，权限字符串末尾如果出现一个加号，例如 -rw-rwxr--+，就表示该文件带有扩展 ACL，这是快速判断某个文件是否设置了 ACL 的常用方法；此时 ls -l 显示的属组那一位实际对应的是 mask，而不是单纯的属组权限。setfacl 读取 -M、-X 输入时接受 getfacl 的输出格式，因此配合掩码、备份与恢复可以完成整套权限的迁移。''',
    options: '''- `-m`, `--modify`：修改 ACL，只改动命令行给出的条目，其余已有条目保持不变。后面跟一条或多条以逗号分隔的 ACL 规则，规则中必须写明权限，例如 -m u:lisa:r,g:dev:rx。这是最常用、影响面最小的设置方式。

- `-M`, `--modify-file`：从文件或标准输入读取要修改的 ACL 规则，作用与 -m 相同，只是规则来源换成文件。读取时接受 getfacl 产生的格式，每行最多一条规则，# 号之后的内容被视为注释。写成 -M- 表示从标准输入读取。

- `-x`, `--remove`：删除指定的 ACL 条目，不影响其他条目。后面跟的是不带权限字段的条目，例如 -x u:lisa 或 -x g:dev。删除一个本来就不存在的条目并不会报错。删除后如果需要，setfacl 会自动补上必需的 mask 条目。

- `-X`, `--remove-file`：从文件或标准输入读取要删除的 ACL 条目，作用与 -x 相同。每行写一条不带权限的条目，同样兼容 getfacl 的输出，写成 -X- 表示从标准输入读取。

- `-b`, `--remove-all`：删除所有扩展 ACL 条目，只保留属主、属组、其他人这三条基本条目。执行后文件权限回到传统三组权限的状态，默认 ACL 也会被一并清掉。

- `-k`, `--remove-default`：删除目录的默认 ACL。如果本来就没有默认 ACL，不会给出警告。这个选项只针对默认 ACL，访问 ACL 不受影响。

- `-n`, `--no-mask`：不自动重算有效权限掩码。setfacl 默认会根据属主组和所有命名用户、命名组的权限并集重算 mask，加上这个选项后，除非你显式给出了 mask，否则 mask 保持原样。想让某条命名权限被现有 mask 限制住时会用到。

- `--mask`：强制重算有效权限掩码，即使命令行里已经显式给出了 mask 也照样重算。它与 -n 的作用相反，用来确保 mask 等于所有受影响条目权限的并集。

- `-d`, `--default`：让所有操作作用于默认 ACL。输入中的普通 ACL 规则会被提升为默认规则，而输入中原本带 default: 的条目会被丢弃并给出警告。默认 ACL 只对目录有意义，且会自动补齐缺失的默认属主、默认属组、默认其他人等基本条目。

- `--set`：用命令行给出的整套规则完整设置 ACL，替换掉原来的 ACL。与 -m 不同，这里给出的规则必须包含全部需要的条目，因为原有扩展条目会被清除。

- `--set-file`：从文件或标准输入读取整套规则来完整替换 ACL，作用与 --set 相同。它接受 getfacl 的输出，因此常与 getfacl 通过管道组合，把 A 文件的 ACL 原样复制到 B 文件，写成 --set-file=- 表示从标准输入读。

- `--restore`：从权限备份中恢复整套目录树的权限，这个备份通常由 getfacl -R 生成。若备份中含有属主、属组注释，setfacl 会尝试一并恢复；含有特殊位注释时会据此设置 setuid、setgid、粘滞位，否则清除这些位。它不能和除 -P、--test 之外的其他选项合用，文件名写成 - 表示从标准输入读取。

- `--test`：测试模式，不真正修改任何文件的 ACL，而是把设置后将会得到的 ACL 列出来。想先确认一条规则会产生什么效果、又不想真的改动文件时很有用。

- `-R`, `--recursive`：递归地把操作应用到指定目录下的所有文件和子目录。给整个项目目录批量授权时常用，但要注意它会影响目录下已有的每一个对象，不能和 --restore 合用。

- `-L`, `--logical`：逻辑遍历，跟随指向目录的符号链接。默认行为是跟随命令行上给出的符号链接而跳过子目录中遇到的符号链接；这个选项只在配合 -R 时起作用，不能和 --restore 合用。

- `-P`, `--physical`：物理遍历，不跟随符号链接，命令行上直接给出的符号链接参数会被拒绝。对于路径参数它只作用于最后一段，前面的路径成分仍可能是符号链接；可与 --restore 合用。

- `-v`, `--version`：打印 setfacl 的版本号并退出，用于确认当前工具版本。

- `-h`, `--help`：打印命令行选项的帮助说明后退出。

- `--`：表示选项结束，其后所有参数都当作文件名，即使以减号开头也不会被误认为选项。处理名字以 - 开头的文件时用它。

- `-`：如果文件名参数单独是一个减号，setfacl 从标准输入读取文件列表，一行一个路径，便于和其他命令通过管道组合批量处理。''',
    examples: '''**给指定用户增加读权限**

这是最基本的扩展 ACL 设置，在原有权限之外单独给 lisa 读权限。

```bash
setfacl -m u:lisa:r file.txt
getfacl -c file.txt
```

输出：

```
user::rw-
user:lisa:r--
group::r--
mask::r--
other::r--
```

原本只有三组基本条目，执行后多出了 user:lisa:r-- 这一命名用户条目，并自动生成了 mask::r-- 行。此时用 ls -l file.txt 会看到权限字符串末尾带了一个 + 号，表示存在 ACL。

**给指定用户读写执行权限**

setfacl -m u:用户名:rwx 文件 表示给这个指定的用户设置读、写、执行三项权限，用户名也可以是数字 UID。

```bash
setfacl -m u:bob:rwx project/
getfacl -c project/
```

输出：

```
user::rwx
user:bob:rwx            #effective:r-x
group::r-x
mask::r-x
other::r-x
```

这里虽然给 bob 设了 rwx，但输出里出现 #effective:r-x，说明实际生效的只有读和执行。原因是 mask 为 r-x，限制了所有命名用户和命名组的权限上限。想让 bob 真正拿到写权限，可以再把 mask 放开，例如 setfacl -m m::rwx project/。

**给指定组设置读和执行权限**

setfacl -m g:组名:r-x 文件 表示为这个组的所有成员单独设置读与执行权限，组名也可写成数字 GID。

```bash
setfacl -m g:dev:r-x project/
getfacl -c project/
```

输出：

```
user::rwx
group::r-x
group:dev:r-x
mask::r-x
other::r-x
```

多出的 group:dev:r-x 就是为 dev 组设置的命名组条目，dev 组成员因此获得读和执行权限。注意 mask 的值会自动重算成属主组和所有命名条目权限的并集。

**修改属主属组等基本条目并与 chmod 交互**

基本条目同样可以用 -m 直接修改，这和使用 chmod 改传统权限有对应关系。

```bash
setfacl -m u::rwx,g::r-x,o::--- file.txt
ls -l file.txt
```

输出：

```
-rwxr-----+ 1 alice staff 0 6月 22 10:00 file.txt
```

u:: 对应属主、g:: 对应属组、o:: 对应其他人。权限串末尾的加号说明文件带有 ACL。需要留意 chmod 与 ACL 的交互：当文件有扩展 ACL 时，chmod 改动属组那三位实际上改变的是 mask，而不是 group:: 条目本身，因为 ls -l 里属组那一位显示的是 mask 的值。所以执行 chmod g+w file.txt 会放开 mask，可能连带放开所有命名用户和组的写权限，这与没有 ACL 时的行为不同，改权限时要格外小心。

**删除指定用户的 ACL 条目**

setfacl -x u:用户名 文件 表示把这个指定用户的整条 ACL 规则移除，其他条目不受影响，也不需要写权限字段。

```bash
setfacl -x u:bob project/
getfacl -c project/
```

输出：

```
user::rwx
group::r-x
group:dev:r-x
mask::r-x
other::r-x
```

对比设置时的输出，user:bob:rwx 那一行已经消失，而 group:dev:r-x 等其他条目仍在。删除一个不存在的条目并不会报错。

**删除指定组的 ACL 条目**

用 -x 加 g:组名 可以移除为某个组单独设置的条目。

```bash
setfacl -x g:dev project/
getfacl -c project/
```

输出：

```
user::rwx
group::r-x
mask::r-x
other::r-x
```

group:dev:r-x 被删掉了。当再没有任何命名用户或命名组条目时，mask 条目通常也会随之消失，只留下三条基本条目。

**删除所有扩展 ACL 条目**

用 -b 一次性清掉所有扩展条目，让文件回到只有基本权限的状态。

```bash
setfacl -b file.txt
getfacl -c file.txt
```

输出：

```
user::rwx
group::r--
other::---
```

所有命名用户、命名组、mask 以及默认 ACL 都被清除，只剩属主、属组、其他人三条，ls -l 的权限串末尾也就不再有加号。

**删除目录的默认 ACL**

用 -k 只删除目录上的默认 ACL，访问 ACL 保持不变。

```bash
setfacl -k project/
getfacl -c project/
```

输出：

```
user::rwx
user:bob:rwx            #effective:r-x
group::r-x
mask::r-x
other::r-x
```

带 default: 前缀的那些行全部消失，但访问 ACL 里的 user:bob 条目仍在。若本来就没有默认 ACL，这条命令不会给出任何警告。

**设置默认 ACL 让子文件继承**

setfacl -d -m ... 目录 表示给目录设置默认 ACL，-d 让后面的规则作用于默认 ACL。

```bash
setfacl -d -m u:bob:rwx,g:dev:r-x project/
getfacl -c project/
```

输出：

```
user::rwx
group::r-x
other::r-x
default:user::rwx
default:user:bob:rwx    #effective:r-x
default:group::r-x
default:group:dev:r-x
default:mask::r-x
default:other::---
```

带 default: 前缀的条目就是默认 ACL，它们不直接控制当前目录的访问，而是规定以后在这个目录里新建的文件和子目录继承到的权限。注意 setfacl 会自动补齐默认属主、默认属组、默认其他人这些基本条目，并保证有命名条目时存在默认 mask。若要把现有访问 ACL 直接复制成默认 ACL，可以执行 getfacl --access project/ | setfacl -d -M- project/。

**从文件读取规则进行修改**

当规则较多或需要重复使用时，用 -M 把规则写进文件再读取。

```bash
cat acl.txt
```

```
u:bob:rw-
g:dev:r-x
```

```bash
setfacl -M acl.txt file.txt
getfacl -c file.txt
```

输出：

```
user::rw-
user:bob:rw-
group::r--
group:dev:r-x
mask::rw-
other::r--
```

-M 按文件中每行一条规则依次修改 ACL，效果等同于把这些规则用 -m 写在命令行上。写成 -M- 则从标准输入读取，因而能直接接收 getfacl 的输出。

**从文件读取条目进行删除**

-X 从文件中读取要删除的条目，每行写一条不带权限的规则。

```bash
cat remove.txt
```

```
u:bob
g:dev
```

```bash
setfacl -X remove.txt file.txt
getfacl -c file.txt
```

输出：

```
user::rw-
group::r--
other::r--
```

文件中列出的 bob 用户条目和 dev 组条目都被删除。和 -x 一样，这里不需要写权限字段，文件中 # 号之后的内容会被当作注释忽略。

**用 set 完整替换 ACL**

--set 用一整套规则整体替换原有 ACL，原有扩展条目会被清掉，因此要把需要的条目写全。

```bash
setfacl --set u::rw,u:bob:rw,g::r,o::- file.txt
getfacl -c file.txt
```

输出：

```
user::rw-
user:bob:rw-
group::r--
other::---
```

与 -m 只增删指定条目不同，--set 之后文件上只存在这次给出的这几条规则。如果原来还有别的命名用户条目，它们会被一并移除。

**把 ACL 从一个文件复制到另一个文件**

--set-file 接受 getfacl 的输出，配合管道可以原样把 A 的 ACL 套到 B 上。

```bash
getfacl file1 | setfacl --set-file=- file2
getfacl -c file2
```

输出：

```
user::rw-
user:lisa:r--
group::r--
mask::r--
other::r--
```

file2 的 ACL 变得和 file1 完全一致。写成 --set-file=- 表示从标准输入读取整套规则，这是备份与迁移权限的常用手法。

**递归给整个目录树授权**

用 -R 把设置应用到目录下的所有文件和子目录。

```bash
setfacl -R -m g:dev:r-X project/
```

给 dev 组授予读权限，并对目录以及本来就有执行权限的文件加上执行位。这里用大写的 X 而不是小写 x，能保证普通文件不会平白多出执行权限，而目录仍能获得执行位以便进入。执行后可用 getfacl -R project/ 检查整棵树的结果。

**用 mask 控制命名条目的实际权限**

mask 是所有命名用户、命名组和属主组条目权限的上限，直接改它能一次性收紧这些条目的实际权限。

```bash
setfacl -m m::rx file.txt
getfacl -c file.txt
```

输出：

```
user::rw-
user:bob:rw-            #effective:r--
group::r--
group:dev:r-x           #effective:r-x
mask::r-x
other::r--
```

把 mask 改成 r-x 后，bob 名义上的写权限被屏蔽，出现 #effective:r-- 注释；dev 组也被从 r-x 限制到只剩 r-x 中 mask 允许的部分。默认情况下 setfacl 会在修改命名条目后自动重算 mask，除非显式给出了 mask；加 -n 则不重算、保留原 mask，加 --mask 则即使显式给出 mask 也强制重算。另外，setfacl --test -m u:bob:rw file.txt 可以先预演结果而不真正改动文件。

**从备份恢复整套权限**

getfacl -R 导出的备份可以用 --restore 原样恢复，包含属主、属组、特殊位等信息。

```bash
setfacl --restore=project.acl
```

这条命令会按照 project.acl 中记录的内容恢复整棵目录树每个文件的属主、所属组、ACL 和 setuid、setgid、粘滞位，常用于迁移目录或灾难恢复。--restore 不能和其他选项混用，唯一的例外是 -P 和 --test；若备份来自绝对路径，导出时记得给 getfacl 加上 -p 以保留前导斜杠。''',
  ),
  LinuxCommand(
    name: 'su',
    category: CategoryId.permission,
    function: '切换当前用户身份并以目标用户执行命令',
    basicUsage: '''```bash
su [选项] [-] [用户名 [参数...]]
```

su 让你临时变成另一个用户来做事。最常见的场景是普通用户需要执行一次管理员操作：输入 su 回车，系统提示输入 root 的密码，验证通过后你就进入 root 的 shell，命令提示符从 \$ 变成 #，此后敲的每条命令都以 root 身份运行。注意这里要输入的是目标账号的密码——切换到 root 就输入 root 的密码，切换到 bob 就输入 bob 的密码，而不是你自己的密码。root 执行 su 切换到任何账号都不需要密码。事情做完以后输入 exit 或按 Ctrl+D，就退回原来的用户身份。

不带用户名时 su 默认切换到 root；指定用户名时就切换到该用户，用户名后面还可以跟上额外参数交给 shell 处理。关键区别在于那个短横线。单独写 su bob 时，系统只更换身份以及 HOME、SHELL（目标是普通用户时还包括 USER 和 LOGNAME），当前工作目录保持不变，PATH 等其他环境变量也基本维持原样，这种新旧混合的环境有时会带来麻烦，比如找不到目标用户自己的命令，或者脚本误把原用户的家目录当成当前用户的家目录。写成 su - bob 则模拟一次真正的登录：先清空绝大部分环境变量，再重新初始化 HOME、SHELL、USER、LOGNAME 和 PATH，同时把工作目录切换到 bob 的家目录，并把 shell 作为登录 shell 启动。因为这种环境干净且可预测，日常使用强烈建议总是带上 -，或者写成等价的 -l、--login。

如果只是想用另一个身份跑一条命令而不想进入交互式 shell，可以用 -c 把命令交给目标 shell 执行，执行完立刻回到原身份，这在脚本里尤其方便。若目标账号的登录 shell 不合适，可以用 -s 指定另一个 shell，比如系统账号默认 shell 是 /sbin/nologin 时用 -s /bin/bash 临时进去排查问题。反过来，如果你希望连 HOME、SHELL、USER 这些变量都原封不动地保留下来，可以用 -m 或 -p，这在调试环境变量引起的差异时很有用，但它和 --login 是互斥的，同时给出时 --login 优先。

无论哪种方式，su 都通过 PAM 完成认证、账户与会话管理，失败的登录尝试会被记录。它还支持把整个会话放进伪终端（-P），以及通过 -g、-G 指定主组和附加组（仅 root 可用）等更细的控制。对脚本而言，最稳妥的习惯是写成 su - 用户名 -c \u0027命令\u0027 这样的完整形式，明确指定登录环境并限定要执行的命令，避免把不确定的环境带进提权后的会话。''',
    options: '''- `-c 命令`，`--command 命令`：把后面的命令通过 shell 的 -c 选项交给目标用户的 shell 执行，而不是进入交互式 shell。执行完命令后立即返回原用户。它会在新会话中运行，适合脚本中一次性提权执行任务。

- `-f`，`--fast`：给 shell 传递 -f 选项，也就是"快速启动"，让 shell 跳过读取启动配置文件。是否真的有效取决于所用 shell 的实现。

- `-g 组`，`--group 组`：指定切换后的主组，可以写组名也可以写数字 GID。这个选项只有 root 能用。

- `-G 组`，`--supp-group 组`：指定一个附加组，可以重复多次。只有 root 能用；如果没用 -g 指定主组，第一个附加组还会被当作主组。

- `-`，`-l`，`--login`：启动一个模拟真实登录的登录 shell。它会清空除 TERM、COLORTERM、NO_COLOR 以及 --whitelist-environment 指定变量之外的环境变量，重新初始化 HOME、SHELL、USER、LOGNAME 和 PATH，切换到目标用户的家目录，并把 shell 的 argv[0] 设为 - 以表明登录身份。这是最推荐的使用方式，单独一个 - 是它的简写。

- `-m`，`-p`，`--preserve-environment`：保留整个环境，不重新设置 HOME、SHELL、USER 和 LOGNAME。适合需要原样继承当前环境的调试场景。指定 --login 时该选项被忽略。

- `-P`，`--pty`：为会话创建一个伪终端，使切换后的会话与原终端隔离，缓解共享终端可能带来的终端注入风险，也便于把整个会话放到后台。当标准输入不是终端（比如管道）时，伪终端的回显会被关闭以免输出混乱。

- `-s shell`，`--shell shell`：用指定的 shell 代替目标用户在 passwd 中登记的登录 shell。shell 的选取按优先级依次为 --shell 指定的值、使用 --preserve-environment 时环境变量 SHELL 的值、目标用户 passwd 条目中的 shell、最后兜底的 /bin/sh。如果目标用户的 shell 是受限 shell（不在 /etc/shells 中），非 root 调用者指定的 --shell 和 SHELL 变量都会被忽略。

- `--session-command=命令`：与 -c 类似但不创建新会话。手册明确不推荐使用，因为共享终端会带来安全风险。

- `-T`，`--no-pty`：不创建伪终端，与 -P 作用相反。

- `-w 列表`，`--whitelist-environment 列表`：使用 --login 清空环境时，保留列表中用逗号分隔的环境变量不被清除。对 HOME、SHELL、USER、LOGNAME 和 PATH 无效，这几个变量总会被重新初始化。

- `-h`，`--help`：显示帮助信息并退出。

- `-V`，`--version`：显示版本信息并退出。

- `--`：选项结束标记，其后的参数不再按选项解析，一律当作用户名或传给 shell 的参数。当用户名以减号开头、或需要把带减号的参数原样传递时，用它消除歧义。

关于密码有一条必须记住的规则：切换到 root 需要输入 root 的密码，普通用户切换到另一个普通用户需要输入那个用户的密码，只有 root 切换到其他用户时才免密。退出切换后的 shell 用 exit 命令或直接按 Ctrl+D。su 通常返回所执行命令的退出状态；若命令被信号终止，则返回信号编号加 128；su 自身出错时返回 1，命令无法执行返回 126，命令找不到返回 127。''',
    examples: '''**切换到 root 并进入交互式 shell**

不带用户名和选项时默认切换到 root，会提示输入 root 的密码。

```bash
su
```

输出：

```
Password:
[root@host alice]#
```

正在输入密码时屏幕不会显示任何字符，这是正常现象。提示符由 \$ 变为 # 表示已获得 root 权限。

**以登录方式切换到 root**

带上 - 会模拟一次完整的登录，工作目录和环境变量都按 root 重新初始化。

```bash
su -
```

输出：

```
Password:
[root@host ~]#
```

提示符末尾从 alice 所在的目录变成 ~，说明工作目录已切到 root 的家目录 /root。

**对比带 - 与不带 - 的环境差异**

先在原用户下记录身份、目录和家目录，再分别用两种方式切换到 bob 观察变化。

```bash
whoami; pwd; echo \$HOME
su bob
whoami; pwd; echo \$HOME
exit
su - bob
whoami; pwd; echo \$HOME
exit
```

输出（输入 bob 密码后）：

```
alice
/home/alice
/home/alice
Password:
bob
/home/alice
/home/bob
Password:
bob
/home/bob
/home/bob
```

逐行看这个结果：切换前是 alice，工作目录和家目录都是 /home/alice；执行 su bob 后 whoami 变成 bob，但 pwd 仍是 /home/alice，说明不带 - 不会切换工作目录，而 HOME 已改成 /home/bob，说明 su 会重设 HOME；执行 su - bob 后 pwd 变成了 /home/bob，说明登录模式会切换到目标用户的家目录，HOME 仍是 /home/bob。两次切换都要求输入 bob 的密码，因为发起者是普通用户 alice。

**切换到指定普通用户**

切换到另一个普通用户时需要输入该用户的密码。

```bash
su bob
```

输出：

```
Password:
[bob@host alice]\$
```

提示符中的用户名变成 bob，但目录部分仍显示 alice，再次印证不带 - 时工作目录不变。

**用 -l 以登录方式切换到指定用户**

-l 与单独的 - 完全等价，只是写成单词形式更易读。

```bash
su -l bob
```

输出：

```
Password:
[bob@host ~]\$
```

目录显示为 ~，表示已经进入 bob 的家目录 /home/bob。

**用 --login 以登录方式切换到指定用户**

--login 是 -l 的长写法，适合在脚本中使用以便自解释。

```bash
su --login bob
```

输出：

```
Password:
[bob@host ~]\$
```

效果与 su - bob、su -l bob 相同。

**以另一个身份执行单条命令**

用 -c 让目标用户执行一条命令，执行完立即回到原身份，不会停留在新 shell 中。

```bash
su - root -c \u0027whoami\u0027
```

输出：

```
Password:
root
```

末尾的 root 是 whoami 的输出，说明命令确实以 root 身份运行；命令结束后提示符保持在原来的 alice 会话中。

**以登录环境执行多条命令**

把多条命令用分号串起来交给 -c，它们都在同一个目标 shell 中执行。

```bash
su - bob -c \u0027whoami; pwd; echo \$HOME\u0027
```

输出：

```
Password:
bob
/home/bob
/home/bob
```

三行依次是身份、工作目录和家目录，全部符合登录模式的预期。

**切换时指定要使用的 shell**

某些系统账号的登录 shell 被设为 /sbin/nologin，用 -s 可以临时指定 /bin/bash 进去检查。

```bash
su -s /bin/bash - www-data
```

输出：

```
www-data@host:/\$
```

当 www-data 本身不允许登录时，只有 root 才能用 -s 覆盖其默认 shell，普通用户这样指定会被忽略。

**保留当前环境切换用户**

用 -m 或 -p 让 HOME、SHELL、USER 等变量维持原值，便于对比环境差异。

```bash
su -m bob
```

输出：

```
[bob@host alice]\$
```

此时 USER 等变量仍是 alice 的值，可能导致某些程序判断出错，因此只建议用于排查问题，不要用于日常操作；若同时写了 --login，本选项会被忽略。

**用 -- 结束选项解析**

当用户名或后续参数以减号开头时，用 -- 告诉 su 后面不再是选项。

```bash
su -- bob
```

输出：

```
Password:
[bob@host alice]\$
```

这里 bob 被当作用户名处理；即使名字以减号开头也不会被误认成选项。

**root 免密切换到普通用户**

root 切换到任何账号都不需要输入密码，常用于服务维护。

```bash
su - bob
```

输出：

```
[bob@host ~]\$
```

注意整个过程中没有 Password: 提示，这与普通用户切换时形成对比。

**用 here document 向 su 传递多条命令**

把命令写进 here document 通过标准输入交给 su，适合在非交互脚本中批量执行。

```bash
su - root <<\u0027EOF\u0027
whoami
pwd
EOF
```

输出：

```
Password:
root
/root
```

密码验证后，两行命令依次执行；如果是 root 在调用则同样不会出现密码提示。

**退出切换后的 shell**

用 exit 结束当前身份并返回上一层用户，按 Ctrl+D 效果相同。

```bash
su - root
exit
whoami
```

输出：

```
Password:
[root@host ~]# exit
logout
alice
```

最后的 alice 说明已经回到原用户；每切换一层就需要退出一次，多层切换时要逐层 exit。

**查看 su 自身的版本**

用 -V 确认当前系统所用 su 的版本，排查选项差异时有用。

```bash
su -V
```

输出：

```
su from util-linux 2.38.1
```

不同版本的选项支持略有差异，例如伪终端相关的 -P、-T 只在较新版本中提供。

**用 -h 查看可用选项**

忘记选项写法时可以用 -h 快速查阅。

```bash
su -h
```

输出为一段选项摘要，列出 -c、-l、-m、-p、-s、-g、-G、-P、-w 等选项的简要说明，与手册页内容一致。''',
  ),
  LinuxCommand(
    name: 'sudo',
    category: CategoryId.permission,
    function: '以其他用户身份执行经过授权的命令',
    basicUsage: '''```bash
sudo [-选项] [变量=值 ...] [命令 [参数 ...]]
```

sudo 让被授权的用户以 root 或其他用户的身份运行命令。最简单的用法是在命令前面加上 sudo，例如 sudo whoami，系统会提示输入当前用户自己的密码——注意不是 root 的密码。验证通过后，whoami 就以 root 身份运行并输出 root。这一点是它使用起来最省心的地方：普通用户不需要知道 root 密码，只要自己的账号在授权名单里，并且能记住自己的密码，就能完成必要的管理操作。如果不加命令直接运行 sudo，则通常会在验证后启动一个 root shell。

授权谁可以运行什么由安全策略决定，默认策略读取 /etc/sudoers 以及 /etc/sudoers.d 目录下的文件。策略可以精确到"某个用户只能在某台主机上以某个用户身份运行某条命令"，因此 sudo 的默认行为是执行完一条命令就返回，而不是像登录那样一直停留在高权限状态。每次提权都会被记录到系统日志中，便于事后审计。命令必须以绝对路径写进配置，这样能避免 PATH 被篡改后执行到同名恶意程序。

认证成功后会留下一个时间戳缓存，默认在同一终端上保持 5 分钟，期间再次使用 sudo 通常无需重复输入密码；超时后需要重新认证。这个缓存按终端区分，不同终端会话互不影响。用 sudo -v 可以只刷新缓存而不执行命令，用 sudo -k 让当前会话的缓存失效，用 sudo -K 则清除该用户所有终端的缓存。如果要在脚本里避免卡在密码提示上，可以加 -n 让它在需要密码时直接报错退出。

sudo 还提供一些改变执行环境的手段：-u 指定以哪个用户身份运行，-g 指定主组，-i 模拟目标用户的登录 shell 并读取其登录配置，-s 启动一个 shell，-E 尽量保留当前环境，-e 以安全方式编辑文件。需要留意重定向的陷阱：sudo echo 文字 > 文件 中，只有 echo 以 root 运行，重定向是由原来的 shell 完成的，因此依然可能因为权限不足而失败，这种情况应改用 sudo tee 文件或把整条命令交给 shell -c 执行。''',
    options: '''- `-A`，`--askpass`：借助外部图形化助手读取密码，助手路径取自 SUDO_ASKPASS 环境变量或 sudo.conf 配置。适合没有终端的图形环境。

- `-B`，`--bell`：在密码提示时同时让终端响铃。使用 askpass 时此选项无效。

- `-b`，`--background`：把命令放到后台执行。sudo 无法用 shell 的作业控制管理它，多数交互式命令在后台也会失败，因此只适合无需终端输入的长时间任务。

- `-C 数字`，`--close-from=数字`：关闭所有编号大于或等于给定值的文件描述符，小于 3 的值不允许使用。是否可用受策略限制，sudoers 中需要开启 closefrom_override。

- `-D 目录`，`--chdir=目录`：在指定目录中运行命令，而不是当前目录。策略可以拒绝这种做法。

- `-E`，`--preserve-env`：请求安全策略保留当前环境。策略可以拒绝；若只想保留部分变量，可用长写法 --preserve-env=变量列表，列表用逗号分隔，该长写法可以重复多次。

- `-e`，`--edit`：不运行命令而是编辑文件，以 sudoedit 名字调用时会自动启用。sudo 会先把文件复制到临时位置，用普通用户权限编辑，完成后再写回原文件，比直接 sudo 文本编辑器更安全，因为编辑器本身仍以普通用户运行。

- `-g 组`，`--group=组`：以指定主组运行命令，可写组名或数字 GID（用 # 前缀）。

- `-H`，`--set-home`：把 HOME 设置为目标用户在 passwd 中登记的家目录。在 env_reset 关闭或环境被特殊定制时用它确保 HOME 正确。

- `-h`，`--help`：显示简短帮助并退出。

- `-h 主机`，`--host=主机`：若策略插件支持远程命令，则在指定主机上执行；sudoers 插件不支持远程命令。它也可以和 -l 搭配查询远程主机的权限。

- `-i`，`--login`：以目标用户的登录 shell 执行命令，读取登录相关的资源文件，并构造类似真实登录的环境。等价于 sudo -u 用户 -H shell -l 的效果，常用于需要完整登录环境的维护任务。

- `-K`，`--remove-timestamp`：删除该用户所有已缓存的凭据，不管来自哪个终端或父进程。它不能和命令或其他选项一起使用。

- `-k`，`--reset-timestamp`：不带命令时让当前会话的缓存凭据失效；与需要认证的命令或选项一起使用时，忽略并跳过缓存而不更新它。按终端分别记录，通常不会影响其他终端会话。

- `-l`，`--list`：列出调用用户在当前主机上的权限；重复写 -l 且策略支持时会给出更详细的格式。后面跟命令时用于检查该命令是否被允许，允许则显示命令的完整路径，不允许则以状态 1 退出。

- `-N`，`--no-update`：需要时仍会认证，但不更新缓存的凭据；与 -k 不同，已有的有效凭据会被使用。sudo -Nnv 常用来检测当前凭据是否有效或是否需要认证。

- `-n`，`--non-interactive`：完全不提示输入，需要密码时直接报错退出。非常适合脚本和自动化任务，避免卡在交互提示上。

- `-P`，`--preserve-groups`：保留调用者的组集合，而不是从目标用户的组重新初始化。

- `-p 提示`，`--prompt=提示`：自定义密码提示语，支持转义符 %H（完整主机名）、%h（短主机名）、%p（调用者用户名）、%U（目标用户）、%u（当前用户）和 %%（百分号本身）。

- `-R 目录`，`--chroot=目录`：在切换根目录后执行命令。该选项已废弃，未来版本会移除，新场景应直接使用 chroot 命令。

- `-S`，`--stdin`：把提示写到标准错误，从标准输入读取密码而不是从终端读取。便于把密码通过管道传入，但密码会出现在进程参数或脚本中，存在泄露风险，应谨慎使用。

- `-s`，`--shell`：运行 shell 而不是普通命令，shell 取自 SHELL 环境变量，未设置时取调用用户在 passwd 中登记的 shell。与 -i 不同，它不会构造完整的登录环境。

- `-T 超时`，`--command-timeout=超时`：为命令设置超时时间，策略可以限制该值或要求显式开启。

- `-U 用户`，`--other-user=用户`：与 -l 搭配，列出指定用户的权限而不是当前用户的。策略可能限制这种查询。

- `-u 用户`，`--user=用户`：以指定用户身份运行命令，默认是 root。用户可写名称，也可用带 # 前缀的数字 UID。

- `-V`，`--version`：显示 sudo 版本以及已配置插件的版本。

- `-v`，`--validate`：只更新缓存凭据，必要时要求认证，但不执行任何命令。默认可把 sudo 超时再延长 5 分钟。

- `--`：结束 sudo 选项解析，其后的选项都原样传给要执行的命令。当命令本身带有以减号开头的参数时必须用它分隔。

sudo 与 su 的定位不同：su 要求输入目标账号的密码并直接切换到该用户的 shell，切换后拥有该用户几乎全部权限；sudo 只需输入自己的密码，由 sudoers 精确规定谁能以谁的身份运行哪些命令，默认只执行一条命令并留下审计日志。sudoers 配置必须用 visudo 编辑，它会做语法检查，避免配错后无法提权。成功与失败的提权都会写入系统日志，Debian/Ubuntu 上常见于 /var/log/auth.log，RHEL 系常见于 /var/log/secure。默认情况下凭据缓存按终端保存 5 分钟，可用 sudo -v 刷新、sudo -k 失效当前终端、sudo -K 全部清除。''',
    examples: '''**以 root 身份执行单条命令**

在命令前加 sudo，验证当前用户密码后命令以 root 运行。

```bash
sudo whoami
```

输出：

```
[sudo] password for alice:
root
```

第一行是密码提示，要求输入的是 alice 自己的密码；第二行 root 是 whoami 的结果，说明提权成功。

**用 sudo 执行需要管理员权限的操作**

安装软件包、修改系统配置这类操作依赖 root 权限。

```bash
sudo apt update
```

输出：

```
[sudo] password for alice:
Hit:1 http://archive.ubuntu.com/ubuntu jammy InRelease
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
All packages are up to date.
```

依次是密码提示、命中的软件源、读取和解析软件包列表的过程，最后一行表示没有可更新的包。如果时间戳缓存仍有效，第一行密码提示不会出现。

**列出当前用户的 sudo 权限**

sudo -l 显示本机上当前用户被授权可以运行的命令。

```bash
sudo -l
```

输出：

```
[sudo] password for alice:
User alice may run the following commands on ubuntu:
    (ALL : ALL) ALL
```

逐行解释：第一行是要求输入 alice 自己密码的提示；第二行说明下面列出的是用户 alice 在主机 ubuntu 上拥有的权限；第三行的三个 ALL 依次表示可以切换成任意用户、可以切换成任意组、可以运行任意命令，也就是完整管理员权限。若缓存有效或配置了 NOPASSWD，第一行不会出现。

**列出包含 NOPASSWD 的精细权限**

sudoers 可以为特定命令免除密码并限制可用命令范围。

```bash
sudo -l
```

输出：

```
User alice may run the following commands on ubuntu:
    (root) NOPASSWD: /usr/bin/systemctl restart nginx
    (ALL) /usr/bin/apt-get update, /usr/bin/apt-get upgrade
```

第一行说明用户和主机；第二行括号里的 root 表示只能切换到 root，NOPASSWD 表示运行后面这条命令时无需输入密码，命令写成绝对路径可防止 PATH 被利用；第三行括号里的 ALL 表示可以切换到任意用户，但只允许运行其后用逗号分隔的 apt-get update 和 apt-get upgrade 两条命令，且这两条仍需要密码。

**检查某条命令是否被允许**

在 -l 后给出完整命令，sudo 会判断它是否在授权范围内。

```bash
sudo -l /usr/bin/systemctl restart nginx
```

输出：

```
User alice may run the following commands on ubuntu:
    (root) NOPASSWD: /usr/bin/systemctl restart nginx
```

匹配到规则时会显示对应的授权行；若不允许，则提示 Sorry, user alice is not allowed to execute ... as root on ubuntu. 并以状态 1 退出。

**以指定用户身份运行命令**

用 -u 把目标用户从默认的 root 换成其他人。

```bash
sudo -u bob whoami
```

输出：

```
[sudo] password for alice:
bob
```

输入的仍是 alice 的密码，而 whoami 输出 bob，说明命令以 bob 身份运行。

**指定运行命令的主组**

用 -g 指定主组，必须同时有可用的用户身份。

```bash
sudo -u bob -g staff id
```

输出：

```
[sudo] password for alice:
uid=1001(bob) gid=50(staff) groups=50(staff)
```

gid=50(staff) 说明主组已按 -g 的指定变为 staff。

**以登录 shell 获得 root 环境**

-i 构造类似真实登录的 root 环境，工作目录和 HOME 都会变成 root 的。

```bash
sudo -i
whoami
pwd
echo \$HOME
```

输出：

```
[sudo] password for alice:
root
/root
/root
```

三行输出依次是身份、工作目录和家目录，都与 root 登录一致；退出时用 exit 返回原用户。

**启动一个 root shell**

-s 启动 shell 但不构造完整登录环境，适合临时执行多条命令。

```bash
sudo -s
whoami
echo \$SHELL
```

输出：

```
[sudo] password for alice:
root
/bin/bash
```

SHELL 显示的是当前 shell 路径；-s 与 -i 的区别在于 -i 会读取登录配置并重置更多环境变量。

**刷新凭据缓存**

-v 只验证密码并刷新时间戳，不执行任何命令。

```bash
sudo -v
```

输出：

```
[sudo] password for alice:
```

验证通过后没有更多输出，缓存有效期默认延长 5 分钟。

**让当前会话的凭据失效**

-k 清除当前终端的缓存，下次使用 sudo 需要重新输入密码。

```bash
sudo -k
```

该命令没有输出。随后的 sudo 会再次提示输入密码；其他终端的缓存不受影响。

**彻底清除所有缓存凭据**

-K 删除该用户在所有终端上的缓存。

```bash
sudo -K
```

该命令没有输出，也不能和具体命令一起使用。执行后任何终端上的下一次 sudo 都需要重新认证。

**在非交互脚本中禁止提示**

-n 让 sudo 在需要密码时直接失败，避免脚本卡住。

```bash
sudo -n true
```

输出：

```
sudo: a password is required
```

如果此前已经通过认证且缓存有效，则会成功执行且没有输出。

**把命令放到后台执行**

-b 让耗时命令在后台运行，sudo 立即返回。

```bash
sudo -b sleep 60
echo \$?
```

输出：

```
0
```

0 表示 sudo 已成功把任务放到后台，而不是说任务已经结束；shell 的作业控制无法管理这种后台任务，交互式命令也不适合这样运行。

**从标准输入读取密码**

-S 把密码从管道传给 sudo，便于自动化但不安全。

```bash
echo \u0027alice_password\u0027 | sudo -S whoami
```

输出：

```
root
```

密码以明文出现在命令或脚本中，可能被历史记录和其他用户看到，生产环境应优先使用 -n 配合 NOPASSWD 配置，或使用凭据管理器。

**自定义密码提示语**

用 -p 让提示更明确，支持调用者和目标用户的占位符。

```bash
sudo -p \u0027请输入 %u 的密码: \u0027 whoami
```

输出：

```
请输入 alice 的密码:
root
```

%u 被展开成当前用户 alice；若写成 %U 则显示目标用户，默认是 root。

**安全地编辑系统文件**

-e 通过临时副本编辑文件，编辑时仍使用普通用户权限。

```bash
sudo -e /etc/hosts
```

命令没有直接输出，而是打开一个编辑器。保存后 sudo 把修改后的临时文件写回 /etc/hosts；把命令改名为 sudoedit 调用时效果相同。相比 sudo vim /etc/hosts，这种方式不会让整个编辑器进程以 root 运行，风险更小。

**保留当前环境执行程序**

-E 请求保留环境变量，但能否保留取决于 sudoers 策略。

```bash
sudo -E env | grep MYVAR
```

输出：

```
MYVAR=hello
```

若策略禁止保留环境，会提示 sudo: sorry, you are not allowed to preserve the environment；只保留个别变量时可改用 --preserve-env=MYVAR 这种更克制的写法。

**用 -- 分隔命令自身的选项**

当要执行的命令带有以减号开头的参数时，用 -- 告诉 sudo 后面都是命令参数。

```bash
sudo -- whoami
```

输出：

```
root
```

没有 -- 时，sudo 会尝试把 -w 之类开头的参数当成自己的选项解析，从而报出无法识别选项的错误。''',
  ),
  LinuxCommand(
    name: 'umask',
    category: CategoryId.permission,
    function: '查看或设置文件创建时的权限掩码',
    basicUsage: '''```bash
umask [-p] [-S] [模式]
```

umask 用来查看或设置"文件创建掩码"，它决定了新建文件和目录默认获得什么权限。不带任何参数时，umask 打印当前的掩码值，默认以八进制数字显示，例如 0022；带上一个数字参数则把掩码设为该值，例如 `umask 077` 之后创建的文件就会更私密。这里的数字表示的是"要去掉哪些权限"，而不是"要授予哪些权限"，理解这一点是正确使用 umask 的关键。掩码的每一位对应一种权限位，系统会从新建对象的基础权限中扣除掩码指定的位：普通文件的基础权限是 666（rw-rw-rw-），目录的基础权限是 777（rwxrwxrwx），因为文件默认不应该带执行位，而目录必须能进入所以要有执行位。于是文件权限约等于 666 减去 umask，目录权限约等于 777 减去 umask，这里的减法是按位去掉而非算术相减，例如掩码 022 会让文件变成 644（rw-r--r--）、目录变成 755（rwxr-xr-x）。

最常见的两个默认值是 0022 和 0002，它们的差别集中在同组用户的写权限上。掩码 0022 表示属主不扣权限、同组和其他用户各扣掉写权限，结果为文件 644、目录 755，这是 root 和系统服务的常见默认值，别人只能读不能改。掩码 0002 只扣掉其他用户的写权限，同组用户保留写权限，结果为文件 664、目录 775，这是很多发行版普通用户的默认值，便于同组成员协作编辑。要判断一个掩码的效果，把三位数按位从 6 或 7 中扣掉即可：例如掩码 027 时，文件是 640（属主 rw-、同组 r--、其他 ---），目录是 750。

umask 既接受八进制数字，也接受类似 chmod 的符号模式。区别在于八进制写的是"要屏蔽掉的位"，而符号模式写的是"允许保留的权限"。例如 `umask 022` 等价于 `umask u=rwx,g=r-x,o=r-x`，因为允许属主 rwx、同组 r-x、其他 r-x，剩下的自然被屏蔽；`umask 002` 等价于 `umask u=rwx,g=rwx,o=r-x`。用 -S 可以让 umask 以符号形式显示当前掩码，便于直观看出各类用户被允许的权限，而 `umask -p` 会输出形如 `umask 0022` 的可直接再次作为命令输入的结果，适合写入配置或脚本。掩码通常由登录配置（如 /etc/profile 或 ~/.bashrc）设定，之后当前 shell 创建的所有新对象都遵循它。

掩码的另一个重要特性是继承：进程创建或修改的掩码会被它启动的子进程继承。也就是说，在 shell 里执行 `umask 077` 后，从这个 shell 启动的脚本、编辑器和后台服务都会以 077 为默认掩码，除非它们自己再改。这让 umask 成为批量控制一组程序新建文件权限的简便手段，例如脚本开头先 `umask 077` 再生成密钥文件，就能保证这些文件默认只有属主可读写。需要注意的是，umask 只影响新建的文件和目录，对已经存在的对象毫无作用；修改已有文件的权限应使用 chmod。另外由于文件基础权限是 666，不带执行位，新建的脚本即使掩码再宽松也不会自动可执行，仍需用 chmod 加 x 位。''',
    options: '''- `-S`：以符号形式显示当前的掩码，而不是八进制数字。例如掩码 0022 会显示为 `u=rwx,g=r-x,o=r-x`。带上模式参数时，也可以写成符号形式来设置掩码，此时写的是"允许保留的权限"，与八进制写法含义相反。

- `-p`：当省略模式参数时，以可直接作为命令输入的形式输出掩码，例如 `umask 0022`。这样输出的内容能被保存下来再次执行，便于在脚本或配置中重现同一掩码；若同时给出模式参数，-p 不输出内容，只负责设置。

- `--symbolic`：部分独立 GNU 版本的 umask 提供的长选项，作用等同于 -S，让输出采用符号形式。多数系统上 umask 是 shell 内建命令，只支持 -S 和 -p，是否提供该长选项以所用系统为准。

- `--help`：部分独立 GNU 版本提供，显示命令帮助信息并退出。作为 shell 内建命令时通常没有该选项，可用 `help umask` 查看帮助。

- `--version`：部分独立 GNU 版本提供，显示版本信息并退出。shell 内建命令一般不支持，以所用系统为准。''',
    examples: '''**查看当前的八进制掩码**

不带参数直接执行 umask，输出的是"被屏蔽"的权限。

```bash
umask
```

输出：

```
0022
```

0022 表示属主不屏蔽任何位（0），同组屏蔽写位（2），其他用户屏蔽写位（2）。普通用户常见值是 0002，root 常见值是 0022。

**用 -S 以符号形式查看掩码**

-S 显示的是各类用户"被允许"的权限，读起来更直观。

```bash
umask -S
```

输出：

```
u=rwx,g=rx,o=rx
```

这与 0022 等价：属主允许 rwx，同组和其他用户允许 r-x，写权限被屏蔽。注意这里的字母表示允许保留的权限，和八进制掩码的含义正好相反。

**在掩码 022 下新建文件**

文件基础权限是 666，扣除 022 后得到 644。

```bash
umask 022
touch report.txt
ls -l report.txt
```

输出：

```
-rw-r--r-- 1 alice alice 0 11月 22 10:00 report.txt
```

权限 rw-r--r-- 就是 644。按位计算：属主 6-0=6（rw-），同组 6-2=4（r--），其他 6-2=4（r--）。同组和其他用户都没有写权限。

**在掩码 022 下新建目录**

目录基础权限是 777，扣除 022 后得到 755。

```bash
umask 022
mkdir project
ls -ld project
```

输出：

```
drwxr-xr-x 2 alice alice 4096 11月 22 10:00 project
```

权限 drwxr-xr-x 就是 755，首字符 d 表示目录。按位计算：属主 7-0=7（rwx），同组 7-2=5（r-x），其他 7-2=5（r-x）。目录有执行位才能进入，所以结果比文件多出 x。

**对比掩码 002 与 022 的差别**

两者只在同组写权限上不同，这是协作场景的关键区别。

```bash
umask 002
touch shared.txt
mkdir shared_dir
ls -l shared.txt
ls -ld shared_dir
```

输出：

```
-rw-rw-r-- 1 alice alice 0 11月 22 10:02 shared.txt
drwxrwxr-x 2 alice alice 4096 11月 22 10:02 shared_dir
```

文件是 664（rw-rw-r--），目录是 775（drwxrwxr-x），同组用户都多了写权限，便于组内协作；换成 umask 022 则分别是 644 和 755，同组只读。

**用符号模式设置掩码**

符号模式写的是希望允许保留的权限。

```bash
umask u=rwx,g=rwx,o=rx
umask
umask -S
```

输出：

```
0002
u=rwx,g=rwx,o=rx
```

允许属主 rwx、同组 rwx、其他 r-x，于是被屏蔽的只有其他用户的写位，即 0002。再次查看时，八进制显示 0002，-S 显示符号形式，两种写法描述的是同一个掩码。

**用掩码 077 创建仅自己可访问的文件**

077 屏蔽同组和其他用户的所有权限，适合私密数据。

```bash
umask 077
touch secret.txt
mkdir private
ls -l secret.txt
ls -ld private
```

输出：

```
-rw------- 1 alice alice 0 11月 22 10:04 secret.txt
drwx------ 2 alice alice 4096 11月 22 10:04 private
```

文件是 600（rw-------），目录是 700（drwx------），除了属主谁也无法访问。

**用掩码 000 创建权限最宽松的新对象**

000 不屏蔽任何权限，通常不推荐长期使用。

```bash
umask 000
touch open.txt
mkdir open_dir
ls -l open.txt
ls -ld open_dir
```

输出：

```
-rw-rw-rw- 1 alice alice 0 11月 22 10:06 open.txt
drwxrwxrwx 2 alice alice 4096 11月 22 10:06 open_dir
```

文件是 666、目录是 777，所有用户都能读写，存在安全隐患，一般只在受控环境临时使用。

**用 -p 输出可复用的掩码设置**

-p 的输出可以直接粘贴回 shell 执行。

```bash
umask -p
```

输出：

```
umask 0022
```

这行文字本身就是一条合法命令，保存后再次执行即可恢复相同的掩码，适合写入脚本或配置文件。

**掩码会被子进程继承**

当前 shell 设置的掩码会传递给它启动的程序。

```bash
umask 077
bash -c \u0027umask\u0027
```

输出：

```
0077
```

新启动的 bash 子进程打印出 0077，说明它继承了父 shell 的掩码。想让某个程序用不同掩码，可以在启动前临时设置，或在子 shell 中设置。

**符号形式与八进制形式互相换算**

理解两种写法的对应关系才能看懂不同系统的配置。

```bash
umask 0027
umask
umask -S
```

输出：

```
0027
u=rwx,g=rx,o=
```

0027 屏蔽同组的写位和其他用户的全部权限（7）。允许保留的权限是 750，所以符号形式显示为 `u=rwx,g=rx,o=`，其他用户没有任何权限。反过来，看到 `u=rwx,g=rx,o=` 也就能算出掩码是 0027。

**root 与普通用户的常见默认值不同**

很多系统用默认值区分管理员和普通用户。

```bash
umask
su - alice
umask
```

输出（示例）：

```
0022
0002
```

root 的 0022 让新文件默认 644，别人不能写；普通用户的 0002 让新文件默认 664，方便同组成员协作。具体值取决于发行版和登录配置。

**umask 不影响已经存在的文件**

掩码只在对象创建的那一刻起作用。

```bash
umask 022
touch old.txt
chmod 666 old.txt
umask 077
touch new.txt
ls -l old.txt new.txt
```

输出：

```
-rw-rw-rw- 1 alice alice 0 11月 22 10:10 old.txt
-rw------- 1 alice alice 0 11月 22 10:10 new.txt
```

old.txt 是先用 022 创建、再用 chmod 改成 666 的，之后把掩码改为 077 并不会影响它；new.txt 是在 077 下新建的，所以是 600。要改已有文件的权限必须用 chmod。

**在脚本里用子 shell 临时收紧掩码**

括号启动的子 shell 不会影响外部 shell 的掩码。

```bash
umask 022
(umask 077; touch secret.txt)
umask
ls -l secret.txt
```

输出：

```
0022
-rw------- 1 alice alice 0 11月 22 10:12 secret.txt
```

子 shell 内部用 077 创建的 secret.txt 是 600，而子 shell 结束后外部 umask 仍是 022。这是脚本里生成临时敏感文件又不污染环境的常用技巧。

**新建脚本默认不可执行，需要 chmod 补上执行位**

因为文件基础权限是 666，掩码无法让新文件自动可执行。

```bash
umask 022
touch run.sh
ls -l run.sh
chmod u+x run.sh
ls -l run.sh
```

输出：

```
-rw-r--r-- 1 alice alice 0 11月 22 10:14 run.sh
-rwxr--r-- 1 alice alice 0 11月 22 10:14 run.sh
```

新建的 run.sh 是 644，没有执行位；必须用 chmod u+x 加上执行位后才能运行。这是 umask 与 chmod 分工的典型体现。

**按位推算掩码对应的权限**

掌握推算方法后可以快速判断任意掩码的结果。

```bash
umask 027
touch data.txt
mkdir data_dir
ls -l data.txt
ls -ld data_dir
```

输出：

```
-rw-r----- 1 alice alice 0 11月 22 10:16 data.txt
drwxr-x--- 2 alice alice 4096 11月 22 10:16 data_dir
```

文件按 666 减 027 得 640（属主 6-0=6 即 rw-，同组 6-2=4 即 r--，其他 6-7 归零即 ---）；目录按 777 减 027 得 750（属主 rwx，同组 r-x，其他 ---）。因此输出分别是 rw-r----- 和 drwxr-x---。''',
  ),
  LinuxCommand(
    name: 'visudo',
    category: CategoryId.permission,
    function: '安全地编辑并检查 sudoers 配置文件',
    basicUsage: '''```bash
visudo [-选项] [-f] [sudoers 文件]
```

visudo 是专门用来编辑 /etc/sudoers 的工具。它不像普通文本编辑器那样直接改文件：先加锁防止两个人同时修改，用你选定的编辑器打开一个临时副本，在你保存退出后再对内容做语法检查，只有检查通过才会把结果安装成正式的 sudoers 文件。这样做非常关键，因为 sudo 完全依赖这个文件判断谁能提权，一旦写错一个字符，可能导致所有人都无法使用 sudo，把自己锁在系统外面。如果文件当前正被别人编辑，visudo 会提示稍后重试，而不是覆盖对方的改动。

直接用 root 权限运行 visudo 就会打开默认的 /etc/sudoers；想编辑 /etc/sudoers.d 目录下的片段文件，可以用 -f 指定路径，从 1.8.27 版起也可以省略 -f 直接写路径。编辑器取自 SUDO_EDITOR、VISUAL 或 EDITOR 环境变量，未设置时用 vi，因此习惯 nano 的用户可以临时指定 EDITOR 再运行。如果文件不存在，visudo 会创建它，除非编辑器退出时没有写入。

检查出问题后 visudo 不会保存，而是打印出错的行号并进入 What now? 提示：输入 e 回到编辑器并且光标定位到出错行，输入 x 放弃修改直接退出，输入 Q 则强行保存并退出。最后这个 Q 要极其谨慎，因为 visudo 认为有语法错误，sudo 也一定会认为有。除了语法，visudo 在检查模式下还会核对文件的属主和权限，避免配置虽然语法正确却因权限过宽而被 sudo 拒绝读取。

日常养成一个习惯会省去很多麻烦：修改配置前先用 visudo -c 检查现有文件，改完再用 visudo -c 复查一遍；自动化脚本里则可以用 visudo -c 的退出码判断配置是否合法，失败就中止发布。''',
    options: '''- `-c`，`--check`：只检查语法而不打开编辑器。它会检查现有 sudoers 文件及其包含的文件；若未指定文件路径，还会检查文件的属主和权限。检查通过退出状态为 0，发现问题为 1。除非同时用了 -q，否则会把检查结果打印到标准输出。

- `-f 文件`，`--file=文件`：指定要编辑或检查的 sudoers 文件，而不是默认的 /etc/sudoers。临时文件是在指定路径后加上 .tmp 后缀；仅在检查模式下，可以用 - 表示从标准输入读取内容。从 1.8.27 版起也可以不写 -f 而直接给出路径。

- `-h`，`--help`：显示简短帮助信息并退出。

- `-I`，`--no-includes`：默认会编辑主文件以及通过 @include、#include 引入的文件，本选项禁止编辑这些包含文件，除非其中已经存在语法错误。用 @includedir、#includedir 引入的目录文件永远不会被编辑，除非它们本身有语法错误。

- `-O`，`--owner`：强制使用默认的属主（用户和组）。编辑模式下会把文件属主改成默认值；检查模式（-c）下若属主不符会报错。未指定 sudoers 路径时该选项默认开启。

- `-P`，`--perms`：强制使用默认的权限模式。编辑模式下会把文件权限改成默认值；检查模式下若权限不符会报错。未指定 sudoers 路径时该选项默认开启。

- `-q`，`--quiet`：静默模式，不打印语法错误的细节。只有和 -c 搭配才有意义，常用于脚本中只靠退出码判断结果。

- `-s`，`--strict`：启用严格检查。若引用了未定义的别名，或者别名之间存在循环，visudo 会把它当作语法错误。由于全大写字母、数字和下划线组成的名字既可能是别名也可能是普通用户或主机名，严格模式有时会误判，需要结合实际配置权衡。

- `-V`，`--version`：打印 visudo 与 sudoers 语法的版本号并退出。排查不同版本间的语法差异时有用。

sudoers 的规则沿袭一套固定写法，每条授权占用一行，基本结构是"用户 主机=(可切换到的用户:组) 命令列表"。第一段指定用户，用户组用百分号开头表示，例如 %wheel 指 wheel 组的所有成员；第二段指定主机名，ALL 表示任意主机；括号里写代入身份，第一个是目标用户，冒号后是目标组，省略时通常使用默认目标用户；最后一段是可以运行的命令，多个命令用逗号分隔，命令必须写绝对路径，还可以带参数和通配符。NOPASSWD: 前缀表示运行这些命令时不需要输入密码，PASSWD: 则明确要求输入密码；命令前的 ! 表示禁止。别名机制用来压缩重复配置，名称必须用大写字母开头，包括 User_Alias（用户别名）、Host_Alias（主机别名）、Cmnd_Alias（命令别名）和 Runas_Alias（可切换身份别名），定义后就能像普通用户、主机、命令一样写在规则里。Defaults 行用于设置全局默认值，例如 env_reset、secure_path、timestamp_timeout、insults、requiretty 等，影响 sudo 的默认行为。''',
    examples: '''**以安全方式编辑默认配置文件**

直接运行 visudo 就会编辑 /etc/sudoers，并自动完成加锁和语法检查。

```bash
sudo visudo
```

命令没有直接输出，而是打开一个编辑器。保存退出后若语法正确则修改生效；若有错误，会打印出错行号并进入 What now? 提示。

**只检查语法不进入编辑器**

用 -c 快速验证当前配置是否合法。

```bash
sudo visudo -c
```

输出：

```
/etc/sudoers: parsed OK
/etc/sudoers.d/admins: parsed OK
```

每一行对应一个被检查的文件，parsed OK 表示该文件语法正确。若文件有错误，相应行会显示 syntax error 及行号，并以状态 1 退出。

**在脚本中静默检查配置**

-c 配合 -q 不输出细节，只靠退出码判断。

```bash
sudo visudo -cq; echo \$?
```

输出：

```
0
```

0 表示语法检查通过；若有错误则输出 1。这种写法适合放在自动化部署脚本里作为发布前的校验步骤。

**查看语法出错时的提示**

故意写错一行后执行检查，可以看到 visudo 如何报告问题。

```bash
sudo visudo -c
```

输出：

```
>>> /etc/sudoers: syntax error near line 12 <<<
What now?
```

第一行指出错误位于第 12 行附近。在 What now? 后可以输入 e 重新编辑并跳到出错行，输入 x 放弃修改退出，输入 Q 强行保存。除非你非常确定自己在做什么，否则不要输入 Q，因为 sudo 也会把这份配置判为非法。

**编辑指定的 sudoers 文件**

管理 /etc/sudoers.d 下的片段文件时用 -f 指定路径。

```bash
sudo visudo -f /etc/sudoers.d/admins
```

命令没有直接输出，会打开编辑器编辑该文件，临时文件为 /etc/sudoers.d/admins.tmp，保存时同样会做加锁和语法检查。

**检查指定的 sudoers 文件**

把 -c 和 -f 组合起来可以只校验某个片段文件。

```bash
sudo visudo -cf /etc/sudoers.d/admins
```

输出：

```
/etc/sudoers.d/admins: parsed OK
```

指定文件路径时，检查模式不会附带校验文件属主和权限；不指定路径时才会一并检查。

**从标准输入检查配置**

检查模式下用 -f - 让 visudo 读取标准输入，适合检查尚未落盘的内容。

```bash
visudo -cf - < /tmp/sudoers.test
```

输出：

```
parsed OK
```

表示从 /tmp/sudoers.test 读入的内容语法正确。注意这种检查只看输入流，不会检查真实文件的权限。

**用严格模式发现别名问题**

-s 会把未定义别名和循环别名当作错误处理。

```bash
sudo visudo -cs
```

输出：

```
>>> /etc/sudoers: Warning: Undefined Cmnd_Alias \u0027WEBCMD\u0027 near line 18 <<<
```

严格模式下这类原本只是警告的问题会变成错误，阻止保存。如果配置里用全大写的普通用户名，严格模式也可能误报，需要留意。

**查看 visudo 版本**

-V 显示程序与语法版本，便于确认不同系统上的语法兼容情况。

```bash
visudo -V
```

输出：

```
Visudo version 1.9.15
Sudoers policy plugin version 1.9.15
Sudoers grammar version 47
```

具体版本号随系统安装的版本而异。语法版本号决定支持哪些高级写法，跨版本迁移配置时应先确认。

**查看帮助信息**

-h 给出简短的选项摘要。

```bash
visudo -h
```

输出为选项列表，例如 -c 检查、-f 指定文件、-q 静默、-s 严格、-V 版本等，与手册页中的说明一致。

**一段典型的 sudoers 配置逐行解释**

下面是一份常见的完整配置，每行右侧的解释说明了它的作用。

```text
Defaults        env_reset
Defaults        secure_path="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
Defaults        timestamp_timeout=5

root            ALL=(ALL:ALL) ALL

%wheel          ALL=(ALL) ALL
%sudo           ALL=(ALL:ALL) NOPASSWD: ALL

alice           ALL=(root) /usr/bin/systemctl restart nginx, /usr/bin/apt-get update

User_Alias      ADMINS = alice, bob
Host_Alias      SERVERS = web01, web02
Cmnd_Alias      WEBCMD = /usr/bin/systemctl restart nginx, /usr/bin/systemctl reload nginx
Runas_Alias     OP = root, www-data

ADMINS          SERVERS=(OP) WEBCMD
```

逐行解释：第一行 Defaults env_reset 开启环境重置，sudo 会清理环境变量并按目标用户重设 HOME、USER 等，避免用户通过环境变量影响提权后的命令。第二行 secure_path 定义 sudo 执行命令时使用的 PATH，只信任列出的系统目录，防止用户在自己的 PATH 中放同名恶意程序。第三行 timestamp_timeout=5 设定凭据缓存 5 分钟，超时后需重新输入密码，设为 0 表示每次都输入，负数表示永不过期。空行只起分隔作用，没有实际意义。第五行 root ALL=(ALL:ALL) ALL 是默认就有的规则，表示 root 在任意主机上可切换到任意用户和任意组并运行任意命令。第七行 %wheel ALL=(ALL) ALL 中的百分号表示组，wheel 组成员可在任意主机上以任意用户运行任意命令。第八行 %sudo ALL=(ALL:ALL) NOPASSWD: ALL 让 sudo 组成员免密运行任意命令，NOPASSWD 极大地方便使用也相应降低了安全性，应只授予可信用户。第十行 alice ALL=(root) /usr/bin/systemctl restart nginx, /usr/bin/apt-get update 把 alice 限制为只能以 root 运行这两条命令，路径写成绝对路径、多个命令用逗号分隔，未写 NOPASSWD 所以仍需密码。第十二到十五行定义四类别名：User_Alias 把 alice 和 bob 归为 ADMINS，Host_Alias 把两台主机归为 SERVERS，Cmnd_Alias 把重启和重载 nginx 的命令归为 WEBCMD，Runas_Alias 把 root 和 www-data 归为 OP；别名必须以大写字母开头。最后一行 ADMINS SERVERS=(OP) WEBCMD 使用这些别名表达一条完整规则：ADMINS 中的用户在 SERVERS 主机上可以切换到 OP 中的身份运行 WEBCMD 中包含的命令，等价于写好几条重复规则但更易维护。

**为特定命令配置免密执行**

给运维账号开放免密的受限命令时，写法如下。

```text
deploy ALL=(root) NOPASSWD: /usr/bin/systemctl restart app, /usr/bin/systemctl status app
```

这一行的意思是：用户 deploy 在任意主机上可以切换到 root，无需密码即可运行 restart app 和 status app 这两条 systemctl 子命令；由于命令路径和参数都写死，deploy 无法借这条规则执行其他操作。若写成 NOPASSWD: ALL 就等于给了完整的免密 root 权限，风险高得多。

**用别名简化多主机多用户的配置**

当多台主机上有多个管理员需要相同权限时，别名能显著减少重复。

```text
User_Alias ADMINS = alice, bob, carol
Host_Alias WEB = web01, web02, web03
Cmnd_Alias RESTART = /usr/bin/systemctl restart nginx

ADMINS WEB=(root) RESTART
```

第一行定义用户别名 ADMINS 包含三人，第二行定义主机别名 WEB 包含三台机器，第三行定义命令别名 RESTART 指向一条具体命令，最后一行用这三个别名写出了原九行规则才能表达的权限，新增成员或主机时只需改对应的别名定义。

**用 Defaults 调整全局行为**

Defaults 行控制 sudo 的整体运行方式。

```text
Defaults !insults
Defaults insults
Defaults requiretty
Defaults timestamp_timeout=0
```

第一行中的感叹号表示取反，即关闭 insults；第二行重新开启 insults，让输错密码时 sudo 说出调侃话语；第三行 requiretty 要求必须从终端运行 sudo，可抵御部分通过管道传递输入的攻击；第四行把凭据缓存设为 0，每次使用 sudo 都必须输入密码，安全性更高但更繁琐。具体支持哪些 Defaults 项取决于所安装的 sudo 版本。

**先检查再编辑的安全流程**

在自动化脚本中把检查与编辑串联，避免带着错误配置继续操作。

```bash
sudo visudo -c && sudo visudo -f /etc/sudoers.d/admins
```

先检查现有配置，只有语法正确（退出码为 0）才会继续打开编辑；若检查失败，后面的命令不会执行。

**编辑时遇到文件被锁定的提示**

visudo 通过锁文件防止并发修改，另一个人正在编辑时会看到如下信息。

```bash
sudo visudo
```

输出：

```
visudo: /etc/sudoers busy, try again later.
```

这表示已有其他进程在编辑该文件。应当等对方保存退出后再试，不要强行删除锁文件或覆盖编辑，以免两个人的改动互相覆盖。''',
  ),
];
