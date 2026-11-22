# dd

## 功能

按指定的块大小复制并可选地转换数据

## 基本用法

```bash
dd [if=输入文件] [of=输出文件] [bs=块大小] [count=块数] [conv=转换方式] [status=级别]
```

dd 的工作是按块读写数据：它从输入位置读出一块，经过可选的转换，再写到输出位置。默认的输入来源是标准输入，默认的输出目标是标准输出，所以你可以只给它转换参数，让它像管道里的一个过滤器那样工作。不过它最常见的形态还是同时指定 if 和 of，前者指明从哪里读，后者指明写到哪里，例如 dd if=source.iso of=/dev/sdb 就是把镜像文件整段写进 U 盘对应的设备。

理解 bs 和 count 的关系是用好 dd 的关键。bs 设定每次读写一块的大小，count 设定一共处理多少块，两者相乘就是预计传输的总字节数。bs 支持 K、M、G 这样的单位，例如 bs=4M count=10 表示每次读写 4 MiB、共 10 次，最终复制 40 MiB。如果只给 bs 不给 count，dd 会一直读到输入结束；如果只给 count 不给 bs，则按默认的 512 字节一块来计算。还有 ibs 和 obs 可以分别指定输入块和输出块的大小，在不相等时由 conv 决定如何补齐。

conv 参数让 dd 在搬运数据之外做转换。toupper 把小写字母转成大写，lcase 把大写字母转成小写，swab 把相邻两个字节两两交换，常用于处理字节序颠倒的数据。notrunc 告诉 dd 不要截断输出文件，这样从头写入一小段内容时后面的部分会保留下来，是做局部覆盖的关键。sync 把不足一块的输入用 NUL 字节补齐到整块，配合固定块大小可以保证每条记录的边界整齐。这些转换值可以用逗号连写，例如 conv=notrunc,sync。skip 让 dd 在读输入时先跳过若干块，seek 让它在写输出时先跳过若干块，两者配合就能只替换一个大文件的中间一段。

必须强调的是 dd 的危险性。它按字节直接操作，不做任何"这看起来是不是磁盘"的确认，一旦 of 指错设备，目标上的数据会在瞬间被不可挽回地覆盖，所以社区里常把它戏称为"磁盘毁灭者"。执行任何以设备为目标的命令前，都要反复核对 of 后面的设备名，确认没有把 sdb 写成 sda。另一个实用建议是加上 status=progress，它会持续刷新已复制字节数、耗时和当前速度，让你随时知道进展，长任务尤其需要这种反馈；而 status=none 则完全关闭统计信息，适合在脚本里只想要干净的数据输出。

## 常用选项

- `if=文件`：指定输入文件，默认从标准输入读取，可以写普通文件、设备文件或 /dev/zero、/dev/urandom 这类特殊设备。
- `of=文件`：指定输出文件，默认写到标准输出，写设备时要格外小心目标名字是否正确。
- `bs=字节数`：同时设定输入块和输出块的大小，支持 K、M、G 等后缀，是控制传输效率最常用的选项。
- `ibs=字节数`：单独设定每次读取的块大小，输入和输出块大小不同时使用。
- `obs=字节数`：单独设定每次写入的块大小，与 ibs 配合可以处理需要补齐的记录格式。
- `count=块数`：限定最多读取多少个输入块，与 bs 相乘就是预计的数据总量。
- `skip=块数`：开始读取之前先跳过指定数量的输入块，用于从文件的中间位置取数据。
- `seek=块数`：开始写入之前先在输出里跳过指定数量的块，用于把数据写到目标文件的指定偏移处。
- `conv=转换列表`：指定一个或多个用逗号分隔的转换方式，常用值有 toupper、lcase、swab、notrunc、sync、excl、noerror。
- `status=级别`：控制统计信息的输出，none 完全不输出，noxfer 不输出最后的传输统计，progress 持续显示进度，default 是常规行为。
- `iflag=标志`：为输入附加标志，例如 direct 使用直接 I/O 绕过缓存，fullblock 尽量读满整块。
- `oflag=标志`：为输出附加标志，例如 sync 使每次写入都同步落盘，direct 绕过系统缓存，append 追加写。
- `--help`：显示简短的帮助信息并退出。
- `--version`：显示版本信息并退出。

