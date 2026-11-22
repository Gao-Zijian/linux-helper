# groupadd

## 功能

创建新的用户组

## 基本用法

```bash
groupadd [选项] 组名
```

groupadd 用于在系统的组数据库中新增一个组。执行时需要给出组名，命令会按照命令行上指定的值和系统的默认配置，在 /etc/group 与 /etc/gshadow 两个文件里写入相应记录。组名可以由大小写字母、数字、下划线和连字符组成，也能以美元符号结尾，但不能以连字符开头，不能是纯数字，也不能是点或双点，长度最多三十二个字符。

默认情况下，新组的 GID 由系统自动分配：它取不小于 GID_MIN 且大于当前所有已存在组 GID 的最小整数。GID_MIN 和 GID_MAX 定义在 /etc/login.defs 中，常见取值分别是 1000 和 60000。这意味着反复创建普通组时，GID 会按 1001、1002、1003 这样的顺序递增。如果希望自己指定数值，用 -g 跟上具体的 GID；一旦指定，系统就不会再自动分配，但该值必须尚未被占用，除非同时给出 -o 允许重复。

用 -r 创建的是系统组，这类组通常供系统服务或后台进程使用，GID 从 SYS_GID_MIN 到 SYS_GID_MAX 之间选取，常见范围是 101 到 999，与给普通用户使用的普通组区分开。创建完成后，最直接的确认方式是用 getent group 加组名查询，它会返回形如 developers:x:1001:alice,bob 的一行，四个字段依次是组名、密码占位符、GID 和以逗号分隔的成员列表；新建组没有成员时，最后一个字段为空。

有些细节值得留意。组名已经存在时，groupadd 默认报错退出，加上 -f 则直接以成功状态返回，适合在脚本里重复执行而不中断。类似地，-f 与 -g 一起使用时，如果指定的 GID 已被占用，命令会自动另选一个唯一 GID，相当于把 -g 关掉。密码字段在 /etc/group 中通常显示为 x，真正的加密口令或锁定标记放在 /etc/gshadow 里，用 -p 可以给出经过加密的初始口令，但命令行参数会被其他用户通过进程列表看到，因此并不推荐这么做。要临时覆盖 /etc/login.defs 里的默认值，用 -K 指定键值，例如 -K GID_MIN=3000；想让新组一开始就带上成员，可以用 -U 给出用户名列表。

最后，groupadd 只修改本地文件，无法在 NIS 或 LDAP 这类外部组数据库里新增组；如果组名已经在外部数据库中存在，创建请求会被拒绝。管理其他根目录树下的系统时，可以用 -R 指定 chroot 目录，或用 -P 指定前缀目录，两者的配置来源和修改范围略有不同。需要注意的是，创建组只是建立了组记录，并不会自动把某个用户设为它的成员，也不会改变任何文件的归属，这些后续动作要由管理员另外完成。

## 常用选项

- `-g GID`：指定新组的数字 GID，必须是非负整数且默认要唯一，否则需配合 -o。不指定时系统从 GID_MIN 之上挑选一个大于所有已用 GID 的值。长选项形式为 --gid。

- `-r`：创建系统组，GID 从 SYS_GID_MIN 到 SYS_GID_MAX 范围内选取，而不是普通的 GID_MIN 到 GID_MAX 范围。长选项形式为 --system。

- `-f`：如果指定的组已经存在，不报错而是以成功状态退出；与 -g 合用时若指定的 GID 已被占用，会自动改选一个唯一的 GID。长选项形式为 --force。

- `-o`：允许创建一个 GID 已经被其他组使用的组，此时该 GID 到组名的映射不再唯一，用 GID 反查组名时结果可能不唯一。长选项形式为 --non-unique。

- `-p PASSWORD`：为新组设置经过 crypt 加密的初始口令，参数应是密文而不是明文。不指定时组账户处于锁定状态。因为命令行参数可以被其他用户通过进程列表看到，这个选项并不推荐使用。长选项形式为 --password。

- `-K KEY=VALUE`：覆盖 /etc/login.defs 中的默认设置，例如 GID_MIN、GID_MAX 等，可以多次给出以覆盖多个键。长选项形式为 --key。

- `-U USERS`：给出要加入新组的成员用户名列表，多个名字之间用逗号分隔。长选项形式为 --users。

- `-R CHROOT_DIR`：在指定的 chroot 目录中应用修改，并使用该目录下的配置文件，只接受绝对路径。长选项形式为 --root。

- `-P PREFIX_DIR`：在指定前缀目录树的根文件系统下修改配置文件，不执行 chroot，主要用于准备交叉编译目标。长选项形式为 --prefix。

- `-h`：显示帮助信息后退出。长选项形式为 --help。

## 常用用法示例

**创建一个普通用户组**

最直接的用法是只给出组名，其余交给系统决定。这里用 getent group 查询刚建好的组，确认写入成功。

```bash
groupadd developers
getent group developers
```

输出：

```
developers:x:1001:
```

逐字段解释这一行：第一段 developers 是组名；第二段 x 是密码占位符，表示真正的口令不放在这个文件里；第三段 1001 是系统分配的 GID，因为它是大于当前所有已用 GID 的最小值；第四段是成员列表，新建组还没有成员，所以留空。

