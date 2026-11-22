# chown

## 功能

改变文件的属主和属组

## 基本用法

```bash
chown [选项] [属主][:[属组]] 文件...
chown [选项] --reference=参考文件 文件...
```

chown 用来修改文件的属主，也可以顺带修改属组。它的核心写法围绕"属主:属组"这个组合展开：只写属主（如 `chown alice file`）就只改属主、属组不变；写成 `chown alice:staff file` 则属主和属组一起改；写成 `chown :staff file` 时属主留空、只改属组，效果等同于 chgrp；写成 `chown alice: file` 表示把属主改成 alice，同时把属组改成 alice 的登录组。冒号前后不能有空格，否则会被当成两个独立参数而出错。属主和属组既可以用名字，也可以用数字形式的 UID 和 GID，这在脚本里按编号处理文件时很方便。改动之后用 `ls -l` 查看，第三列是属主、第四列是属组，两列的变化一目了然。

权限限制是 chown 与 chgrp 最关键的区别：只有 root 能改变文件的属主。普通用户即使拥有文件，也不能把文件送给别人，因为这等于把自己的磁盘配额和责任转嫁出去；系统把这项能力保留给管理员。普通用户能做的只是用 chgrp 在自身所属的组之间调整属组。因此当普通用户执行带属主的 chown 时，通常会得到 Operation not permitted。只有 root（或通过 sudo 提权）才能执行 `chown alice file` 这类操作。

-R 选项让 chown 递归地修改目录及其下所有文件和子目录，这在迁移用户数据、重置项目归属时很常用。但它的风险也最大：一旦路径写错，比如把 /etc 或整个根目录树递归改掉，可能让系统服务因为文件属主异常而无法启动，造成难以恢复的破坏。执行前务必用 `ls -ld` 确认目标路径，并考虑先用 -v 在小范围试运行。与 chgrp 一样，-v 显示每个文件的处理过程，-c 只报告实际改动，-f 抑制大部分错误输出，这些选项常与 -R 搭配以便观察和排错。

符号链接方面，chown 默认作用于链接指向的目标文件（--dereference），加 -h（--no-dereference）才改链接自身，且只在文件系统支持时生效。递归时还可用 -H、-L、-P 决定是否跟随指向目录的符号链接，默认是 -P 不跟随。不方便写出具体属主属组时，可以用 `--reference=参考文件` 让目标照抄参考文件的归属；`--from=旧属主:旧属组` 则提供条件式修改，只有当前归属匹配才动手，适合脚本做幂等操作。还要注意，改变属主或属组本身不会改动权限位，如果需要控制访问，仍要配合 chmod 或 ACL。

## 常用选项

- `-R`，`--recursive`：递归操作，把指定目录及其下所有文件、子目录的属主和属组一起修改。用于整棵目录树换归属，风险较大，执行前确认路径正确，并可用 -H、-L、-P 控制符号链接的处理。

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

- `--version`：显示命令的版本信息并退出。

## 常用用法示例

**只改文件的属主，并用 ls -l 对比**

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
chown: changing ownership of 'report.txt': Operation not permitted
```

这条命令通常需要 root 或 sudo 执行，例如 `sudo chown bob report.txt`。

**普通用户不能把文件送给别人**

即使文件是自己的，普通用户也不能把它转给其他用户。

```bash
chown bob ~/myfile.txt
```

输出：

```
chown: changing ownership of '/home/alice/myfile.txt': Operation not permitted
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
changed ownership of 'app.conf' from root:root to alice:staff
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
changed ownership of 'app.conf' from root:root to alice:staff
```

只有第一次真正改动时输出一行，第二次没有变化所以静默。

**用 -f 静默处理错误**

-f 压掉大部分报错，但退出码仍反映结果。

```bash
chown -f alice nosuchfile.txt
echo $?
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
changed ownership of 'app.conf' from root:root to alice:staff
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
chown: refusing to operate recursively on '/'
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

三个文件的属主和属组都统一改成了 alice:staff。递归时若需决定是否跟随符号链接目录，可加上 -H、-L 或 -P（默认 -P 不跟随）。
