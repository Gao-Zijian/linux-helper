# tar

## 功能

把多个文件和目录收集起来打包成一个归档文件并按需压缩

## 基本用法

```bash
tar [选项] [归档文件] [待打包文件...]
```

tar 把一批文件和目录写进同一个文件里，这个结果就叫归档文件。归档会把它们原本的目录结构、文件名、权限、属主和修改时间一并保存下来，日后可以完整地还原。一次操作由三部分组成：先决定做什么，再指明对哪个归档做，最后给出涉及哪些文件。这三部分分别由主操作选项、紧跟 -f 的归档文件名和命令行末尾的文件列表承担。

主操作选项决定这一趟要干的活。-c 表示创建，把给出的文件打进一个新归档；-x 表示解出，把归档里的成员还原到磁盘；-t 表示列出，只看看里面装了什么而不动它；-r 表示追加，把新文件加到已有归档的末尾；-u 表示更新，只有当某个文件比归档里的副本更新时才把它追加进去。这几个动作一次只选一个，写多个时由最后出现的主操作决定实际行为，所以通常只写一个就够了。

归档放在哪儿由 -f 告诉它，紧随其后的参数就是归档文件名，例如 -f backup.tar。压缩交给另外几个选项：-z 调用 gzip，-j 调用 bzip2，-J 调用 xz，它们都和 -c 或 -x 写在一起，像 -czf 就是创建并用 gzip 压缩，-xzf 是用 gzip 解压并还原。加上 -v 会在处理每个文件时把名字打印出来，方便确认进度，也便于事后核对归档内容。

-C 是个位置敏感的选项，它只影响写在它后面的相对路径。项目里常见的做法是先切到项目的父目录再打包，这样归档里记录的是 project/README.md 这样的相对路径，而不是一长串绝对路径，解包时也就不会把文件铺得到处都是。解包时若发现归档最外层统一套着一个目录，而你想让内容直接落到当前位置，可以用 --strip-components=N 去掉前面 N 层路径，N 取 1 就是去掉最外面那层目录名。

