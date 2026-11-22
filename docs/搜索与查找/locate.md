# locate

## 功能

从文件名数据库中快速定位文件路径

## 基本用法

```bash
locate [选项] 模式...
```

locate 的查找速度和 find 完全不在一个量级，原因在于它根本不去遍历磁盘。系统里预先保存着一份文件名数据库，常见实现 mlocate 或 plocate 把它放在 /var/lib/mlocate/mlocate.db，里面记录了建立数据库那一刻整个文件系统里所有文件的路径。locate 要做的只是打开这份数据库，在里面检索包含给定模式的字符串，然后命中就输出，整个过程通常在瞬间完成，即使搜索整个系统也几乎感觉不到延迟。

"查快照"这个机制带来一个必须记住的代价：结果可能滞后。刚创建的文件还没进数据库，locate 搜不到；已经删除的文件依旧留在数据库里，locate 照样会列出来。数据库一般由系统的定时任务每天更新一次，也可以随时手工执行 sudo updatedb 重建。如果你刚装了软件或刚下载了文件却搜不到，先更新数据库往往就解决了。

给的模式如果不包含通配符，locate 会找出数据库里所有"包含这个字符串"的路径，而不是要求完全相等。模式里可以使用星号、问号和方括号这些通配符，此时要求整条路径与模式精确匹配，所以通常会写成 *关键词* 这种前后都带星号的形式。因为通配符对 shell 也有特殊含义，含通配符的模式一定要用引号包起来，否则会被 shell 提前展开。默认匹配的是完整路径，想只按最后一段文件名匹配，要加 -b。

还有几点值得留意。数据库在建立时受权限限制，普通用户可能看不到某些只有管理员才有权限访问的目录条目。加上 -e 之后，locate 会对每个结果做一次实时存在性检查，这能过滤掉已删除的文件，但匹配项很多时会明显变慢。当输出直接送到终端时，文件名里的特殊字符会被转义显示，而重定向到文件或管道时则原样输出。最后，locate 找到的是路径字符串，它并不保证你对这些文件有读写权限。

## 常用选项

- `-i`：忽略大小写，模式和数据库中的路径都不区分大小写。记不清文件名的大小写时非常方便，例如 locate -i readme 能同时匹配 README、readme 和 ReadMe。

- `-c`：只输出匹配结果的总数，而不逐条列出路径。想快速知道某个关键词命中多少个文件时用它。如果同时给了 -p，则仍然会把结果打印出来。

- `-l N`：把结果数量限制为 N 条，避免一次刷屏。它和 -c 一起用时，统计数字也不会超过这个上限，例如 locate -c -l 10 python 最多只报告 10 条。

- `-b`：只按文件名最后一段（基名）匹配，而不是整条路径。例如 locate -b passwd 只会匹配名叫 passwd 的文件，而不会因为某个目录叫 passwd 就命中整条路径。

- `-r`：把模式当作正则表达式来解释，而不是默认的 glob 通配模式。正则表达式匹配的是完整路径，想锚定开头或结尾要用 ^ 和 $。可以用 --regextype 指定正则方言，默认是 emacs 风格。

- `-e`：只输出当前确实存在的文件名，把数据库里记录但已被删除的条目过滤掉。它以牺牲速度为代价换取准确性，匹配项很多时慢得明显。还有大写的 -E 作用相反，只输出当前已经不存在的文件名。

- `-S`：打印关于每个数据库的统计信息，例如数据库文件的路径大小、收录的文件数量、最后一次更新时间，然后退出而不执行搜索。若同时给了搜索模式，则统计和搜索都会进行。它是了解数据库新旧程度、判断是否需要 updatedb 的直接手段。

- `-q`：静默模式，不输出数据库缺失等错误消息。在脚本里使用 locate 时，如果不想因为数据库尚未建立而产生的报错干扰输出，可以加上它。

- `-d 路径`：指定要搜索的数据库文件，代替默认数据库。路径可以是多个数据库文件用冒号分隔的列表，其中用 - 表示从标准输入读取。也可以用环境变量 LOCATE_PATH 达到同样目的，而 -d 的优先级高于该环境变量。

- `-w`：按数据库中的完整路径名匹配，这是默认行为。显式写出来主要用于抵消某些环境下被设置成按基名匹配的默认配置。

- `-0`：用 ASCII 空字符而不是换行作为结果之间的分隔符。它专为配合 xargs -0 设计，能安全处理文件名中含空格或换行的情况。

- `-p`：即便出现了 -S 或 -c 这类通常抑制结果输出的选项，也仍然把匹配结果打印出来。

- `-P`、`-H`、`-L`：这三者控制用 -e 或 -E 检查存在性时如何看待断开的符号链接。默认 -L 把断链当作不存在，-P 和 -H 则把断链仍视作存在，其中推荐使用 -P。

- `-m`、`-s`：接受但不产生任何效果，纯粹为兼容 BSD 版本的 locate 而保留。

- `--version`：打印 locate 的版本号后退出。

- `--help`：显示选项摘要后退出。

## 常用用法示例

**按关键词查找文件**

最基本的用法，找出路径中包含指定字符串的所有文件。

```bash
locate passwd
```

输出：

```
/etc/passwd
/etc/passwd-
/usr/share/man/man5/passwd.5.gz
/usr/bin/passwd
```

结果来自数据库快照，包含路径中出现该字符串的所有条目，而不只叫 passwd 的文件。

**忽略大小写查找**

