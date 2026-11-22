# chmod

## 功能

改变文件的访问权限位

## 基本用法

```bash
chmod [选项] 符号模式 文件...
chmod [选项] 八进制模式 文件...
chmod [选项] --reference=参考文件 文件...
```

chmod 用来改变文件的访问权限位，也就是决定谁可以读、写、执行某个文件或进入某个目录。它有两种表达模式的方式。符号模式的写法是 `[谁][操作符][权限]`：`谁` 用 u（属主）、g（同组用户）、o（其他用户）、a（所有用户，即 u+g+o）表示；操作符 `+` 表示在原有基础上添加权限，`-` 表示去掉权限，`=` 表示精确设置为指定权限并清掉没写出来的位；权限用 r（读）、w（写）、x（执行或对目录的搜索）、X（仅当对象是目录或已经有人有执行权时才加执行位）、s（setuid 或 setgid）、t（sticky）表示。多个改动可以用逗号隔开一次完成，例如 `chmod u+x,go-w file`。权限部分还可以只写一个 u、g 或 o，表示把另一类用户的权限复制过来，比如 `chmod g=u file` 让同组用户获得与属主相同的权限。如果省略"谁"，效果相当于对 a 操作，但 umask 中屏蔽掉的位不受影响。

数字模式用一个到四个八进制数字表示权限，每个位由 4（读）、2（写）、1（执行）相加得到。最常用的是三位数字，依次对应属主、同组、其他用户，例如 755 表示属主 rwx、同组 r-x、其他 r-x，644 表示属主 rw-、同组 r--、其他 r--。四位数字时，最前面那一位表示三个特殊权限：setuid 记为 4，setgid 记为 2，sticky 记为 1，所以 4755、2755、1755 分别是在 755 的基础上加上对应的特殊位。写三位数字时高位会按 0 处理，也就是不会设置特殊位；要显式清掉目录已有的 setuid/setgid 位，需写成四位如 0755，或用符号方式 `u-s,g-s`。

三个特殊权限的作用值得专门说明。setuid 位（符号 `u+s`，数字 4）设在可执行文件上时，程序运行时会以文件属主的身份执行，而不是以启动它的用户身份，典型的例子是 /usr/bin/passwd，普通用户运行它时临时获得 root 权限来改自己的密码；这个位一旦用在有漏洞或来路不明的程序上，会让攻击者借权属主提权，因此非常危险。setgid 位（符号 `g+s`，数字 2）设在可执行文件上时，程序以文件所属组的身份运行；设在目录上时，目录中新建的文件会自动继承目录的属组，而不是创建者的主组，这在多人协作共享目录里很方便，但也要注意组内成员都能写目录，可能互相覆盖文件。sticky 位（符号 `o+t`，数字 1）设在目录上时，即对目录有写权限的用户，也只能删除或改名自己拥有的文件，不能删别人的文件，/tmp 就是典型例子（权限 1777，显示为 drwxrwxrwt），它防止用户在公共目录里恶意删除他人文件；若其他用户没有执行位，sticky 会显示为大写 T。

理解 `ls -l` 的输出是用好 chmod 的基础。权限串一共 10 个字符：第 1 个字符表示文件类型，`-` 是普通文件、`d` 是目录、`l` 是符号链接、`c` 是字符设备、`b` 是块设备、`p` 是命名管道、`s` 是套接字；后面 9 个字符每 3 个一组，依次是属主、同组、其他用户的 r、w、x 权限，缺失的位置用 `-` 占位。例如 `-rwxr-xr--` 中首字符 `-` 表示普通文件，`rwx` 表示属主可读可写可执行，`r-x` 表示同组可读可执行但不可写，`r--` 表示其他用户只读。特殊位会占用相应组里 x 的位置：属主组的 x 变成 s 表示 setuid，同组的 x 变成 s 表示 setgid，其他组的 x 变成 t 表示 sticky。chmod 默认不会改变符号链接本身的权限，因为多数系统的 chmod 调用无法修改链接权限，而且符号链接的权限通常被忽略；命令行上明确列出的符号链接，chmod 会作用于它指向的文件，但递归遍历时遇到的符号链接会被跳过。

## 常用选项

- `-c`，`--changes`：只报告实际发生改动的文件，类似 -v 但更安静。权限本来就符合要求的文件不输出任何内容，适合脚本里减少噪音。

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

- `--version`：显示命令的版本信息并退出。

## 常用用法示例

**查看并逐位理解 ls -l 的权限串**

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
mode of 'note.txt' changed from 0755 (rwxr-xr-x) to 0644 (rw-r--r--)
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

符号链接的权限位在多数系统上无法真正改变，所以 link.txt 显示为 lrwxrwxrwx，重要的是 target.txt 的权限保持 rw-r--r-- 没有被改动。