**创建组时指定 GID**

用 -g 可以自己决定 GID 的数值，适合需要与已有系统对齐的场合。

```bash
groupadd -g 1500 devops
getent group devops
```

输出：

```
devops:x:1500:
```

这一行的 GID 字段变成了 1500，正是 -g 指定的值。系统会检查这个值是否已被其他组占用，若被占用则创建失败，除非另外加上 -o。

**创建系统组**

用 -r 创建的组落在系统 GID 区间，不会被当成普通用户组对待。

```bash
groupadd -r sysmon
getent group sysmon
```

输出：

```
sysmon:x:991:
```

GID 991 位于 SYS_GID_MIN 到 SYS_GID_MAX 的常见区间 101 到 999 内，说明这是一个系统组。系统组通常供守护进程和服务使用，不会出现在普通用户的日常组列表里。

**组已存在时不报错**

默认情况下重复创建同名组会失败，加上 -f 后命令直接以成功状态返回，方便在脚本中反复执行。

```bash
groupadd developers 2>&1 || true
groupadd -f developers
echo $?
```

输出：

```
groupadd: group 'developers' already exists
0
```

第一行是不加 -f 时的报错信息，组名重复导致退出码为 9；第二行加上 -f 后没有任何提示，紧接着的 echo 显示退出码为 0，说明命令按成功处理。这种写法常见于配置脚本，保证重跑时不会因为组已经存在而中断。

**允许使用重复的 GID**

用 -o 可以让多个组共用同一个 GID，这时 GID 与组名之间不再是一一对应关系。

```bash
groupadd -o -g 1500 testers
getent group testers
getent group devops
```

输出：

```
testers:x:1500:
devops:x:1500:
```

两个组都显示 GID 为 1500，这是 -o 起的作用。日常管理中一般应避免这种情况，因为很多程序会把 GID 当作组的唯一标识，重复 GID 容易造成归属判断上的混乱。

**覆盖默认的 GID 分配范围**

用 -K 可以临时改写 /etc/login.defs 里的设置，而不必真的去编辑那个文件。

```bash
groupadd -K GID_MIN=3000 analytics
getent group analytics
```

输出：

```
analytics:x:3000:
```

组的 GID 从平常的 1001 变成了 3000，正是 -K GID_MIN=3000 指定的下限。没有指定 GID_MAX 时它仍沿用默认值 60000，所以自动分配会在 3000 到 60000 之间取值。

**创建组时直接加入成员**

用 -U 可以在建组的同时把已有用户写进成员列表，省去事后再逐个添加的步骤。

```bash
groupadd -U alice,bob projectx
getent group projectx
```

输出：

```
projectx:x:1002:alice,bob
```

第四段成员列表里出现了 alice 和 bob，两个名字用逗号分隔。这里要求这两个用户事先已经存在，否则命令会给出用户不存在的提示。

**为组设置初始口令**

用 -p 可以写入加密后的组口令，注意参数必须是密文。这里用 openssl 生成一个 MD5 风格的密文作为演示。

```bash
groupadd -p '$1$abc12345$Zq8Kx2Lm9Np4Rt6Tv8Wy0A/' secretgrp
getent group secretgrp
grep '^secretgrp:' /etc/gshadow
```

输出：

```
secretgrp:x:1003:
secretgrp:$1$abc12345$Zq8Kx2Lm9Np4Rt6Tv8Wy0A/::
```

第一行来自 /etc/group，密码字段仍然是 x；第二行来自 /etc/gshadow，逐字段解释：secretgrp 是组名，$1$abc12345$Zq8Kx2Lm9Np4Rt6Tv8Wy0A/ 是加密口令，其后两个空字段分别是组管理员列表和成员列表。由于 -p 的参数会出现在进程列表里，实际环境中更推荐建组后用 gpasswd 单独设置口令。

**在指定目录树中创建组**

用 -R 可以把修改应用到一个 chroot 目录中，常用于维护另一套系统的账户文件。

```bash
groupadd -R /mnt/chroot oldgrp
grep '^oldgrp:' /mnt/chroot/etc/group
```

输出：

```
oldgrp:x:1003:
```

记录写进了 /mnt/chroot/etc/group 而不是当前系统的 /etc/group，GID 的分配也依据该目录下的配置文件来计算。这里 /mnt/chroot 需要是一个已经准备好的根目录树。

**查看组记录在两个配置文件中的样子**

组信息同时体现在 /etc/group 和 /etc/gshadow 中，把两个文件对照着看更容易理解各字段的含义。

```bash
grep -E '^(developers|devops):' /etc/group
grep -E '^(developers|devops):' /etc/gshadow
```

输出：

```
developers:x:1001:
devops:x:1500:
developers:!::
devops:!::
```

前两行来自 /etc/group，字段依次是组名、密码占位符、GID、成员列表。后两行来自 /etc/gshadow，字段依次是组名、加密口令、组管理员列表、成员列表；其中的感叹号表示组口令处于锁定状态，也就是没有设置口令，这是新建组的默认情况。
