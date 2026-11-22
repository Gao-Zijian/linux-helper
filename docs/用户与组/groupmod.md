# groupmod

## 功能

修改系统中已存在用户组的属性

## 基本用法

```bash
groupmod [选项] 组名
```

groupmod 用来改动一个已经存在的组的定义，本质是修改组数据库里的相应记录，主要涉及 /etc/group 和 /etc/gshadow，在改动 GID 时还会牵连 /etc/passwd 中把该组作为主组的用户。命令要求给出的组必须已经存在，否则会报组不存在并退出。它一次可以只改一项，也可以把改名和改 GID 组合起来完成。

改 GID 用 -g。这个选项有几个值得注意的连带影响：系统会把那些以该组为主组的用户在 /etc/passwd 里的 GID 字段一并更新，保证这些用户的主组仍然指向同一个组；但是磁盘上那些旧 GID 所属的文件不会自动迁移，如果希望它们继续归这个组，需要管理员事后手工用 chgrp 之类的工具逐个改过来。另外 groupmod 改 GID 时不会去核对 /etc/login.defs 里的 GID_MIN、GID_MAX、SYS_GID_MIN、SYS_GID_MAX 这些范围限制，所以完全可以把 GID 设到常规区间之外，是否需要规避由管理员自己判断。通常情况下 GID 必须唯一，想允许和别的组重复就要加上 -o。

改名字用 -n，它只替换组的名字，GID 保持不变。这一点很关键：用户和文件归属在底层都是靠数字 GID 关联的，而不是靠组名，所以改名之后原来的成员关系会自动延续，以该组为主组的用户在 id 等工具的输出里会看到新的组名。换句话说，改组名比改 GID 安全得多，前者几乎不会破坏归属关系，后者则可能留下需要手工收拾的文件。

成员列表可以用 -U 整体替换，也可以用 -a 配合 -U 在原有基础上追加，两种方式的差别在于是否保留现有成员。组的加密口令用 -p 修改，参数必须是已经加密好的密文，而且因为会出现在命令行上，使用时要注意泄露风险。需要提醒的是，/etc/gshadow 中还有一个组管理员字段，当前的 groupmod 并不提供设置它的选项，要维护管理员名单得改用 gpasswd 这类专门工具。

修改完成后应当复查结果。用 getent group 加新名字或新 GID 查询，可以确认组名、GID 和成员列表是否已更新；用 id 加用户名查询，可以确认用户的主组是否已经跟着指向新的 GID 或新的组名。管理另一套根目录树下的系统时，可以用 -R 指定 chroot 目录，或用 -P 指定前缀目录，两者的配置来源和修改范围略有不同。

## 常用选项

- `-g GID`：把指定组的 GID 改为 GID，值必须是非负十进制整数且默认要唯一，除非配合 -o。以该组为主组的用户会同步更新，但旧 GID 所属的文件需要手工迁移。长选项形式为 --gid。

- `-n NEW_GROUP`：把组的名字改为 NEW_GROUP，GID 不变，成员关系和主组关联都靠 GID 因而自动延续。长选项形式为 --new-name。

- `-o`：与 -g 配合使用，允许把 GID 改成已经被其他组占用的值，此时 GID 到组名的映射不再唯一。长选项形式为 --non-unique。

- `-p PASSWORD`：设置组的加密口令，参数是经过 crypt 算法生成的密文而不是明文。由于命令行参数可被其他用户通过进程列表看到，这个选项并不推荐使用。长选项形式为 --password。

- `-U USERS`：用逗号分隔的用户名列表替换组的现有成员列表。单独使用会覆盖原有成员，想追加需要再加 -a。长选项形式为 --users。

- `-a`：与 -U 配合使用，把 -U 给出的用户追加到现有成员列表末尾，而不是替换整个列表。长选项形式为 --append。

- `-R CHROOT_DIR`：在指定的 chroot 目录中应用修改，并使用该目录下的配置文件，只接受绝对路径。长选项形式为 --root。

- `-P PREFIX_DIR`：在指定前缀目录树的根文件系统下修改配置文件，不执行 chroot，主要用于准备交叉编译目标。长选项形式为 --prefix。

- `-h`：显示帮助信息后退出。长选项形式为 --help。

## 常用用法示例

**修改组的 GID**

用 -g 把已有组的 GID 换成新的数值，这里以 developers 组为例。

```bash
groupmod -g 2000 developers
getent group developers
```

输出：

```
developers:x:2000:
```

GID 字段从原来的 1001 变成了 2000，组名和其余字段不变。要注意的是，如果磁盘上还有归属为 1001 的文件，它们不会自动改成 2000，需要管理员自行用 chgrp 迁移，否则这些文件就不再归 developers 组所有。

**修改组的名字**

