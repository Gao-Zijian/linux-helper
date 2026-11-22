# getfacl

## 功能

显示文件的访问控制列表 ACL

## 基本用法

```bash
getfacl [-aceEsRLPtpndvh] 文件...
```

getfacl 用来查看某个文件或目录上设置的访问控制列表。传统的 Unix 权限只有属主、所属组、其他人三组，而 ACL 能在此基础上为指定的某个用户或某个组单独设定权限，getfacl 就是把这些更细致的权限设置完整地展示出来。你只要把文件路径交给它，例如 getfacl project，屏幕上就会列出这个文件的名称、属主、所属组，以及一条条权限条目。

它读取到的内容不只是"谁能读、谁能写"这么简单。输出里既包含对应传统权限的属主、属组、其他人这三个基本条目，也包含为具体用户和具体组额外添加的命名条目，还会单独列出一个叫 mask 的有效权限掩码。getfacl 默认会把名义权限和实际生效权限都呈现出来：当某条命名权限被 mask 压低时，它会在该行末尾用 #effective: 注释标出真正有效的权限，让你一眼看出设置的权限和最终能用的权限之间的差别。

对于目录，getfacl 还能显示默认 ACL。默认 ACL 不直接决定这个目录本身的访问，而是规定以后在这个目录里新建的文件和子目录该继承什么样的权限。带有 default: 前缀的条目就是默认 ACL，这在搭建多人协作共享目录时特别有用——你只需在父目录上设置一次，之后新建的文件自动带上合适的权限。要注意只有目录才能拥有默认 ACL，普通文件永远没有。

getfacl 的输出被设计成可以直接作为 setfacl 的输入，因此它常被用来做权限备份和迁移：先用 getfacl -R 把整个目录树的权限导出到文件，需要时在另一台机器上用 setfacl --restore 原样恢复。查看时也能按需筛选，比如只看访问 ACL、只看默认 ACL、隐藏表头、用数字代替用户名、递归列出子目录等等。如果所在文件系统不支持 ACL，getfacl 就退化成只显示传统权限位对应的那三条基本条目。还有一个前提是进程要对文件所在目录有搜索（执行）权限，才能读取到它的 ACL。

## 常用选项

- `-a`, `--access`：只显示文件的访问 ACL，也就是直接控制当前对象访问的那些条目。默认情况下 getfacl 会把访问 ACL 和默认 ACL 一起显示，加上这个选项后就只保留访问部分，默认 ACL 不再出现。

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

- `-`：如果文件名参数单独是一个减号，getfacl 会从标准输入读取文件列表，一行一个文件名。这样可以和 find 这类命令通过管道组合，批量查看一大批文件的 ACL。

## 常用用法示例

**查看普通文件的基本 ACL**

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

生成的 project.acl 记录了每个文件的属主、所属组、权限和特殊位。日后执行 `setfacl --restore=project.acl` 即可把整套权限恢复回来，迁移目录或做灾备时非常有用；若需要保留绝对路径，记得加上 -p。