## 常用用法示例

下面这些示例假设当前目录里有 source.txt、input.txt、image.iso 等文件，系统中还接有一块待写入的 U 盘设备 /dev/sdb，示例中的设备名仅为演示，实际操作时务必按本机情况确认。

**把一个文件完整复制到另一个文件**

最基础的用法是同时给出 if 和 of，dd 按默认的 512 字节块把输入写进输出。

```bash
dd if=source.txt of=dest.txt
```

输出：

```
2+0 records in
2+0 records out
1024 bytes (1.0 kB, 1.0 KiB) copied, 0.000412 s, 2.5 MB/s
```

这里输入文件是 1024 字节，按 512 字节一块正好两块，所以记录数是 2+0。加号前面的数字是完整块数，加号后面是最后不足一块的零头数；若看到 2+1，说明除了两个完整块还有一个残缺块。最后一行给出总字节数、以 kB 和 KiB 两种单位表示的大小、耗时和平均速度。这些统计信息写到标准错误，正常的数据流仍然走输入和输出文件。

**用 bs 与 count 精确控制复制量**

从 /dev/zero 这个不断产出零字节的设备读取，配合 bs 和 count 就能造出指定大小的空文件。

```bash
dd if=/dev/zero of=zerofile.bin bs=1M count=10
```

输出：

```
10+0 records in
10+0 records out
10485760 bytes (10 MB, 10 MiB) copied, 0.008142 s, 1.3 GB/s
```

bs=1M 表示每块 1 MiB 即 1048576 字节，count=10 表示读 10 块，两者相乘得到 10485760 字节，正好是 10 MiB。注意这里的 M 按 1024 进制计算，所以输出同时给出 10 MB 和 10 MiB 两种写法。想生成 100 MiB 就把 count 改成 100，块大小保持 1M 即可。

**把文本全部转成大写**

conv=toupper 在写入前把遇到的 lowercase 字母换成大写，适合与管道配合做快速转换。

```bash
printf 'Hello Linux\n' | dd conv=toupper status=none
```

输出：

```
HELLO LINUX
```

这里没有指定 if 和 of，dd 从标准输入读、往标准输出写，像一个普通的文本过滤器。status=none 关掉了统计信息，屏幕上只剩转换结果。

**把文本全部转成小写**

conv=lcase 做相反的事，把大写字母变成小写。

```bash
printf 'HELLO LINUX\n' | dd conv=lcase status=none
```

输出：

```
hello linux
```

**两两交换相邻的字节**

conv=swab 把输入按两个字节一组交换顺序，常用来处理字节序反了的数据文件。

```bash
printf 'abcdef' > a.bin
dd if=a.bin of=b.bin conv=swab status=none
xxd -p b.bin
```

输出：

```
badcfe
```

原始六个字节依次是 a、b、c、d、e、f，两两交换后变成 b、a、d、c、f、e，用十六进制打印就是 badcfe。注意这个转换值的正确拼写是 swab，而不是 swap。

**局部覆盖而不截断目标文件**

默认情况下 dd 一打开输出文件就把它截断成零长度，conv=notrunc 阻止这一行为，让你只改开头的几个字节。

```bash
printf 'ABCDEFGHIJ' > target.bin
printf 'xyz' > patch.bin
dd if=patch.bin of=target.bin conv=notrunc status=none
cat target.bin
```

输出：

```
xyzDEFGHIJ
```

原本的十个字符里只有前三个被替换成 xyz，后面的 DEFGHIJ 原样保留，这正是修改磁盘特定扇区而不破坏其余内容所需要的特性。

**把不足一块的输入补齐**

conv=sync 用 NUL 字节把输入填到整块大小，保证输出的每条记录长度一致。

```bash
printf 'abc' | dd bs=4 conv=sync status=none | xxd
```

输出：

```
00000000: 6162 6300                             abc.
```

