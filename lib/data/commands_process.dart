import '../models/command.dart';

/// 进程管理命令
const List<LinuxCommand> processCommands = [
  LinuxCommand(
    name: 'ps',
    category: CategoryId.process,
    function: '显示当前进程快照',
    basicUsage:
        'ps 是 process status 的缩写，显示某一时刻系统的进程快照，是排查"现在有哪些程序在跑"的核心工具。ps 的命令行选项有一个著名的历史包袱：它同时支持 Unix 风格（带单横线，如 -ef）、BSD 风格（不带横线，如 aux）和 GNU 长选项（双横线），三种风格语法不同甚至含义相反——Unix 的 -e 等价于 BSD 的 a，都表示"所有进程"。这是 Unix 家族在 1980 年代标准化的过程中，BSD 和 System V 两条分支各自发展出不同 ps，后来合并到 Linux 时两种语法都被保留了下来，至今仍让初学者困惑。最常用的两个组合是 ps aux 和 ps -ef：aux 显示所有用户的全部进程，列包含用户、PID、CPU/内存占用、启动命令等；-ef 则用完整格式列出进程，包含 PPID（父进程）和启动时间，便于梳理进程的父子关系。ps 的输出常和 grep 组合过滤（ps aux | grep nginx），也常和 kill 组合，先查 PID 再终止。理解各列含义很有价值：PID 是进程号，PPID 是父进程号，%CPU/%MEM 是资源占用，STAT 是状态码（R 运行、S 睡眠、Z 僵尸、T 停止），TIME 是累计 CPU 时间。ps 本身只给瞬时快照，要看实时动态则用 top 或 htop。',
    options: [
      CommandOption('aux', 'BSD 风格：显示所有用户的所有进程'),
      CommandOption('-ef', 'Unix 风格：完整格式显示所有进程'),
      CommandOption('-e, -A', '显示所有进程'),
      CommandOption('-f', '完整格式，含 PPID、启动时间等'),
      CommandOption('-l', '长格式，含优先级 NI、状态等字段'),
      CommandOption('-a', '显示除会话领导外的所有进程'),
      CommandOption('-x', '显示没有控制终端的进程（常与 -a 连用）'),
      CommandOption('-u <用户>', '按用户名过滤进程'),
      CommandOption('-p <PID>', '只显示指定 PID 列表'),
      CommandOption('-C <命令名>', '按可执行文件名选择进程'),
      CommandOption('--ppid <PID>', '按父进程 PID 过滤'),
      CommandOption('-T', '显示线程'),
      CommandOption('-L', '显示线程（含 LWP/TID）'),
      CommandOption('-H', '显示进程层级（树状）'),
      CommandOption('-w / -ww', '不截断行宽 / 完全显示命令行'),
      CommandOption('--sort=<列>', '按指定列排序，如 --sort=-%mem'),
      CommandOption('-o <格式>', '自定义输出列，如 -o pid,ppid,cmd'),
      CommandOption('--forest', '以树状显示进程父子关系'),
    ],
    examples: [
      CommandExample('ps aux', '查看所有进程的详细信息'),
      CommandExample('ps -ef', '完整格式查看进程及父进程'),
      CommandExample('ps -eLf', '查看所有进程的线程'),
      CommandExample('ps -C sshd', '查看名为 sshd 的进程'),
      CommandExample('ps -p 1234 -o pid,ppid,%cpu,%mem,cmd', '查看指定进程的关键指标'),
      CommandExample('ps aux | grep nginx', '查找 nginx 相关进程'),
      CommandExample('ps aux --sort=-%cpu | head', '按 CPU 占用降序排列'),
      CommandExample('ps aux --sort=-%mem | head', '按内存占用排序'),
      CommandExample('ps -ef --forest', '树状查看进程父子关系'),
      CommandExample('ps -eo pid,ppid,stat,cmd --sort=-%cpu', '自定义列并按 CPU 排序'),
      CommandExample('ps -T -p 1234', '查看某个进程的所有线程'),
    ],
  ),
  LinuxCommand(
    name: 'top',
    category: CategoryId.process,
    function: '实时显示进程和系统负载',
    basicUsage:
        'top 是一个交互式的实时监控工具，动态刷新显示系统负载、CPU/内存使用率，以及按资源占用排序的进程列表。启动后界面顶部是系统概览（运行时间、负载、CPU 核数使用情况、内存和 swap），下面是最占资源的进程表。它支持丰富的交互按键：P 按 CPU 排序、M 按内存排序、T 按运行时间排序，k 输入 PID 终止进程，r 调整进程优先级，q 退出，1 展开显示每个 CPU 核的使用率，c 切换显示完整命令。top 是运维人员的日常装备，系统变慢时第一反应就是开个 top 看是谁在吃 CPU 或内存。它比 ps 更适合持续观察，比 htop 更轻量、几乎所有系统都自带。',
    options: [
      CommandOption('-d <秒>', '指定刷新间隔'),
      CommandOption('-p <PID>', '只监控指定进程'),
      CommandOption('-u <用户>', '只显示指定用户的进程'),
      CommandOption('-b', '批处理模式，用于脚本'),
      CommandOption('-n <次数>', '批处理模式下刷新 N 次后退出'),
      CommandOption('-H', '显示线程'),
      CommandOption('-c', '显示完整的命令行'),
      CommandOption('-o <字段>', '按指定字段排序，如 -o %MEM'),
    ],
    examples: [
      CommandExample('top', '启动实时监控'),
      CommandExample('top -d 2', '每 2 秒刷新一次'),
      CommandExample('top -c', '显示完整命令行'),
      CommandExample('top -o %MEM', '按内存占用排序'),
      CommandExample('top -u root', '只监控 root 的进程'),
      CommandExample('top -p 1234', '只监控指定 PID'),
      CommandExample('top -b -n 1', '输出一次快照后退出'),
      CommandExample('top -b -n 1 > top.txt', '把快照保存到文件'),
    ],
  ),
  LinuxCommand(
    name: 'htop',
    category: CategoryId.process,
    function: '增强版的交互式进程监控',
    basicUsage:
        'htop 是 top 的增强替代品，提供彩色的界面、更直观的 CPU/内存条形图，以及完全鼠标可点击的交互。相比 top，它最大的便利是支持方向键和鼠标直接选择进程，可以用 F 键按各种列排序，F9 杀死进程，F5 切换进程树视图，F2 进入设置，还能上下滚动查看所有进程（top 默认只显示一屏）。它的输出经过精心配色，一眼就能看出哪个进程在狂吃资源。htop 不是默认安装的，需要 apt install htop 或 yum install htop。如果你觉得 top 的操作方式太反人类，htop 会是更舒服的选择。',
    options: [
      CommandOption('-u <用户>', '只显示指定用户的进程'),
      CommandOption('-p <PID>', '只监控指定进程'),
      CommandOption('-d <秒>', '指定刷新间隔'),
      CommandOption('-t', '树状显示进程'),
      CommandOption('-s <列>', '按指定列排序'),
    ],
    examples: [
      CommandExample('htop', '启动增强版监控'),
      CommandExample('htop -u www-data', '只监控指定用户'),
      CommandExample('htop -p 100,200', '监控多个指定进程'),
    ],
  ),
  LinuxCommand(
    name: 'kill',
    category: CategoryId.process,
    function: '向进程发送信号',
    basicUsage:
        'kill 的名称有误导性——它其实不是"杀死进程"这么简单，而是向进程发送一个信号（signal）。默认发送的是 SIGTERM（15），礼貌地请求进程自行退出，进程可以捕获并做清理工作。只有 SIGKILL（9）才是无法被捕获和忽略的强制终止，由内核直接结束进程。用法 kill PID，kill -9 PID 则是常见的强制手段。kill -l 会列出所有可用信号。值得注意的是 kill 只接收 PID，要按进程名杀进程用 pkill 或 killall。实践中推荐的顺序是先用 kill（SIGTERM）给进程留出保存状态的机会，实在不退出再上 kill -9。另外 kill 默认只能对自己拥有的进程生效，杀别人的进程需要相应权限。',
    options: [
      CommandOption('-l, --list', '列出所有信号'),
      CommandOption('-9, -KILL', '发送 SIGKILL 强制终止'),
      CommandOption('-15, -TERM', '发送 SIGTERM 请求退出（默认）'),
      CommandOption('-1, -HUP', '发送 SIGHUP 重新加载配置'),
      CommandOption('-2, -INT', '发送 SIGINT（等价 Ctrl+C）'),
      CommandOption('-STOP / -CONT', '暂停进程 / 恢复进程'),
    ],
    examples: [
      CommandExample('kill 1234', '礼貌地终止 PID 1234 的进程'),
      CommandExample('kill -TERM 1234', '发送终止信号（默认）'),
      CommandExample('kill -9 1234', '强制杀死进程'),
      CommandExample('kill -HUP 1234', '让进程重载配置'),
      CommandExample('kill -STOP 1234', '暂停进程（可用 CONT 恢复）'),
      CommandExample('kill -CONT 1234', '恢复被暂停的进程'),
      CommandExample('kill -l', '列出所有信号'),
      CommandExample('kill -9 \$(pgrep name)', '按名字找到 PID 后强杀'),
    ],
  ),
  LinuxCommand(
    name: 'killall',
    category: CategoryId.process,
    function: '按名称终止进程',
    basicUsage:
        'killall 按进程名称而非 PID 来终止进程，killall firefox 会向所有名为 firefox 的进程发送信号，比"先 ps 查 PID 再 kill"省一步。默认发送 SIGTERM，-9 强制终止。-i 交互模式每个进程都询问确认，-u 限定只处理某用户的进程，-w 等待进程真正结束。它适合快速关掉所有同名的进程实例。注意 killall 是按名字精确匹配的，且不同系统行为略有差异（Solaris 上的 killall 曾是个危险命令，会杀死所有进程，但 Linux 上不存在这个问题）。',
    options: [
      CommandOption('-9', '强制终止'),
      CommandOption('-i, --interactive', '逐个询问确认'),
      CommandOption('-u <用户>', '只处理指定用户的进程'),
      CommandOption('-w, --wait', '等待进程真正退出'),
      CommandOption('-I, --ignore-case', '忽略大小写'),
    ],
    examples: [
      CommandExample('killall firefox', '终止所有 firefox 进程'),
      CommandExample('killall -9 nginx', '强制终止所有 nginx'),
      CommandExample('killall -i java', '逐个确认终止 java 进程'),
      CommandExample('killall -u tom', '终止 tom 用户的所有进程'),
      CommandExample('killall -w firefox', '终止并等待进程退出'),
      CommandExample('killall -I FIREFOX', '忽略大小写匹配进程名'),
    ],
  ),
  LinuxCommand(
    name: 'pkill',
    category: CategoryId.process,
    function: '按名称或模式匹配并终止进程',
    basicUsage:
        'pkill 和 killall 类似，也是按名字杀进程，但它支持正则表达式匹配，灵活性更高。pkill nginx 匹配所有名字含 nginx 的进程，pkill -f 匹配完整的命令行（而不只是进程名），这是它最常用的杀手锏——例如 pkill -f "python app.py" 能精确命中用特定参数启动的进程。它还有 -u 按用户、-t 按终端过滤，默认发送 SIGTERM，-9 强制。pkill 与 pgrep 出自同一套 procps 工具，pgrep 只查找并打印 PID，pkill 则直接发信号，两者选项几乎一致，通常先用 pgrep 确认要杀的目标无误，再换成 pkill 执行。',
    options: [
      CommandOption('-f, --full', '匹配完整命令行'),
      CommandOption('-9', '强制终止'),
      CommandOption('-u <用户>', '只匹配指定用户的进程'),
      CommandOption('-t <终端>', '只匹配指定终端'),
      CommandOption('-x, --exact', '精确匹配进程名'),
    ],
    examples: [
      CommandExample('pkill nginx', '终止名字匹配 nginx 的进程'),
      CommandExample('pkill -x sshd', '精确匹配进程名终止'),
      CommandExample('pkill -f "python app.py"', '匹配完整命令行终止'),
      CommandExample('pkill -f "node server.js"', '按完整命令匹配 node 服务'),
      CommandExample('pkill -9 -u tom', '强制终止 tom 用户的所有进程'),
    ],
  ),
  LinuxCommand(
    name: 'pgrep',
    category: CategoryId.process,
    function: '按名称查找进程 PID',
    basicUsage:
        'pgrep 按名字或模式查找进程，输出匹配的 PID，只查不杀。它和 pkill 是同一对工具的两面：先用 pgrep 确认目标，再用 pkill 动手。pgrep nginx 输出所有 nginx 进程的 PID，-f 匹配完整命令行，-l 同时显示进程名，-u 按用户过滤，-a 显示完整命令行。它的价值在于脚本化——把 pgrep 的结果喂给其它命令，或判断某进程是否存在（pgrep -x nginx && echo running）。相比 ps | grep 的老办法，pgrep 不会把 grep 自己匹配进去，结果更干净。',
    options: [
      CommandOption('-f, --full', '匹配完整命令行'),
      CommandOption('-l, --list-name', '同时显示进程名'),
      CommandOption('-a', '显示完整命令行'),
      CommandOption('-u <用户>', '按用户过滤'),
      CommandOption('-x, --exact', '精确匹配进程名'),
    ],
    examples: [
      CommandExample('pgrep nginx', '查找 nginx 的 PID'),
      CommandExample('pgrep -l nginx', '查找并显示进程名'),
      CommandExample('pgrep -af python', '查找 python 进程及完整命令'),
      CommandExample('pgrep -u root', '查找 root 的所有进程'),
      CommandExample('pgrep -x sshd', '精确查找 sshd 进程'),
    ],
  ),
  LinuxCommand(
    name: 'jobs',
    category: CategoryId.process,
    function: '查看当前 shell 的后台任务',
    basicUsage:
        'jobs 是 shell 内建命令，列出当前 shell 会话里的后台任务及其状态（运行中 Running、已停止 Stopped）。后台任务的产生方式是在命令末尾加 &（如 sleep 100 &），或用 Ctrl+Z 把前台任务挂起。jobs 输出每个任务的编号、状态和命令，配合 fg 把任务调回前台、bg 让任务继续在后台运行。jobs -l 会额外显示每个后台任务的 PID。这些作业控制（job control）机制让你在一个终端里同时管理多个任务。',
    options: [
      CommandOption('-l', '同时显示后台任务的 PID'),
      CommandOption('-p', '只显示 PID'),
      CommandOption('-r', '只显示运行中的任务'),
      CommandOption('-s', '只显示已停止的任务'),
    ],
    examples: [
      CommandExample('jobs', '查看后台任务列表'),
      CommandExample('jobs -l', '查看任务及 PID'),
    ],
  ),
  LinuxCommand(
    name: 'fg',
    category: CategoryId.process,
    function: '把后台任务调回前台',
    basicUsage:
        'fg 是 foreground 的缩写，把后台运行或已挂起的任务调回前台继续执行。用法 fg 或 fg %1（%1 是 jobs 里显示的任务编号）。典型场景是：你运行了一个耗时命令后发现要交互，用 Ctrl+Z 挂起它，处理完别的再用 fg 恢复；或者把一个 & 启动的后台任务重新拉回前台看它的输出。它和 bg 是一对，共同构成作业控制的核心操作。',
    options: [
      CommandOption('fg %<任务号>', '把指定后台任务调回前台'),
      CommandOption('fg', '把最近的后台任务调回前台'),
    ],
    examples: [
      CommandExample('fg', '恢复最近的任务到前台'),
      CommandExample('fg %2', '恢复 2 号任务到前台'),
    ],
  ),
  LinuxCommand(
    name: 'bg',
    category: CategoryId.process,
    function: '让挂起的任务在后台继续运行',
    basicUsage:
        'bg 是 background 的缩写，让一个被 Ctrl+Z 挂起（Stopped）的任务转到后台继续运行，相当于给这个任务加上 & 的效果。用法 bg 或 bg %任务号。典型场景：前台任务占着终端不放，用 Ctrl+Z 挂起，然后 bg 把它丢到后台跑，终端就空出来干别的了。它和 fg 配合完成前台与后台之间的切换。',
    options: [
      CommandOption('bg %<任务号>', '让指定任务在后台继续'),
      CommandOption('bg', '让最近挂起的任务在后台继续'),
    ],
    examples: [
      CommandExample('bg', '让最近挂起的任务后台运行'),
      CommandExample('bg %1', '让 1 号任务后台运行'),
    ],
  ),
  LinuxCommand(
    name: 'nice',
    category: CategoryId.process,
    function: '以指定优先级启动进程',
    basicUsage:
        'nice 在启动一个进程时设置它的调度优先级（nice 值）。nice 值范围从 -20（最高优先级）到 19（最低优先级），默认是 0，数字越大进程越"谦让"，把 CPU 让给别的进程。普通用户只能把 nice 值调大（降低优先级），只有 root 能调到负值。用法 nice -n 10 command，例如 nice -n 19 tar -czf big.tar.gz dir 会让这个吃 CPU 的压缩任务以最低优先级运行，避免拖慢系统。相关的 renice 用于调整一个已在运行的进程的优先级。',
    options: [
      CommandOption('-n <优先级>', '设置 nice 值，范围 -20 到 19'),
      CommandOption('--adjustment=<值>', '等价 -n'),
    ],
    examples: [
      CommandExample('nice -n 10 command', '以较低优先级启动命令'),
      CommandExample('nice -n -5 ./important', '以较高优先级启动（需 root）'),
      CommandExample('nice -n 19 tar -czf big.tar.gz dir', '低优先级执行压缩'),
    ],
  ),
  LinuxCommand(
    name: 'renice',
    category: CategoryId.process,
    function: '调整运行中进程的优先级',
    basicUsage:
        'renice 修改一个已经在运行的进程的 nice 值，是 nice 的运行时版本。用法 renice -n 值 -p PID 或 renice 值 PID，例如 renice 19 -p 1234 把该进程降到最低优先级。普通用户只能调大自己进程的 nice 值，调小或改别人的进程需要 root 权限。发现某个进程正在狂占 CPU 影响其它任务时，可以用 renice 给它降级，比直接 kill 更温和。',
    options: [
      CommandOption('-n <优先级>', '设置新的 nice 值'),
      CommandOption('-p <PID>', '指定要调整的进程'),
      CommandOption('-u <用户>', '调整某用户的所有进程'),
      CommandOption('-g <组>', '调整某进程组'),
    ],
    examples: [
      CommandExample('renice 19 -p 1234', '把进程降到最低优先级'),
      CommandExample('sudo renice -5 -p 5678', '提高进程优先级'),
      CommandExample('renice 10 -u tom', '降低 tom 所有进程的优先级'),
    ],
  ),
  LinuxCommand(
    name: 'nohup',
    category: CategoryId.process,
    function: '让命令忽略挂断信号持续运行',
    basicUsage:
        'nohup 是 no hang up 的缩写，让命令在终端关闭或 SSH 断开后继续运行。当终端关闭时，系统会向它上面的进程发送 SIGHUP（挂断）信号，默认会终止这些进程；nohup 让命令忽略这个信号，从而"免疫"终端断开。典型用法 nohup command &，输出默认重定向到 nohup.out 文件。它常和 & 配合，用于启动长时间运行的服务或脚本，例如 nohup ./long_task.sh > task.log 2>&1 &。现代场景里 systemd 服务或 tmux/screen 是更完善的方案，但 nohup 因其简单依然是快速后台化的首选。',
    options: [
      CommandOption('（无选项）', 'nohup command & 让命令忽略挂断信号'),
      CommandOption('> file 2>&1', '重定向输出到文件'),
    ],
    examples: [
      CommandExample('nohup ./server &', '让服务忽略挂断信号后台运行'),
      CommandExample('nohup python app.py > app.log 2>&1 &', '后台运行并记录日志'),
      CommandExample('nohup npm start &', '让 npm 服务后台持续运行'),
      CommandExample('nohup ./long.sh > out.log 2>&1 &', '脚本后台运行并落盘输出'),
    ],
  ),
  LinuxCommand(
    name: 'disown',
    category: CategoryId.process,
    function: '把后台任务从 shell 的任务列表中移除',
    basicUsage:
        'disown 是 bash 内建命令，把某个后台任务从 shell 的作业列表里摘除，这样即使退出 shell，该任务也不会收到 SIGHUP 而被终止。用法是先用 Ctrl+Z 挂起或 & 启动任务，然后 disown %任务号（或 disown -h 保留任务但忽略挂断信号）。它的效果和 nohup 有相似之处，但操作路径不同：nohup 是在启动时就防护，disown 是事后补救——命令已经在跑，你突然要关终端又不想让它死，disown 就能救场。',
    options: [
      CommandOption('-h', '保留任务但标记为忽略 SIGHUP'),
      CommandOption('-a', '对所有任务生效'),
      CommandOption('-r', '只对运行中的任务生效'),
    ],
    examples: [
      CommandExample('disown %1', '把 1 号任务移出作业列表'),
      CommandExample('disown -h %2', '让 2 号任务忽略挂断信号'),
    ],
  ),
  LinuxCommand(
    name: 'watch',
    category: CategoryId.process,
    function: '周期性重复执行命令并显示结果',
    basicUsage:
        'watch 每隔固定时间（默认 2 秒）重新执行一条命令，并全屏刷新显示最新结果，让你持续观察某个值的变化。例如 watch -n 1 "ls -l file" 每秒刷新文件状态，watch df -h 持续观察磁盘空间，watch -n 5 "ps aux --sort=-%mem | head" 追踪内存大户。选项 -n 指定间隔，-d 高亮显示两次输出之间变化的部分，非常醒目。它相当于把"手动反复敲同一条命令"自动化了，观察实时变化的场景特别实用。按 Ctrl+C 退出。',
    options: [
      CommandOption('-n <秒>', '指定刷新间隔，如 -n 1'),
      CommandOption('-d, --differences', '高亮显示变化的部分'),
      CommandOption('-t', '不显示标题栏'),
      CommandOption('-g', '两次变化时退出'),
    ],
    examples: [
      CommandExample('watch df -h', '每 2 秒刷新磁盘空间'),
      CommandExample('watch -n 1 date', '每秒刷新时间'),
      CommandExample('watch -d "netstat -t"', '高亮网络连接的变化'),
    ],
  ),
  LinuxCommand(
    name: 'time',
    category: CategoryId.process,
    function: '统计命令执行耗时',
    basicUsage:
        'time 在命令执行结束后报告它消耗的资源，输出三类时间：real（真实经过的墙钟时间）、user（进程在用户态消耗的 CPU 时间）、sys（在内核态消耗的 CPU 时间）。user 和 sys 之和是纯 CPU 时间，real 是实际等待时间；如果 real 远大于 user+sys，说明命令大量时间在等待 IO 或网络。time 是性能分析的基础工具，用来量化"这条命令到底快不快"。注意 shell 内建的 time 和 /usr/bin/time 是两回事，后者功能更丰富（-v 显示更多统计）。',
    options: [
      CommandOption('（内建无选项）', 'time command 输出三类耗时'),
      CommandOption('-v', '（外部 /usr/bin/time）详细统计'),
      CommandOption('-o <文件>', '（外部）结果写入文件'),
    ],
    examples: [
      CommandExample('time ls -R /', '统计递归列目录的耗时'),
      CommandExample('time ./compile.sh', '统计编译耗时'),
      CommandExample('/usr/bin/time -v curl example.com', '查看详细资源统计'),
    ],
  ),
  LinuxCommand(
    name: 'timeout',
    category: CategoryId.process,
    function: '限制命令运行的最长时间',
    basicUsage:
        'timeout 让命令运行超过指定时长后自动终止，防止某个命令无限挂起。用法 timeout 秒数 command，例如 timeout 10 curl url 让请求最多跑 10 秒。时间支持 s/m/h/d 后缀。-k 指定发送 KILL 前的宽限期，-s 指定发送的信号（默认 SIGTERM）。脚本里调用可能卡死的外部命令时，timeout 是必备的保险。',
    options: [
      CommandOption('-k <时间>', 'TERM 后再等多久发 KILL'),
      CommandOption('-s <信号>', '指定超时后发送的信号'),
      CommandOption('-v, --verbose', '超时终止时打印提示'),
    ],
    examples: [
      CommandExample('timeout 10 curl example.com', '最多允许请求 10 秒'),
      CommandExample('timeout 5m ./script.sh', '限制脚本最多跑 5 分钟'),
      CommandExample('timeout -k 5 30 ./job', '30 秒超时，再等 5 秒强杀'),
    ],
  ),
  LinuxCommand(
    name: 'sleep',
    category: CategoryId.process,
    function: '暂停执行指定的时间',
    basicUsage:
        'sleep 让当前进程暂停指定的时间，然后继续。时间默认以秒为单位，也可以加后缀：s 秒、m 分钟、h 小时、d 天，还支持小数（sleep 0.5）。它看似简单，却是脚本里的重要工具：等待某个服务启动、制造测试间隔、控制循环节奏（while 循环里 sleep 1 就是每秒执行一次）。sleep 也常用于给异步操作留出缓冲时间。',
    options: [
      CommandOption('NUMBER[SUFFIX]', '时间及单位，如 5、2m、1.5s'),
    ],
    examples: [
      CommandExample('sleep 5', '暂停 5 秒'),
      CommandExample('sleep 2m', '暂停 2 分钟'),
      CommandExample('while true; do echo hi; sleep 1; done', '每秒循环执行'),
    ],
  ),
  LinuxCommand(
    name: 'wait',
    category: CategoryId.process,
    function: '等待后台进程结束',
    basicUsage:
        'wait 是 shell 内建命令，让脚本等待指定的后台进程或所有后台任务执行完毕后再继续。不带参数时等待当前 shell 的所有后台任务；wait PID 等待特定进程。这在需要并行启动多个任务、全部完成后才能继续的脚本里非常关键：先 cmd1 & cmd2 & 并行跑，再 wait 等待它们都结束，最后做汇总。wait 返回最后一个等待进程的退出状态。',
    options: [
      CommandOption('wait [PID]', '等待指定后台进程结束'),
      CommandOption('wait', '等待所有后台任务结束'),
    ],
    examples: [
      CommandExample('cmd1 & cmd2 & wait', '并行执行后等待全部完成'),
      CommandExample('long_task & wait \$!', '等待刚启动的后台任务'),
    ],
  ),
];
