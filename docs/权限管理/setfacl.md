# setfacl

## 功能

设置文件的访问控制列表 ACL

## 基本用法

```bash
setfacl [-bkndRLPvh] [{-m|-x} acl_spec] [{-M|-X} acl_file] 文件...
```

setfacl 用来给文件和目录设置访问控制列表。传统权限只能区分属主、所属组和其他人，而 ACL 允许你在这个基础上为任意指定的用户或组单独授予或收回权限，setfacl 就是完成这种精细设置工具。最常用的写法是 setfacl -m 加上一条 ACL 规则再跟上文件名，例如 setfacl -m u:lisa:r file，意思是在 file 上给 lisa 增加读权限。

ACL 规则有固定的写法。u:用户名:权限 表示指定某个用户，u::权限 表示属主，g:组名:权限 表示指定某个组，g::权限 表示所属组，o:权限 表示其他人，m:权限 表示有效权限掩码。权限可以用 rwx 这样的字母组合，也可以用 4、2、1 相加得到的数字。规则里的用户名和组名也能写成对应的数字 ID，大写 X 表示仅当目标本身是目录、或已经对某个用户具有执行权限时才赋予执行位，这样批量处理时能避免给普通文件乱加执行权限。

修改和设置有两种层次。setfacl -m 只修改你提到的那些条目，其他已有的 ACL 条目保持不动，这是日常最安全、最常用的方式。而 --set 和 --set-file 是用一整套新规则整体替换原有 ACL，原有的扩展条目会被清掉，所以使用时要写全所有需要的条目。要删除某些条目用 -x，它只去掉指定的条目而保留其余；-b 则一次性删除所有扩展条目，只留下属主、属组、其他人这三条基本条目；-k 专门删除目录的默认 ACL。

默认 ACL 是 setfacl 的一个重要能力。加上 -d 后，所有操作都作用于默认 ACL，普通规则会被提升为默认规则，使得在该目录下新建的文件和子目录自动继承这些权限。典型做法是 setfacl -d -m u:lisa:rwx dir，让以后在 dir 里创建的东西都给 lisa 相应权限。注意只有目录才有默认 ACL，对普通文件设置默认规则是不允许的。

有一个贯穿始终的概念是 mask 掩码。只要 ACL 里出现了命名用户或命名组条目，就必须有一个 mask 来限定这些条目的权限上限。默认情况下 setfacl 会自动重算 mask，把它设为属主组、所有命名用户和命名组权限的并集；如果显式给出了 mask，就以给出的为准，除非再加 --mask 强制重算。加 -n 则不重算。理解这一点很关键：当你给某用户设置 rwx，随后又发现实际权限只有 r-x，多半就是 mask 在起作用，可以用 getfacl 查看被 #effective: 标注的真实权限。

使用 setfacl 有几个前提条件。所在文件系统必须支持 ACL，否则 setfacl 只能尽量用传统权限位去近似表示 ACL，并报错退出。只有文件属主和具有相应能力的进程（root）才能修改 ACL。另外，用 ls -l 查看时，权限字符串末尾如果出现一个加号，例如 -rw-rwxr--+，就表示该文件带有扩展 ACL，这是快速判断某个文件是否设置了 ACL 的常用方法；此时 ls -l 显示的属组那一位实际对应的是 mask，而不是单纯的属组权限。setfacl 读取 -M、-X 输入时接受 getfacl 的输出格式，因此配合掩码、备份与恢复可以完成整套权限的迁移。

## 常用选项

- `-m`, `--modify`：修改 ACL，只改动命令行给出的条目，其余已有条目保持不变。后面跟一条或多条以逗号分隔的 ACL 规则，规则中必须写明权限，例如 -m u:lisa:r,g:dev:rx。这是最常用、影响面最小的设置方式。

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

- `-`：如果文件名参数单独是一个减号，setfacl 从标准输入读取文件列表，一行一个路径，便于和其他命令通过管道组合批量处理。

## 常用用法示例

**给指定用户增加读权限**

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

这条命令会按照 project.acl 中记录的内容恢复整棵目录树每个文件的属主、所属组、ACL 和 setuid、setgid、粘滞位，常用于迁移目录或灾难恢复。--restore 不能和其他选项混用，唯一的例外是 -P 和 --test；若备份来自绝对路径，导出时记得给 getfacl 加上 -p 以保留前导斜杠。