-i 让大小写不再成为障碍，适合记不清确切写法的场景。

```bash
locate -i readme
```

输出：

```
/usr/share/doc/README
/home/alice/ReadMe.txt
/opt/app/README.md
```

README、ReadMe 等不同写法都被找了出来。

**限制返回结果的数量**

-l 把输出压到指定的条数，避免关键词太宽泛时刷屏。

```bash
locate -l 5 .conf
```

输出：

```
/etc/ld.so.conf
/etc/nsswitch.conf
/etc/resolv.conf
/etc/apt/sources.list.d/debian.sources
/etc/ssl/openssl.cnf
```

只显示前五条匹配结果。

**统计匹配结果的数量**

-c 不列路径，只给出一个总数。

```bash
locate -c -i "\.log$"
```

输出：

```
37
```

表示数据库中共有 37 条以 .log 结尾的路径。这里的模式用引号包住，避免被 shell 解释。

**只按文件名匹配**

-b 让匹配只发生在路径最后一段上。

```bash
locate -b httpd.conf
```

输出：

```
/etc/httpd/conf/httpd.conf
/usr/local/apache2/conf/httpd.conf
```

只列出文件名本身是 httpd.conf 的路径，不会因为某层目录名叫 httpd.conf 而误命中。

**使用通配符查找**

包含通配符时要求整条路径匹配，所以习惯在关键词两侧都加星号。

```bash
locate "*.jpg"
```

输出：

```
/home/alice/photos/vacation.jpg
/usr/share/backgrounds/wallpaper.jpg
```

星号必须有引号保护，否则 shell 会拿当前目录的文件去展开它，导致 locate 收到错误的模式。

**用正则表达式查找**

-r 把模式当作正则表达式，这里匹配以 .bak 结尾的路径。

```bash
locate -r '\.bak$'
```

输出：

```
/etc/apache2/httpd.conf.bak
/home/bob/notes.txt.bak
```

$ 锚定结尾，所以只列出真正以 .bak 结束的路径。正则里的反斜杠要用单引号包住以免被 shell 吃掉。

**只显示当前真实存在的文件**

-e 会逐条核对文件是否还在，过滤掉数据库里的陈旧记录。

```bash
locate -e -i "report.*\.pdf"
```

输出：

```
/home/alice/reports/annual_report.pdf
/home/bob/finance/monthly_report.pdf
```

数据库里可能还有早已删除的同名文件，加上 -e 后它们不会出现，代价是每一条都要访问一次磁盘确认。

**只显示已被删除的文件**

大写 -E 的作用与 -e 相反，专门找出数据库里有、磁盘上却已不存在的路径。

```bash
locate -E "*.tmp"
```

输出：

```
/tmp/session_old.tmp
/tmp/cache_temp.tmp
```

这些是数据库记录了但当前已经找不到文件，常用于清理残留记录或核对删除结果。

**查看数据库的统计信息**

-S 告诉你数据库的规模和新旧，是判断要不要更新数据库的依据。

```bash
locate -S
```

输出：

```
Database /var/lib/mlocate/mlocate.db:
	15,234 directories
	182,017 files
	9,876,543 bytes in file names
	4,123,456 bytes used to store database
```

各行含义依次是：数据库文件路径、收录的目录数、收录的文件数、文件名占用的字节数、数据库本身占用的字节数。执行这条命令时并不进行搜索。

**更新数据库后再查找**

新建的文件要先更新数据库才能被 locate 找到，完整过程如下。

```bash
touch /home/alice/new_project.txt
locate new_project.txt
sudo updatedb
locate new_project.txt
```

第一次 locate 没有输出，因为文件还没进数据库；执行 sudo updatedb 重建数据库后，第二次 locate 输出：

```
/home/alice/new_project.txt
```

updatedb 会重新扫描系统并覆盖数据库，通常需要几秒到几十秒，取决于文件数量。普通用户没有写数据库的权限，所以要加 sudo。

**静默模式下查找**

-q 抑制数据库缺失等错误消息，让脚本输出保持干净。

```bash
locate -q "some_pattern"
```

输出为空且没有任何报错，即便数据库尚未建立也不会在标准错误上打印提示。

**指定自定义数据库**

-d 可以改用你自己维护的数据库文件，而不是系统的默认库。

```bash
locate -d /tmp/myfiles.db "*.conf"
```

输出：

```
/tmp/myfiles/app.conf
/tmp/myfiles/service.conf
```

这里检索的是 /tmp/myfiles.db 里记录的条目。多个数据库路径可用冒号连起来一次搜索。

**把结果安全地交给其他命令**

-0 配合 xargs -0 能正确处理带空格的文件名。

```bash
locate -0 "*.txt" | xargs -0 -r grep -l "TODO"
```

输出：

```
/home/alice/项目 说明.txt
/home/bob/my notes.txt
```

这两个文件名都含空格，用默认的换行分隔会被拆错，空字符分隔则没有这个问题。-r 保证没有输入时 xargs 不执行命令。

**查找特定目录下的一类文件**

把目录片段和扩展名组合到一条模式里，可以缩小范围。

```bash
locate -i "/usr/share/doc/*/changelog*"
```

输出：

```
/usr/share/doc/bash/CHANGES
/usr/share/doc/nginx/changelog.Debian.gz
/usr/share/doc/zlib1g/changelog.Debian.gz
```

模式里的斜杠和星号按通配规则匹配整条路径，所以能限定在 doc 目录下查找变更日志文件。