用 -n 给组换一个新名字，GID 保持不变。

```bash
groupmod -n devteam developers
getent group devteam
```

输出：

```
devteam:x:2000:
```

组名从 developers 变成了 devteam，GID 仍是 2000。这正是改名与改 GID 的关键差别：名字变了但数字标识没变，所以成员关系和文件归属都不受影响。

**确认改名后用户的主组仍以 GID 关联**

改完组名后查看用户记录，可以验证用户的主组是跟着 GID 走的。

```bash
getent passwd alice
id alice
```

输出：

```
alice:x:1001:2000::/home/alice:/bin/bash
uid=1001(alice) gid=2000(devteam) groups=2000(devteam)
```

getent passwd 输出的第四个字段是数字 2000，也就是主组 GID，里面并不保存组名；id 命令把这个数字解析成了 devteam。所以即便组改了名，alice 依然属于同一个组，不需要对用户做任何改动。

**允许把 GID 改成重复值**

默认情况下 GID 必须唯一，加上 -o 才能改成别的组已经在用的值。

```bash
groupmod -o -g 2000 testers
getent group testers
getent group devteam
```

输出：

```
testers:x:2000:
devteam:x:2000:
```

两个组现在共用 GID 2000。这样做会让 GID 与组名的对应关系变得模糊，多数管理工具按 GID 反查时只能返回其中一个名字，除非有特殊需求，一般不建议这样配置。

**向组中追加成员**

用 -a 配合 -U 可以在保留现有成员的前提下增加新成员。

```bash
groupmod -a -U charlie devteam
getent group devteam
```

输出：

```
devteam:x:2000:alice,bob,charlie
```

成员列表从 alice,bob 扩展为 alice,bob,charlie，原有两人被保留，charlie 被加到了末尾。如果这里省略 -a，结果就会完全不同，原有成员会被新列表覆盖。

**整体替换组成员列表**

单独使用 -U 会把成员列表整个换成新给出的名单。

```bash
groupmod -U alice,bob devteam
getent group devteam
```

输出：

```
devteam:x:2000:alice,bob
```

上一步追加进来的 charlie 从成员列表里消失了，因为 -U 是替换而不是追加。这个选项适合需要精确设定成员名单的场景，执行前最好先确认新名单没有漏掉本应保留的人。

**修改组的加密口令**

用 -p 写入经过 crypt 加密的组口令，这里换一个组来演示，避免影响后面的验证。

```bash
groupmod -p '$1$xyz98765$Ab3Cd5Ef7Gh9Ij1Kl2Mn4/' secureteam
grep '^secureteam:' /etc/gshadow
```

输出：

```
secureteam:$1$xyz98765$Ab3Cd5Ef7Gh9Ij1Kl2Mn4/::
```

逐字段解释这一行：secureteam 是组名，$1$xyz98765$Ab3Cd5Ef7Gh9Ij1Kl2Mn4/ 是加密后的口令，后面两个空字段依次是组管理员列表和成员列表。组口令设置后，不属于该组的用户在用 newgrp 切换时就需要输入它。

**一次完成改名和改 GID**

两个选项可以写在一条命令里同时生效，适合需要整体调整组的场合。

```bash
groupmod -n devops -g 2100 devteam
getent group devops
getent passwd alice
```

输出：

```
devops:x:2100:alice,bob
alice:x:1001:2100::/home/alice:/bin/bash
```

第一行说明组名变成了 devops、GID 变成了 2100，成员列表保持原样。第二行说明 alice 的 /etc/passwd 记录中主组 GID 也自动从 2000 更新成了 2100，这正是 groupmod 处理 GID 时对用户记录所做的同步。

**验证两个配置文件中的记录保持一致**

组名和 GID 改动后，/etc/group 与 /etc/gshadow 中的对应记录也应该同步更新。

```bash
getent group devops
grep '^devops:' /etc/gshadow
```

输出：

```
devops:x:2100:alice,bob
devops:!::alice,bob
```

两行的组名都是 devops，成员列表都是 alice,bob，说明两个文件保持一致。/etc/group 中的 x 是密码占位符，/etc/gshadow 中的感叹号表示组口令处于锁定状态，也就是没有设置口令，属于正常情况。

**在指定目录树中修改组**

用 -R 可以把改动应用到另一个 chroot 目录里的账户数据库，而不是当前系统。

```bash
groupmod -R /mnt/chroot -g 2200 oldgrp
grep '^oldgrp:' /mnt/chroot/etc/group
```

输出：

```
oldgrp:x:2200:
```

GID 改为 2200 的记录出现在 /mnt/chroot/etc/group 中，当前系统的 /etc/group 不受影响。这种做法常用于维护离线系统镜像或交叉编译目标的账户配置。
