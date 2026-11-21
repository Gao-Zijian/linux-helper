import '../models/command.dart';

/// 文件与目录管理命令
const List<LinuxCommand> fileCommands = [
  LinuxCommand(
    name: 'ls',
    category: CategoryId.file,
    function: '列出目录内容',
    basicUsage:
        'ls 是 list 的缩写，是使用频率最高的命令之一，几乎每次打开终端都会用到。它的历史可以追溯到 1961 年的 CTSS 系统以及 1965 年的 Multics 系统，Unix 的 ls 命令则由 Ken Thompson 和 Dennis Ritchie 等人继承发展而来。ls 的职责非常纯粹：把目录里的文件和子目录的名字显示出来，但它通过丰富的选项可以同时显示权限、所有者、大小、修改时间等元数据。最常用的组合是 ls -l，它用"长格式"输出，每一行包含文件类型与权限位、硬链接数、属主、属组、字节数、修改时间和文件名，行首的十个字符里第一个字符表示文件类型（- 普通文件、d 目录、l 符号链接、b 块设备、c 字符设备、s 套接字、p 命名管道），后面九个字符则按"属主/属组/其他人"三组各三个权限位（r 读、w 写、x 执行）排列。日常里人们习惯给 ls 配一个别名 alias ls="ls --color=auto"，让不同类型的文件显示不同颜色，这样目录、可执行文件、链接一眼就能分辨。ls -a 会额外显示以点开头的隐藏文件，ls -h 把文件大小换成人类可读的 K/M/G 单位，ls -t 按修改时间倒序排列，ls -S 按文件大小排序。值得一提的是，ls 的结果默认并不区分文件和目录，很多新手误以为 ls 是"查看目录本身"，其实它查看的是目录这个特殊文件里记录的名字列表。',
    options: [
      CommandOption('-a, --all', '显示所有文件，包括以 . 开头的隐藏文件'),
      CommandOption('-l', '使用长格式，显示权限、属主、大小、时间等详细信息'),
      CommandOption('-h, --human-readable', '与 -l 配合，文件大小以 K/M/G 等可读单位显示'),
      CommandOption('-t', '按修改时间排序，最新的排在最前'),
      CommandOption('-S', '按文件大小排序，最大的排在最前'),
      CommandOption('-r, --reverse', '反转排序结果'),
      CommandOption('-R, --recursive', '递归列出所有子目录内容'),
      CommandOption('-i, --inode', '显示每个文件的 inode 编号'),
      CommandOption('-d, --directory', '只显示目录本身的信息，不列出目录内容'),
      CommandOption('-1', '每行只显示一个文件名'),
    ],
    examples: [
      CommandExample('ls', '列出当前目录下的文件和目录名'),
      CommandExample('ls -la', '以长格式列出所有文件（含隐藏文件）的详细信息'),
      CommandExample('ls -lh', '长格式 + 人类可读的文件大小'),
      CommandExample('ls -lt', '按修改时间从新到旧排列'),
      CommandExample('ls -lS', '按文件大小从大到小排列'),
      CommandExample('ls -R', '递归列出当前目录及所有子目录的内容'),
      CommandExample('ls -ld /etc', '只查看 /etc 目录本身的属性，不展开其内容'),
    ],
  ),
  LinuxCommand(
    name: 'cd',
    category: CategoryId.file,
    function: '切换当前工作目录',
    basicUsage:
        'cd 是 change directory 的缩写，用于切换 shell 的当前工作目录。它是 shell 的内建命令而非独立的外部程序，因为"当前目录"是每个进程私有的状态，如果 cd 做成外部程序，它改变的就只是子进程自己的工作目录，返回后 shell 仍停在原地，所以必须由 shell 自己来执行。cd 最常用的几种写法各有讲究：cd 后面直接跟目录名进入该目录；cd ~ 或单独一个 cd 回到当前用户的家目录；cd .. 回到上一级目录；cd - 是一个很实用的技巧，它回到上一次所在的目录，并在屏幕上打印出那个路径，适合在两个目录之间来回切换。路径可以用相对路径（相对于当前目录）也可以用绝对路径（从根 / 开始）。带空格的目录名要用引号括起来，或用反斜杠转义空格。tab 键补全是 cd 的最好搭档，输入路径的前几个字符后按 tab，shell 会自动补全，省去大量打字。',
    options: [
      CommandOption('cd [目录]', '进入指定目录'),
      CommandOption('cd ~', '回到当前用户的家目录'),
      CommandOption('cd ..', '回到上一级目录'),
      CommandOption('cd -', '回到上一次所在目录'),
      CommandOption('cd /', '切换到根目录'),
    ],
    examples: [
      CommandExample('cd /etc', '切换到 /etc 目录'),
      CommandExample('cd', '直接回到当前用户的家目录'),
      CommandExample('cd ..', '返回上一级目录'),
      CommandExample('cd -', '在前后两个目录之间来回切换'),
      CommandExample('cd ~/project', '进入家目录下的 project 目录'),
    ],
  ),
  LinuxCommand(
    name: 'pwd',
    category: CategoryId.file,
    function: '显示当前工作目录的绝对路径',
    basicUsage:
        'pwd 是 print working directory 的缩写，作用是打印当前所在工作目录的完整绝对路径。它是 shell 内建命令，同时系统里也有一个同名的外部程序 /bin/pwd。两者默认行为基本一致，差别在于：内建命令通常显示的是"逻辑路径"（保留进入时用的符号链接路径），而外部 /bin/pwd 默认显示"物理路径"（把所有符号链接都解析成真实路径）。比如你通过符号链接 /tmp/link 进入了 /var/log，内建 pwd 可能显示 /tmp/link，而 pwd -P 或 /bin/pwd 会显示 /var/log。当你在深层目录里迷失方向，或者要写脚本把当前路径记录到变量里时，pwd 就派上用场了。它也是初学者最早接触的命令之一，通常和 cd、ls 一起构成熟悉文件系统的第一步。',
    options: [
      CommandOption('-L, --logical', '显示逻辑路径（默认），保留符号链接'),
      CommandOption('-P, --physical', '显示物理路径，解析所有符号链接'),
    ],
    examples: [
      CommandExample('pwd', '打印当前目录的绝对路径'),
      CommandExample('pwd -P', '打印解析符号链接后的真实物理路径'),
      CommandExample('cd /tmp && pwd', '进入 /tmp 后确认当前所在位置'),
    ],
  ),
  LinuxCommand(
    name: 'mkdir',
    category: CategoryId.file,
    function: '创建目录',
    basicUsage:
        'mkdir 是 make directory 的缩写，用于创建新目录。它一次可以创建多个目录，把名字依次写在后面即可。最常用的选项是 -p，它允许你一口气创建多级嵌套目录，即使父目录尚不存在也不会报错，而是自动把缺失的上级目录一并补上，例如 mkdir -p a/b/c 会依次创建 a、a/b、a/b/c 三级目录。如果没有 -p，要建的目录的父目录必须已经存在，否则会报 No such file or directory。-v 选项会让它把创建的每一个目录都打印出来，便于确认。-m 选项允许在创建的同时直接指定权限，比如 mkdir -m 700 secret 会创建一个只有属主能访问的目录。日常组织项目、创建备份目录、搭目录骨架时都会用到它。',
    options: [
      CommandOption('-p, --parents', '自动创建缺失的父目录，已存在也不报错'),
      CommandOption('-v, --verbose', '打印创建的每个目录'),
      CommandOption('-m, --mode', '创建时直接指定目录权限'),
    ],
    examples: [
      CommandExample('mkdir project', '创建名为 project 的目录'),
      CommandExample('mkdir -p a/b/c', '一次创建多级嵌套目录'),
      CommandExample('mkdir -m 700 secret', '创建仅属主可访问的目录'),
      CommandExample('mkdir -v dir1 dir2', '创建多个目录并打印结果'),
    ],
  ),
  LinuxCommand(
    name: 'rmdir',
    category: CategoryId.file,
    function: '删除空目录',
    basicUsage:
        'rmdir 是 remove directory 的缩写，专门用来删除"空"目录。它和 rm -r 相比最大的特点是保守：只删空目录，目录里只要还有任何文件或子目录，它就会拒绝执行并报错 Directory not empty。这个特性让它成为删除目录时更安全的选择，几乎不会因为手滑造成误删。rmdir 一次可以删除多个目录，-p 选项会在删除目标目录后，继续尝试把已经变空的父目录也一并删除，例如 rmdir -p a/b/c 会依次删除 c、b、a（前提是每层都只剩这一个条目）。由于 rmdir 只处理空目录，实际使用中很多人在需要删非空目录时会更习惯用 rm -rf，但那是有风险的强力手段，应当谨慎。',
    options: [
      CommandOption('-p, --parents', '删除目标目录后，连已经变空的父目录一起删'),
      CommandOption('-v, --verbose', '打印删除过程'),
      CommandOption('--ignore-fail-on-non-empty', '目录非空时不报错，静默跳过'),
    ],
    examples: [
      CommandExample('rmdir emptydir', '删除一个空目录'),
      CommandExample('rmdir -p a/b/c', '逐层删除变空的父目录'),
      CommandExample('rmdir dir1 dir2', '一次删除多个空目录'),
    ],
  ),
  LinuxCommand(
    name: 'rm',
    category: CategoryId.file,
    function: '删除文件或目录',
    basicUsage:
        'rm 是 remove 的缩写，用来删除文件或目录。这是一个强大且危险到近乎"传说级"的命令，流传最广的段子就是千万别在根目录下执行 rm -rf /，它会试图删掉整个文件系统。rm 删除文件时默认不需要确认，删了就删了，而且它不像图形界面的回收站那样可以找回（除非有专门的文件恢复手段），所以使用前一定要想清楚。要删除目录及其全部内容需要加 -r 递归选项，配合 -f 强制选项可以忽略不存在的文件和确认提示，组合成著名的 rm -rf。-i 选项会让每个文件都先询问确认，是谨慎型用户的护身符；-v 打印删除过程。删带特殊字符的文件名时，可以用 -- 明确分隔选项和文件名，防止以 - 开头的文件名被当成选项。另外需要强调，rm 删除的只是文件的"名字"这一入口，数据块随后会被标记为可复用，但很多情况下内容仍残留在磁盘上，这也是为什么彻底抹除敏感数据需要 shred 等专门工具。',
    options: [
      CommandOption('-f, --force', '强制删除，不提示、忽略不存在的文件'),
      CommandOption('-r, -R, --recursive', '递归删除目录及其全部内容'),
      CommandOption('-i', '删除每个文件前都询问确认'),
      CommandOption('-v, --verbose', '打印被删除的每个文件'),
      CommandOption('-d, --dir', '删除空目录（不递归）'),
      CommandOption('--', '分隔选项与文件名，防止 - 开头的名字被当选项'),
    ],
    examples: [
      CommandExample('rm file.txt', '删除单个文件'),
      CommandExample('rm -i *.txt', '删除所有 txt 文件，每个都询问确认'),
      CommandExample('rm -rf build', '递归强制删除 build 目录及其内容（慎用）'),
      CommandExample('rm -v *.log', '删除所有 log 文件并打印过程'),
      CommandExample('rm -- -file', '删除名为 -file 的特殊文件'),
    ],
  ),
  LinuxCommand(
    name: 'cp',
    category: CategoryId.file,
    function: '复制文件或目录',
    basicUsage:
        'cp 是 copy 的缩写，用于复制文件或目录，语法为 cp 源 目标。复制目录时必须加 -r 递归选项，否则会报错提示省略了目录。-i 选项在目标文件已存在时询问是否覆盖，很多发行版为了安全已经把它设成了 cp 的默认别名；-u 选项只在源文件比目标新时才复制，常用于增量备份；-p 选项在复制时保留权限、时间戳等属性，不带它的话新文件会采用默认权限和当前时间；-a 是"归档模式"，等于 -dpR 的组合，能完整保留符号链接、权限、属主和时间戳，是做整目录备份的最佳选择。-v 打印复制过程。此外 cp 支持一次复制多个文件到一个目录，只要把多个源写在前面、目录写在最后即可。',
    options: [
      CommandOption('-r, -R, --recursive', '递归复制目录'),
      CommandOption('-i, --interactive', '覆盖前询问确认'),
      CommandOption('-u, --update', '仅当源文件更新时复制'),
      CommandOption('-p', '保留权限、时间戳等属性'),
      CommandOption('-a, --archive', '归档模式复制，完整保留属性与链接'),
      CommandOption('-v, --verbose', '打印复制过程'),
      CommandOption('-f, --force', '覆盖时强制，不提示'),
      CommandOption('-l, --link', '不复制内容，改为创建硬链接'),
      CommandOption('-s, --symbolic-link', '不复制内容，改为创建符号链接'),
    ],
    examples: [
      CommandExample('cp a.txt b.txt', '把 a.txt 复制为 b.txt'),
      CommandExample('cp -r dir1 dir2', '递归复制整个目录'),
      CommandExample('cp -a src dst', '归档模式完整复制目录，保留一切属性'),
      CommandExample('cp -u a.txt backup/', '仅当 a.txt 更新时才覆盖备份'),
      CommandExample('cp f1 f2 f3 /tmp/', '一次复制多个文件到同一目录'),
    ],
  ),
  LinuxCommand(
    name: 'mv',
    category: CategoryId.file,
    function: '移动或重命名文件/目录',
    basicUsage:
        'mv 是 move 的缩写，身兼两职：既能把文件或目录从一个位置移动到另一个位置，也能给它们改名，语法同样是 mv 源 目标。当目标和源在同一个文件系统时，移动实际上只是修改了目录里记录的路径（rename 系统调用），速度极快，几乎不涉及数据拷贝；而跨文件系统移动则会退化为"先复制再删除"的过程，大文件会明显变慢。用 mv 改名的经典场景是 mv oldname.txt newname.txt。移动多个文件到目录时，最后一个参数必须是已存在的目录。mv -i 在覆盖前询问，mv -u 只在源更新时移动，mv -v 打印过程。和 cp 不同，mv 移动目录不需要 -r，直接 mv dir1 dir2 即可。',
    options: [
      CommandOption('-i, --interactive', '覆盖前询问确认'),
      CommandOption('-u, --update', '仅当源文件更新时移动'),
      CommandOption('-v, --verbose', '打印移动过程'),
      CommandOption('-f, --force', '覆盖时不提示'),
      CommandOption('-n, --no-clobber', '不覆盖已存在的文件'),
      CommandOption('-b, --backup', '覆盖前先备份目标文件'),
    ],
    examples: [
      CommandExample('mv a.txt /tmp/', '把 a.txt 移动到 /tmp'),
      CommandExample('mv old.txt new.txt', '重命名文件'),
      CommandExample('mv dir1 dir2', '移动或重命名目录'),
      CommandExample('mv -i *.txt docs/', '移动所有 txt 文件，覆盖前询问'),
      CommandExample('mv -v f1 f2 f3 /backup/', '移动多个文件并打印过程'),
    ],
  ),
  LinuxCommand(
    name: 'touch',
    category: CategoryId.file,
    function: '创建空文件或更新文件时间戳',
    basicUsage:
        'touch 最广为人知的用途是"快速创建一个空文件"，但它设计初衷其实是修改文件的时间戳。Unix 里每个文件有三个时间属性：访问时间 atime（最后被读取的时间）、修改时间 mtime（内容最后被改动的时间）和状态变更时间 ctime（元数据最后变化的时间）。不带任何选项执行 touch 文件名，若文件不存在就创建一个空文件，若已存在就把它的 atime 和 mtime 都更新为当前时间。选项 -a 只改访问时间，-m 只改修改时间，-t 和 -d 则可以把时间戳设成指定的过去或未来某个时刻。这个能力在构建系统和测试脚本里特别有用，例如 make 就是依据文件时间戳判断哪些目标需要重新编译，手工 touch 一下源文件就能强制触发重编译。',
    options: [
      CommandOption('-a', '只更新访问时间 atime'),
      CommandOption('-m', '只更新修改时间 mtime'),
      CommandOption('-c, --no-create', '文件不存在时不创建'),
      CommandOption('-d, --date', '设置指定的时间，如 touch -d "2 days ago" f'),
      CommandOption('-t', '以 [[CC]YY]MMDDhhmm[.ss] 格式指定时间'),
      CommandOption('-r, --reference', '使用另一文件的时间作为参考'),
    ],
    examples: [
      CommandExample('touch file.txt', '创建空文件，或更新已有文件时间戳'),
      CommandExample('touch -a file.txt', '只更新访问时间'),
      CommandExample('touch -d "2 days ago" file.txt', '把时间设为两天前'),
      CommandExample('touch -r a.txt b.txt', '让 b.txt 的时间戳与 a.txt 一致'),
    ],
  ),
  LinuxCommand(
    name: 'ln',
    category: CategoryId.file,
    function: '创建链接（硬链接或符号链接）',
    basicUsage:
        'ln 是 link 的缩写，用来给文件或目录创建链接。链接分两种，概念截然不同。硬链接（默认，ln a b）是给同一个 inode 起的另一个名字，相当于一个文件有多个入口，删除其中一个名字，数据依然存在，只有所有硬链接都被删掉后数据才会真正释放；硬链接不能跨文件系统，也不能指向目录。符号链接（ln -s，俗称软链接）则是一个独立的小文件，里面记录的是指向目标的路径字符串，类似 Windows 的快捷方式，可以指向目录也可以跨文件系统，但目标一旦被删除，符号链接就成了悬空链接（断链）。软链接大量用于库文件的版本管理，例如 libfoo.so 指向 libfoo.so.2，升级库时只需改链接指向即可。ln -s 的语法容易记混，习惯记忆方式是把目标写在前面：ln -s 目标 链接名。-f 强制覆盖已存在的链接，-n 防止解引用目录。',
    options: [
      CommandOption('-s, --symbolic', '创建符号链接（软链接）'),
      CommandOption('-f, --force', '强制覆盖已存在的目标'),
      CommandOption('-n, --no-dereference', '不跟随目录符号链接'),
      CommandOption('-v, --verbose', '打印创建过程'),
      CommandOption('-b, --backup', '覆盖前先备份'),
    ],
    examples: [
      CommandExample('ln a.txt b.txt', '为 a.txt 创建硬链接 b.txt'),
      CommandExample('ln -s /usr/bin/python3 python', '创建指向 python3 的软链接'),
      CommandExample('ln -sf target link', '强制更新软链接指向'),
      CommandExample('ln -s ../config/app.conf app.conf', '用相对路径创建软链接'),
    ],
  ),
  LinuxCommand(
    name: 'stat',
    category: CategoryId.file,
    function: '显示文件或文件系统的详细状态',
    basicUsage:
        'stat 能一次性展示一个文件或目录的全部元数据，比 ls -l 提供的信息更完整也更结构化：包括文件大小（精确到字节）、占用块数、IO 块大小、文件类型、设备号、inode 号、硬链接数、访问权限、uid/gid、以及 atime/mtime/ctime 三个时间戳的精确时刻，甚至包括"出生时间"（创建时间，取决于文件系统是否支持）。它常被用来排查权限和时间相关的问题，比如判断一个脚本为什么被认为"过期"、某个文件到底是什么时候被改的。加 -f 选项时，stat 转而显示文件所在文件系统的信息，例如文件系统类型（ext4、xfs、tmpfs 等）、块大小、总块数和空闲块数，相当于一份文件系统体检报告。-c 和 --printf 允许自定义输出格式，在脚本里抽取单个字段非常方便，例如 stat -c %s file 只输出文件字节数。',
    options: [
      CommandOption('-f, --file-system', '显示文件系统信息而非文件信息'),
      CommandOption('-c, --format', '自定义输出格式'),
      CommandOption('-L, --dereference', '跟随符号链接'),
      CommandOption('-t, --terse', '以紧凑的制表符分隔格式输出'),
    ],
    examples: [
      CommandExample('stat file.txt', '查看文件的完整状态信息'),
      CommandExample('stat -f /', '查看根目录所在文件系统的信息'),
      CommandExample('stat -c %s file.txt', '只输出文件的字节大小'),
      CommandExample('stat -c %a file.txt', '以八进制输出文件的权限位'),
    ],
  ),
  LinuxCommand(
    name: 'file',
    category: CategoryId.file,
    function: '识别文件类型',
    basicUsage:
        'file 通过读取文件开头的"魔数"（magic number）来识别它的真实类型，而不是看扩展名。这是 Unix 世界一个重要观念：文件类型由内容决定，扩展名只是给人看的约定，Linux 并不强制依赖它。file 能区分文本文件、各类可执行文件（ELF）、图片格式（PNG/JPEG/GIF）、压缩包、音频视频、脚本的 shebang 类型等，甚至能判断文本文件的编码和行尾格式。它的判断依据来自一个名为 magic 的数据库，包含成千上万种文件特征的指纹。file 在处理来源不明、没有扩展名或被改错扩展名的文件时特别有用，也是很多脚本自动分拣文件的第一步。',
    options: [
      CommandOption('-b, --brief', '只输出类型，不显示文件名'),
      CommandOption('-i, --mime', '输出 MIME 类型，如 text/plain'),
      CommandOption('-z, --uncompress', '对压缩文件尝试解压后再识别'),
      CommandOption('-L, --dereference', '跟随符号链接判断目标文件类型'),
    ],
    examples: [
      CommandExample('file unknown.bin', '识别未知文件的真实类型'),
      CommandExample('file *.txt', '批量识别多个文件类型'),
      CommandExample('file -i photo.jpg', '输出文件的 MIME 类型'),
      CommandExample('file -b app', '只输出 app 的类型描述'),
    ],
  ),
  LinuxCommand(
    name: 'tree',
    category: CategoryId.file,
    function: '以树状图显示目录结构',
    basicUsage:
        'tree 把目录和子目录以树状缩进的图形方式打印出来，让人一眼看清目录的层级结构，这是 ls -R 的扁平列表做不到的。输出中用竖线和横线绘制分支，目录与文件一目了然。常用选项里，-L 限定递归的深度，避免把整个家目录全铺开；-d 只显示目录，忽略文件；-a 包含隐藏文件；-f 在每个条目前打印完整路径；-h 显示文件大小；-C 输出彩色。tree 不是所有发行版的默认组件，Debian/Ubuntu 下需要先 apt install tree。它在做项目结构说明、给目录拍快照、向别人解释文件组织时非常好用。',
    options: [
      CommandOption('-L <层级>', '限制显示的最大目录深度'),
      CommandOption('-d', '只显示目录，不显示文件'),
      CommandOption('-a', '包含隐藏文件'),
      CommandOption('-f', '打印每个文件的完整路径'),
      CommandOption('-h', '显示文件大小'),
      CommandOption('-C', '彩色输出'),
    ],
    examples: [
      CommandExample('tree', '以树状图显示当前目录结构'),
      CommandExample('tree -L 2', '只显示两层深度的目录结构'),
      CommandExample('tree -d', '只显示目录树'),
      CommandExample('tree -a -L 1', '显示第一层并包含隐藏文件'),
    ],
  ),
  LinuxCommand(
    name: 'basename',
    category: CategoryId.file,
    function: '取路径的最后一部分（文件名）',
    basicUsage:
        'basename 接收一个路径，输出它的最后一段，也就是去掉目录前缀后的文件名。例如 basename /usr/bin/ls 输出 ls。它还可以接一个可选的后缀参数，把这个后缀从结果里剥掉，比如 basename report.txt .txt 输出 report，这在批量处理带扩展名的文件时非常方便。basename 是 shell 脚本里的常客，常常配合循环把一堆路径转换成纯文件名，或配合参数扩展 \${var##*/} 达到同样目的。它的镜像命令是 dirname，一个取尾部、一个取头部，两者经常成对出现。',
    options: [
      CommandOption('-a, --multiple', '支持同时处理多个路径参数'),
      CommandOption('-s, --suffix', '去除文件名末尾的后缀'),
      CommandOption('-z, --zero', '以空字符而非换行分隔输出'),
    ],
    examples: [
      CommandExample('basename /usr/bin/ls', '输出 ls'),
      CommandExample('basename report.txt .txt', '输出去掉后缀的 report'),
      CommandExample('basename -a /a/b /c/d', '同时处理多个路径'),
    ],
  ),
  LinuxCommand(
    name: 'dirname',
    category: CategoryId.file,
    function: '取路径的目录部分',
    basicUsage:
        'dirname 是 basename 的镜像，接收一个路径，输出它去掉文件名后的目录部分。例如 dirname /usr/bin/ls 输出 /usr/bin，dirname report.txt 输出一个点号 . 表示当前目录。它在脚本里常用于"定位脚本自身所在目录"这个经典需求：dirname "\$0" 可以得到脚本被调用时的路径前缀，再配合 cd 就能让脚本无论在哪儿被调用都切换到自己的目录下工作。dirname 不做路径的规范化，也不会检查目录是否存在，它只是纯粹地做字符串层面的截取。',
    options: [
      CommandOption('-z, --zero', '以空字符而非换行分隔输出'),
    ],
    examples: [
      CommandExample('dirname /usr/bin/ls', '输出 /usr/bin'),
      CommandExample('dirname report.txt', '输出 . 表示当前目录'),
      CommandExample('cd "\$(dirname "\$0")"', '脚本中切换到自身所在目录'),
    ],
  ),
  LinuxCommand(
    name: 'realpath',
    category: CategoryId.file,
    function: '解析并输出规范化的绝对路径',
    basicUsage:
        'realpath 把给定路径转换成规范化的绝对路径：去掉路径里的 . 和 ..、解析所有符号链接、补齐绝对路径前缀。例如在某个目录下 realpath ../foo 会输出 foo 的真实绝对位置，即使 foo 是软链接也会被解析到它最终指向的真实路径。与之相关的 readlink 则专门用于读取符号链接本身的内容。realpath 在写脚本、拼接路径、比对两个路径是否指向同一位置时非常可靠，因为符号链接和相对路径的干扰都被它消除了。选项 -m 表示即使路径不存在也照样规范化，--relative-to 则输出相对于某个基准目录的相对路径。',
    options: [
      CommandOption('-m, --canonicalize-missing', '即使路径不存在也规范化'),
      CommandOption('-e', '所有路径都必须存在，否则报错'),
      CommandOption('--relative-to=<目录>', '输出相对于指定目录的相对路径'),
      CommandOption('-s, --strip', '解析符号链接但不转成绝对路径'),
    ],
    examples: [
      CommandExample('realpath ./foo', '输出 foo 的规范绝对路径'),
      CommandExample('realpath link', '解析软链接，输出目标真实路径'),
      CommandExample('realpath -m /a/b/../c', '规范化一个尚不存在的路径'),
    ],
  ),
  LinuxCommand(
    name: 'readlink',
    category: CategoryId.file,
    function: '显示符号链接指向的目标',
    basicUsage:
        'readlink 用于读取一个符号链接文件里保存的目标路径，也就是"这个软链接指向谁"。不带选项时它原样输出链接内容，比如一个指向 ../lib/libfoo.so.2 的链接就输出 ../lib/libfoo.so.2；加 -f 则会把相对路径解析成最终的绝对真实路径，加 -e 还要求目标真实存在。排查"程序加载了哪个库"这类问题时，readlink -f 往往是关键一步：ls -l 能看到链接名和指向，但要得到最终落地的真实文件，就要靠 readlink -f 逐层解析。',
    options: [
      CommandOption('-f, --canonicalize', '解析为最终的真实绝对路径'),
      CommandOption('-e', '解析为真实路径，且目标必须存在'),
      CommandOption('-n', '输出末尾不添加换行'),
    ],
    examples: [
      CommandExample('readlink link', '显示链接记录的原始目标路径'),
      CommandExample('readlink -f link', '解析出链接最终指向的真实文件'),
      CommandExample('readlink -f /usr/bin/python', '查看 python 最终指向的解释器'),
    ],
  ),
  LinuxCommand(
    name: 'install',
    category: CategoryId.file,
    function: '复制文件并设置属性',
    basicUsage:
        'install 表面上和 cp 类似都是复制文件，但它专为软件安装场景设计，能力更强大：复制的同时可以一步到位地设置权限、属主、属组，还能创建目标目录，甚至结合 strip 把二进制里的调试符号去掉。典型用法是 install -m 0755 -o root -g root prog /usr/bin/，它把程序复制到系统目录并赋予正确权限，比"先 cp 再 chmod 再 chown"的三连操作更简洁也更安全（因为权限是原子设置的，不存在复制后短暂的权限窗口）。用 -d 选项则可以把 install 当成加强版 mkdir 来创建目录树。很多 Makefile 的 install 目标内部就是调用这个命令。',
    options: [
      CommandOption('-m, --mode', '设置目标文件权限，如 0755'),
      CommandOption('-o, --owner', '设置属主'),
      CommandOption('-g, --group', '设置属组'),
      CommandOption('-d, --directory', '创建目录'),
      CommandOption('-s, --strip', '复制时去除二进制调试符号'),
      CommandOption('-v, --verbose', '打印过程'),
    ],
    examples: [
      CommandExample('install -m 0755 prog /usr/bin/', '安装程序并设置权限'),
      CommandExample('install -d /usr/local/share/myapp', '创建目录树'),
      CommandExample('install -o root -g root conf /etc/myapp.conf', '复制配置并设置属主'),
    ],
  ),
  LinuxCommand(
    name: 'mktemp',
    category: CategoryId.file,
    function: '创建唯一的临时文件或临时目录',
    basicUsage:
        'mktemp 用于安全地创建临时文件或临时目录，并返回它的路径。它的价值在于"唯一性"和"安全性"：生成的名字会带上随机部分，几乎不可能与已有文件冲突，也避免了脚本里用固定名字（如 /tmp/tmp1）带来的竞态和安全隐患——两个进程同时跑、或有人预先放置了同名文件，都可能导致数据被覆盖或劫持。用法 mktemp 默认在 /tmp 下创建临时文件，mktemp -d 创建临时目录，通过模板可以指定命名格式，其中 X 会被替换成随机字符，例如 mktemp /tmp/myscript.XXXXXX。脚本里通常这样用：tmp=\$(mktemp)，最后再配合 trap "rm -f \$tmp" EXIT 确保退出时清理。',
    options: [
      CommandOption('-d, --directory', '创建临时目录'),
      CommandOption('-p, --tmpdir', '指定临时目录位置'),
      CommandOption('-t', '使用系统临时目录并允许省略模板前缀'),
      CommandOption('-u, --dry-run', '只生成名字，不实际创建'),
    ],
    examples: [
      CommandExample('mktemp', '在 /tmp 创建临时文件并输出路径'),
      CommandExample('mktemp -d', '创建临时目录'),
      CommandExample('mktemp /tmp/mydata.XXXXXX', '按模板生成带随机串的临时文件'),
      CommandExample('tmp=\$(mktemp)', '脚本中把临时文件路径存入变量'),
    ],
  ),
  LinuxCommand(
    name: 'truncate',
    category: CategoryId.file,
    function: '调整文件大小（扩大或截断）',
    basicUsage:
        'truncate 把文件的大小调整到指定值。文件比目标值大时，多余部分被截掉；比目标值小时，文件被扩展，新扩展的部分填满零字节（空洞文件）。它常用于快速制造测试用的大文件、预留磁盘空间，或清空一个文件（truncate -s 0 file 等效于清空但保留 inode 和权限）。-s 指定大小，支持 K/M/G/T 等后缀，比如 truncate -s 1G bigfile 瞬间生成一个 1G 的空洞文件——注意这种稀疏文件虽然逻辑大小是 1G，实际占用的磁盘块可能远小于 1G，这是它和 dd 造文件的一个重要区别。',
    options: [
      CommandOption('-s, --size', '指定目标大小，如 -s 1G'),
      CommandOption('-c, --no-create', '文件不存在时不创建'),
    ],
    examples: [
      CommandExample('truncate -s 0 file.log', '把日志文件清空为 0 字节'),
      CommandExample('truncate -s 1G bigfile', '快速生成 1G 的测试文件'),
      CommandExample('truncate -s 100M img.raw', '把文件调整到 100M'),
    ],
  ),
  LinuxCommand(
    name: 'rename',
    category: CategoryId.file,
    function: '按规则批量重命名文件',
    basicUsage:
        'rename 用 Perl 正则表达式批量重命名文件，语法为 rename 表达式 文件列表。它把每个文件名应用表达式替换后生成新名字，是批量改名的利器。例如 rename "s/.txt/.md/" *.txt 会把当前目录所有 txt 文件的扩展名换成 md，rename "s/ /_/g" * 会把所有文件名里的空格替换成下划线。需要留意的是，不同发行版提供的 rename 实现不同：Debian/Ubuntu 的 rename 用的是 Perl 版（支持正则），而 Fedora/RedHat 系的 rename 是 util-linux 的简化版（语法是 rename 旧串 新串 文件）。写脚本前最好先确认自己系统上是哪个版本。',
    options: [
      CommandOption('-n, --no-act', '只打印将要改成的名字，不真正执行'),
      CommandOption('-v, --verbose', '打印被重命名的文件'),
      CommandOption('-f, --force', '覆盖已存在的目标文件'),
    ],
    examples: [
      CommandExample('rename "s/.txt/.md/" *.txt', '把所有 txt 扩展名批量改为 md'),
      CommandExample('rename "s/ /_/g" *', '把文件名中的空格替换为下划线'),
      CommandExample('rename -n "s/^/prefix_/" *', '预览加前缀的效果，不执行'),
    ],
  ),
  LinuxCommand(
    name: 'dd',
    category: CategoryId.file,
    function: '底层方式复制或转换数据',
    basicUsage:
        'dd 是一个底层的块复制工具，逐块读取输入并写入输出，因此得名 data duplicator 或致敬早期 JCL 的 DD 语句。它不像 cp 那样关心"文件"的概念，而是直接对字节流和块进行操作，所以能做很多普通复制做不到的事：制作 U 盘启动盘（dd if=ubuntu.iso of=/dev/sdb）、生成固定大小的测试文件、备份整个磁盘或分区、把数据写入裸设备、做大小写转换（conv=ucase/lcase）等。参数用 if 指定输入、of 指定输出、bs 指定块大小、count 指定块数、conv 指定转换选项。dd 有个危险的外号叫 disk destroyer，因为把 if 和 of 写反（尤其 of 指向 /dev/sda 这类整盘设备）会造成灾难性覆盖，操作前务必反复核对。执行中给进程发 SIGUSR1 信号还能让它打印当前进度。',
    options: [
      CommandOption('if=', '输入文件（默认 stdin）'),
      CommandOption('of=', '输出文件（默认 stdout）'),
      CommandOption('bs=', '块大小，如 bs=4M'),
      CommandOption('count=', '复制的块数'),
      CommandOption('conv=', '转换选项，如 notrunc、sync、ucase'),
      CommandOption('status=progress', '显示复制进度'),
    ],
    examples: [
      CommandExample('dd if=ubuntu.iso of=/dev/sdb bs=4M status=progress', '制作 U 盘启动盘'),
      CommandExample('dd if=/dev/zero of=test bs=1M count=100', '生成 100M 的零填充文件'),
      CommandExample('dd if=/dev/sda of=disk.img bs=64K', '备份整块磁盘为镜像'),
      CommandExample('dd if=old of=new conv=ucase', '复制并把内容转为大写'),
    ],
  ),
  LinuxCommand(
    name: 'split',
    category: CategoryId.file,
    function: '把大文件切分成多个小文件',
    basicUsage:
        'split 把一个大文件按行数或大小切分成若干小文件，常用于处理超出工具承载能力的大文件、或把大文件拆开传输。默认按 1000 行切分，生成的文件名依次为 xaa、xab、xac……；用 -l 指定按行切分，-b 指定按字节大小切分（支持 K/M/G 后缀），-n 可以按指定份数平均切分。通过 -d 让后缀用数字而非字母，--additional-suffix 自定义后缀。-a 控制后缀长度。切分后可以用 cat 把碎片重新合并（cat x* > original）。它和 csplit 的区别在于 csplit 按内容匹配的分隔行来切，split 则按数量机械切分。',
    options: [
      CommandOption('-l <行数>', '按行数切分'),
      CommandOption('-b <大小>', '按字节大小切分，如 -b 100M'),
      CommandOption('-n <份数>', '平均切分成指定份数'),
      CommandOption('-d', '输出文件名后缀用数字'),
      CommandOption('-a <长度>', '输出文件名后缀的长度'),
    ],
    examples: [
      CommandExample('split -b 100M big.iso part_', '把大文件按 100M 切分'),
      CommandExample('split -l 1000 data.txt part_', '按每 1000 行切分'),
      CommandExample('split -d -b 1M file f_', '按 1M 切分，后缀用数字'),
      CommandExample('cat xaa xab xac > merged', '把切分后的碎片合并还原'),
    ],
  ),
];
