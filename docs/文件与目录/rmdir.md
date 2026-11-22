# rmdir

## 功能

删除指定的空目录

## 基本用法

```bash
rmdir [选项] 目录名...
```

rmdir 的用途很专一：把一个空的目录从文件系统里移除。它成功的前提只有一条，就是这个目录里必须什么都没有，既不能有普通文件，也不能有子目录。只要目录里还剩任何条目，它就会拒绝执行并给出目录非空的错误，原有的内容一个都不会被动到。这种"只认空目录"的约束其实是一种保护，它确保你不会因为敲错一个命令就把还装着资料的目录连根删掉，因此 rmdir 用起来让人放心。

和创建目录时一样，rmdir 也可以一次接收多个目录名，例如 rmdir cache temp backup 会尝试逐个删除，只要这几个目录都是空的就都能成功。如果其中某个不为空，它只会对那一个报错，其余空的目录照删不误，命令整体的退出码会反映是否出现过失败。想看清每一步的结果，可以加上 -v，它会在每次真正移除一个目录后打印一行确认信息，让你知道命令执行到了哪里。

真正体现 rmdir 特色的是 -p 这个选项。加上它之后，rmdir 在删掉指定的目录后，会顺带检查它的各级父目录，如果父目录因为这次删除而变空了，就继续向上删除，直到遇到还有内容的目录或到达路径顶端为止。例如 rmdir -p a/b/c 会先删 c，再删变空的 b，最后删变空的 a，一步就把整条空目录链清理干净。这个选项配合 -v 使用时，能把每一层的删除过程都显示出来，遇到某一层非空而停住时你也能从提示中看出是在哪一级停下的。

还有一个容易忽略的细节是 --ignore-fail-on-non-empty。默认情况下遇到非空目录，rmdir 会报错并返回失败，而加上这个选项后，它对这些非空目录就"装作没看见"，不报错也不算失败，只把能删的空目录删掉。这在批量清理的脚本里很有用，因为你往往不关心哪些目录因为还有内容而被留下，只希望整个流程平顺走完。需要注意的是，它改变的是对失败的报告方式，并不会强行删除非空目录里的内容。

最后，对于不存在的路径或者根本不是目录的文件，rmdir 会给出对应的错误，比如没有那个文件或目录、不是目录等。理解这些提示能帮你快速判断是路径写错了，还是对象类型不对。

## 常用选项

- `-p`、`--parents`：删除指定目录后，继续向上检查并删除它的各级父目录，前提是这些父目录在删除后已经变空。遇到还有内容的父目录就停下，常用于一次清理整条空目录链。

- `-v`、`--verbose`：每成功移除一个目录就打印一行提示信息，把删除过程显示出来。配合 -p 时能看到每一级父目录是否也被删掉，便于定位是在哪一层停下的。

- `--ignore-fail-on-non-empty`：对非空目录不再报告错误，也不因此让命令整体失败，只安静地跳过它们并继续处理其他目录。它不改变删除行为，非空目录里的内容不会被删除。

- `--`：表示选项到此结束，其后的参数即使以减号开头也一律当作目录名处理，用来删除名字比较特殊的目录。

- `--help`：显示命令的帮助信息后退出，其中列出所有选项的简要说明。

- `--version`：显示命令的版本号后退出，用来确认当前使用的工具版本。

## 常用用法示例

**删除一个空目录**

用 -v 可以在删除的同时看到一条确认信息，明确知道目录已经被移除。

```bash
rmdir -v emptydir
```

输出：

```
rmdir: removing directory, 'emptydir'
```

这一行表示 emptydir 已被成功删除，目录名用单引号括起。

**一次删除多个空目录**

把多个目录名排在一行，rmdir 会逐个处理，用的都是空的就能全部删掉。

```bash
mkdir cache temp backup
rmdir -v cache temp backup
```

输出：

```
rmdir: removing directory, 'cache'
rmdir: removing directory, 'temp'
rmdir: removing directory, 'backup'
```