输入只有三个字节 abc，指定块大小为 4，于是末尾补上一个值为 0 的字节，十六进制看到 61 62 63 00，右侧 ASCII 栏显示为 abc 加一个点表示不可打印字符。

**跳过输入与输出中的块**

skip 在读的一侧跳过若干块，seek 在写的一侧跳过若干块，两者配合可以把源文件的中间一段搬到目标文件的指定偏移。

```bash
printf '0123456789abcdefghij' > source.bin
dd if=source.bin of=out.bin bs=4 skip=1 seek=2 count=2 status=none
xxd -p out.bin
```

输出：

```
00000000000000003435363738396162
```

源按 4 字节分块，跳过第 0 块后取第 1、2 块，内容是 ASCII 的 4567 和 89ab；目标跳过前 2 块（8 字节）才写入，所以前面是 16 个十六进制零，后面跟着 3435363738396162，即那 8 个 ASCII 字符的十六进制表示。

**让长任务显示实时进度**

status=progress 在复制过程中不断刷新一行进度信息，包含已传输字节数、已用时间和当前速度。

```bash
dd if=image.iso of=/dev/sdb bs=4M status=progress
```

输出（任务结束时屏幕上的最后状态）：

```
1512+0 records in
1512+0 records out
6346328064 bytes (6.3 GB, 5.9 GiB) copied, 25.4 s, 250 MB/s
```

任务运行期间还会看到类似 `1512000000 bytes (1.5 GB, 1.4 GiB) copied, 6.0 s, 252 MB/s` 的行在原位置反复更新，结束时才打印完整的统计。写入设备时务必先确认 /dev/sdb 的确是那块 U 盘，写错名字会毁掉别的磁盘数据。

**备份并恢复硬盘的主引导记录**

主引导记录位于磁盘的第一个 512 字节扇区，用 bs=512 count=1 就能把它单独读出来保存成文件。

```bash
dd if=/dev/sda of=mbr.img bs=512 count=1
```

输出：

```
1+0 records in
1+0 records out
512 bytes (512 B) copied, 0.000734 s, 698 kB/s
```

保存下来的 mbr.img 包含引导代码和分区表。需要恢复时按相反方向写回。

```bash
dd if=mbr.img of=/dev/sda bs=512 count=1
```

输出：

```
1+0 records in
1+0 records out
512 bytes (512 B) copied, 0.000921 s, 556 kB/s
```

恢复操作会把当前分区表整个覆盖成备份里的版本，除非确实知道自己在做什么，否则不要对系统盘执行。

**用镜像文件制作启动 U 盘**

把发行版镜像整段写进 U 盘设备，是 dd 最常见的实际用途之一。

```bash
dd if=ubuntu.iso of=/dev/sdb bs=4M status=progress oflag=sync
```

输出：

```
2048+0 records in
2048+0 records out
2147483648 bytes (2.1 GB, 2.0 GiB) copied, 42.7 s, 50.3 MB/s
```

bs=4M 让每次读写 4 MiB，比默认的 512 字节快得多；status=progress 给出进度；oflag=sync 保证每批数据真正落盘，避免拔出 U 盘时还有数据留在缓存里。注意目标必须是整块设备 /dev/sdb，而不是它上面的某个分区 /dev/sdb1。

**生成指定大小的随机测试数据**

/dev/urandom 提供伪随机字节流，配合 bs 和 count 可以生成用于测试的随机文件。

```bash
dd if=/dev/urandom of=random.bin bs=1M count=5 status=progress
```

输出：

```
5+0 records in
5+0 records out
5242880 bytes (5.2 MB, 5.0 MiB) copied, 0.039 s, 134 MB/s
```

得到的文件正好 5 MiB，内容不可预测，适合填充磁盘、测试压缩率或做擦除前的样本。

**在脚本里只保留干净的数据流**

status=none 关闭所有统计和进度信息，让 dd 的输出能直接被下游命令使用。

```bash
printf 'mixed CASE text' | dd conv=toupper status=none | tr -d ' '
```

输出：

```
MIXEDCASETEXT
```

dd 负责转换大小写，tr 去掉空格，整条管道的输出里没有任何统计行混入，便于脚本继续处理。
