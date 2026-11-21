import '../models/command.dart';

/// Shell 内建命令与通用工具
const List<LinuxCommand> shellCommands = [
  LinuxCommand(
    name: 'echo',
    category: CategoryId.shell,
    function: '输出文本到标准输出',
    basicUsage:
        'echo 把后面的参数打印到标准输出，是最简单也最常用的命令之一。echo hello 输出 hello，echo "hello world" 输出带空格的内容（空格分隔的多个参数默认也会被 echo 连成一个输出）。-n 选项不输出末尾换行，-e 启用转义字符（\\n 换行、\\t 制表符等）。echo 在脚本里无处不在：打印提示信息、把内容追加到文件（echo "text" >> file）、调试变量（echo \$VAR）。注意 echo 的行为在不同 shell 间略有差异（比如对 -e 和转义的处理），追求可移植性时 printf 是更规范的选择。',
    options: [
      CommandOption('-n', '不输出末尾换行'),
      CommandOption('-e', '解析转义字符'),
      CommandOption('-E', '不解析转义字符（默认）'),
    ],
    examples: [
      CommandExample('echo hello', '输出文本'),
      CommandExample('echo -n "no newline"', '输出但不换行'),
      CommandExample('echo -e "line1\\nline2"', '输出多行'),
      CommandExample('echo "\$HOME"', '输出环境变量的值'),
      CommandExample('echo "\$((1+2))"', '输出算术运算结果'),
      CommandExample('echo "text" >> file.txt', '追加内容到文件'),
      CommandExample('echo {a,b,c}', '大括号展开输出多个值'),
    ],
  ),
  LinuxCommand(
    name: 'printf',
    category: CategoryId.shell,
    function: '格式化输出文本',
    basicUsage:
        'printf 按指定格式输出文本，功能比 echo 强大且更规范，格式串支持 C 语言的 printf 风格：%s 字符串、%d 整数、%f 浮点数、%x 十六进制、\\n 换行、\\t 制表符等。printf "%s is %d years old\\n" "Alice" 30 会输出 Alice is 30 years old。它的优势在于行为在各 shell 间完全一致、格式控制精确，写脚本生成表格、对齐输出、格式化数字时比 echo 可靠得多。',
    options: [
      CommandOption('%s / %d / %f / %x', '字符串/整数/浮点/十六进制占位符'),
      CommandOption('\\n / \\t', '换行/制表符转义'),
    ],
    examples: [
      CommandExample('printf "Hello\\n"', '输出并换行'),
      CommandExample('printf "%s: %d\\n" "count" 42', '格式化输出'),
      CommandExample('printf "%05d\\n" 7', '补零输出 00007'),
    ],
  ),
  LinuxCommand(
    name: 'read',
    category: CategoryId.shell,
    function: '从输入读取内容到变量',
    basicUsage:
        'read 是 shell 内建命令，从标准输入（或文件、管道）读取一行内容，赋值给变量。read name 会等待用户输入并存入 name 变量。它常配合 -p 显示提示符（read -p "请输入：" name）、-t 设置超时、-s 隐藏输入（读密码）、-a 读入数组、-n 限制字符数。read 是脚本实现交互的核心：读取用户输入、逐行处理文件（while read line; do ... done < file）都离不开它。',
    options: [
      CommandOption('-p <提示>', '显示提示信息'),
      CommandOption('-t <秒>', '超时时间'),
      CommandOption('-s', '静默模式（读密码）'),
      CommandOption('-a <数组>', '读入数组'),
      CommandOption('-n <数量>', '读取 N 个字符'),
    ],
    examples: [
      CommandExample('read name', '读取输入存入变量'),
      CommandExample('read -p "Name: " name', '带提示读取'),
      CommandExample('read -s -p "Password: " pass', '静默读密码'),
      CommandExample('while read line; do echo \$line; done < f', '逐行读文件'),
    ],
  ),
  LinuxCommand(
    name: 'export',
    category: CategoryId.shell,
    function: '设置环境变量',
    basicUsage:
        'export 把 shell 变量导出为环境变量，使其对之后启动的所有子进程可见。用法 export VAR=value 或先 VAR=value 再 export VAR。普通变量只在当前 shell 内有效，export 之后才会传给子进程，这是理解环境变量传递的关键。export PATH=\$PATH:/new/dir 追加 PATH 是最常见的用法。不带参数 export 列出所有已导出的变量。它是配置开发环境、设置编译参数、传递配置给程序的基石。',
    options: [
      CommandOption('VAR=value', '设置并导出变量'),
      CommandOption('-p', '列出所有导出变量'),
    ],
    examples: [
      CommandExample('export PATH=\$PATH:/usr/local/bin', '追加 PATH'),
      CommandExample('export JAVA_HOME=/usr/lib/jvm/java', '设置环境变量'),
      CommandExample('export LANG=en_US.UTF-8', '设置语言环境'),
      CommandExample('export', '查看所有环境变量'),
    ],
  ),
  LinuxCommand(
    name: 'alias',
    category: CategoryId.shell,
    function: '给命令起别名',
    basicUsage:
        'alias 给命令（或命令组合）起一个短名字，减少重复输入。alias ll="ls -la" 之后敲 ll 就等于 ls -la，alias rm="rm -i" 让 rm 更安全，alias gs="git status" 简化常用 git 命令。不带参数执行 alias 列出当前所有别名，unalias 删除别名。别名通常写在 ~/.bashrc 或 ~/.bash_aliases 里持久化。注意别名只在交互式 shell 里默认生效，脚本里要用别名需要显式开启。它是提升命令行效率的第一利器。',
    options: [
      CommandOption('alias 名="命令"', '定义别名'),
      CommandOption('（无参数）', '列出所有别名'),
    ],
    examples: [
      CommandExample('alias ll="ls -la"', '定义 ll 别名'),
      CommandExample('alias', '查看所有别名'),
      CommandExample('alias gs="git status"', '简化 git 命令'),
    ],
  ),
  LinuxCommand(
    name: 'unalias',
    category: CategoryId.shell,
    function: '删除命令别名',
    basicUsage:
        'unalias 删除之前定义的别名。unalias ll 删除 ll 别名，unalias -a 删除所有别名。当某个别名影响了你的操作、或者你想临时用回命令的原始行为时，就用它解除。临时忽略别名的另一个办法是在命令前加反斜杠（\\ls 执行原始的 ls）。',
    options: [
      CommandOption('-a', '删除所有别名'),
    ],
    examples: [
      CommandExample('unalias ll', '删除 ll 别名'),
      CommandExample('unalias -a', '删除所有别名'),
    ],
  ),
  LinuxCommand(
    name: 'source',
    category: CategoryId.shell,
    function: '在当前 shell 执行脚本',
    basicUsage:
        'source 在当前 shell 进程里执行一个脚本文件，而不是开一个子进程。source ~/.bashrc 让改动立即生效（不必重新登录），source env.sh 加载环境变量配置。它和直接执行脚本的关键区别：直接 ./script.sh 会在子 shell 里跑，脚本里改的变量、cd 的目录都不会影响当前 shell；而 source 则在当前 shell 里执行，所有修改都保留下来。source 的别名是点号（.），. ~/.bashrc 和 source ~/.bashrc 完全等价。它用于加载配置、导入函数和变量定义。',
    options: [
      CommandOption('（脚本文件）', '在当前 shell 执行'),
      CommandOption('.', 'source 的别名'),
    ],
    examples: [
      CommandExample('source ~/.bashrc', '重新加载 bash 配置'),
      CommandExample('source env.sh', '加载环境变量脚本'),
      CommandExample('. ./funcs.sh', '用点号加载函数定义'),
    ],
  ),
  LinuxCommand(
    name: 'history',
    category: CategoryId.shell,
    function: '查看命令历史',
    basicUsage:
        'history 显示当前 shell 执行过的命令历史记录，每条带编号。history 直接列出全部历史，history 10 看最近 10 条。配合感叹号可以快速复用历史命令：!! 重复上一条、!n 执行编号 n 的命令、!grep 执行最近一条以 grep 开头的命令。Ctrl+R 反向搜索历史是最实用的快捷键。历史记录默认保存在 ~/.bash_history 文件里。history -c 清空历史。它是提高命令行效率的另一个核心工具。',
    options: [
      CommandOption('-c', '清空历史'),
      CommandOption('（数字）', '显示最近 N 条'),
      CommandOption('!!', '执行上一条命令'),
      CommandOption('!n', '执行编号为 n 的命令'),
    ],
    examples: [
      CommandExample('history', '查看全部历史'),
      CommandExample('history 20', '查看最近 20 条'),
      CommandExample('!!', '重复上一条命令'),
      CommandExample('history -c', '清空历史'),
    ],
  ),
  LinuxCommand(
    name: 'exit',
    category: CategoryId.shell,
    function: '退出 shell',
    basicUsage:
        'exit 退出当前 shell（或脚本）。在终端里 exit 会关闭终端窗口（或返回上一级 shell），在脚本里 exit 结束脚本执行。exit 可以带一个退出状态码参数（exit 0 表示成功，exit 1 表示失败），这个状态码会被父进程或调用者读取，用于判断脚本是否成功执行，是脚本错误处理的基础。退出码约定：0 成功，非 0 表示各种错误。',
    options: [
      CommandOption('exit [状态码]', '退出并返回状态码'),
    ],
    examples: [
      CommandExample('exit', '退出当前 shell'),
      CommandExample('exit 0', '以成功状态退出'),
      CommandExample('exit 1', '以失败状态退出'),
    ],
  ),
  LinuxCommand(
    name: 'set',
    category: CategoryId.shell,
    function: '查看和设置 shell 选项与参数',
    basicUsage:
        'set 是 shell 内建命令，功能多样。不带参数执行会列出当前 shell 的所有变量（比 env 更全，包含函数和未导出变量）。它还能设置 shell 行为选项：set -e 让脚本在任何命令失败时立即退出（脚本健壮性的关键）、set -u 使用未定义变量时报错、set -x 打印每条执行的命令（调试脚本利器）、set -o 查看/设置选项。写严谨的脚本常以 set -euo pipefail 开头。此外 set -- 还能重新设定位置参数。',
    options: [
      CommandOption('-e', '命令失败立即退出'),
      CommandOption('-u', '未定义变量报错'),
      CommandOption('-x', '打印执行过程（调试）'),
      CommandOption('-o', '查看/设置选项'),
    ],
    examples: [
      CommandExample('set', '查看所有变量'),
      CommandExample('set -euo pipefail', '脚本开头启用严格模式'),
      CommandExample('set -x', '开启执行过程打印'),
    ],
  ),
  LinuxCommand(
    name: 'unset',
    category: CategoryId.shell,
    function: '删除变量或函数',
    basicUsage:
        'unset 删除 shell 变量或函数。unset VAR 删除变量，unset -f func 删除函数。它和 export 相对——export 是设置并导出，unset 是彻底移除。脚本里清理临时变量、避免变量污染时使用。',
    options: [
      CommandOption('-f', '删除函数'),
      CommandOption('-v', '删除变量（默认）'),
    ],
    examples: [
      CommandExample('unset VAR', '删除变量'),
      CommandExample('unset -f myfunc', '删除函数'),
    ],
  ),
  LinuxCommand(
    name: 'eval',
    category: CategoryId.shell,
    function: '把参数当作命令执行',
    basicUsage:
        'eval 把后面的参数拼接成一条命令并执行，相当于"二次解析"。它常用来间接执行命令或变量里存着的命令，例如 cmd="ls -l"; eval \$cmd 会执行 ls -l。eval 也用于构建动态变量名、动态构造命令行。但 eval 是把双刃剑：如果拼接的内容来自不可信输入，可能造成命令注入漏洞，所以使用时要格外小心，能不用就不用。',
    options: [
      CommandOption('（命令串）', '将参数作为命令执行'),
    ],
    examples: [
      CommandExample('eval "\$cmd"', '执行变量中的命令'),
      CommandExample('eval "echo \$((1+2))"', '执行动态构造的命令'),
    ],
  ),
  LinuxCommand(
    name: 'exec',
    category: CategoryId.shell,
    function: '替换当前进程执行命令',
    basicUsage:
        'exec 用指定命令替换当前的 shell 进程（而非开子进程）。exec command 执行后 shell 被 command 取代，不再返回；exec 3<file 则用于重定向文件描述符。它最常用于脚本最后 exec /usr/bin/app 来"变身"成另一个程序、或 exec >log 2>&1 把整个脚本的输出重定向到日志文件。',
    options: [
      CommandOption('exec <命令>', '替换当前进程执行命令'),
      CommandOption('exec <n>文件', '重定向文件描述符'),
    ],
    examples: [
      CommandExample('exec bash', '用新的 bash 替换当前 shell'),
      CommandExample('exec > output.log 2>&1', '把后续输出重定向到文件'),
    ],
  ),
  LinuxCommand(
    name: 'shift',
    category: CategoryId.shell,
    function: '移动位置参数',
    basicUsage:
        'shift 把位置参数（\$1、\$2、\$3...）向左移动一位：原来的 \$2 变成 \$1，\$3 变成 \$2，依此类推，\$1 被丢弃。shift 2 一次移动两位。它常用于脚本里循环处理命令行参数，逐一把参数取出来处理。配合 while 循环可以遍历所有位置参数。',
    options: [
      CommandOption('shift [数量]', '移动指定数量的位置参数'),
    ],
    examples: [
      CommandExample('shift', '位置参数左移一位'),
      CommandExample('while [ \$# -gt 0 ]; do echo \$1; shift; done', '遍历所有参数'),
    ],
  ),
  LinuxCommand(
    name: 'seq',
    category: CategoryId.shell,
    function: '生成数字序列',
    basicUsage:
        'seq 生成一串数字序列，用于循环和批量操作。seq 5 输出 1 到 5，seq 2 10 输出 2 到 10，seq 1 2 10 输出 1、3、5、7、9（步长为 2）。-s 指定分隔符（默认换行），-w 补零对齐宽度，-f 指定格式。它常配合 for 循环（for i in \$(seq 1 10)）或批量生成文件名使用。',
    options: [
      CommandOption('-s <分隔符>', '指定分隔符'),
      CommandOption('-w', '补零对齐'),
      CommandOption('-f <格式>', '指定输出格式'),
    ],
    examples: [
      CommandExample('seq 5', '输出 1 到 5'),
      CommandExample('seq 1 2 10', '输出 1 到 10 的奇数'),
      CommandExample('seq -w 1 10', '补零输出 01 到 10'),
    ],
  ),
  LinuxCommand(
    name: 'bc',
    category: CategoryId.shell,
    function: '任意精度的命令行计算器',
    basicUsage:
        'bc 是 basic calculator 的缩写，一个支持任意精度计算的命令行计算器。直接执行 bc 进入交互模式输入算式，也可以 echo "1+2" | bc 管道计算。它支持四则运算、幂运算（^）、括号，通过 scale 变量控制小数位数（echo "scale=2; 10/3" | bc 输出 3.33），-l 加载数学库支持 sqrt()、s() 等函数。shell 原生只支持整数运算，需要小数和复杂数学时 bc 是标准答案。',
    options: [
      CommandOption('-l', '加载数学函数库'),
      CommandOption('scale=N', '设置小数位数'),
    ],
    examples: [
      CommandExample('echo "1+2" | bc', '计算 1+2'),
      CommandExample('echo "scale=2; 10/3" | bc', '保留两位小数的除法'),
      CommandExample('echo "sqrt(16)" | bc -l', '计算平方根'),
    ],
  ),
  LinuxCommand(
    name: 'xargs',
    category: CategoryId.shell,
    function: '把标准输入转换为命令参数',
    basicUsage:
        'xargs 读取标准输入的内容，把它作为参数传给指定的命令，解决"某些命令不接受管道输入、只接受参数"的问题。最经典的用法是 find ... | xargs rm，或 find . -name "*.log" | xargs grep error。由于命令行参数有长度上限，xargs 会自动分批调用命令；-n 指定每次传几个参数，-I {} 用 {} 占位符替换参数位置（xargs -I {} mv {} dir/），-P 并行执行，-0 配合 find 的 -print0 处理带空格的文件名（这是最佳实践，能避免文件名含空格时的错误）。',
    options: [
      CommandOption('-n <数量>', '每次传 N 个参数'),
      CommandOption('-I {}', '用占位符替换参数'),
      CommandOption('-P <数量>', '并行执行'),
      CommandOption('-0', '以空字符分隔输入'),
      CommandOption('-t', '打印实际执行的命令'),
    ],
    examples: [
      CommandExample('find . -name "*.log" | xargs rm', '批量删除找到的文件'),
      CommandExample('find . -name "*.txt" -print0 | xargs -0 grep foo', '安全地批量搜索'),
      CommandExample('ls | xargs -n 5', '每次传 5 个参数分批处理'),
      CommandExample('ls | xargs -I {} echo "file: {}"', '逐个处理'),
      CommandExample('cat urls.txt | xargs -P 4 curl -O', '并行下载'),
      CommandExample('echo "a b c" | xargs -t mkdir', '打印实际执行的命令'),
    ],
  ),
  LinuxCommand(
    name: 'test',
    category: CategoryId.shell,
    function: '条件判断测试',
    basicUsage:
        'test 是 shell 内建命令，用于条件判断，返回真（0）或假（1）。它常以 [ ... ] 的形式出现（方括号是 test 的别名写法），是 if 语句和循环的基石。常用的判断包括：文件测试 -f 是文件、-d 是目录、-e 存在、-r/-w/-x 可读/写/执行；字符串测试 = 相等、!= 不等、-z 为空、-n 非空；数值比较 -eq、-ne、-gt、-lt、-ge、-le。例如 if [ -f file ]; then ... 判断文件是否存在。注意方括号两侧必须有空格。',
    options: [
      CommandOption('-f / -d / -e', '判断是否文件/目录/存在'),
      CommandOption('-z / -n', '字符串为空/非空'),
      CommandOption('= / !=', '字符串相等/不等'),
      CommandOption('-eq / -gt / -lt', '数值相等/大于/小于'),
    ],
    examples: [
      CommandExample('[ -f file ] && echo exists', '判断文件存在'),
      CommandExample('[ -d dir ] || mkdir dir', '目录不存在则创建'),
      CommandExample('if [ "\$a" = "\$b" ]; then ...', '字符串比较'),
      CommandExample('[ \$n -gt 10 ]', '数值比较'),
    ],
  ),
  LinuxCommand(
    name: 'true',
    category: CategoryId.shell,
    function: '永远返回成功状态',
    basicUsage:
        'true 是一个什么也不做、永远返回退出码 0（成功）的极简命令。它常被用于需要一个"必然成功"命令占位的地方：while true; do ... done 构造无限循环，true 作为空操作的占位符（比如还没写好的分支），或在条件里强制为真。它是 Unix 哲学的极致体现——最小化、可组合。',
    options: [
      CommandOption('（无选项）', '返回成功退出码 0'),
    ],
    examples: [
      CommandExample('while true; do echo hi; sleep 1; done', '无限循环'),
      CommandExample('true && echo ok', '作为成功占位符'),
    ],
  ),
  LinuxCommand(
    name: 'false',
    category: CategoryId.shell,
    function: '永远返回失败状态',
    basicUsage:
        'false 与 true 相反，什么也不做但永远返回退出码 1（失败）。它常被用来测试错误处理逻辑、让脚本刻意返回失败、或在条件判断里构造"必然假"的分支。比如脚本末尾 false 表示以失败状态结束。',
    options: [
      CommandOption('（无选项）', '返回失败退出码 1'),
    ],
    examples: [
      CommandExample('false || echo "failed"', '测试失败分支'),
      CommandExample('false && echo never', '该命令不会执行'),
    ],
  ),
  LinuxCommand(
    name: 'let',
    category: CategoryId.shell,
    function: '执行算术运算',
    basicUsage:
        'let 是 bash 内建命令，执行整数算术运算。let x=1+2 把 3 赋给 x，let "x = x + 1" 自增，let "a = 2 * 3" 计算。它是老式 bash 的算术写法，现代脚本更常用 \$((...)) 算术展开（x=\$((1+2))）或 ((x++))，更简洁直观。不过了解 let 对阅读老脚本仍有帮助。',
    options: [
      CommandOption('let x=表达式', '计算并赋值'),
    ],
    examples: [
      CommandExample('let x=1+2', '计算 1+2 赋给 x'),
      CommandExample('let "x = x * 2"', '变量翻倍'),
    ],
  ),
  LinuxCommand(
    name: 'declare',
    category: CategoryId.shell,
    function: '声明变量及其属性',
    basicUsage:
        'declare 声明变量并设置属性，是 bash 的类型化变量机制。declare -i x 声明整数变量（赋值时自动算术计算），declare -a arr 声明数组，declare -A map 声明关联数组（哈希表），declare -r 只读变量，declare -x 导出为环境变量。不带参数执行 declare 会列出所有变量及其属性。它让 bash 的变量能力超出简单的字符串，支持有限的类型约束。',
    options: [
      CommandOption('-i', '整数变量'),
      CommandOption('-a', '数组'),
      CommandOption('-A', '关联数组'),
      CommandOption('-r', '只读'),
      CommandOption('-x', '导出为环境变量'),
    ],
    examples: [
      CommandExample('declare -i x=5', '声明整数变量'),
      CommandExample('declare -a arr=(a b c)', '声明数组'),
      CommandExample('declare -r PI=3.14', '声明只读变量'),
    ],
  ),
  LinuxCommand(
    name: 'ulimit',
    category: CategoryId.shell,
    function: '查看和设置资源限制',
    basicUsage:
        'ulimit 查看和设置当前 shell 及其子进程的资源使用上限。ulimit -a 列出所有限制，-n 是打开文件描述符的最大数量（服务器高并发时经常要调大它），-u 最大进程数，-s 栈大小，-c core 文件大小，-f 可创建文件的最大大小。它是防止单个进程耗尽系统资源、以及突破默认限制（如调高文件句柄上限以支撑高并发）的工具。',
    options: [
      CommandOption('-a', '查看所有限制'),
      CommandOption('-n', '最大文件描述符数'),
      CommandOption('-u', '最大进程数'),
      CommandOption('-c', 'core 文件大小'),
      CommandOption('-f', '最大文件大小'),
    ],
    examples: [
      CommandExample('ulimit -a', '查看所有资源限制'),
      CommandExample('ulimit -n', '查看文件描述符上限'),
      CommandExample('ulimit -n 65535', '调高文件描述符上限'),
    ],
  ),
];
