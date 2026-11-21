import '../models/command.dart';

/// 搜索与查找命令
const List<LinuxCommand> searchCommands = [
  LinuxCommand(
    name: 'grep',
    category: CategoryId.search,
    function: '按模式搜索文本内容',
    basicUsage:
        'grep 是搜索文本内容的核心工具，名字来自早期行编辑器 ed 的命令 g/re/p（global / regular expression / print，全局搜索正则并打印匹配行）。它在文件或输入流中查找符合正则表达式的行并输出。最基础用法 grep 关键词 文件，例如 grep error app.log 找出日志里所有含 error 的行。grep 的选项极其丰富：-i 忽略大小写，-v 反向匹配（输出不匹配的行），-n 显示行号，-r 递归搜索目录，-l 只列出含匹配的文件名，-c 统计匹配行数，-w 整词匹配，-E 启用扩展正则（等价于 egrep），-A/-B/-C 显示匹配行前后若干行的上下文。grep 的能力如此核心，以至于 Unix 哲学里"过滤"这个概念几乎和它画等号。和 find 的区别在于：find 按文件名和属性找文件，grep 按文件内容找文本，二者经常组合使用（find | xargs grep）。',
    options: [
      CommandOption('-i, --ignore-case', '忽略大小写'),
      CommandOption('-v, --invert-match', '输出不匹配的行'),
      CommandOption('-n, --line-number', '显示行号'),
      CommandOption('-r, --recursive', '递归搜索目录'),
      CommandOption('-l, --files-with-matches', '只列出含匹配的文件名'),
      CommandOption('-c, --count', '统计匹配行数'),
      CommandOption('-w, --word-regexp', '整词匹配'),
      CommandOption('-E', '使用扩展正则表达式'),
      CommandOption('-F, --fixed-strings', '把搜索串当固定字符串，不解析正则'),
      CommandOption('-o, --only-matching', '只输出匹配到的部分'),
      CommandOption('-m <次数>', '每个文件最多匹配 N 次后停止'),
      CommandOption('-q, --quiet', '静默模式，只返回状态码'),
      CommandOption('-A/-B/-C <行数>', '显示匹配行后/前/前后的上下文'),
    ],
    examples: [
      CommandExample('grep error app.log', '搜索日志中含 error 的行'),
      CommandExample('grep -in "fatal" app.log', '忽略大小写并显示行号'),
      CommandExample('grep -v "^#" conf.conf', '去掉注释行，显示有效配置'),
      CommandExample('grep -r "TODO" src/', '递归搜索目录中的 TODO'),
      CommandExample('grep -l pattern *.txt', '列出含匹配的 txt 文件名'),
      CommandExample('grep -c error app.log', '统计 error 出现的行数'),
      CommandExample('grep -o "IP=[0-9.]*" log', '只提取匹配到的 IP 部分'),
      CommandExample('grep -w root /etc/passwd', '整词匹配 root'),
      CommandExample('grep -A3 error app.log', '显示 error 行及其后 3 行'),
    ],
  ),
  LinuxCommand(
    name: 'egrep',
    category: CategoryId.search,
    function: 'grep 的扩展正则版本',
    basicUsage:
        'egrep 等价于 grep -E，即使用扩展正则表达式的 grep。在扩展正则里，+、?、|、() 这些元字符不需要反斜杠转义即可直接使用，写起来更直观，例如 egrep "error|fatal|panic" 一行就能同时匹配多个关键词，而基础正则要写成 grep "error\\|fatal\\|panic"。历史上 egrep、fgrep 是独立的程序，如今它们分别是 grep -E 和 grep -F 的别名（新版本甚至只是符号链接或 shell 别名），功能上完全一致。日常写正则时，大多数人都偏好扩展正则的简洁语法。',
    options: [
      CommandOption('(同 grep 所有选项)', '用法与 grep 一致，正则语法更宽松'),
    ],
    examples: [
      CommandExample('egrep "error|fatal" app.log', '同时匹配多个关键词'),
      CommandExample('egrep "^[0-9]+\$" nums.txt', '匹配纯数字行'),
      CommandExample('egrep -i "warn(ing)?" app.log', '匹配 warn 或 warning'),
      CommandExample('egrep -c "error" app.log', '统计匹配行数'),
      CommandExample('egrep -v "^(#|;)" conf', '过滤掉注释行'),
    ],
  ),
  LinuxCommand(
    name: 'fgrep',
    category: CategoryId.search,
    function: 'grep 的固定字符串版本（不解析正则）',
    basicUsage:
        'fgrep 等价于 grep -F，即"固定字符串"模式搜索：把搜索串当作普通文本而非正则表达式，其中的 . * [ ] 等特殊字符都按字面匹配。当你要搜索的内容本身就含大量正则元字符（比如路径、代码片段、带点号的 IP 地址）时，用 fgrep 可以避免转义的麻烦，也更快更安全。例如 fgrep "\$HOME" script.sh 会精确匹配字面量 \$HOME，而 grep 默认可能把 \$ 解释成正则的行尾锚点。它现在也是 grep -F 的别名。',
    options: [
      CommandOption('(同 grep 所有选项)', '用法与 grep 一致，搜索串按字面处理'),
    ],
    examples: [
      CommandExample('fgrep "a.b" file.txt', '精确匹配 a.b，点号不当通配符'),
      CommandExample('fgrep "\$HOME" script.sh', '匹配字面量 \$HOME'),
      CommandExample('fgrep -i "path/to/file" log', '忽略大小写匹配字面路径'),
    ],
  ),
  LinuxCommand(
    name: 'find',
    category: CategoryId.search,
    function: '按条件查找文件',
    basicUsage:
        'find 是文件查找的终极工具，按文件名、类型、大小、时间、权限、属主等几乎一切条件在目录树里递归查找文件。最基础用法 find 路径 -name 模式，例如 find / -name "*.log" 在整个根目录下找 log 文件。条件之间可以用逻辑运算符组合，-name 按名字（支持通配符）、-iname 忽略大小写、-type f/d/l 指定类型、-size +100M 按大小、-mtime -7 按修改天数、-user 按属主、-perm 按权限。find 的真正威力在于 -exec，它能把找到的每个文件交给其它命令处理，例如 find . -name "*.tmp" -exec rm {} \\; 批量删除，或 find . -mtime +30 -delete 删除 30 天前的文件。还有 -print0 配合 xargs -0 处理带空格的文件名。-maxdepth 限制递归深度，避免扫描过深。find 表达式语法较晦涩（-a 与、-o 或、! 非），但一旦掌握便所向披靡。',
    options: [
      CommandOption('-name <模式>', '按文件名匹配（支持通配符）'),
      CommandOption('-iname <模式>', '忽略大小写的文件名匹配'),
      CommandOption('-type <类型>', '按类型：f 文件、d 目录、l 链接'),
      CommandOption('-size <大小>', '按大小，如 +100M、-1k'),
      CommandOption('-mtime <天数>', '按修改时间，-7 表示 7 天内'),
      CommandOption('-user <用户>', '按属主'),
      CommandOption('-perm <权限>', '按权限'),
      CommandOption('-empty', '查找空文件或空目录'),
      CommandOption('-newer <文件>', '查找比指定文件更新的'),
      CommandOption('-inum <inode>', '按 inode 编号查找'),
      CommandOption('-not / !', '对条件取反'),
      CommandOption('-print0', '用空字符分隔输出（配合 xargs -0）'),
      CommandOption('-exec <命令> {} \\;', '对每个结果执行命令'),
      CommandOption('-delete', '删除匹配的文件'),
      CommandOption('-maxdepth <层数>', '限制递归深度'),
    ],
    examples: [
      CommandExample('find . -name "*.log"', '查找当前目录下的 log 文件'),
      CommandExample('find / -name "*.conf" 2>/dev/null', '全盘查找配置文件'),
      CommandExample('find . -type f -size +100M', '查找大于 100M 的文件'),
      CommandExample('find . -type f -empty', '查找空文件'),
      CommandExample('find . -type d -name "node_modules"', '查找所有 node_modules 目录'),
      CommandExample('find . -mtime -7', '查找 7 天内修改过的文件'),
      CommandExample('find . -newer a.txt', '查找比 a.txt 更新的文件'),
      CommandExample('find . -name "*.tmp" -exec rm {} \\;', '批量删除临时文件'),
      CommandExample('find . -name "*.txt" -exec grep -l foo {} \\;', '查找含 foo 的 txt'),
      CommandExample('find . -type f -name "*.jpg" -size +1M', '查找大于 1M 的图片'),
    ],
  ),
  LinuxCommand(
    name: 'locate',
    category: CategoryId.search,
    function: '通过索引快速查找文件',
    basicUsage:
        'locate 通过一个预建的文件名数据库快速查找文件，速度远超逐层遍历的 find，因为它是查索引而非实时扫描。数据库通常由 updatedb 命令（或 cron 定时任务）定期更新，因此新创建的文件在下次更新前搜不到，刚删除的文件可能仍出现在结果里，这是它"快但可能过时"的代价。用法 locate 关键字，关键字会做子串匹配，输出所有路径包含该关键字的文件。选项 -i 忽略大小写，-c 只统计数量，-l 限制结果条数，-r 使用正则。日常"记不清文件放哪了"时，locate 通常是第一选择。',
    options: [
      CommandOption('-i, --ignore-case', '忽略大小写'),
      CommandOption('-c, --count', '只输出匹配数量'),
      CommandOption('-l <数量>', '限制输出条数'),
      CommandOption('-r <正则>', '使用正则匹配'),
      CommandOption('-e, --existing', '只显示当前确实存在的文件'),
    ],
    examples: [
      CommandExample('locate nginx.conf', '快速查找 nginx 配置文件'),
      CommandExample('locate -i python', '忽略大小写查找 python 相关文件'),
      CommandExample('locate -c "*.mp3"', '统计 mp3 文件数量'),
      CommandExample('locate -l 10 nginx', '只显示前 10 条结果'),
      CommandExample('locate "*.conf"', '查找所有配置文件'),
      CommandExample('sudo updatedb', '手动更新 locate 数据库'),
    ],
  ),
  LinuxCommand(
    name: 'which',
    category: CategoryId.search,
    function: '查找命令的可执行文件位置',
    basicUsage:
        'which 在 PATH 环境变量列出的目录里查找某个命令对应的可执行文件，并打印找到的第一个完整路径。它是回答"我敲的这个命令到底执行的是哪个文件"的工具，例如 which python 会告诉你 python 实际指向 /usr/bin/python 还是某个虚拟环境里的版本。which -a 会列出 PATH 中所有同名文件而非只第一个，这在排查"命令被谁劫持了"时很有用。它不搜索当前目录、不搜索内建命令和别名（那些要用 type 来查）。',
    options: [
      CommandOption('-a, --all', '列出 PATH 中所有匹配，而非第一个'),
      CommandOption('-s, --silent', '不输出，只返回状态码'),
    ],
    examples: [
      CommandExample('which python', '查看 python 的实际路径'),
      CommandExample('which -a git', '查看 PATH 中所有 git'),
      CommandExample('which ls', '查看 ls 可执行文件的位置'),
      CommandExample('which node npm', '一次查多个命令'),
    ],
  ),
  LinuxCommand(
    name: 'whereis',
    category: CategoryId.search,
    function: '查找命令的二进制、源码和手册页位置',
    basicUsage:
        'whereis 在系统固定的标准位置（如 /bin、/usr/bin、man 目录、源码目录）查找命令相关的文件，一次返回多个类别：可执行文件、源代码、手册页（man page）。它不依赖 PATH，而是搜索预定义的系统路径，所以能找到 PATH 之外的东西。例如 whereis ls 会同时给出 ls 的二进制路径和 man 手册路径。它适合快速了解一个命令的"全套资料"在哪，缺点是只能搜标准位置，无法像 find 那样全盘搜索。',
    options: [
      CommandOption('-b', '只搜索二进制文件'),
      CommandOption('-m', '只搜索手册页'),
      CommandOption('-s', '只搜索源码'),
    ],
    examples: [
      CommandExample('whereis ls', '查找 ls 的二进制和手册页'),
      CommandExample('whereis -b gcc', '只查 gcc 的二进制位置'),
      CommandExample('whereis -m passwd', '只查 passwd 的手册页'),
    ],
  ),
  LinuxCommand(
    name: 'type',
    category: CategoryId.search,
    function: '判断命令类型（内建/别名/外部程序）',
    basicUsage:
        'type 是 shell 内建命令，用来判断一个名字到底是什么：shell 内建命令、别名、函数、还是外部可执行文件，并显示它实际会执行什么。这是排查"命令行为和我预期不符"的关键工具，比如 type ls 可能显示 ls is aliased to "ls --color=auto"，揭示了你敲 ls 时其实执行的是带颜色的别名。type -a 列出该名字的所有解释（可能有别名又有外部程序），type -t 只输出简短的类型标签（alias、keyword、builtin、file、function）。它是 shell 层面的自我诊断工具，比 which 更全面。',
    options: [
      CommandOption('-a', '列出该名字的所有解释'),
      CommandOption('-t', '只输出类型标签'),
      CommandOption('-p', '只显示外部命令的路径'),
    ],
    examples: [
      CommandExample('type ls', '查看 ls 是别名还是外部命令'),
      CommandExample('type -a cd', '查看 cd 的所有解释'),
      CommandExample('type -t echo', '输出 echo 的类型（builtin）'),
      CommandExample('type -p python', '只显示 python 的外部命令路径'),
      CommandExample('type -t if', '查看 if 的类型（keyword）'),
    ],
  ),
  LinuxCommand(
    name: 'apropos',
    category: CategoryId.search,
    function: '按关键词搜索手册页',
    basicUsage:
        'apropos 在系统所有 man 手册页的"名称和简述"里按关键词搜索，帮你在不知道确切命令名时找到相关命令。例如 apropos "copy files" 会列出 cp、cpio、scp 等与复制文件相关的命令。它搜索的是手册页的 whatis 数据库（由 mandb 维护），所以速度很快。apropos 本质等价于 man -k，两者可以互换。它是"我大概知道想干什么但不知道用哪个命令"时的救星，配合 man 阅读搜索结果，就构成了自学命令的完整闭环。',
    options: [
      CommandOption('-k, --keyword', '按关键词搜索（默认）'),
      CommandOption('-e, --exact', '精确匹配'),
      CommandOption('-r, --regex', '用正则匹配'),
    ],
    examples: [
      CommandExample('apropos "copy files"', '查找与复制文件相关的命令'),
      CommandExample('apropos compress', '查找压缩相关命令'),
      CommandExample('apropos -e "delete"', '精确匹配 delete'),
      CommandExample('apropos -r "^mk"', '正则查找 mk 开头的命令'),
    ],
  ),
  LinuxCommand(
    name: 'whatis',
    category: CategoryId.search,
    function: '一句话说明命令用途',
    basicUsage:
        'whatis 显示一个命令的简短描述——就是它 man 手册页 NAME 部分的那一句话。例如 whatis ls 输出 "list directory contents"。它从手册页的 whatis 数据库中读取，几乎是即时返回。当你只想快速了解某命令是干嘛的、不想读整页手册时，whatis 是最快的选择。多个命令名可以一次查询。',
    options: [
      CommandOption('-w', '支持通配符匹配'),
      CommandOption('-r', '用正则匹配'),
    ],
    examples: [
      CommandExample('whatis ls', '查看 ls 的一句话说明'),
      CommandExample('whatis grep sed awk', '一次查询多个命令'),
      CommandExample('whatis -r "^mk"', '正则查询 mk 开头的命令'),
    ],
  ),
  LinuxCommand(
    name: 'man',
    category: CategoryId.search,
    function: '查看命令的手册页',
    basicUsage:
        'man 是 manual（手册）的缩写，用来查看命令的完整参考手册，是 Unix 自 1971 年以来延续至今的文档体系。man ls 会打开 ls 的手册页，里面按固定结构组织：NAME（名称与一句话描述）、SYNOPSIS（语法概要）、DESCRIPTION（详细说明）、OPTIONS（选项）、EXAMPLES（示例）、SEE ALSO（参见）等。手册按主题分成多个章节（section），1 用户命令、2 系统调用、3 库函数、5 配置文件格式、8 系统管理命令等，同名条目可能出现在多个章节，用 man 5 passwd 可以指定查看配置文件而非命令。阅读时用和 less 相同的快捷键翻页，按 q 退出。man -k 等价于 apropos 搜索。它是 Linux 最权威的内置文档，遇到任何命令先 man 一把是资深用户的本能。',
    options: [
      CommandOption('-k', '等价 apropos，按关键词搜索'),
      CommandOption('-f', '等价 whatis，显示一句话说明'),
      CommandOption('-a', '显示所有章节的同名条目'),
      CommandOption('-P <分页器>', '指定分页程序，如 less'),
    ],
    examples: [
      CommandExample('man ls', '查看 ls 的手册页'),
      CommandExample('man 5 passwd', '查看 passwd 的配置文件手册'),
      CommandExample('man 1 printf', '查看 printf 命令（第 1 章）手册'),
      CommandExample('man -k copy', '搜索与 copy 相关的手册'),
      CommandExample('man -f ls', '显示 ls 的一句话说明'),
      CommandExample('man man', '查看 man 自己的手册'),
    ],
  ),
  LinuxCommand(
    name: 'info',
    category: CategoryId.search,
    function: '查看 GNU Info 格式文档',
    basicUsage:
        'info 是 GNU 项目的文档查看器，阅读以 Texinfo 格式编写的、比 man 更详细的超文本文档。很多 GNU 工具（如 coreutils、bash、grep）的 Info 文档比 man 手册更完整，甚至带章节导航、交叉引用和完整教程。进入后可以用方向键移动，回车跟随链接，n 下一节点、p 上一节点、u 上一级、l 返回，q 退出。对于习惯 man 的人来说 info 的按键略有不同，所以也有人更喜欢用 man 或直接上网查。不过对于 GNU 系工具，info 常藏着 man 里没有的细节。',
    options: [
      CommandOption('-f <文件>', '查看指定 Info 文件'),
      CommandOption('--node=<节点>', '直接跳到指定节点'),
    ],
    examples: [
      CommandExample('info ls', '查看 ls 的 Info 文档'),
      CommandExample('info bash', '查看 bash 的完整 Info 手册'),
    ],
  ),
  LinuxCommand(
    name: 'help',
    category: CategoryId.search,
    function: '查看 shell 内建命令的帮助',
    basicUsage:
        'help 是 bash 的内建命令，用来查看其它内建命令（如 cd、echo、export、alias）的帮助信息。内建命令没有独立的 man 手册页（它们的说明在 bash 的 man 或 info 里），所以 help 就是最快入口，例如 help cd 直接显示 cd 的用法和选项。不带参数执行 help 会列出所有内建命令的清单。对于外部命令则应使用 man 或命令 --help，help 命令对它们无效。',
    options: [
      CommandOption('-d', '只显示简短描述'),
      CommandOption('-m', '以 man 风格显示'),
      CommandOption('-s', '只显示语法概要'),
    ],
    examples: [
      CommandExample('help cd', '查看 cd 内建命令的帮助'),
      CommandExample('help', '列出所有内建命令'),
      CommandExample('help -d export', '查看 export 的一句话描述'),
    ],
  ),
];
