# lsmod

## 功能

列出当前内核中已经加载的所有模块及其大小和依赖关系

## 基本用法

```bash
lsmod
```

lsmod 把内核当前已经加载的模块逐行打印出来。内核模块是一段可以在系统运行时加载和卸载的代码，用来提供驱动程序、文件系统支持或网络协议等功能，并不是编译进内核的固定部分。lsmod 读取内核维护的模块列表，整理成三列：第一列是模块名称，第二列是模块占用的内存大小，第三列是被引用情况。这三列合起来就能回答三个问题——系统里装了哪些模块、每个模块占多少内存、谁正在用它。

第三列的内容最值得琢磨。它的开头是一个数字，表示这个模块当前被引用了多少次，后面跟着的模块名是引用者的列表。引用可以理解为依赖关系：如果模块甲的功能依赖模块乙，那么加载甲的时候乙也会被加载，乙的被引用数就会增加，并且乙的这一列会出现甲的名字。因此，顺着第三列的模块名反查，就能还原出模块之间的依赖链。反过来，一个模块的被引用数为零，说明眼下没有别的模块或进程在依赖它，满足一定条件时才有机会被卸载。

输出的第一行是表头，真正的模块数据从第二行开始，这在用 awk 或 tail 处理输出时要记得跳过。模块列表是按内核记录的顺序排列的，并不是按名称或大小排序，需要排序时可以把输出交给 sort 处理。lsmod 只显示已经加载的模块，不列出内核里存在但尚未加载的模块，也不会显示直接编译进内核而没有作为独立模块存在的功能。

这个命令本身非常简单，几乎没有改变行为的开关，日常使用中更常见的做法是把它和文本处理命令配合起来：用 grep 搜索某个模块是否加载、用 awk 提取模块名列、用 sort 按大小排序、用 wc 统计模块数量。需要查看单个模块的详细参数、版本和依赖关系描述时，则要改用专门用于查询模块信息的工具，lsmod 只负责呈现这份简洁的清单。另外，内核记录在模块列表里的信息比 lsmod 显示的更丰富，包括模块的状态和加载地址，这些内容需要直接查看内核提供的原始模块文件才能看到。

## 常用选项

- `-s` / `--syslog`：把错误信息发送到系统日志，而不是打印到标准错误输出。lsmod 平时很少产生错误信息，这个选项主要用于日志集中管理的环境。

- `-v` / `--verbose`：打印程序执行过程的详细信息。lsmod 通常只在出错时才输出消息，加上这个选项后能看到它的工作步骤，用于排查命令本身的问题。

- `-V` / `--version`：显示 lsmod 工具自身的版本信息并退出，注意这不是内核版本。

- `-h` / `--help`：显示帮助信息并退出，帮助里会列出这个命令真正支持的全部选项。

lsmod 的选项很少，因为它做的事情本身就只是读取并打印一份内核维护的清单，能改变行为的开关仅有上面这几个。所以在实际使用中，需要更灵活的输出形式时，习惯上都是把它的输出交给别的工具处理：只想看到模块名时用 awk 取第一列，按占用大小排序时交给 sort，想确认某个模块是否加载时交给 grep，按模块名首字母过滤时用 grep 配合正则。lsmod 自身不会提供按名称过滤或按树形展示依赖关系的开关，因为那些能力要靠内核提供更详细的数据才能实现，超出了这个命令的职责范围。

## 常用用法示例

**列出所有已加载的模块**

不带任何选项直接运行，得到完整的模块清单。下面是一台普通桌面系统的输出节选。

```bash
lsmod
```

输出：

```
Module                  Size  Used by
nft_compat             20480  0
nf_tables             200704  1 nft_compat
nfnetlink              20480  2 nf_tables
xt_conntrack           16384  1
nf_conntrack          172032  3 xt_conntrack,nf_nat,nf_tables
nf_defrag_ipv6         20480  1 nf_conntrack
nf_defrag_ipv4         16384  1 nf_conntrack
nf_nat                 53248  1
xfrm_user              40960  1
tunnel4                16384  1 xfrm4_tunnel
i915                 2818048  1
drm_kms_helper        278528  1 i915
cec                    65536  1 i915
drm                   622592  3 drm_kms_helper,i915
snd_hda_intel          65536  0
snd_hda_codec         172032  2 snd_hda_intel,snd_hda_core
snd_hda_core          110592  1 snd_hda_codec
snd_hwdep              20480  1 snd_hda_codec
snd_pcm               151552  2 snd_hda_codec,snd_hda_core
snd_timer              40960  1 snd_pcm
snd                   118784  5 snd_hwdep,snd_timer,snd_pcm
```

三列含义如下。Module 是模块名称，例如 nf_tables 是防火墙规则集模块，i915 是英特尔核显驱动，snd_hda_intel 是声卡驱动。Size 是模块在内核空间中占用的内存字节数，i915 为 2818048 字节，是清单里占用最大的一个。Used by 的开头数字是被引用数，后面的名字是引用者列表，以 nf_tables 这一行为例，数字 1 表示它被引用一次，nft_compat 就是那个引用者，说明 nft_compat 依赖 nf_tables 提供的功能。再看 nf_conntrack 这一行，被引用数是 3，引用者有 xt_conntrack、nf_nat 和 nf_tables 三个，彼此用逗号分隔。引用数为 0 的模块如 nft_compat 和 snd_hda_intel，表示当前没有其他模块依赖它们，但它们本身可能仍被用户空间的程序使用。