路径上有个必须留意的细节。默认创建归档时，tar 会自动去掉文件名开头的斜杠，并给出一条 Removing leading `/' from member names 的提示，归档里存的是 etc/hostname 而不是 /etc/hostname。这是出于安全考虑：一旦归档保留了绝对路径，解包时尤其是以 root 身份，文件会被写到原来的绝对位置，可能覆盖系统文件。确实要保留前导斜杠时才显式加 -P，但解包这类归档务必先确认来源可靠。

打包时想跳过某些文件，用 --exclude=模式 指定要排除的名字，模式支持通配符，需要排除多类文件时可以重复写多次；--wildcards 则让列出和解包时也能用通配符去匹配成员名。下面两条命令展示了项目备份中最常见的组合：先切目录打包，再解到别处并去掉顶层路径。

```bash
tar -czf /backup/project.tar.gz -C /home/user project
tar -xzf /backup/project.tar.gz -C /tmp/restore --strip-components=1
```

## 常用选项

- `-c`：创建新的归档文件，把命令行上给出的文件和目录写进去。目录默认会连同其内容递归地一起打包，它是打包这个动作的核心选项。

- `-x`：从归档中解出文件，把成员按记录的路径和属性还原到磁盘。若后面跟了成员名，则只解出指定的那几个。

- `-t`：列出归档的内容清单，只显示成员名字而不真正解包。配合 -v 可以看到权限、属主、大小、时间等详细信息。

- `-r`：把文件追加到已有归档的末尾。目标必须是未压缩的普通归档，压缩过的归档无法直接追加。

- `-u`：更新归档，只有当指定文件比归档中的同名成员修改时间更新时才把它追加进去。旧版本不会被替换，而是继续留在归档里，因此归档中可能出现同名成员的多个副本。

- `-A`：把一个归档的内容拼接追加到另一个归档末尾。参与拼接的归档格式必须一致，压缩归档不能拼接。

- `-f`：指定归档文件名，紧跟其后的参数就是归档路径。它几乎每次都会出现，因为不指定时 tar 会去找默认的磁带设备而不是你要的文件。

- `-v`：显示详细过程，把正在处理的每个文件名打印出来。多用几个 -v（如 -vv）还能看到更细的信息。

- `-z`：调用 gzip 处理归档数据，创建时压缩、解包时解压，总是与 -c 或 -x 组合使用。

- `-j`：调用 bzip2 处理归档数据，用法与 -z 类似，生成的归档通常以 tar.bz2 结尾。

- `-J`：调用 xz 处理归档数据，压缩率通常更高，生成的归档以 tar.xz 结尾。

- `-C`：在处理文件前先切换到指定目录。它是位置敏感的，只影响写在它之后的相对路径参数，因此常放在文件列表前面用来整理归档内的路径层级。

- `-p`：解包时保留归档中记录的权限设置，把文件权限还原成归档时的样子。普通用户解包时默认会适当放宽权限，加上它则尽量原样恢复。

- `-P`：保留文件名开头的斜杠，创建归档时不去掉绝对路径的前导斜杠。解包这类归档会把文件写到绝对位置，有覆盖系统文件的风险，使用前要确认归档来源。

- `--exclude=模式`：把匹配指定模式的文件排除在归档之外，模式支持通配符，需要排除多类文件时可重复使用该选项。

- `--wildcards`：在成员名的匹配中使用通配符，影响列出和解包时按名字筛选成员的行为。

- `--strip-components=N`：解包时从每个成员的路径开头去掉 N 层目录，常用于去掉归档最外层统一的目录名，让内容直接落到目标目录。

- `--delete`：从归档中删除指定的成员，删除后会重写归档文件。它不能作用于压缩归档。

- `-O`：把解出的文件内容写到标准输出而不是磁盘上，适合只查看某个成员的内容或把它交给管道处理。

- `-k`：解包时不覆盖已经存在的文件，目标文件若已存在就跳过，用于保护现有数据。

- `-N`：只归档比指定日期更新的文件，只有该日期之后的改动才会被打包进去，常用于做增量备份。

## 常用用法示例

**把目录打包成归档文件**

这是最基本的用法。当前目录下有一个 project 目录，用 -c 创建、-f 指定文件名，就能把它连同内容打成一个包。

```bash
tar -cf project.tar project/
ls -l project.tar
```

输出：

```
-rw-r--r-- 1 user user 8192 Jan 15 10:35 project.tar
```

归档 project.tar 已经生成，大小 8192 字节。

**创建 gzip 压缩归档**

把 -z 和 -c、-f 写在一起（合并为 -czf），打包的同时用 gzip 压缩，生成的文件通常以 tar.gz 结尾。

```bash
tar -czf project.tar.gz project/
ls -l project.tar project.tar.gz
```

输出：

```
-rw-r--r-- 1 user user 8192 Jan 15 10:35 project.tar
-rw-r--r-- 1 user user 2148 Jan 15 10:36 project.tar.gz
```

同样一批文件，压缩后的 project.tar.gz 只有 2148 字节，明显小于未压缩的 8192 字节。

**列出归档里有哪些文件**

用 -t 查看归档内容，不会把文件解出来。

```bash
tar -tf project.tar
```

输出：

```
project/
project/README.md
project/src/
project/src/main.c
project/src/util.c
project/docs/
project/docs/guide.txt
project/config.ini
```

目录成员以斜杠结尾，文件按其相对路径逐行列出，能看到完整的目录层级。

**查看归档的详细清单**

给 -t 再加一个 -v，会像 ls -l 那样逐项显示详细信息。

```bash
tar -tvf project.tar
```

输出：

```
drwxr-xr-x user/user         0 2024-01-15 10:30 project/
-rw-r--r-- user/user      1234 2024-01-15 10:30 project/README.md
drwxr-xr-x user/user         0 2024-01-15 10:30 project/src/
-rw-r--r-- user/user      2048 2024-01-15 10:30 project/src/main.c
-rw-r--r-- user/user       512 2024-01-15 10:30 project/src/util.c
drwxr-xr-x user/user         0 2024-01-15 10:30 project/docs/
-rw-r--r-- user/user       890 2024-01-15 10:30 project/docs/guide.txt
-rw-r--r-- user/user       256 2024-01-15 10:30 project/config.ini
```

每一行的字段依次是：第一列十位权限串，开头 d 表示目录，- 表示普通文件，其后三组 rwx 分别对应属主、属组和其他用户的读写执行权限；第二列是属主和属组，这里都是 user；第三列是以字节为单位的大小，目录通常显示为 0；第四、五列是修改日期和时间，即 2024-01-15 10:30；最后一列是成员在归档中的路径名。

**把归档解包到当前目录**

用 -x 解包，不给 -v 时命令安静地完成任务，成功后没有任何输出。

```bash
tar -xf project.tar
```

（无输出）

tar 默认把成员还原到当前目录，并按归档记录重建 project 目录及其中的文件。解包不会打印进度，是否成功可以用 echo $? 查看退出状态，为 0 即成功。

**用 -C 从别的目录打包并保持路径简洁**

因为 -C 只作用于其后的相对路径，常见的做法是先切到父目录，再只把项目目录名交给 tar，这样归档里不会带上冗长的绝对路径。

```bash
tar -czf /backup/project.tar.gz -C /home/user project
tar -tzf /backup/project.tar.gz
```

输出：

```
project/
project/README.md
project/src/
project/src/main.c
project/src/util.c
project/docs/
project/docs/guide.txt
project/config.ini
```

归档内的路径都以 project/ 开头，而不是 /home/user/project/，这正是 -C 放在文件列表前带来的效果，解包时不会把文件写到深层目录里。

**解包到指定目录**

同样利用 -C，把归档还原到一个空的临时目录，便于检验或试运行。

```bash
mkdir -p /tmp/restore
tar -xf project.tar -C /tmp/restore
ls /tmp/restore/project
```

输出：

```
README.md  config.ini  docs  src
```

文件被解到 /tmp/restore/project 下，原来的 project.tar 本身不受影响，可以反复解包到不同位置。

**解包时去掉顶层路径**

归档里所有成员都在 project/ 这一层下面，加 --strip-components=1 去掉这一层，内容就直接落在当前目录。

```bash
mkdir -p /tmp/flat
tar -xzf project.tar.gz -C /tmp/flat --strip-components=1
ls /tmp/flat
```

输出：

```
README.md  config.ini  docs  src
```

当前目录下不再多出 project 一层，README.md、docs、src 直接出现，这正是去掉一层路径的结果。若写 --strip-components=2，则会继续去掉 src/、docs/ 这一层，把里面的文件也铺到当前目录。

**向已有归档追加文件**

-r 把新文件加到未压缩归档的末尾，适合归档已经生成后又想补进去几个文件的情形。

```bash
echo "extra" > extra.txt
tar -rf project.tar extra.txt
tar -tf project.tar | tail -3
```

输出：

```
project/docs/guide.txt
project/config.ini
extra.txt
```

新增的 extra.txt 出现在清单末尾，说明它被成功追加。注意 -r 不能用于 project.tar.gz 这类压缩归档。

**只把更新的文件追加进归档**

-u 会比较文件与归档中副本的修改时间，只有更新的才追加，常用于增量备份。

```bash
echo "new content" >> project/README.md
tar -uf project.tar project/README.md
tar -tvf project.tar | grep README.md
```

输出：

```
-rw-r--r-- user/user      1250 2024-01-15 11:02 project/README.md
-rw-r--r-- user/user      1234 2024-01-15 10:30 project/README.md
```

清单里出现了两条 README.md：上面一条是 11:02 修改后新追加的版本，大小 1250；下面一条是原来 10:30 的旧版本，大小 1234。-u 不会删除旧副本，解包时后出现的版本通常会覆盖先出现的版本。

**从归档中删除指定文件**

--delete 从归档里移除某个成员，它只能作用于未压缩的归档。

```bash
tar --delete -f project.tar project/docs/guide.txt
tar -tf project.tar | grep docs
```

输出：

```
project/docs/
```

guide.txt 已经不在清单里，只剩下空的 docs 目录成员，说明删除成功。

**打包时排除不需要的文件**

假设 project 下还有一个 cache 目录存放临时文件，用 --exclude 把它排除掉。

```bash
tar -czf clean.tar.gz --exclude='project/cache' project/
tar -tzf clean.tar.gz
```

输出：

```
project/
project/README.md
project/src/
project/src/main.c
project/src/util.c
project/docs/
project/docs/guide.txt
project/config.ini
```

与之前的清单相比，project/cache 及其中的内容完全没有出现。--exclude 的模式支持通配符，写成 --exclude='*.log' 就能排除所有日志文件。

**保留绝对路径时的提示**

默认创建归档时 tar 会去掉前导斜杠并给出警告；显式加 -P 才会保留绝对路径。

```bash
tar -cf abs.tar /etc/hostname
```

输出：

```
tar: Removing leading `/' from member names
```

这条警告写在标准错误上，说明前导斜杠已被去掉，归档里实际存的是 etc/hostname。若改用 tar -Pcf abs.tar /etc/hostname，成员名就保留为 /etc/hostname，解包时会写到绝对路径，可能覆盖系统文件，因此只在确认来源可靠时才这样做。
