# realpath

## 功能

返回路径的规范化绝对路径

## 基本用法

```bash
realpath [选项] 文件...
```

realpath 的工作是把你给它的路径整理成一份规整的绝对路径。所谓规整，指的是结果里不再有多余的重复斜杠，不再有表示当前目录的点和表示上级目录的点，也不再残留任何符号链接。给它一个相对路径，它会相对当前工作目录把完整路径算出来；给它一串夹杂着点、上级目录点和符号链接的路径，它会逐段展开，最后给出一个干净的绝对路径。这个结果可以直接交给别的程序使用，不必担心路径里藏着会让程序误解的成分。

默认情况下，只要除最后一段之外的所有路径成分都是已经存在的目录，realpath 就算成功，最后一段本身可以不存在。这意味着你可以拿它去查询一个还没创建的文件最终会落在什么位置，而不必先把文件建出来。路径末尾如果带着斜杠，只要不是开头那种根目录斜杠，会被自动忽略。如果一次给出多个路径，realpath 会按顺序逐行输出每个结果，方便批量处理。

对符号链接的处理有两种顺序，由 -P 和 -L 决定。默认采用 -P，也就是先把路径中遇到的符号链接解开，再去处理其后的上级目录点；-L 则反过来，先按字面处理完上级目录点，最后才解析符号链接。当路径里出现“符号链接后紧跟上级目录点”这种写法时，两种顺序会得出完全不同的结果，需要根据实际想要的是链接目标的上一级还是路径字面上看起来的上一级来选择。

还有几个开关调整存在性检查和行为边界。-e 要求所有路径成分都真实存在，任何一个缺失就失败；-m 则相反，遇到不存在的成分一律当作目录继续推算，完全不做存在性检查。-s 让 realpath 不去解析符号链接，只清理点、上级目录点和重复斜杠，和 -m 一起用时甚至可以纯粹在字符串层面运算而不碰磁盘。另外，-q 用来抑制诊断信息，-z 把每条结果以空字符结尾以便安全传给 xargs -0 这类工具。

最后是一对生成相对路径的选项。--relative-to 指定一个参照目录，让结果变成相对于这个目录的路径，非常适合生成配置文件里那种可移植的相对路径。--relative-base 指定一个基准目录，只有当文件确实位于这个基准目录之下时才输出相对路径，否则保留绝对路径。两者可以配合使用，此时位于基准目录之下的文件按相对于参照目录的形式输出，其余文件仍输出绝对路径。

## 常用选项

- `-e`：要求给定路径的所有成分都必须真实存在，任何一个缺失或不可访问就失败。路径以斜杠结尾时，还要求最终解析结果是一个目录。

- `-m`：对路径成分不作存在性要求，遇到缺失的成分就当作目录继续推算。适合在文件尚未创建时算出它规范化后的绝对路径。

- `-s`：不解析符号链接，只消除当前目录点、上级目录点和重复斜杠。和 -m 一起使用时，realpath 只处理文件名本身，完全不访问磁盘。

- `-E`：不因为指定的文件不存在就报错，这是 GNU realpath 的默认行为。为了在不同系统上保持一致，需要这种宽松行为时可以显式写出来。

- `-L`：按逻辑方式处理，路径中的符号链接会被解析，但解析发生在随后的上级目录点处理完之后。它和 -P 相对，用于决定“符号链接后跟上级目录点”时到底回退到哪一层。

- `-P`：按物理方式处理，先解析路径中的符号链接，再处理其后的上级目录点。这是默认的运作模式。

- `-q`：抑制针对指定文件名的诊断信息，失败时保持安静，只靠退出状态反映结果。

- `-z`：用空字符而不是换行符结束每条输出。这样即使路径中含有空格或换行，也能被 xargs -0 等工具正确切分，不会被拆成多个字段。

- `--relative-to=目录`：把解析后的文件名输出成相对于指定目录的形式。它遵循 -m 和 -e 对文件存在性的要求。

- `--relative-base=目录`：当文件位于指定基准目录之下时输出相对路径，否则输出绝对路径。它同样遵循 -m 和 -e 对存在性的要求。

- `--help`：显示命令的帮助信息后退出，其中列出所有可用选项的简要说明。

- `--version`：显示命令的版本号后退出，用来确认当前使用的工具版本。

## 常用用法示例

**规范化带重复斜杠和点成分的路径**

realpath 会把多余的斜杠合并，把当前目录点和上级目录点消掉。

```bash
cd /home/user
realpath /usr/bin/ ///tmp/.//foo
```

输出：

```
/usr/bin
/tmp/foo
```

第一行把 /usr/bin/ 末尾的斜杠去掉；第二行里三个斜杠合并成一个，中间的当前目录点被消除，得到 /tmp/foo。

**把相对路径转成绝对路径**

给定的相对路径会相对于当前工作目录补全成绝对路径。

```bash
cd /home/user
realpath docs/../report.txt
```

输出：

```
/home/user/report.txt
```

docs 与其后的上级目录点相互抵消，剩下的 report.txt 被拼到当前目录 /home/user 之后，得到完整绝对路径。

**解析路径中的符号链接**

