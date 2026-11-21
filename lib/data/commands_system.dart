import '../models/command.dart';

/// 系统信息命令
const List<LinuxCommand> systemCommands = [
  LinuxCommand(
    name: 'uname',
    category: CategoryId.system,
    function: '显示系统内核信息',
    basicUsage:
        'uname 是 unix name 的缩写，用来显示当前系统的信息，最经典也最常见的用法是 uname -a，一口气输出内核名、主机名、内核版本号、硬件架构、操作系统等全部信息。单独执行 uname 默认只显示内核名称（如 Linux）。各选项对应不同字段：-s 内核名、-n 主机名、-r 内核版本（release）、-v 内核编译版本、-m 机器硬件架构（如 x86_64、aarch64）、-p 处理器类型、-i 硬件平台、-o 操作系统。写脚本判断系统架构时，uname -m 是标准做法，很多安装脚本靠它决定下载 x86 还是 arm 的二进制包。',
    options: [
      CommandOption('-a, --all', '显示全部信息'),
      CommandOption('-s, --kernel-name', '内核名称'),
      CommandOption('-n, --nodename', '主机名'),
      CommandOption('-r, --kernel-release', '内核版本'),
      CommandOption('-m, --machine', '硬件架构'),
      CommandOption('-o, --operating-system', '操作系统'),
    ],
    examples: [
      CommandExample('uname -a', '查看完整系统信息'),
      CommandExample('uname -r', '只查看内核版本'),
      CommandExample('uname -m', '查看硬件架构'),
      CommandExample('uname -srm', '查看内核名、版本和架构'),
    ],
  ),
  LinuxCommand(
    name: 'hostname',
    category: CategoryId.system,
    function: '显示或设置主机名',
    basicUsage:
        'hostname 显示或设置系统的主机名（网络上的机器标识）。不带参数时打印当前主机名，hostname 新名字 可以临时修改主机名（重启后失效），持久化修改则需要编辑 /etc/hostname 文件或用 hostnamectl set-hostname。选项 -i 显示主机名对应的 IP 地址，-I 显示所有非回环 IP 地址，-f 显示完整限定域名（FQDN），-s 只显示短主机名（去掉域名部分）。在多机服务器环境里，确认自己连到了哪台机器时 hostname 是最快的检查。',
    options: [
      CommandOption('-i, --ip-address', '显示主机名对应的 IP'),
      CommandOption('-I, --all-ip-addresses', '显示所有非回环 IP'),
      CommandOption('-f, --fqdn', '显示完整域名'),
      CommandOption('-s, --short', '只显示短主机名'),
    ],
    examples: [
      CommandExample('hostname', '查看当前主机名'),
      CommandExample('hostname -I', '查看本机所有 IP 地址'),
      CommandExample('hostname -f', '查看完整域名'),
    ],
  ),
  LinuxCommand(
    name: 'uptime',
    category: CategoryId.system,
    function: '显示系统运行时间和负载',
    basicUsage:
        'uptime 显示系统已经连续运行了多长时间，同时给出当前时间、登录用户数和过去 1 分钟、5 分钟、15 分钟的平均负载（load average）。负载是衡量系统繁忙程度的关键指标：大致可以理解为"等待运行的进程平均数"，数字和 CPU 核数对比——单核机器负载 1.0 意味着满载，多核则要除以核数。uptime 是排查"系统为什么变卡"的第一眼：如果负载远高于核数，说明有进程在排队。它的历史可以追溯到早期 Unix，是最古老的系统诊断命令之一。',
    options: [
      CommandOption('-p, --pretty', '以更友好的格式显示运行时长'),
      CommandOption('-s, --since', '显示系统启动的时间点'),
    ],
    examples: [
      CommandExample('uptime', '查看运行时长和负载'),
      CommandExample('uptime -p', '只显示"已运行 X 小时"'),
      CommandExample('uptime -s', '查看系统启动时间'),
      CommandExample('watch -n 1 uptime', '每秒刷新负载和运行时长'),
    ],
  ),
  LinuxCommand(
    name: 'date',
    category: CategoryId.system,
    function: '显示或设置系统日期时间',
    basicUsage:
        'date 显示当前的日期和时间，也能设置系统时间（需要权限）。它的强大之处在于输出格式完全自定义，用 + 号加格式串控制，例如 date +%Y-%m-%d 输出 2024-01-15 这样的标准日期，%H:%M:%S 输出时分秒，%A 星期几，%s 是 Unix 时间戳。写日志、给文件命名、记录脚本执行时间都离不开它。date -d 还能解析和计算时间，date -d "yesterday" 显示昨天，date -d "+1 week" 显示一周后，这对脚本里做日期运算非常方便。设置时间用 date -s "2024-01-15 10:30:00"，现代系统更推荐用 timedatectl。',
    options: [
      CommandOption('+%Y-%m-%d', '自定义格式输出日期'),
      CommandOption('+%H:%M:%S', '输出时分秒'),
      CommandOption('+%s', '输出 Unix 时间戳'),
      CommandOption('-d <字符串>', '解析或计算时间，如 -d "yesterday"'),
      CommandOption('-s <字符串>', '设置系统时间'),
      CommandOption('-u, --utc', '以 UTC 时间显示'),
    ],
    examples: [
      CommandExample('date', '显示当前日期时间'),
      CommandExample('date +%Y-%m-%d', '输出标准格式日期'),
      CommandExample('date "+%Y-%m-%d %H:%M:%S"', '输出完整日期时间'),
      CommandExample('date +%s', '输出当前 Unix 时间戳'),
      CommandExample('date +%A', '输出星期几'),
      CommandExample('date -d "2 days ago"', '计算两天前的日期'),
      CommandExample('date -d "@1600000000"', '把时间戳转成日期'),
      CommandExample('date -u', '以 UTC 时间显示'),
    ],
  ),
  LinuxCommand(
    name: 'cal',
    category: CategoryId.system,
    function: '显示日历',
    basicUsage:
        'cal 打印日历，不带参数显示当前月份的月历，当前日期会被高亮标出。cal 2024 显示 2024 年整年日历，cal 3 2024 显示 2024 年 3 月，cal -3 显示上个月、本月、下个月三个月。-y 显示整年，-j 用一年中的第几天（儒略日）标注日期。它是终端里快速查日期、查星期几的小工具，简洁直观，也是 Unix 最早的一批实用程序之一。',
    options: [
      CommandOption('-3', '显示前后三个月'),
      CommandOption('-y', '显示整年日历'),
      CommandOption('-j', '以儒略日编号显示'),
      CommandOption('-m', '以周一起始'),
    ],
    examples: [
      CommandExample('cal', '显示本月日历'),
      CommandExample('cal 2024', '显示 2024 年全年日历'),
      CommandExample('cal -3', '显示前后三个月的日历'),
    ],
  ),
  LinuxCommand(
    name: 'who',
    category: CategoryId.system,
    function: '显示当前登录的用户',
    basicUsage:
        'who 列出当前登录到系统的所有用户及其登录信息：用户名、登录终端（tty/pts）、登录时间和来源 IP。它读取 /var/run/utmp 文件，是检查"现在有谁在系统上"的标准工具。输出里 pts/0 这类表示远程伪终端会话，tty1 等表示本地控制台。who 配合选项能提供更多信息：-b 系统最后启动时间，-r 当前运行级别，-q 只显示用户数和用户名清单。它和 w 的区别在于 w 还额外显示每个用户在做什么。',
    options: [
      CommandOption('-b', '显示系统最后启动时间'),
      CommandOption('-r', '显示当前运行级别'),
      CommandOption('-q', '只显示用户数和用户名'),
      CommandOption('-H', '显示表头'),
    ],
    examples: [
      CommandExample('who', '查看当前登录的用户'),
      CommandExample('who -b', '查看系统启动时间'),
      CommandExample('who -q', '统计登录用户数'),
    ],
  ),
  LinuxCommand(
    name: 'whoami',
    category: CategoryId.system,
    function: '显示当前有效用户名',
    basicUsage:
        'whoami 打印当前会话的"有效用户"名字，回答"我现在到底是谁"的问题。它和 id -un 等价，但比 who am i 更可靠——后者在 sudo 之后可能显示错误。当你频繁 su 或 sudo 切换身份、在脚本里需要知道当前身份时，whoami 是最直接的确认方式。它显示的是有效用户 ID 对应的名字，即 sudo 之后 whoami 会显示 root 而非原用户。',
    options: [
      CommandOption('（无常用选项）', '直接输出当前用户名'),
    ],
    examples: [
      CommandExample('whoami', '查看当前用户'),
      CommandExample('sudo whoami', 'sudo 后确认身份（显示 root）'),
    ],
  ),
  LinuxCommand(
    name: 'id',
    category: CategoryId.system,
    function: '显示用户的 UID、GID 和所属组',
    basicUsage:
        'id 显示用户的身份信息：用户 ID（UID）、组 ID（GID）以及所属的所有组。不带参数时显示当前用户的信息，id 用户名 则查看指定用户。输出形如 uid=1000(user) gid=1000(user) groups=1000(user),27(sudo)，其中 groups 列出该用户所属的全部附加组，这在排查"用户为什么访问不了某文件"时很关键——文件权限是按组判断的，用户所在的任何一个组拥有权限即可。-u 只显示 UID，-g 只显示 GID，-G 显示所有组 ID，-n 配合它们显示名字而非数字。写脚本检查权限、或者 sudo 后确认身份时常用。',
    options: [
      CommandOption('-u', '只显示用户 ID'),
      CommandOption('-g', '只显示主组 ID'),
      CommandOption('-G', '显示所有组 ID'),
      CommandOption('-n', '显示名字而非数字'),
    ],
    examples: [
      CommandExample('id', '查看当前用户的完整身份信息'),
      CommandExample('id www-data', '查看指定用户的 uid 和组'),
      CommandExample('id -u', '只输出当前用户的 UID'),
      CommandExample('id -nG', '列出当前用户所属的所有组名'),
    ],
  ),
  LinuxCommand(
    name: 'w',
    category: CategoryId.system,
    function: '显示登录用户及其活动',
    basicUsage:
        'w 是 who 的增强版，除了列出登录用户，还显示他们当前正在运行的命令、登录时间、空闲时长和系统负载。第一行是 uptime 的输出，之后每个用户一行，最后一列 WHAT 显示该用户正在执行的命令。w 是管理员快速了解"谁在系统上干什么"的一站式工具。选项 -h 隐藏表头，-s 精简输出，-f 显示来源。',
    options: [
      CommandOption('-h', '不显示表头'),
      CommandOption('-s', '精简输出'),
      CommandOption('-f', '显示登录来源'),
    ],
    examples: [
      CommandExample('w', '查看登录用户及其活动'),
      CommandExample('w -s', '精简查看用户活动'),
    ],
  ),
  LinuxCommand(
    name: 'last',
    category: CategoryId.system,
    function: '查看历史登录记录',
    basicUsage:
        'last 读取 /var/log/wtmp 文件，倒序显示系统的历史登录记录：谁在什么时间从哪登录、何时登出、会话持续多久。它还能显示系统重启记录（行首是 reboot）。last 是排查"有没有可疑登录"、追踪用户登录习惯、审计系统使用情况的重要工具。last -n 10 只看最近 10 条，last 用户名 只看某用户。相关的 lastb 读取 /var/log/btmp 显示登录失败记录，用来发现暴力破解尝试。',
    options: [
      CommandOption('-n <数量>', '只显示最近 N 条'),
      CommandOption('-a', '把主机名放到最后显示'),
      CommandOption('-x', '同时显示关机、运行级别变更记录'),
    ],
    examples: [
      CommandExample('last', '查看所有历史登录记录'),
      CommandExample('last -n 20', '查看最近 20 条登录记录'),
      CommandExample('last root', '查看 root 的登录历史'),
    ],
  ),
  LinuxCommand(
    name: 'lastb',
    category: CategoryId.system,
    function: '查看登录失败记录',
    basicUsage:
        'lastb 读取 /var/log/btmp 文件，显示登录失败的记录，也就是谁在什么时候尝试登录但失败了。这是安全审计的核心工具，能帮助发现针对 SSH 等服务的暴力破解攻击——如果看到大量来自陌生 IP 的失败尝试，说明有人正在尝试猜密码。需要 root 权限才能查看。用法和 last 类似，支持 -n 限制条数。',
    options: [
      CommandOption('-n <数量>', '只显示最近 N 条'),
      CommandOption('-a', '把主机名放到最后显示'),
    ],
    examples: [
      CommandExample('sudo lastb', '查看登录失败记录'),
      CommandExample('sudo lastb -n 20', '查看最近 20 条失败记录'),
    ],
  ),
  LinuxCommand(
    name: 'free',
    category: CategoryId.system,
    function: '显示内存使用情况',
    basicUsage:
        'free 显示系统的物理内存和交换分区（swap）的使用情况，输出总量、已用、空闲、缓存等指标。最常用的是 free -h，用人类可读的 G/M 单位显示。理解 free 的输出需要知道 Linux 的内存策略：系统会尽量用空闲内存做缓存（buffer/cache），所以"空闲"（free）很小不一定代表内存紧张，真正要看的是 available 这一列——它表示在不影响现有进程的前提下还能分配多少内存。当 available 持续很低、swap 大量使用时，才说明内存确实不够。free 是内存排查的第一站。',
    options: [
      CommandOption('-h, --human', '以人类可读单位显示'),
      CommandOption('-m', '以 MB 为单位显示'),
      CommandOption('-g', '以 GB 为单位显示'),
      CommandOption('-s <秒>', '每隔 N 秒刷新一次'),
      CommandOption('-t, --total', '显示汇总行'),
    ],
    examples: [
      CommandExample('free -h', '以可读单位查看内存使用'),
      CommandExample('free -m', '以 MB 为单位查看'),
      CommandExample('free -g', '以 GB 为单位查看'),
      CommandExample('free -h --total', '查看内存并显示汇总'),
      CommandExample('free -h -s 2', '每 2 秒刷新内存状态'),
    ],
  ),
  LinuxCommand(
    name: 'lsblk',
    category: CategoryId.system,
    function: '列出块设备（磁盘、分区）信息',
    basicUsage:
        'lsblk 是 list block devices 的缩写，以树状结构列出系统的块设备：磁盘（如 sda）、分区（sda1、sda2）、逻辑卷、以及它们之间的挂载关系。输出包含设备名、大小、类型、挂载点等，是了解磁盘布局的最直观工具。lsblk -f 额外显示文件系统类型、UUID 和标签，lsblk -o 可自定义显示的列。相比老式 fdisk -l 的输出，lsblk 的树状视图清晰得多，是现代系统上查看磁盘结构的第一选择。',
    options: [
      CommandOption('-f, --fs', '显示文件系统类型、UUID、挂载点'),
      CommandOption('-a, --all', '显示所有设备，包括空的'),
      CommandOption('-o <列>', '自定义显示列'),
      CommandOption('-m', '显示属主和权限'),
    ],
    examples: [
      CommandExample('lsblk', '查看磁盘和分区结构'),
      CommandExample('lsblk -f', '查看文件系统类型和挂载点'),
      CommandExample('lsblk -o NAME,SIZE,TYPE,MOUNTPOINT', '自定义列查看'),
      CommandExample('lsblk -a', '查看所有设备（含空的）'),
      CommandExample('lsblk /dev/sda', '只查看指定磁盘'),
    ],
  ),
  LinuxCommand(
    name: 'lscpu',
    category: CategoryId.system,
    function: '显示 CPU 架构信息',
    basicUsage:
        'lscpu 汇总 /proc/cpuinfo 的信息，以清晰格式显示 CPU 的架构、型号、核心数、线程数、频率、缓存大小、字节序等。关键指标包括 CPU(s) 逻辑处理器总数、Core(s) per socket 每颗物理核数、Thread(s) per core 超线程数、Model name 型号、以及支持的指令集 Flags（如 avx2）。判断机器性能、确定编译优化参数、检查是否支持虚拟化（看 Flags 里的 vmx/svm）时都要用到它。',
    options: [
      CommandOption('-e', '以列表形式显示每个 CPU'),
      CommandOption('-p', '只显示在线 CPU'),
      CommandOption('-J, --json', '以 JSON 格式输出'),
    ],
    examples: [
      CommandExample('lscpu', '查看完整 CPU 信息'),
      CommandExample('lscpu | grep "Model name"', '只看 CPU 型号'),
      CommandExample('lscpu | grep -i virt', '检查是否支持虚拟化'),
    ],
  ),
  LinuxCommand(
    name: 'lsusb',
    category: CategoryId.system,
    function: '列出 USB 设备',
    basicUsage:
        'lsusb 列出系统所有 USB 总线上的设备，输出总线号、设备号、厂商 ID、产品 ID 和设备描述。它读取 USB 设备数据库，能把十六进制的 ID 翻译成厂商和产品名（如 Realtek、Logitech）。-t 以树状显示 USB 设备的层级关系，-v 显示详尽信息，-s 按总线号:设备号精确查询。排查 USB 设备是否被识别、驱动是否加载、插拔 U 盘后系统是否看到它时，lsusb 是第一手情报。',
    options: [
      CommandOption('-t', '以树状结构显示'),
      CommandOption('-v, --verbose', '显示详细信息'),
      CommandOption('-s <总线:设备>', '精确查询指定设备'),
      CommandOption('-d <厂商:产品>', '按 ID 过滤'),
    ],
    examples: [
      CommandExample('lsusb', '列出所有 USB 设备'),
      CommandExample('lsusb -t', '树状查看 USB 设备层级'),
      CommandExample('lsusb -v', '查看 USB 设备详细信息'),
    ],
  ),
  LinuxCommand(
    name: 'lspci',
    category: CategoryId.system,
    function: '列出 PCI 设备',
    basicUsage:
        'lspci 列出系统所有 PCI/PCIe 总线上的设备，包括显卡、网卡、声卡、NVMe 硬盘、USB 控制器等。输出含设备地址、厂商、型号，-v 显示更详细信息，-k 显示每个设备由哪个内核驱动接管（drivers），-nn 同时显示数字的厂商和设备 ID。排查硬件是否被正确识别、驱动是否加载时，lspci 配合 lspci -k 是标准流程。',
    options: [
      CommandOption('-v, --verbose', '显示详细信息'),
      CommandOption('-k', '显示内核驱动'),
      CommandOption('-nn', '显示数字厂商/设备 ID'),
      CommandOption('-s <地址>', '精确查询指定设备'),
    ],
    examples: [
      CommandExample('lspci', '列出所有 PCI 设备'),
      CommandExample('lspci -k', '查看设备及对应驱动'),
      CommandExample('lspci | grep -i vga', '查找显卡信息'),
    ],
  ),
  LinuxCommand(
    name: 'lsmod',
    category: CategoryId.system,
    function: '列出已加载的内核模块',
    basicUsage:
        'lsmod 列出当前已加载的内核模块（驱动），输出模块名、大小和被哪些模块依赖。内核模块是 Linux 把驱动做成可插拔组件的机制，lsmod 实际是格式化 /proc/modules 的内容。排查驱动问题时，lsmod | grep 模块名 能确认某个驱动有没有加载。配合 modprobe 加载模块、rmmod 卸载模块、modinfo 查看模块信息，构成完整的模块管理闭环。',
    options: [
      CommandOption('（无常用选项）', '直接列出已加载模块'),
    ],
    examples: [
      CommandExample('lsmod', '列出所有已加载模块'),
      CommandExample('lsmod | grep nvidia', '检查显卡驱动是否加载'),
      CommandExample('lsmod | grep usb', '查看 USB 相关模块'),
    ],
  ),
  LinuxCommand(
    name: 'dmesg',
    category: CategoryId.system,
    function: '查看内核日志（环形缓冲）',
    basicUsage:
        'dmesg 打印内核环形缓冲区里的日志，记录系统启动过程、硬件检测、驱动加载、以及运行时的内核事件和错误。系统刚启动时硬件有没有被正确识别、磁盘 IO 报错、USB 设备插拔、网络接口状态，都能在 dmesg 里找到痕迹。dmesg 输出往往很长，常用 dmesg | tail 看末尾、dmesg | grep 关键词过滤。-T 把时间戳转成人类可读的日期时间，-w 持续跟踪新日志。现代系统里 dmesg 的内容也并入了 journalctl（journalctl -k），但 dmesg 依然是最直接的内核日志入口。',
    options: [
      CommandOption('-T', '时间戳转为可读日期'),
      CommandOption('-w, --follow', '持续输出新日志'),
      CommandOption('-H', '人类可读的输出'),
      CommandOption('-l <级别>', '按日志级别过滤'),
    ],
    examples: [
      CommandExample('dmesg | tail', '查看最近的内核日志'),
      CommandExample('dmesg | grep -i usb', '查看 USB 相关内核消息'),
      CommandExample('dmesg -T | grep -i error', '带时间查看错误日志'),
      CommandExample('dmesg -w', '持续跟踪内核日志'),
    ],
  ),
  LinuxCommand(
    name: 'hwclock',
    category: CategoryId.system,
    function: '读写硬件时钟（RTC）',
    basicUsage:
        'hwclock 读取或设置硬件时钟（Real Time Clock，主板上的 CMOS 时钟）。系统有两套时间：硬件时钟独立于操作系统、关机也走时，系统时钟则是内核维护的、开机后从硬件时钟同步而来。hwclock -r 读取硬件时钟，hwclock -w 把系统时间写回硬件时钟，hwclock -s 用硬件时钟设置系统时间。历史上还有个经典问题是 Linux 和 Windows 对硬件时钟的时区约定不同（本地时间 vs UTC），导致双系统时间错乱，需要 hwclock 或 timedatectl 统一。现代系统多由 systemd 自动同步，直接操作 hwclock 已不常见。',
    options: [
      CommandOption('-r, --show', '读取硬件时钟'),
      CommandOption('-w, --systohc', '把系统时间写入硬件时钟'),
      CommandOption('-s, --hctosys', '用硬件时钟设置系统时间'),
    ],
    examples: [
      CommandExample('hwclock -r', '读取硬件时钟'),
      CommandExample('hwclock -w', '同步系统时间到硬件时钟'),
    ],
  ),
  LinuxCommand(
    name: 'timedatectl',
    category: CategoryId.system,
    function: '管理系统日期时间和时区',
    basicUsage:
        'timedatectl 是 systemd 提供的日期时间管理工具，替代传统的 date 和 hwclock 完成时区、NTP 同步的统一管理。不带参数执行会显示当前本地时间、UTC 时间、时区、是否启用 NTP 同步等状态。list-timezones 列出所有可用时区，set-timezone Asia/Shanghai 设置时区，set-time 手动设置时间，set-ntp true 开启网络时间同步。相比零散的旧命令，timedatectl 把时间相关配置集中管理，是现代 Linux 的标准做法。',
    options: [
      CommandOption('status', '显示时间状态（默认）'),
      CommandOption('list-timezones', '列出所有时区'),
      CommandOption('set-timezone <时区>', '设置时区'),
      CommandOption('set-time <时间>', '手动设置时间'),
      CommandOption('set-ntp <true|false>', '开关网络时间同步'),
    ],
    examples: [
      CommandExample('timedatectl', '查看时间和时区状态'),
      CommandExample('timedatectl set-timezone Asia/Shanghai', '设置上海时区'),
      CommandExample('timedatectl set-ntp true', '开启网络时间同步'),
    ],
  ),
  LinuxCommand(
    name: 'hostnamectl',
    category: CategoryId.system,
    function: '查看和设置主机名',
    basicUsage:
        'hostnamectl 是 systemd 提供的工具，用来查看和设置主机名及相关的系统标识信息。不带参数执行会显示主机名、操作系统、内核、硬件、机器 ID 等信息。set-hostname 新名字 可以持久化地修改主机名（写入 /etc/hostname，重启后仍生效），这比直接用 hostname 命令的临时修改更彻底。它还支持设置"漂亮主机名"等附加属性。现代 Linux 推荐用它管理主机名。',
    options: [
      CommandOption('status', '显示主机名和系统信息（默认）'),
      CommandOption('set-hostname <名字>', '持久化设置主机名'),
      CommandOption('set-icon-name <名字>', '设置图标名'),
    ],
    examples: [
      CommandExample('hostnamectl', '查看主机名和系统信息'),
      CommandExample('sudo hostnamectl set-hostname myserver', '修改主机名'),
    ],
  ),
  LinuxCommand(
    name: 'env',
    category: CategoryId.system,
    function: '显示或设置环境变量',
    basicUsage:
        'env 不带参数时列出当前 shell 的所有环境变量（形如 KEY=VALUE），如 PATH、HOME、USER、LANG 等。它另一个重要用途是在一个干净或修改过的环境里运行命令：env VAR=value command 会临时设置变量并执行命令，env -i command 则在完全清空环境变量的情况下运行命令（常用于隔离测试）。env 还常用于查看某个脚本会用到的 PATH 是什么、排查变量是否被正确传递。与之相关的 printenv 专门打印环境变量，set 则列出 shell 变量（范围更广）。',
    options: [
      CommandOption('-i, --ignore-environment', '以空环境运行命令'),
      CommandOption('-u <变量>', '移除某个环境变量'),
      CommandOption('VAR=value', '临时设置变量并执行命令'),
    ],
    examples: [
      CommandExample('env', '列出所有环境变量'),
      CommandExample('env | grep PATH', '查看 PATH 变量'),
      CommandExample('env -i bash', '以干净环境启动 bash'),
      CommandExample('env DEBUG=1 ./app', '带临时变量运行程序'),
    ],
  ),
  LinuxCommand(
    name: 'printenv',
    category: CategoryId.system,
    function: '打印环境变量的值',
    basicUsage:
        'printenv 打印环境变量。不带参数时和 env 类似地列出所有变量；带上变量名则只打印该变量的值，例如 printenv HOME 输出 /home/user。它和 env 的区别在于功能更聚焦：只读不写，纯粹用于查看。在脚本里取变量值、调试环境配置时，printenv PATH 是最清晰的表达。注意它只显示环境变量，不含 shell 自定义变量（那些要用 echo \$VAR 或 set 查看）。',
    options: [
      CommandOption('（无常用选项）', 'printenv 变量名 打印指定变量值'),
    ],
    examples: [
      CommandExample('printenv', '列出所有环境变量'),
      CommandExample('printenv HOME', '查看 HOME 变量'),
      CommandExample('printenv PATH', '查看 PATH 变量'),
    ],
  ),
];
