# fold

## 功能

把超过指定宽度的长行按宽度折断成多行

## 基本用法

```bash
fold [选项]... [文件...]
```

fold 解决的问题很具体：有些文本里的行太长了，超出了屏幕、纸张或某个接口允许的宽度，需要在指定的位置把它折断成几段短行。它逐行读入，数到设定宽度就插入一个换行符，然后继续数下一段，如此把一行拆成多行输出。默认的折断宽度是 80 列，也就是常见的终端宽度，输出内容读起来像手动折过行一样整齐。需要留意的是 fold 只插入换行，不会删除或改变任何字符，原文里的每个字符都会保留下来，只是被重新分行了。

fold 有两种计数方式。默认按屏幕显示列数折断，宽字符（比如汉字）通常算两列；加 -b 则完全按字节计数，一个汉字算三个字节（UTF-8 下）。对纯英文文本两种方式结果相同，对中文文本结果可能差别很大，做宽度适配时要按目标用途选择。fold 的默认行为是在计满宽度后立即折断，哪怕正好切在一个单词中间也不管；加 -s 选项后 fold 会尽量在空格处折断，尽量不把单词切成两半，输出更适合阅读。

fold 不会改变原有的换行符——输入中本来就有的换行照常保留，fold 只是在超长行内部追加新的换行。配合管道使用时，fold 常用来限制输出宽度给 less、column、终端显示等场景服务，比如把一段长 URL 或 base64 折成多行查看。需要强调的是 fold 是"硬折断"，它不知道语义，不理解段落，也不会调整空格，只想在指定宽度处换行时它是最简单直接的工具。

## 常用选项

- `-b` 或 `--bytes`：按字节计数宽度而不是按显示列数。一个 ASCII 字符算一个字节，UTF-8 的汉字算三个字节。处理二进制或以字节为单位限制宽度时用它。

- `-s` 或 `--spaces`：在空格处折断，尽量不把一个单词切成两段。折断前会回退到最近的空格处再换行，输出更符合阅读习惯；如果一行中找不到空格则按宽度硬折。

- `-w 宽度` 或 `--width=宽度`：指定折断宽度，单位是列（-b 时是字节）。默认宽度是 80 列。可以写成 -w 20 或 --width=20。

- `--help`：显示帮助信息并退出。

- `--version`：显示版本信息并退出。

不给文件名时 fold 从标准输入读取，因此它常接在管道末尾做宽度规整。宽度设为 0 等价于不折断（原样输出），实际中极少用到。

## 常用用法示例

**按默认宽度 80 列折断长行**

不指定 -w 时按 80 列折断。

```bash
printf "This is a very long line that will exceed eighty columns when printed on a standard terminal screen and needs folding.\n" | fold | head -3
```

输出：

```
This is a very long line that will exceed eighty columns when printed on a standard 
terminal screen and needs folding.
```

第一个折断点在第 80 个字符后，剩余内容移到下一行，原文字符一个不少。

**指定折断宽度为 20**

-w 20 让每行最多 20 列，快速看到折断效果。

```bash
echo "abcdefghijklmnopqrstuvwxyz" | fold -w 20
```

输出：

```
abcdefghijklmnopqrst
uvwxyz
```

前 20 个字母占满第一行，剩下 6 个字母移到第二行，总字符数不变。

**按字节折断（-b）**

-b 把宽度按字节算，对纯英文结果与按列相同，但对多字节字符不同。

```bash
echo "abcdefghijklmnopqrstuvwxyz" | fold -b -w 10
```

输出：

```
abcdefghij
klmnopqrst
uvwxyz
```

每 10 个字节折一次，恰好每 10 个字母一行。

**在空格处折断避免切断单词（-s）**

-s 让折断点尽量落在空格上，不会把单词硬切成两段。

```bash
echo "the quick brown fox jumps over the lazy dog" | fold -w 15 -s
```

输出：

```
the quick brown
fox jumps over
the lazy dog
```

每行不超过 15 列，且单词都完整；如果不加 -s，brown 可能被切成 bro 和 wn 两段。

**对比 -s 与不加 -s 的差别**

同样宽度，硬折断会切断单词。

```bash
echo "the quick brown fox" | fold -w 10
```

输出：

```
the quick 
brown fox
```

宽度 10 列时 the quick 正好占 9 列加空格，brown 被移到下一行；但若宽度更小，单词可能被从中间切开，而加 -s 能避免这种情况。

**处理中文文本按列折断**

默认按显示列折断，汉字算两列。

```bash
echo "床前明月光疑是地上霜" | fold -w 8
```

输出：

```
床前明月
光疑是地
上霜
```

每个汉字算 2 列，8 列正好放 4 个汉字，共三行输出。

**中文文本按字节折断（-b）**

UTF-8 汉字占 3 字节，按字节折断可能切出乱码。

```bash
echo "床前明月光" | fold -b -w 6
```

输出（可能出现乱码）：

```
床前
明月
光
```

每 6 字节正好 2 个汉字，这里恰好切在字符边界；若宽度不是 3 的倍数则会产生半个汉字的乱码，处理中文时应优先用按列折断或选择合适的宽度。

**配合管道规整长 URL 方便查看**

把一长串 URL 折成多行，便于阅读或复制。

```bash
echo "https://example.com/api/v1/resource?id=12345&token=abcdef&callback=json" | fold -w 40
```

输出：

```
https://example.com/api/v1/resource?id=1
2345&token=abcdef&callback=json
```

URL 每 40 列折一次，虽然切断了 URL（不能直接点击），但查看内容方便；需要保持 URL 完整时不要用 fold。

**保留原有换行并只折超长行**

fold 不会改变原有的换行符，短行原样保留。

```bash
printf "short line\nthis is a much longer line that needs folding at some point\n" | fold -w 20
```

输出：

```
short line
this is a much longe
r line that needs fol
ding at some point
```

第一行 short line 没超 20 列，原样输出一行；第二行超长被折成三行，原有换行符保持不变。

**把 fold 输出重定向到文件**

折断后的结果可以直接存成新文件。

```bash
echo "abcdefghijklmnopqrstuvwxyz" | fold -w 5 > folded.txt
cat folded.txt
```

输出：

```
abcde
fghij
klmno
pqrst
uvwxy
z
```

每行 5 个字母，最后不足 5 列的 z 单独占一行，原文字符总数不变。

**宽度设得很大等价于不折断**

-w 值大于最长行宽度时，输出与输入相同。

```bash
echo "short" | fold -w 1000
```

输出：

```
short
```

宽度 1000 远大于行宽，没有折断发生，行内容原样输出。

**用于给 base64 或哈希值折行方便粘贴**

长串哈希折行后更易核对。

```bash
echo "d41d8cd98f00b204e9800998ecf8427e" | fold -w 16
```

输出：

```
d41d8cd98f00b204
e9800998ecf8427e
```

32 位哈希被折成两行各 16 个字符，便于目视比对。