realpath 会把符号替换成它指向的真实位置。

```bash
ln -s /home/user/project/report.txt link
realpath link
```

输出：

```
/home/user/project/report.txt
```

link 本身是个符号链接，realpath 解开它后直接给出最终文件的绝对路径。

**默认允许最后一段不存在**

除最后一段外的目录都存在时，即便文件还没建出来也能算出路径。

```bash
realpath /home/user/newdir/newfile.txt
```

输出：

```
/home/user/newdir/newfile.txt
```

newdir 已经存在而 newfile.txt 尚未创建，默认行为允许最后一段缺失，因此正常输出结果。

**用 -e 要求所有成分都存在**

-e 比默认行为严格，最后一段缺失也会失败。

```bash
realpath -e /home/user/newdir/newfile.txt
echo $?
```

输出：

```
realpath: /home/user/newdir/newfile.txt: No such file or directory
1
```

因为 newfile.txt 不存在，-e 给出错误说明，退出状态为 1，没有任何路径输出。

**用 -m 把不存在的成分当目录**

-m 完全跳过存在性检查，纯按路径字符串推算结果。

```bash
realpath -m /home/user/a/b/../c.txt
```

输出：

```
/home/user/a/c.txt
```

即使 a 和 b 都不存在，-m 仍把 b 与上级目录点抵消，得到规整后的绝对路径。

**用 -s 只清理路径而不解析链接**

-s 让 realpath 停留在字符串层面，不跟随符号链接。

```bash
ln -s /tmp/targetdir /home/user/link
realpath -s /home/user/link/../report.txt
realpath /home/user/link/../report.txt
```

输出：

```
/home/user/report.txt
/tmp/report.txt
```

第一行加 -s 后只按字面把 link/.. 消掉，得到 /home/user/report.txt；第二行默认先解析 link 为 /tmp/targetdir，再回退一级得到 /tmp/report.txt。

**-P 与 -L 解析顺序的差别**

当符号链接后面紧跟上级目录点时，两种顺序会得到不同结果。

```bash
mkdir -p /home/user/dir /tmp/targetdir
ln -s /tmp/targetdir /home/user/link
realpath -P /home/user/link/../file
realpath -L /home/user/link/../file
```

输出：

```
/tmp/file
/home/user/file
```

-P 先把 link 解析为 /tmp/targetdir，再退一级得到 /tmp/file；-L 先按字面处理 link/.. 回到 /home/user，得到 /home/user/file。

**用 --relative-to 生成相对路径**

指定参照目录后，结果变成相对于它的路径。

```bash
cd /home/user
realpath --relative-to=/home/user /home/user/docs/report.txt
realpath --relative-to=/home/user /tmp/foo.txt
```

输出：

```
docs/report.txt
../../tmp/foo.txt
```

第一个文件在参照目录之下，输出简洁的 docs/report.txt；第二个在参照目录之外，需要从 /home/user 上退两级才能到达 /tmp，所以是 ../../tmp/foo.txt。

**用 --relative-base 限定相对路径的范围**

只有位于基准目录下的文件才转成相对路径，其余保留绝对路径。

```bash
realpath --relative-base=/home/user /home/user/docs/report.txt /tmp/foo.txt
```

输出：

```
docs/report.txt
/tmp/foo.txt
```

report.txt 位于 /home/user 之下，因此输出相对于它的 docs/report.txt；foo.txt 不在基准目录里，保持绝对路径不变。

**同时使用 --relative-to 和 --relative-base**

两个选项配合时可以精确控制哪些文件转相对、相对谁。

```bash
realpath --relative-to=/home/user/docs --relative-base=/home/user \
         /home/user/docs/report.txt /tmp/foo.txt
```

输出：

```
report.txt
/tmp/foo.txt
```

位于基准目录 /home/user 之下的 report.txt 按相对于 /home/user/docs 的形式输出为 report.txt；不在基准目录中的 foo.txt 仍输出绝对路径。

**一次处理多个路径**

realpath 会按给定顺序逐行输出每个规范化结果。

```bash
cd /home/user
realpath ./docs// /usr/bin/ /no/such/path
```

输出：

```
/home/user/docs
/usr/bin
/no/such/path
```

三行依次对应三个输入，末尾的 /no/such/path 虽然不存在，但因为只有最后一段缺失，默认仍正常输出。

**用 -q 抑制错误信息**

-q 让失败的命令保持安静，只通过退出状态反映结果。

```bash
realpath -q -e /no/such/path
echo $?
```

输出：

```
1
```

这次没有出现错误文字，只有退出状态 1 表明因为 -e 的要求没有得到满足而失败。

**用 -z 安全处理含空格的路径**

-z 以空字符结尾输出，配合 xargs -0 能正确处理带空格的路径。

```bash
mkdir -p "/home/user/my docs"
realpath -z "/home/user/my docs/report.txt" | xargs -0 -I{} echo "路径为 {}"
```

输出：

```
路径为 /home/user/my docs/report.txt
```

路径中含有空格，若按换行切分会被拆成两段，而空字符分隔让 xargs -0 把它当作一个完整参数传给后续命令。