三行提示对应三个被删掉的目录，顺序与命令行给出的顺序一致。

**删除非空目录会失败**

只要目录里还有文件或子目录，rmdir 就拒绝删除，并且原有内容完全不受影响。

```bash
mkdir data
touch data/keep.txt
rmdir data
```

输出：

```
rmdir: failed to remove 'data': Directory not empty
```

错误分为两部分，前半句指出哪个目录删除失败，后半句 Directory not empty 说明原因是目录非空，此时命令的退出码为非零值。

**递归删除整条空目录链**

用 -p 可以在删掉目标目录后顺着父目录一路向上清理，把变空的上级目录一并移除。

```bash
mkdir -p a/b/c
rmdir -pv a/b/c
```

输出：

```
rmdir: removing directory, 'a/b/c'
rmdir: removing directory, 'a/b'
rmdir: removing directory, 'a'
```

三行提示反映了自下而上的删除顺序，先是最深的 c，再是变空的 b，最后是变空的 a。

**父目录非空时在上层停下**

-p 只删那些变空的父目录，一旦某一层还有别的内容就停在那里，不会继续向上强删。

```bash
mkdir -p a/b/c
touch a/other.txt
rmdir -pv a/b/c
```

输出：

```
rmdir: removing directory, 'a/b/c'
rmdir: removing directory, 'a/b'
rmdir: failed to remove 'a': Directory not empty
```

c 和 b 被成功删掉，但 a 里还留着 other.txt，所以删除在 a 这一层失败并停止，a 目录本身被保留下来。

**忽略非空目录的失败**

加上 --ignore-fail-on-non-empty 后，遇到非空目录时不再报错、也不算整体失败，可以安静地跳过。

```bash
mkdir data
touch data/keep.txt
rmdir --ignore-fail-on-non-empty data
echo "退出码=$?"
```

输出：

```
退出码=0
```

命令以成功状态返回，没有任何错误输出，但 data 目录连同里面的 keep.txt 依然还在，因为这个选项并不会真的删除非空目录。

**删除不存在的目录**

目标路径不存在时，rmdir 会明确告诉你找不到这个目录。

```bash
rmdir nosuchdir
```

输出：

```
rmdir: failed to remove 'nosuchdir': No such file or directory
```

No such file or directory 说明路径本身不存在，常见原因是名字拼错或者已经被删掉了。

**对普通文件使用会报错**

rmdir 只接受目录，如果给的是一个普通文件，它会提示这不是目录。

```bash
touch note.txt
rmdir note.txt
```

输出：

```
rmdir: failed to remove 'note.txt': Not a directory
```

Not a directory 说明参数指向的不是目录，想删除普通文件应该用专门移除文件的做法。

**配合 find 批量清理空目录**

想在目录树里一次性清掉所有空目录，可以让 find 找出空目录再交给 rmdir 逐个删除，-depth 保证先处理深层目录。

```bash
find . -depth -type d -empty -exec rmdir {} \;
find . -type d | sort
```

输出：

```
.
./keep
```

第一个 find 把空目录都删掉了，第二个 find 显示只剩下当前目录和一个仍非空或被保留的 keep 目录，说明清理已经生效。

**只删空目录与递归删除的功能区别**

rmdir 的职责仅限于空目录，它遇到装了内容的目录会停手，这一点和能够连内容一起递归移除的工具形成鲜明对照：前者保守安全，适合确认目录确实空了再清理；后者功能更强，但也意味着一次误操作就可能连带删掉里面的资料。

```bash
mkdir data
touch data/keep.txt
rmdir data
rm -r data
ls -d data
```

输出：

```
rmdir: failed to remove 'data': Directory not empty
ls: cannot access 'data': No such file or directory
```

第一条命令因为目录非空而失败，data 被保留；换成能递归移除的 rm -r 后，data 连同 keep.txt 一起消失，所以最后 ls 报告找不到该目录。两者的差异不在历史而在功能边界：只处理空目录意味着多一道确认，递归处理则能一步到位但需要你自行承担内容被删的后果。
