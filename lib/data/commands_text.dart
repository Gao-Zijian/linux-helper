import '../models/command.dart';

/// 文本处理命令
const List<LinuxCommand> textCommands = [
  LinuxCommand(
    name: 'cat',
    category: CategoryId.text,
    function: '连接文件并输出内容',
    basicUsage:
        'cat 是 concatenate（连接）的缩写，本职工作是"把多个文件按顺序拼接起来输出到标准输出"。虽然现在大家最常用它来快速查看小文件内容（cat file.txt），但它的设计初衷是连接：cat a.txt b.txt c.txt 会把三个文件的内容依次打印出来，配合重定向 cat a.txt b.txt > combined.txt 就能完成文件合并。cat 支持 -n 给每行加行号、-b 只给非空行加行号、-A 显示所有不可见字符（行尾的 \$、制表符的 ^I 等）。有个久经流传的技巧是 cat > file << EOF ... EOF，用来快速把一段文本写入文件。值得注意的是 cat 读取大文件时会把内容一股脑刷屏，这时更适合用 less。另外 "cat file | grep pattern" 这种写法被称为 useless use of cat（无意义的 cat 用法），因为 grep pattern file 更高效，还少一次进程切换。',
    options: [
      CommandOption('-n, --number', '给所有行加行号'),
      CommandOption('-b, --number-nonblank', '只给非空行加行号'),
      CommandOption('-A, --show-all', '显示所有不可见字符'),
      CommandOption('-s, --squeeze-blank', '连续空行压缩为一行'),
      CommandOption('-E', '在行尾显示 \$ 符号'),
      CommandOption('-T', '把制表符显示为 ^I'),
    ],
    examples: [
      CommandExample('cat file.txt', '查看文件内容'),
      CommandExample('cat a.txt b.txt > c.txt', '合并两个文件到 c.txt'),
      CommandExample('cat -n file.txt', '带行号查看文件'),
      CommandExample('cat -A file.txt', '显示隐藏字符，排查格式问题'),
      CommandExample('cat > note.txt << EOF', '用 heredoc 快速写入多行文本'),
    ],
  ),
  LinuxCommand(
    name: 'tac',
    category: CategoryId.text,
    function: '倒序输出文件内容',
    basicUsage:
        'tac 是 cat 反过来写，功能也正好相反：从最后一行开始往前打印文件内容。它常被用来倒序查看日志，把最新的记录放到最上面，避免在长长的日志末尾翻页。tac 的实现方式是把文件的行从尾到头逆序输出，注意它反转的是"行"的顺序，每一行内部的字符顺序不变。它和 reverse 的概念要区分开：rev 命令才是把每行字符倒过来写。tac 没有太多选项，用法简单直接，可以和 head 组合取"最后 N 行"之外更灵活的需求。',
    options: [
      CommandOption('-b, --before', '在每行前附加分隔符（少见）'),
      CommandOption('-r, --regex', '用正则作为分隔符'),
      CommandOption('-s, --separator', '指定行分隔符'),
    ],
    examples: [
      CommandExample('tac access.log', '倒序查看日志，最新记录在前'),
      CommandExample('tac file.txt | head -n 20', '看最后 20 行（倒序）'),
    ],
  ),
  LinuxCommand(
    name: 'head',
    category: CategoryId.text,
    function: '显示文件开头部分',
    basicUsage:
        'head 默认输出文件的前 10 行，用于快速预览文件开头，判断文件是什么、格式对不对。用 -n 可以指定行数，-n 5 显示前 5 行，-n -5 则显示"除了最后 5 行之外的所有行"。-c 按字节数截取。-q 静默模式不打印文件名，-v 始终打印文件名（多个文件时默认就会打印文件名作为分隔头）。head 经常和 tail 配合，比如 head -n 1 取表头。它的名字和 tail（尾巴）相对，一个是头一个是尾。',
    options: [
      CommandOption('-n <行数>', '显示前 N 行，如 -n 20'),
      CommandOption('-c <字节数>', '显示前 N 个字节'),
      CommandOption('-q, --quiet', '多个文件时不打印文件名'),
      CommandOption('-v, --verbose', '始终打印文件名'),
    ],
    examples: [
      CommandExample('head file.txt', '显示文件前 10 行'),
      CommandExample('head -n 20 file.txt', '显示前 20 行'),
      CommandExample('head -c 100 file.txt', '显示前 100 个字节'),
      CommandExample('head -n -5 file.txt', '显示除最后 5 行外的所有行'),
    ],
  ),
  LinuxCommand(
    name: 'tail',
    category: CategoryId.text,
    function: '显示文件末尾部分',
    basicUsage:
        'tail 默认输出文件的最后 10 行，是查看日志的首选工具。-n 指定行数，-n 20 显示最后 20 行，-n +20 则从第 20 行开始显示到结尾。-c 按字节截取。tail 最有名的功能是 -f（follow），它会持续跟踪文件末尾，文件新增内容时实时滚动显示，运维看日志几乎离不开 tail -f app.log；-F 是加强版，即使日志文件被轮转（重命名或删除重建）也能继续跟踪。-f 配合 grep 可以实时过滤关键字，如 tail -f log | grep ERROR。按 Ctrl+C 退出跟踪。',
    options: [
      CommandOption('-n <行数>', '显示最后 N 行，如 -n 20'),
      CommandOption('-c <字节数>', '显示最后 N 个字节'),
      CommandOption('-f, --follow', '持续跟踪文件新增内容'),
      CommandOption('-F', '跟踪文件，并处理日志轮转'),
      CommandOption('--pid=<PID>', '跟踪到指定进程结束时退出'),
      CommandOption('-q, --quiet', '不打印文件名'),
    ],
    examples: [
      CommandExample('tail file.txt', '显示文件最后 10 行'),
      CommandExample('tail -n 50 app.log', '显示日志最后 50 行'),
      CommandExample('tail -f app.log', '实时跟踪日志输出'),
      CommandExample('tail -f app.log | grep ERROR', '实时过滤错误日志'),
      CommandExample('tail -n +100 file.txt', '从第 100 行显示到结尾'),
    ],
  ),
  LinuxCommand(
    name: 'less',
    category: CategoryId.text,
    function: '分页浏览文件内容',
    basicUsage:
        'less 是一个分页查看器，用来浏览大文件，号称"少即是多"（less is more，名字正是对更早的 more 命令的调侃和超越）。相比一次性刷屏的 cat 和老式的 more，less 支持双向滚动、搜索和大量快捷键：空格或 f 向下翻页，b 向上翻页，方向键逐行移动，g 跳到开头、G 跳到结尾，/ 向下搜索、? 向上搜索、n 跳到下一个匹配，q 退出。它采取按需加载的方式，即便打开几个 GB 的日志也毫不吃力。less 还能直接查看压缩文件（会调用 zless 之类的能力）、把管道输出分页（ps aux | less），甚至用 -N 显示行号。对于任何可能很长的输出，less 都是比 cat 更优雅的选择。',
    options: [
      CommandOption('-N', '显示行号'),
      CommandOption('-S', '不折行，横向滚动查看长行'),
      CommandOption('-i', '搜索时忽略大小写'),
      CommandOption('-F', '内容不足一屏时自动退出'),
      CommandOption('-R', '保留 ANSI 颜色转义码'),
      CommandOption('+G', '打开时直接跳到文件末尾'),
    ],
    examples: [
      CommandExample('less large.log', '分页浏览大文件'),
      CommandExample('less -N file.txt', '带行号浏览'),
      CommandExample('ps aux | less', '分页查看进程列表'),
      CommandExample('less -S wide.csv', '不折行查看宽表格'),
    ],
  ),
  LinuxCommand(
    name: 'more',
    category: CategoryId.text,
    function: '分页显示文件（less 的前身）',
    basicUsage:
        'more 是早期的分页查看器，功能比 less 简单：只能向前翻页，不能随意回退。空格向下翻一屏，回车向下翻一行，q 退出，/ 搜索，按 b 只能有限地回退一屏。如今 less 几乎全面取代了 more，但因为 more 在几乎所有 Unix 系统上都存在，且符合 POSIX 标准，写跨平台脚本时仍可能用到它。在管道里 more 的典型场景是 ls -l | more 之类，让长输出分页显示。习惯上大家都推荐用 less 替代 more，这也正是 less 名字的由来。',
    options: [
      CommandOption('-<数字>', '指定每屏显示的行数'),
      CommandOption('-d', '显示操作提示'),
      CommandOption('-c', '清屏后再显示内容'),
      CommandOption('-f', '统计实际行数而非折行数'),
    ],
    examples: [
      CommandExample('more file.txt', '分页查看文件'),
      CommandExample('ls -l | more', '分页查看长列表输出'),
      CommandExample('more -10 file.txt', '每屏只显示 10 行'),
    ],
  ),
  LinuxCommand(
    name: 'nl',
    category: CategoryId.text,
    function: '给文件内容加行号输出',
    basicUsage:
        'nl 是 number lines 的缩写，给文本加上行号后输出，本质上比 cat -n 更灵活和强大。它默认只给非空行编号，空白行不计数，这个行为和 cat -n 不同。nl 支持多种编号风格：-b a 给所有行都编号，-b t 只给非空行编号（默认），-b n 不编号；-n ln 左对齐、-n rn 右对齐、-n rz 右对齐并补零；-w 控制行号宽度，-s 指定行号和内容之间的分隔符。它主要用于阅读代码、检查数据文件行数、或在文档里定位某一行的位置。',
    options: [
      CommandOption('-b a', '给所有行都编号'),
      CommandOption('-b t', '只给非空行编号（默认）'),
      CommandOption('-n rz', '右对齐且补零的编号'),
      CommandOption('-w <宽度>', '设置行号字段宽度'),
      CommandOption('-s <分隔符>', '设置行号与内容的分隔符'),
    ],
    examples: [
      CommandExample('nl file.txt', '给非空行加行号'),
      CommandExample('nl -ba file.txt', '给所有行（含空行）加行号'),
      CommandExample('nl -w 4 -n rz file.txt', '补零的 4 位宽度行号'),
    ],
  ),
  LinuxCommand(
    name: 'wc',
    category: CategoryId.text,
    function: '统计行数、单词数、字节数',
    basicUsage:
        'wc 是 word count 的缩写，统计文件的行数、单词数和字节数（字符数），默认一次输出三者的组合，后面跟文件名。三个选项分别对应：-l 行数、-w 单词数、-c 字节数、-m 字符数、-L 最长行的长度。日常最高频的用法是 wc -l，比如统计文件有多少行、日志产生多少条记录、进程列表有多少行（ps aux | wc -l）。没有参数时 wc 从标准输入读取。统计多个文件时，最后还会给出一行合计（total）。它是脚本里做数据量判断的常用工具。',
    options: [
      CommandOption('-l, --lines', '统计行数'),
      CommandOption('-w, --words', '统计单词数'),
      CommandOption('-c, --bytes', '统计字节数'),
      CommandOption('-m, --chars', '统计字符数'),
      CommandOption('-L, --max-line-length', '显示最长行的长度'),
    ],
    examples: [
      CommandExample('wc -l file.txt', '统计文件行数'),
      CommandExample('wc -w file.txt', '统计单词数'),
      CommandExample('wc -c file.txt', '统计字节数'),
      CommandExample('ls | wc -l', '统计当前目录下条目数量'),
      CommandExample('wc file1 file2', '统计多个文件并给出合计'),
    ],
  ),
  LinuxCommand(
    name: 'sort',
    category: CategoryId.text,
    function: '对文本行进行排序',
    basicUsage:
        'sort 对文本内容按行排序，默认按整行的字典序（基于当前 locale）升序排列。-r 逆序，-n 按数值大小排序（否则 10 会排在 2 前面，因为按字符比 "1" < "2"），-k 指定按第几列排序，-t 指定列分隔符，-u 排序时去重，-h 按人类可读的大小（如 2K、1G）排序，-f 忽略大小写，-M 按月份名排序。sort 的经典搭档是 uniq，两者常常组成 sort | uniq -c 的管道来做词频统计。处理 CSV 时 -t , -k 2 按第二列排序是必备技能。-o 可以直接把结果写回文件，避免 sort file > file 这种截断文件导致的空文件陷阱。',
    options: [
      CommandOption('-r, --reverse', '逆序排列'),
      CommandOption('-n, --numeric-sort', '按数值排序'),
      CommandOption('-k <列>', '按指定列排序，如 -k 2'),
      CommandOption('-t <分隔符>', '指定列分隔符'),
      CommandOption('-u, --unique', '排序并去重'),
      CommandOption('-h, --human-numeric-sort', '按 K/M/G 大小排序'),
      CommandOption('-f, --ignore-case', '忽略大小写'),
      CommandOption('-o <文件>', '结果输出到指定文件'),
    ],
    examples: [
      CommandExample('sort file.txt', '按字典序升序排序'),
      CommandExample('sort -n nums.txt', '按数值排序'),
      CommandExample('sort -k 2 -t , data.csv', '按 CSV 第 2 列排序'),
      CommandExample('sort -nr sizes.txt', '按数值逆序'),
      CommandExample('sort | uniq -c', '统计每个唯一行的出现次数'),
    ],
  ),
  LinuxCommand(
    name: 'uniq',
    category: CategoryId.text,
    function: '去除或统计相邻重复行',
    basicUsage:
        'uniq 处理文件里的重复行，但它只对"相邻"的重复行生效，所以标准用法是先 sort 再 uniq。默认 uniq 输出时会去掉相邻的重复行，保留唯一；-c 在每行前加上它连续出现的次数，是做词频统计的核心；-d 只输出重复过的行；-u 只输出没有重复的行；-i 忽略大小写。一个经典组合是 sort words.txt | uniq -c | sort -nr，先统计再按次数降序，就能得到高频词排行榜。理解"相邻"这个前提非常重要，否则很多人会困惑为什么 uniq 单独用没效果。',
    options: [
      CommandOption('-c, --count', '每行前加上出现次数'),
      CommandOption('-d, --repeated', '只输出重复的行'),
      CommandOption('-u, --unique', '只输出不重复的行'),
      CommandOption('-i, --ignore-case', '忽略大小写'),
      CommandOption('-w, --check-chars', '只比较前 N 个字符'),
    ],
    examples: [
      CommandExample('uniq file.txt', '去除相邻重复行'),
      CommandExample('sort file.txt | uniq', '排序后去重'),
      CommandExample('sort file.txt | uniq -c', '统计每行出现次数'),
      CommandExample('sort f.txt | uniq -c | sort -nr', '按出现次数降序排行'),
      CommandExample('uniq -u file.txt', '只显示不重复的行'),
    ],
  ),
  LinuxCommand(
    name: 'cut',
    category: CategoryId.text,
    function: '按列提取文本字段',
    basicUsage:
        'cut 从每行文本中抽取指定的字段或字符，是处理列式数据（日志、CSV、ps 输出）的利器。有两种切割方式：-d 指定分隔符、-f 指定字段号，例如 cut -d: -f1 /etc/passwd 按冒号切分并取第一个字段（用户名）；或者 -c 直接按字符位置抽取，cut -c1-5 取每行前 5 个字符。字段号可以用逗号列多个（-f1,3），用连字符表示范围（-f2-5），用 -f2- 表示从第 2 列到结尾。-f 与 -d 通常搭配使用，不指定 -d 时默认按制表符分隔。它是提取数据列的轻量首选，比 awk 简单得多，处理单一分隔符的规整数据尤其顺手。',
    options: [
      CommandOption('-d <分隔符>', '指定字段分隔符'),
      CommandOption('-f <字段>', '抽取指定字段，如 -f1,3'),
      CommandOption('-c <字符范围>', '按字符位置抽取，如 -c1-5'),
      CommandOption('--complement', '取补集，即去掉指定字段'),
      CommandOption('-s', '不输出不含分隔符的行'),
    ],
    examples: [
      CommandExample('cut -d: -f1 /etc/passwd', '提取所有用户名'),
      CommandExample('cut -d, -f2 data.csv', '提取 CSV 第 2 列'),
      CommandExample('cut -c1-5 file.txt', '提取每行前 5 个字符'),
      CommandExample('cut -d" " -f1 access.log', '按空格切分取第 1 列'),
    ],
  ),
  LinuxCommand(
    name: 'tr',
    category: CategoryId.text,
    function: '字符替换、删除或压缩',
    basicUsage:
        'tr 是 translate 的缩写，在字符级别做转换，只从标准输入读取、写到标准输出，不能直接操作文件（需要重定向）。它有三类主要用途：一是字符替换，tr a-z A-Z 把输入里的所有小写字母换成大写；二是删除字符，tr -d "0-9" 删掉所有数字；三是压缩重复字符，tr -s " " 把连续的空格压成一个。tr 的字符集可以用范围 a-z、字符类 [:lower:]、[:upper:]、[:digit:]、[:space:] 等。它处理流式转换特别高效，常用于大小写转换、去除 Windows 换行符 \\r（tr -d "\\r"）、把 CSV 的分隔符换成别的字符等。和 sed 相比，tr 只做单字符到单字符的映射，简单但极快。',
    options: [
      CommandOption('-d, --delete', '删除指定字符'),
      CommandOption('-s, --squeeze-repeats', '把连续重复的字符压缩为一个'),
      CommandOption('-c, --complement', '对字符集取补集'),
    ],
    examples: [
      CommandExample('echo hello | tr a-z A-Z', '小写转大写'),
      CommandExample('tr -d "\\r" < win.txt', '去除 Windows 的换行符'),
      CommandExample('tr -s " " < file.txt', '压缩连续空格'),
      CommandExample('tr -d "0-9" < file.txt', '删除所有数字'),
      CommandExample('cat file.txt | tr "," "\\t"', '把逗号替换为制表符'),
    ],
  ),
  LinuxCommand(
    name: 'paste',
    category: CategoryId.text,
    function: '按列合并多个文件',
    basicUsage:
        'paste 把多个文件按行并排拼接，对应关系是"第 N 行的内容拼在一起"，默认用制表符分隔。例如 paste a.txt b.txt 会把两个文件第 1 行拼成一行、第 2 行拼成一行，依此类推，形成一张多列表格。-d 可以指定自定义分隔符，-d, 用逗号、-d"|" 用竖线。它最常用于把两列数据合成一张表，或把单列数据转换成多列。注意 paste 是"横向"拼接，而 cat 是"纵向"拼接（首尾相接），二者方向相反。',
    options: [
      CommandOption('-d <分隔符>', '指定列分隔符，如 -d, 或 -d"|"'),
      CommandOption('-s, --serial', '把每个文件的内容串成一行'),
    ],
    examples: [
      CommandExample('paste a.txt b.txt', '把两个文件按行并排合并'),
      CommandExample('paste -d, a.txt b.txt', '用逗号分隔合并'),
      CommandExample('paste -d"|" f1 f2 f3', '用竖线分隔三列'),
    ],
  ),
  LinuxCommand(
    name: 'join',
    category: CategoryId.text,
    function: '按公共字段关联合并两个文件',
    basicUsage:
        'join 是文本版的数据库连接操作，把两个已经按公共字段排序的文件按该字段对齐合并，类似 SQL 的 JOIN。默认以每行第一个字段作为连接键，例如 join file1 file2 会把键相同的行合并成一行。用 -1 和 -2 分别指定两个文件里作为键的列号，-t 指定分隔符，-a 输出不匹配的行，-o 精确指定输出哪些列。join 要求两个文件都已经按连接键排好序，否则结果会出错，这是它和 paste 的本质区别——paste 按行号机械拼接，join 按内容智能关联。',
    options: [
      CommandOption('-1 <列>', '文件 1 的键所在列'),
      CommandOption('-2 <列>', '文件 2 的键所在列'),
      CommandOption('-t <分隔符>', '指定分隔符'),
      CommandOption('-a <文件号>', '输出指定文件中无法匹配的行'),
      CommandOption('-o <格式>', '自定义输出列'),
    ],
    examples: [
      CommandExample('join file1 file2', '按第一列关联合并'),
      CommandExample('join -1 1 -2 2 a.txt b.txt', '用 a 的第 1 列、b 的第 2 列关联'),
      CommandExample('join -t , -1 1 -2 1 a.csv b.csv', '逗号分隔的 CSV 关联'),
    ],
  ),
  LinuxCommand(
    name: 'comm',
    category: CategoryId.text,
    function: '比较两个已排序文件的异同',
    basicUsage:
        'comm 逐行比较两个已排序的文件，输出三列：第 1 列是只在文件 1 中出现的行，第 2 列是只在文件 2 中出现的行，第 3 列是两个文件都有的行。通过 -1、-2、-3 选项可以抑制对应的列，比如 comm -12 只显示共有行（交集），comm -23 只显示文件 1 独有的行。comm 要求输入文件必须先排序，否则结果没有意义。它是做集合运算（差集、交集）的经典工具。',
    options: [
      CommandOption('-1', '不输出第 1 列（仅文件 1 独有）'),
      CommandOption('-2', '不输出第 2 列（仅文件 2 独有）'),
      CommandOption('-3', '不输出第 3 列（共有行）'),
      CommandOption('--total', '附加输出每列的行数统计'),
    ],
    examples: [
      CommandExample('comm a.txt b.txt', '三列显示两个文件的异同'),
      CommandExample('comm -12 a.txt b.txt', '只显示两文件共有行（交集）'),
      CommandExample('comm -23 a.txt b.txt', '只显示 a 独有的行（差集）'),
    ],
  ),
  LinuxCommand(
    name: 'diff',
    category: CategoryId.text,
    function: '逐行比较文件差异',
    basicUsage:
        'diff 逐行比较两个文件（或两个目录），输出它们之间的差异，是版本控制、代码评审和打补丁的基石。默认输出采用标准 diff 格式：以 < 开头的行属于第一个文件，> 开头的行属于第二个文件，配合行号范围说明差异的位置。-u 输出 unified diff 格式，这是 git 和 patch 最常用、人类也最好读的格式，用 - 和 + 分别表示删除和新增的行；-c 是 context 格式。-r 递归比较目录，-i 忽略大小写，-w 忽略所有空白差异，-q 只报告文件是否不同而不显示细节。diff 的输出配合 patch 命令可以生成补丁并应用到其它文件。',
    options: [
      CommandOption('-u, --unified', '输出 unified diff 格式'),
      CommandOption('-c', '输出 context diff 格式'),
      CommandOption('-r, --recursive', '递归比较目录'),
      CommandOption('-i, --ignore-case', '忽略大小写'),
      CommandOption('-w, --ignore-all-space', '忽略所有空白差异'),
      CommandOption('-q, --brief', '只报告是否不同'),
      CommandOption('-N', '把缺失的文件视为空文件'),
    ],
    examples: [
      CommandExample('diff a.txt b.txt', '比较两个文件的差异'),
      CommandExample('diff -u old.c new.c', '以 unified 格式查看差异'),
      CommandExample('diff -r dir1 dir2', '递归比较两个目录'),
      CommandExample('diff -u old new > change.patch', '生成补丁文件'),
    ],
  ),
  LinuxCommand(
    name: 'cmp',
    category: CategoryId.text,
    function: '逐字节比较两个文件',
    basicUsage:
        'cmp 在字节级别比较两个文件，发现第一个不同的字节就报告它的位置（字节偏移和行号），然后停止。它适合判断两个二进制文件是否完全一致，比 diff 更底层、更快速。两个文件完全相同时 cmp 不输出任何内容，返回状态码 0；不同则返回 1，这在脚本里判断文件是否一致非常方便。-l 列出所有不同的字节，-s 静默模式只返回状态码，-n 限制比较的字节数。',
    options: [
      CommandOption('-l', '列出所有不同的字节及其偏移'),
      CommandOption('-s, --silent', '不输出，仅用退出码表示结果'),
      CommandOption('-n <字节数>', '只比较前 N 个字节'),
    ],
    examples: [
      CommandExample('cmp a.bin b.bin', '比较两个二进制文件'),
      CommandExample('cmp -l a.bin b.bin', '列出所有不同字节的位置'),
      CommandExample('cmp -s a b && echo same', '脚本中判断两文件是否相同'),
    ],
  ),
  LinuxCommand(
    name: 'patch',
    category: CategoryId.text,
    function: '把补丁应用到文件',
    basicUsage:
        'patch 读取 diff 生成的补丁文件，并把修改应用到目标文件上，是"分发修改"的经典工具。用法 patch < change.patch 会把补丁应用到补丁里记录的文件；patch file.txt < fix.patch 则显式指定目标文件。选项 -p 控制剥离补丁里路径前缀的层数（git 的 patch 常用 -p1），-R 反向应用即撤销补丁，--dry-run 只模拟不真正修改。在 git 出现之前，开源社区就是靠 diff 和 patch 通过邮件交换代码改动的。如今它仍广泛用于内核补丁、系统维护和批量打补丁。',
    options: [
      CommandOption('-p <层数>', '剥离补丁路径前缀的层数，如 -p1'),
      CommandOption('-R, --reverse', '反向应用，撤销补丁'),
      CommandOption('--dry-run', '模拟应用，不真正修改'),
      CommandOption('-b', '应用前自动备份原文件'),
    ],
    examples: [
      CommandExample('patch < fix.patch', '应用补丁'),
      CommandExample('patch -p1 < fix.patch', '剥离一层路径前缀后应用'),
      CommandExample('patch -R < fix.patch', '撤销已应用的补丁'),
      CommandExample('patch --dry-run < fix.patch', '测试补丁能否干净应用'),
    ],
  ),
  LinuxCommand(
    name: 'sed',
    category: CategoryId.text,
    function: '流式文本编辑器',
    basicUsage:
        'sed 是 stream editor（流编辑器）的缩写，按行读取输入、执行编辑命令后输出，本身不修改文件（除非加 -i）。它是处理文本的瑞士军刀，核心动作是一个字母代表的操作：s 替换、d 删除、p 打印、a 追加、i 插入、y 字符转换。最常用的替换命令 s/旧/新/ 用斜杠分隔，后面加 g 表示替换该行所有匹配而非仅第一个，s/旧/新/g 堪称 sed 使用频率之王。地址可以限定操作范围：sed -n 5,10p 打印第 5 到 10 行，sed /pattern/d 删除匹配的行。sed 支持正则表达式，配合 -E 使用扩展正则更直观。-i 直接修改文件（常配 .bak 后缀做备份，-i.bak）。sed 与 awk 并称文本处理双雄，sed 适合按行做替换、删除等编辑，awk 更适合按字段做计算。',
    options: [
      CommandOption('-n, --quiet', '取消默认输出，只打印 p 指定的行'),
      CommandOption('-e <脚本>', '追加执行脚本'),
      CommandOption('-i[后缀]', '直接修改文件，可带后缀备份'),
      CommandOption('-E, -r', '使用扩展正则表达式'),
      CommandOption('s/旧/新/g', '替换操作，g 表示全局'),
      CommandOption('d', '删除匹配行'),
      CommandOption('p', '打印匹配行'),
    ],
    examples: [
      CommandExample('sed "s/foo/bar/g" file.txt', '全局替换 foo 为 bar'),
      CommandExample('sed -n 5,10p file.txt', '打印第 5 到 10 行'),
      CommandExample('sed "/^\$/d" file.txt', '删除所有空行'),
      CommandExample('sed -i "s/old/new/" file.txt', '直接修改文件'),
      CommandExample('sed -n "/error/p" app.log', '只打印含 error 的行'),
    ],
  ),
  LinuxCommand(
    name: 'awk',
    category: CategoryId.text,
    function: '按字段处理文本的编程语言',
    basicUsage:
        'awk 是一个完整的文本处理编程语言，得名于三位作者 Aho、Weinberger、Kernighan 的姓氏首字母。它把每一行按分隔符切分成字段，字段用 \$1、\$2、\$3 引用，\$0 是整行，并围绕"匹配条件 + 动作"的模式工作：awk \'条件 {动作}\'。最经典的用法是按列提取和统计，比如 awk \'{print \$1}\' 打印第一列，awk -F: \'{print \$1, \$7}\' 指定冒号分隔并打印用户名和 shell。awk 内置了强大的能力：变量 NR 是行号、NF 是字段数、FS/OFS 是分隔符；支持算术运算和 BEGIN/END 块，END 块常用于打印统计结果，如 awk \'{sum += \$2} END {print sum}\' 求第二列之和。它还有 if、for、数组、函数等完整编程结构，可以写出相当复杂的单行程序，是运维和数据处理绕不开的利器。',
    options: [
      CommandOption('-F <分隔符>', '指定输入字段分隔符，如 -F:'),
      CommandOption('-v <变量=值>', '传递外部变量'),
      CommandOption('\'{print \$1}\'', '打印第 1 列'),
      CommandOption('BEGIN{...}', '处理开始前执行'),
      CommandOption('END{...}', '处理结束后执行'),
    ],
    examples: [
      CommandExample('awk "{print \$1}" file.txt', '打印每行第 1 列'),
      CommandExample('awk -F: "{print \$1, \$7}" /etc/passwd', '打印用户名和 shell'),
      CommandExample('awk "{sum += \$2} END {print sum}" f', '求第 2 列总和'),
      CommandExample('awk "NR==5" file.txt', '打印第 5 行'),
      CommandExample('awk -F, "\$3 > 100" data.csv', '筛选第 3 列大于 100 的行'),
    ],
  ),
  LinuxCommand(
    name: 'tee',
    category: CategoryId.text,
    function: '同时输出到屏幕和文件',
    basicUsage:
        'tee 从标准输入读取数据，一份写到标准输出（屏幕），另一份写到指定文件，名字取自 T 型管道接头（T-splitter）。它的典型场景是"既想在屏幕上实时看到命令输出，又想把它存到文件里"：command | tee output.txt 会把输出同时显示并保存；command | tee -a output.txt 用追加模式，避免覆盖已有内容。tee 也常用于在管道中间"分叉"数据、或把输出同时写到多个文件（tee f1 f2 f3）。需要写系统文件又受权限限制时，sudo tee 是替代 sudo 重定向的常用技巧，比如 echo x | sudo tee /etc/file。',
    options: [
      CommandOption('-a, --append', '追加到文件而非覆盖'),
      CommandOption('-i, --ignore-interrupts', '忽略中断信号'),
    ],
    examples: [
      CommandExample('ls | tee list.txt', '显示列表并保存到文件'),
      CommandExample('make 2>&1 | tee build.log', '边看编译输出边存日志'),
      CommandExample('echo x | sudo tee /etc/file', '以 sudo 权限写系统文件'),
      CommandExample('cmd | tee -a log.txt', '追加到日志不覆盖'),
    ],
  ),
  LinuxCommand(
    name: 'od',
    category: CategoryId.text,
    function: '以八进制或其它格式转储文件',
    basicUsage:
        'od 是 octal dump 的缩写，把文件内容以八进制（或十六进制等）格式转储出来，用于查看二进制文件的原始字节。默认用八进制显示，-t 选项可以指定输出格式，如 -t x1 十六进制单字节、-t c 按可打印字符、-t d 十进制、-t o 八进制。-A 指定地址基数，-j 跳过开头的字节，-N 限制转储的字节数。当你想看一个二进制文件里到底藏着什么字节序列时，od 和 hexdump、xxd 是同一类工具，od 偏传统，hexdump 更现代，xxd 则额外支持把十六进制转回二进制。',
    options: [
      CommandOption('-t <类型>', '指定输出格式，如 x1、c、d、o'),
      CommandOption('-A <基数>', '指定地址基数，如 x、d、n'),
      CommandOption('-j <字节>', '跳过开头的 N 个字节'),
      CommandOption('-N <字节>', '只转储 N 个字节'),
    ],
    examples: [
      CommandExample('od file.bin', '以八进制转储文件'),
      CommandExample('od -t x1 file.bin', '以十六进制逐字节转储'),
      CommandExample('od -t c file.txt', '按可打印字符转储'),
      CommandExample('od -A x -t x1 file.bin', '十六进制地址 + 十六进制内容'),
    ],
  ),
  LinuxCommand(
    name: 'hexdump',
    category: CategoryId.text,
    function: '以十六进制转储文件内容',
    basicUsage:
        'hexdump 以十六进制形式显示文件的原始字节，是分析二进制数据、网络包、固件、文件格式的常用工具。默认格式是左边十六进制字节、右边对应的 ASCII 可打印字符（不可打印的显示为点）。-C 是公认最实用的模式，采用经典的十六进制+ASCII 双列布局，和许多十六进制编辑器一致；-c 类似但略有差别。可以配合 -n 限制字节数、-s 指定起始偏移。它和 xxd 定位相似，xxd 的优势是支持 -r 反向转回二进制，而 hexdump 的 -C 输出更符合直觉。',
    options: [
      CommandOption('-C, --canonical', '经典格式：十六进制 + ASCII 双列'),
      CommandOption('-n <字节数>', '只转储 N 个字节'),
      CommandOption('-s <偏移>', '从指定偏移开始'),
      CommandOption('-e <格式>', '自定义输出格式'),
    ],
    examples: [
      CommandExample('hexdump -C file.bin', '经典格式转储文件'),
      CommandExample('hexdump -C -n 100 file.bin', '只看前 100 字节'),
      CommandExample('hexdump -C -s 0x200 file.bin', '从偏移 0x200 开始转储'),
    ],
  ),
  LinuxCommand(
    name: 'xxd',
    category: CategoryId.text,
    function: '十六进制转储，并支持反向转换',
    basicUsage:
        'xxd 生成文件的十六进制转储，最大的特色是支持 -r 选项把十六进制文本再转回二进制文件，这在没有十六进制编辑器时手工编辑二进制数据特别有用。默认输出十六进制字节加右侧 ASCII 预览。-i 选项则生成一个 C 语言风格的字节数组头文件，常用于把资源文件嵌入到 C 程序里。-p 以纯十六进制连续输出（plain 模式）。-l 限制长度，-s 指定偏移。xxd 常与 Vim 配合（Vim 里 :%!xxd 可以把文件切换成十六进制编辑模式，改完 :%!xxd -r 再转回来）。',
    options: [
      CommandOption('-r', '把十六进制转回二进制'),
      CommandOption('-i', '生成 C 头文件风格的字节数组'),
      CommandOption('-p', '纯十六进制连续输出'),
      CommandOption('-l <长度>', '限制输出长度'),
      CommandOption('-s <偏移>', '从指定偏移开始'),
    ],
    examples: [
      CommandExample('xxd file.bin', '转储为十六进制'),
      CommandExample('xxd -r file.hex > file.bin', '把十六进制还原为二进制'),
      CommandExample('xxd -i file.bin > file.h', '生成 C 头文件'),
      CommandExample('xxd -p file.bin', '纯十六进制连续输出'),
    ],
  ),
  LinuxCommand(
    name: 'strings',
    category: CategoryId.text,
    function: '提取二进制文件中的可打印字符串',
    basicUsage:
        'strings 扫描二进制文件，把其中连续的可打印 ASCII 字符序列提取出来，用于快速了解一个未知可执行文件或数据文件里藏着什么文本：错误提示、版本号、URL、内嵌的配置、库名等。默认只提取长度 4 及以上的字符串，-n 可以调整最小长度，-a 强制扫描整个文件。-t x 在每行前打印该字符串在文件中的十六进制偏移，方便定位。分析恶意软件、逆向工程、判断文件来源时，strings 往往是最先执行的一步侦察。',
    options: [
      CommandOption('-n <长度>', '只提取长度不小于 N 的字符串'),
      CommandOption('-a, --all', '扫描整个文件'),
      CommandOption('-t <基数>', '打印字符串的文件偏移，如 -t x'),
      CommandOption('-e <编码>', '指定字符编码，如 -e l 小端 UTF-16'),
    ],
    examples: [
      CommandExample('strings app.bin', '提取二进制中的字符串'),
      CommandExample('strings -n 8 app.bin', '只提取长度 8 以上的字符串'),
      CommandExample('strings -t x app.bin', '显示每个字符串的偏移地址'),
    ],
  ),
  LinuxCommand(
    name: 'rev',
    category: CategoryId.text,
    function: '反转每行字符顺序',
    basicUsage:
        'rev 把每行字符从右到左倒序输出，例如 hello 变成 olleh。它反转的是行内字符顺序，和 tac 反转行顺序恰好垂直。rev 单独使用的场景不多，但在管道里偶尔有用，比如需要从右往左截取字段时，可以先 rev 再用 cut 从左截取，最后再 rev 回来。它是"小而专"Unix 工具的典型代表。',
    options: [],
    examples: [
      CommandExample('echo hello | rev', '输出 olleh'),
      CommandExample('rev file.txt', '反转文件每行字符'),
    ],
  ),
  LinuxCommand(
    name: 'fold',
    category: CategoryId.text,
    function: '按指定宽度折行',
    basicUsage:
        'fold 把过长的行按指定宽度折成多行，默认 80 列。-w 指定折行宽度，-s 尽量在空白处折断而不是硬切单词中间，-b 按字节而非字符计数。它常用于把超长日志或数据行折叠到可读的宽度，或配合终端查看没有换行的文本。与之相对的 fmt 更智能，会尽量保持单词完整并重新排版段落。',
    options: [
      CommandOption('-w <宽度>', '指定折行宽度，默认 80'),
      CommandOption('-s, --spaces', '在空白处折断'),
      CommandOption('-b, --bytes', '按字节计数'),
    ],
    examples: [
      CommandExample('fold -w 40 long.txt', '按 40 列折行'),
      CommandExample('fold -s -w 60 para.txt', '在空格处折断到 60 列'),
    ],
  ),
  LinuxCommand(
    name: 'fmt',
    category: CategoryId.text,
    function: '重新排版段落文本',
    basicUsage:
        'fmt 把文本重新排版为指定宽度的整齐段落，会智能地在单词边界处换行、合并短的相邻行、调整间距，让段落看起来规整。-w 指定目标宽度，-s 只折行不合并（保持原有换行），-u 统一单词间距（单词间一个空格、句子间两个空格）。它常用来把邮件、文档或脚本注释整理成统一的版式。',
    options: [
      CommandOption('-w <宽度>', '指定目标宽度'),
      CommandOption('-s, --split-only', '只折行，不合并行'),
      CommandOption('-u, --uniform-spacing', '统一间距'),
    ],
    examples: [
      CommandExample('fmt -w 72 doc.txt', '把文档排版为 72 列'),
      CommandExample('fmt -u doc.txt', '统一间距重新排版'),
    ],
  ),
];