**查看模块的状态与加载地址**

内核维护的原始模块文件比 lsmod 的输出多出几个字段，直接查看它可以看到完整内容。

```bash
grep '^nf_tables' /proc/modules
```

输出：

```
nf_tables 200704 1 - Live 0xffffffffc05a0000
```

这一行共有六个字段，从左到右依次解释。第一个 nf_tables 是模块名。第二个 200704 是模块大小，单位是字节，与 lsmod 输出里的 Size 列一致。第三个 1 是被引用数。第四个短横线表示依赖这个模块的模块列表为空，在某些字段排列里这个位置是依赖关系，这里用短横线占位。第五个 Live 是模块状态，表示模块已经完成加载并处于正常运行状态，模块正在卸载时这个位置会出现 Unloading 等其他状态。第六个 0xffffffffc05a0000 是模块代码被加载到的内核虚拟地址，这是一个内核空间的地址，普通程序不能直接访问。lsmod 在整理输出时省略了状态和地址这两个字段，只保留前三列和引用者信息。

**只显示模块名称**

用 awk 跳过表头并取第一列，就能得到纯粹的模块名清单。

```bash
lsmod | awk 'NR>1 {print $1}'
```

输出（节选）：

```
nft_compat
nf_tables
nfnetlink
xt_conntrack
nf_conntrack
nf_defrag_ipv6
nf_defrag_ipv4
nf_nat
xfrm_user
tunnel4
i915
drm_kms_helper
```

NR 是 awk 的当前行号，NR>1 跳过第一行的表头，print $1 打印以空白分隔的第一列。这种输出可以直接作为循环的输入，逐个处理每个模块名。

**判断某个模块是否已经加载**

用 grep 搜索模块名，找到就说明已经加载，找不到说明没有加载或名字写错。

```bash
lsmod | grep vfat
```

输出：

```
vfat                   20480  1
```

这一行说明 vfat 模块已经加载，大小为 20480 字节，被引用一次。如果对应的模块没有加载，grep 不会产生任何输出，只会以非零状态退出，因此脚本里可以用它来做条件判断。搜索时使用完整模块名能避免误匹配，例如 grep '^vfat' 只匹配行首的 vfat。

**查看某个模块的依赖关系**

第三列同时给出了被引用数和引用者，用 grep 找到目标行就能看到谁依赖它。

```bash
lsmod | grep '^nf_conntrack'
```

输出：

```
nf_conntrack          172032  3 xt_conntrack,nf_nat,nf_tables
```

被引用数为 3，引用者是 xt_conntrack、nf_nat 和 nf_tables。这说明只要这三个模块中任何一个还在使用，nf_conntrack 就必须保持加载状态。顺着引用者继续查下去，例如 grep '^nf_nat'，就能一层层理清整个依赖链条。

**统计已加载模块的数量**

跳过表头后统计行数，就能知道当前加载了多少个模块。

```bash
lsmod | tail -n +2 | wc -l
```

输出：

```
21
```

tail -n +2 表示从第二行开始输出，正好跳过表头，wc -l 统计剩下的行数。这里得到 21，表明系统当前加载了 21 个模块。真实系统上的数字从几十到上百不等，取决于硬件和启用的功能。

**按占用内存大小排序**

用 sort 对第二列做数值降序排序，找出占用内存最多的模块。

```bash
lsmod | sort -k2 -nr | head -5
```

输出：

```
Module                  Size  Used by
i915                 2818048  1
drm                   622592  3 drm_kms_helper,i915
drm_kms_helper        278528  1 i915
nf_tables             200704  1 nft_compat
nf_conntrack          172032  3 xt_conntrack,nf_nat,nf_tables
```

-k2 表示按第二列排序，-n 表示按数值比较，-r 表示降序。表头因为不是数字，在数值比较中被排到了最前面。从结果看，显示驱动 i915 占用的内存远超其他模块，这是图形驱动模块体积普遍较大的正常现象。

**找出当前无人依赖的模块**

用 awk 筛选被引用数为零的模块。

```bash
lsmod | awk 'NR>1 && $3==0 {print $1}'
```

输出：

```
nft_compat
xt_conntrack
nf_nat
snd_hda_intel
```

第三列等于零表示没有其他模块依赖它们。这类模块是可以被卸载的候选对象，但是否真的能卸载，还要看有没有用户空间的进程正在使用对应的设备或功能。清理模块前应当先确认它确实不再需要。

**查看命令帮助**

用 -h 获取这个命令支持的选项列表。

```bash
lsmod -h
```

输出（节选）：

```
Usage: lsmod [options]

Display the status of modules in the Linux Kernel

Options:
 -s, --syslog         Use syslog for errors.
 -v, --verbose        Show details about what's going on.
 -V, --version        Show version of program and exit.
 -h, --help           Show this help message and exit.
```

帮助确认了 lsmod 只有四个真正的选项，日常使用几乎不需要它们。那些流传的 -n、-l、-t 之类的字母并不属于这个命令，需要相应功能时应改用管道配合文本处理工具。

**查看工具版本**

用 -V 显示 lsmod 自身的版本号。

```bash
lsmod -V
```

输出：

```
lsmod from kmod v30
```

这里显示的是 kmod 工具集的版本，而不是内核版本。想知道内核版本应当使用查看系统内核信息的命令，两者不要混淆。
