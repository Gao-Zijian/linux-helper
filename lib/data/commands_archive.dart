import '../models/command.dart';

/// 压缩与归档命令
const List<LinuxCommand> archiveCommands = [
  LinuxCommand(
    name: 'tar',
    category: CategoryId.archive,
    function: '打包和解包归档文件',
    basicUsage:
        'tar 是 tape archive 的缩写，名字源于它最初为磁带备份而设计的历史，如今是 Linux 上最核心的归档工具。需要先厘清一个常见误解：tar 本身只做"打包"（把多个文件合并成一个 .tar 文件），并不压缩；压缩是 gzip、bzip2 等工具的事。tar 通过选项把它们串起来，就形成了我们熟悉的组合。最常用的几个用法是：tar -czf archive.tar.gz dir 用 gzip 压缩打包（c 创建、z gzip、f 指定文件），tar -xzf archive.tar.gz 解压，tar -tf archive.tar.gz 只查看归档内容不解压，tar -xvf archive.tar 解包并显示过程。j 对应 bzip2（.tar.bz2），J 对应 xz（.tar.xz）。解压 tar 还有一个极其常用的记忆口诀"tar -xzf"，几乎每个 Linux 用户都背过。加 -C 可以解压到指定目录，--exclude 打包时排除文件。tar 打包会保留目录结构和文件权限，是分发源码和备份目录的标准格式。',
    options: [
      CommandOption('-c, --create', '创建归档'),
      CommandOption('-x, --extract', '解压归档'),
      CommandOption('-t, --list', '列出归档内容'),
      CommandOption('-z', '使用 gzip 压缩/解压'),
      CommandOption('-j', '使用 bzip2'),
      CommandOption('-J', '使用 xz'),
      CommandOption('-v, --verbose', '显示处理过程'),
      CommandOption('-f <文件>', '指定归档文件名'),
      CommandOption('-C <目录>', '解压到指定目录'),
      CommandOption('--exclude <模式>', '打包时排除匹配的文件'),
      CommandOption('-r', '向已有归档追加文件'),
      CommandOption('--delete', '从归档中删除文件'),
      CommandOption('-u', '只追加比归档中更新的文件'),
    ],
    examples: [
      CommandExample('tar -czf backup.tar.gz dir', '打包并 gzip 压缩目录'),
      CommandExample('tar -xzf backup.tar.gz', '解压 tar.gz 文件'),
      CommandExample('tar -cjf backup.tar.bz2 dir', '用 bzip2 压缩打包'),
      CommandExample('tar -cJf backup.tar.xz dir', '用 xz 压缩打包'),
      CommandExample('tar -tf backup.tar.gz', '查看归档内容不解压'),
      CommandExample('tar -czvf backup.tar.gz dir', '压缩并显示过程'),
      CommandExample('tar -czf backup.tar.gz --exclude="*.log" dir', '打包但排除 log'),
      CommandExample('tar -xzf file.tar.gz -C /tmp', '解压到指定目录'),
      CommandExample('tar -xzf file.tar.gz specific.txt', '只解压归档中的某个文件'),
    ],
  ),
  LinuxCommand(
    name: 'gzip',
    category: CategoryId.archive,
    function: '压缩文件（GNU zip）',
    basicUsage:
        'gzip 是 GNU zip 的缩写，基于 DEFLATE 算法压缩单个文件，是 Linux 上最常见的压缩格式之一。它一次只压缩一个文件，压缩后原文件被替换为 .gz 文件（这是它和 zip 的重要区别——zip 能打包多文件，gzip 只管单个文件，所以多文件通常先 tar 再 gzip）。gzip file 压缩，gunzip 或 gzip -d 解压，gzip -k 压缩但保留原文件，gzip -c 输出到标准输出（配合重定向），gzip -9 用最高压缩率（-1 最快）。查看 gzip 压缩文件的内容不必先解压，zcat 和 zless 可以直接读取 .gz 文件。',
    options: [
      CommandOption('-d, --decompress', '解压'),
      CommandOption('-k, --keep', '保留原文件'),
      CommandOption('-c', '输出到标准输出'),
      CommandOption('-1 到 -9', '压缩级别，1 最快 9 最省'),
      CommandOption('-v, --verbose', '显示压缩率'),
      CommandOption('-t, --test', '测试压缩文件完整性'),
    ],
    examples: [
      CommandExample('gzip file.txt', '压缩文件为 file.txt.gz'),
      CommandExample('gzip -d file.txt.gz', '解压 gz 文件'),
      CommandExample('gzip -k file.txt', '压缩但保留原文件'),
      CommandExample('gzip -c file.txt > file.gz', '压缩并自定义输出'),
      CommandExample('gzip -9 bigfile', '最高压缩率压缩'),
      CommandExample('gzip -l file.gz', '查看压缩文件信息'),
      CommandExample('gzip -t file.gz', '测试压缩文件完整性'),
    ],
  ),
  LinuxCommand(
    name: 'gunzip',
    category: CategoryId.archive,
    function: '解压 gzip 文件',
    basicUsage:
        'gunzip 是 gzip 的解压命令，等价于 gzip -d，用于把 .gz 文件还原成原文件。gunzip file.gz 解压并删除 .gz 文件，gunzip -k file.gz 解压但保留 .gz 原文件，gunzip -c file.gz 输出到标准输出。它也能解压 .Z、.tgz 等由 gzip 产生的文件。',
    options: [
      CommandOption('-k, --keep', '解压后保留原文件'),
      CommandOption('-c', '输出到标准输出'),
      CommandOption('-l', '列出压缩文件信息'),
    ],
    examples: [
      CommandExample('gunzip file.gz', '解压 gz 文件'),
      CommandExample('gunzip -k file.gz', '解压但保留原文件'),
    ],
  ),
  LinuxCommand(
    name: 'zcat',
    category: CategoryId.archive,
    function: '直接查看 gzip 压缩文件内容',
    basicUsage:
        'zcat 可以直接查看 .gz 压缩文件的内容而无需先解压，等价于 gzip -dc。zcat file.gz 会把解压后的内容输出到标准输出，配合管道就能直接处理压缩数据：zcat file.gz | grep pattern 直接在压缩日志里搜索。它是处理大量 gzip 日志（如 .log.gz）时的得力工具，避免了解压占用磁盘空间。相关的还有 zless（分页查看）、zgrep（直接搜索）。',
    options: [
      CommandOption('（无常用选项）', 'zcat file.gz 输出解压内容'),
    ],
    examples: [
      CommandExample('zcat file.gz', '查看压缩文件内容'),
      CommandExample('zcat file.gz | grep error', '直接在压缩文件里搜索'),
    ],
  ),
  LinuxCommand(
    name: 'bzip2',
    category: CategoryId.archive,
    function: '高压缩率的文件压缩',
    basicUsage:
        'bzip2 是另一种经典压缩工具，采用 Burrows-Wheeler 变换算法，通常比 gzip 压缩率更高（文件更小），但压缩速度更慢。用法和 gzip 几乎一一对应：bzip2 file 压缩为 .bz2，bunzip2 或 bzip2 -d 解压，-k 保留原文件，-9 最高压缩。bzip2 也压缩单个文件，多文件需先 tar 再 bzip2，组合就是 tar -cjf archive.tar.bz2。它的 .bz2 后缀在源码包和旧发行版中很常见，如今 xz 因为更高的压缩率逐渐取代了它的位置。',
    options: [
      CommandOption('-d, --decompress', '解压'),
      CommandOption('-k, --keep', '保留原文件'),
      CommandOption('-c', '输出到标准输出'),
      CommandOption('-1 到 -9', '压缩级别'),
    ],
    examples: [
      CommandExample('bzip2 file', '压缩为 file.bz2'),
      CommandExample('bzip2 -d file.bz2', '解压 bz2 文件'),
      CommandExample('bzip2 -k file', '压缩但保留原文件'),
      CommandExample('tar -cjf archive.tar.bz2 dir', 'bzip2 压缩打包'),
      CommandExample('tar -xjf archive.tar.bz2', '解压 bzip2 归档'),
    ],
  ),
  LinuxCommand(
    name: 'bunzip2',
    category: CategoryId.archive,
    function: '解压 bzip2 文件',
    basicUsage:
        'bunzip2 是 bzip2 的解压命令，等价于 bzip2 -d，把 .bz2 文件还原。bunzip2 file.bz2 解压并删除原文件，-k 保留原文件，-c 输出到标准输出。用法和 gunzip 完全对称。',
    options: [
      CommandOption('-k, --keep', '解压后保留原文件'),
      CommandOption('-c', '输出到标准输出'),
    ],
    examples: [
      CommandExample('bunzip2 file.bz2', '解压 bz2 文件'),
      CommandExample('bunzip2 -k file.bz2', '解压但保留原文件'),
    ],
  ),
  LinuxCommand(
    name: 'xz',
    category: CategoryId.archive,
    function: '高压缩率压缩（LZMA）',
    basicUsage:
        'xz 是基于 LZMA 算法的压缩工具，压缩率通常比 gzip 和 bzip2 都高，是当前 Linux 世界的主流压缩格式（内核源码、发行版软件包都大量使用 .xz）。用法与 gzip 家族一致：xz file 压缩为 .xz，xz -d 或 unxz 解压，-k 保留原文件，-1 到 -9 压缩级别，-T 多线程压缩加快速度。因为压缩率高，它在压缩体积敏感的场景（软件分发、备份归档）占主导地位，tar -cJf 就是 tar 结合 xz 的打包方式。代价是解压速度和内存占用相对较高。',
    options: [
      CommandOption('-d, --decompress', '解压'),
      CommandOption('-k, --keep', '保留原文件'),
      CommandOption('-c', '输出到标准输出'),
      CommandOption('-1 到 -9', '压缩级别'),
      CommandOption('-T <线程数>', '多线程压缩'),
    ],
    examples: [
      CommandExample('xz file', '压缩为 file.xz'),
      CommandExample('xz -d file.xz', '解压 xz 文件'),
      CommandExample('xz -k file', '压缩但保留原文件'),
      CommandExample('tar -cJf archive.tar.xz dir', 'xz 压缩打包'),
      CommandExample('tar -xJf archive.tar.xz', '解压 xz 归档'),
      CommandExample('xz -9 -T 4 bigfile', '多线程最高压缩'),
    ],
  ),
  LinuxCommand(
    name: 'unxz',
    category: CategoryId.archive,
    function: '解压 xz 文件',
    basicUsage:
        'unxz 是 xz 的解压命令，等价于 xz -d，把 .xz 文件还原。unxz file.xz 解压并删除原文件，-k 保留原文件，-c 输出到标准输出。',
    options: [
      CommandOption('-k, --keep', '解压后保留原文件'),
      CommandOption('-c', '输出到标准输出'),
    ],
    examples: [
      CommandExample('unxz file.xz', '解压 xz 文件'),
      CommandExample('unxz -k file.xz', '解压但保留原文件'),
    ],
  ),
  LinuxCommand(
    name: 'zip',
    category: CategoryId.archive,
    function: '创建 zip 压缩包',
    basicUsage:
        'zip 创建 .zip 格式的压缩包。和 tar+gzip 的组合不同，zip 本身就能同时完成"打包 + 压缩"，一个命令搞定多文件和目录，且 .zip 格式在 Windows 上原生支持，是跨平台交换文件的首选。zip archive.zip file1 file2 把文件压进包，zip -r archive.zip dir 递归打包目录，-9 最高压缩，-e 加密（设密码），-x 排除文件。-m 压缩后删除原文件。zip 起源于 1989 年的 PKZIP，其算法演化自早期的 LZ77，是流传最广的压缩格式之一。',
    options: [
      CommandOption('-r', '递归打包目录'),
      CommandOption('-9', '最高压缩'),
      CommandOption('-e', '加密压缩（设置密码）'),
      CommandOption('-x <文件>', '排除指定文件'),
      CommandOption('-m', '压缩后删除原文件'),
      CommandOption('-u', '更新已有包中的文件'),
    ],
    examples: [
      CommandExample('zip -r archive.zip dir', '递归压缩整个目录'),
      CommandExample('zip archive.zip a.txt b.txt', '压缩多个文件'),
      CommandExample('zip -9 -r archive.zip dir', '最高压缩率打包'),
      CommandExample('zip -e -r secret.zip dir', '加密压缩'),
      CommandExample('zip -r a.zip dir -x "*.log"', '压缩但排除 log 文件'),
      CommandExample('zip -r a.zip dir -x "*.git*"', '压缩但排除版本库'),
    ],
  ),
  LinuxCommand(
    name: 'unzip',
    category: CategoryId.archive,
    function: '解压 zip 压缩包',
    basicUsage:
        'unzip 解压 .zip 文件。unzip archive.zip 解压到当前目录，-d 指定解压目录，-l 只列出包内内容不解压，-o 覆盖已有文件不询问，-n 不覆盖已有文件，-P 指定解压密码，-t 测试压缩包完整性。unzip 还能解压单个文件（unzip archive.zip file.txt）。它是处理来自 Windows/macOS 的 zip 文件的必备工具。',
    options: [
      CommandOption('-d <目录>', '解压到指定目录'),
      CommandOption('-l', '只列出内容不解压'),
      CommandOption('-o', '覆盖已有文件'),
      CommandOption('-n', '不覆盖已有文件'),
      CommandOption('-P <密码>', '解压密码'),
      CommandOption('-t', '测试压缩包完整性'),
    ],
    examples: [
      CommandExample('unzip archive.zip', '解压到当前目录'),
      CommandExample('unzip -d /tmp archive.zip', '解压到指定目录'),
      CommandExample('unzip -l archive.zip', '查看压缩包内容'),
      CommandExample('unzip -o archive.zip', '覆盖已有文件直接解压'),
      CommandExample('unzip -n archive.zip', '不覆盖已有文件'),
      CommandExample('unzip -t archive.zip', '测试压缩包完整性'),
      CommandExample('unzip -P pass archive.zip', '用密码解压'),
    ],
  ),
  LinuxCommand(
    name: '7z',
    category: CategoryId.archive,
    function: '高压缩率的 7-Zip 压缩',
    basicUsage:
        '7z 是 7-Zip 软件的 Linux 命令行版本，使用 LZMA 算法，压缩率极高，是"把文件压到最小"的常用选择。用法 7z a archive.7z 文件/目录 创建压缩包，7z x archive.7z 解压，7z l archive.7z 列出内容，7z e 解压到当前目录（打平目录结构），7z t 测试完整性。-p 设置密码，-m0=lzma2 选择压缩算法。7z 还能解压几乎所有常见格式（zip、rar、tar、gz 等），是一个万能解压器。需要注意的是它默认不是所有发行版都预装，需安装 p7zip 或 7zip 包。',
    options: [
      CommandOption('a', '创建压缩包'),
      CommandOption('x', '完整解压（保留目录结构）'),
      CommandOption('e', '解压到当前目录（打平结构）'),
      CommandOption('l', '列出内容'),
      CommandOption('t', '测试完整性'),
      CommandOption('-p <密码>', '设置密码'),
    ],
    examples: [
      CommandExample('7z a archive.7z dir', '创建高压缩率包'),
      CommandExample('7z x archive.7z', '解压 7z 文件'),
      CommandExample('7z l archive.7z', '查看包内容'),
      CommandExample('7z x -ppass archive.7z', '用密码解压'),
    ],
  ),
  LinuxCommand(
    name: 'unrar',
    category: CategoryId.archive,
    function: '解压 rar 压缩包',
    basicUsage:
        'unrar 解压 RAR 格式的压缩包（RAR 是 WinRAR 的专有格式，Linux 上通常只能解压不能创建）。unrar x archive.rar 解压并保留目录结构，unrar e archive.rar 解压到当前目录打平结构，unrar l 列出内容，unrar t 测试完整性。RAR 在中文互联网场景下很常见（分卷压缩 .part1.rar），遇到分卷包解压时解第一个分卷即可自动识别后续。unrar 需要额外安装（如 unrar 或 unrar-free 包）。',
    options: [
      CommandOption('x', '解压并保留目录结构'),
      CommandOption('e', '解压到当前目录'),
      CommandOption('l', '列出内容'),
      CommandOption('t', '测试完整性'),
    ],
    examples: [
      CommandExample('unrar x archive.rar', '解压 rar 文件'),
      CommandExample('unrar l archive.rar', '查看 rar 内容'),
      CommandExample('unrar x part1.rar', '解压分卷包'),
    ],
  ),
  LinuxCommand(
    name: 'zstd',
    category: CategoryId.archive,
    function: '快速高压缩比压缩（Zstandard）',
    basicUsage:
        'zstd 是 Zstandard 压缩算法的命令行工具，由 Facebook 开发，最大特点是压缩速度极快且压缩率不低，在"速度与体积"之间取得了极佳的平衡，还支持极高的解压速度。用法 zstd file 压缩为 .zst，zstd -d 或 unzstd 解压，-k 保留原文件，-# 指定级别（-19 更小更慢），-T 多线程。它在容器镜像、数据库备份、日志压缩等领域迅速普及，是近年最受关注的压缩格式之一。',
    options: [
      CommandOption('-d, --decompress', '解压'),
      CommandOption('-k, --keep', '保留原文件'),
      CommandOption('-#', '压缩级别，如 -19'),
      CommandOption('-T <线程>', '多线程'),
    ],
    examples: [
      CommandExample('zstd file', '压缩为 file.zst'),
      CommandExample('zstd -d file.zst', '解压 zst 文件'),
      CommandExample('zstd -19 -T 4 bigfile', '多线程高压缩'),
    ],
  ),
  LinuxCommand(
    name: 'cpio',
    category: CategoryId.archive,
    function: '拷贝归档工具（initramfs 使用）',
    basicUsage:
        'cpio 是 copy in/out 的缩写，是比 tar 更古老的归档工具，虽然日常使用不如 tar 普遍，但它有一个重要的专属领地——Linux 内核的 initramfs（初始内存文件系统）就是用 cpio 格式打包的。用法上，cpio 通常和 find 配合：find . | cpio -o > archive.cpio 打包，cpio -id < archive.cpio 解包。-o 是打包模式（copy-out），-i 是解包模式（copy-in），-d 解包时自动创建目录，-t 列出内容。它的设计是管道友好的（输入输出都走标准流），这也正是它能和 find 无缝衔接的原因。',
    options: [
      CommandOption('-o, --create', '打包（copy-out）'),
      CommandOption('-i, --extract', '解包（copy-in）'),
      CommandOption('-t, --list', '列出内容'),
      CommandOption('-d', '解包时创建目录'),
      CommandOption('-v, --verbose', '显示过程'),
    ],
    examples: [
      CommandExample('find . | cpio -o > archive.cpio', '打包目录'),
      CommandExample('cpio -id < archive.cpio', '解包'),
      CommandExample('cpio -it < archive.cpio', '查看内容'),
    ],
  ),
];
