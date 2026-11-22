# groupdel

## 功能

删除系统中已存在的用户组

## 基本用法

```bash
groupdel [选项] 组名
```

groupdel 用来删除一个已经存在的组。它修改的是系统的组账户文件，把 /etc/group 和 /etc/gshadow 中所有与该组相关的记录清掉。命令执行成功时本身不输出任何内容，要确认结果得靠事后的查询，例如用 getent group 加组名，如果查不到记录就说明已经删除。给出的组必须存在，否则命令会报组不存在并以非零状态退出。

最重要的一条限制是：不能删除任何用户的主组。主组是 /etc/passwd 中每个用户记录里的 GID 字段所指的组，系统认为用户必须有一个有效主组，所以只要有用户把它当作主组，groupdel 就会拒绝删除并指出是哪个用户。要删掉这样的组，得先把相关用户的主组改到别的组，或者干脆删除这些用户，再来删除组。只有在明确知道后果的情况下才用 -f 强制删除，因为强行删掉主组之后，用户记录里会残留一个已经没有对应组名的 GID，看起来就像归属了一个不存在的组，后续容易引发权限判断上的混乱。

删除之前最好做两项检查。一是确认没有用户以它为主组，可以用 getent passwd 配合 awk 按 GID 字段筛选；二是看看组里还有没有附加成员，也就是 /etc/group 记录第四个字段中列出的那些用户。删除组不会删除这些用户账号，但他们从此失去这个附加组，原本依赖该组的权限也会随之消失，更稳妥的做法是先用 gpasswd 把成员逐个移出去。

还有一点容易被忽略：磁盘上属于这个组的文件不会因为组被删掉就自动改归属。删除之后，这些文件的组字段只剩下一个没有名字的 GID 数字，ls 显示时通常就是那个数字。如果这些文件还需要保留并交给别的组，应当先用 find 按 GID 找出它们，再用 chgrp 改成合适的组。管理另一套根目录树下的系统时，可以用 -R 指定 chroot 目录，或用 -P 指定前缀目录，两者的配置来源和修改范围略有不同。

## 常用选项

- `-f`：强制删除组，即使有用户正把它当作主组也不再拒绝。这个选项会留下指向不存在组名的 GID，使用时务必清楚后果。长选项形式为 --force。

- `-R CHROOT_DIR`：在指定的 chroot 目录中应用修改，并使用该目录下的配置文件，只接受绝对路径。长选项形式为 --root。

- `-P PREFIX_DIR`：在指定前缀目录树的根文件系统下修改配置文件，不执行 chroot，主要用于准备交叉编译目标。长选项形式为 --prefix。

- `-h`：显示帮助信息后退出。长选项形式为 --help。

## 常用用法示例

**删除一个普通用户组**

先建一个临时组再删除，用 getent group 验证删除结果。groupdel 本身没有输出。

```bash
groupadd tempgrp
groupdel tempgrp
getent group tempgrp || echo "组已不存在"
```

输出：

```
组已不存在
```

groupdel 执行时安静地完成了删除，没有任何提示。getent group 查不到记录并返回非零状态，于是后面的 echo 打印出提示文字，说明这个组确实已经从组数据库中消失。

**确认组记录从两个配置文件中消失**

组信息同时写在 /etc/group 和 /etc/gshadow 中，删除后两个文件里的相关行都应该没有了。

```bash
grep '^tempgrp:' /etc/group /etc/gshadow || echo "两个文件中均已无记录"
```

输出：

```
两个文件中均已无记录
```

grep 在两份文件里都没有匹配到 tempgrp 开头的行，返回非零状态，触发了后面的 echo。这说明 groupdel 同时清理了 /etc/group 和 /etc/gshadow，没有留下残留记录。

**无法删除用户的主组**

如果还有用户把该组作为主组，直接删除会被拒绝。这里先建一个以 mingrp 为主组的用户再尝试删除。

```bash
useradd -g mingrp -m david 2>/dev/null || groupadd mingrp
groupdel mingrp
echo $?
```

输出：

```
groupdel: cannot remove the primary group of user 'david'
8
```

报错信息明确指出 david 正在使用这个主组，退出码 8 表示不能删除用户的主组。这是系统的保护机制，防止用户失去有效主组。

**先把用户主组改掉再删除组**

正确的做法是先安置好用户，再删除不再需要的组。

```bash
usermod -g users david
groupdel mingrp
getent group mingrp || echo "组已删除"
```

输出：

```
组已删除
```

先用 usermod 把 david 的主组改成 users，这样 mingrp 就不再是任何人的主组，随后 groupdel 顺利删除了它。这个顺序是删除主组时的标准流程。

**强制删除用户主组**

用 -f 可以越过保护直接删除，但要清楚这会留下没有名字的 GID。

```bash
groupadd -g 2100 mingrp
groupdel -f mingrp
id david
```

输出：

```
uid=1002(david) gid=2100 groups=2100
```

id 输出里 gid 显示成数字 2100 而不是组名，因为 mingrp 已经被删除，系统找不到对应的组名可显示。david 的账号还在，但主组已经是个空壳，这会影响依赖组名的程序和权限判断，所以除非有特殊把握，不要随意使用 -f。

**删除前查找以该组为主组的用户**

在动手删除之前，可以主动按 GID 筛查哪些用户正在把它当主组。

```bash
getent passwd | awk -F: '$4==2100 {print $1, $4}'
```

输出：

```
david 2100
```

awk 以冒号分隔 /etc/passwd 的每一行，第四个字段正是主组 GID，这里筛出 GID 为 2100 的用户 david。查出结果后就应该先处理这个用户，再考虑删除组。若没有任何输出，说明没有用户以它为主组。

**检查组里是否还有附加成员**

附加成员写在该组记录的第四个字段里，删除组之前应当确认这支成员的去向。

```bash
getent group oldgrp
```

输出：

```
oldgrp:x:2001:alice,bob
```

成员列表显示 alice 和 bob 是这个组的附加成员。删除 oldgrp 不会删除这两个账号，但他们就失去了这个附加组所带来的权限。更稳妥的是先用 gpasswd -d oldgrp alice 这样的命令把成员移走，再删除组。

**删除一个不存在的组**

对不存在的组执行删除会报错，退出码为 6。

```bash
groupdel nosuchgrp
echo $?
```

输出：

```
groupdel: group 'nosuchgrp' does not exist
6
```

第一行是错误信息，指出指定的组不存在；退出码 6 对应组不存在这种情况。在脚本中可以根据这个退出码判断删除是否成功。

**检查是否还有属于该组的文件**

删除组之后，原本属于它的文件会留下无名的 GID，最好事先用 find 找出来统一处理。

```bash
find /home -gid 2001 -ls 2>/dev/null
```

输出：

```
 132  4 -rw-r--r--   1 alice 2001   1024 Jan 15 10:00 /home/alice/report.txt
 148  4 drwxr-xr-x   2 bob   2001   4096 Jan 15 10:05 /home/bob/shared
```

每行显示一个文件的 inode、权限、属主、属组 GID、大小、时间和路径。可以看到属组一栏是数字 2001 而不是组名，说明这个 GID 已经没有对应的组记录。若这些文件还要继续使用，应当用 chgrp 把它们改到一个仍然存在的组。

**在指定目录树中删除组**

用 -R 可以删除另一个 chroot 目录中的组，而当前系统不受影响。

```bash
groupdel -R /mnt/chroot oldgrp
grep '^oldgrp:' /mnt/chroot/etc/group || echo "该目录树中已无此组"
```

输出：

```
该目录树中已无此组
```

grep 在 /mnt/chroot/etc/group 中找不到 oldgrp 的记录，说明删除发生在指定的 chroot 目录里。这种做法适合维护离线系统镜像或另一套根目录树。
