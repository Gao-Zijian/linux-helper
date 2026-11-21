import '../models/command.dart';

/// 系统服务命令
const List<LinuxCommand> serviceCommands = [
  LinuxCommand(
    name: 'systemctl',
    category: CategoryId.service,
    function: '管理 systemd 服务',
    basicUsage:
        'systemctl 是 systemd 的核心管理命令，用于控制服务（service）、查看系统状态、管理启动项等，是现代 Linux 发行版的标配。最常用的操作是管理服务：systemctl start nginx 启动、stop 停止、restart 重启、status 查看状态、enable 设置开机自启、disable 取消自启、reload 重载配置。systemctl status 服务名 会显示服务的运行状态、最近日志、进程信息，是排查服务问题的第一入口。systemctl list-units 列出所有单元，systemctl 不带参数则进入状态概览。systemd 取代了老式的 SysV init 和 service 命令，是理解现代 Linux 启动和服务管理的关键。',
    options: [
      CommandOption('start/stop/restart <服务>', '启动/停止/重启服务'),
      CommandOption('status <服务>', '查看服务状态'),
      CommandOption('enable/disable <服务>', '设置/取消开机自启'),
      CommandOption('reload <服务>', '重载配置'),
      CommandOption('is-enabled <服务>', '查看是否开机自启'),
      CommandOption('list-units', '列出所有单元'),
      CommandOption('list-unit-files', '列出所有单元文件'),
      CommandOption('mask/unmask <服务>', '屏蔽/解除屏蔽服务'),
      CommandOption('daemon-reload', '重载 systemd 配置'),
    ],
    examples: [
      CommandExample('sudo systemctl start nginx', '启动 nginx'),
      CommandExample('sudo systemctl enable nginx', '设置开机自启'),
      CommandExample('systemctl status nginx', '查看服务状态'),
      CommandExample('systemctl is-enabled nginx', '查看是否开机自启'),
      CommandExample('sudo systemctl restart sshd', '重启 ssh 服务'),
      CommandExample('sudo systemctl reload nginx', '重载 nginx 配置'),
      CommandExample('systemctl list-units --type=service', '列出所有服务'),
      CommandExample('systemctl list-units --type=service --state=running', '列出运行中的服务'),
      CommandExample('sudo systemctl daemon-reload', '重载 systemd 配置'),
    ],
  ),
  LinuxCommand(
    name: 'service',
    category: CategoryId.service,
    function: '管理 SysV 风格服务（兼容层）',
    basicUsage:
        'service 是管理 SysV init 风格服务的命令，在现代 systemd 系统上大多作为 systemctl 的兼容包装存在。service nginx start/stop/restart/status 管理服务，service --status-all 列出所有服务状态。它的历史比 systemd 更悠久，语法对新手更友好（service nginx restart 比 systemctl restart nginx 更口语化）。在 systemd 系统上，service 命令最终仍会转发给 systemctl，两者可以互换使用，但写新脚本时建议直接用 systemctl。',
    options: [
      CommandOption('<服务> start/stop/restart', '管理服务'),
      CommandOption('<服务> status', '查看状态'),
      CommandOption('--status-all', '列出所有服务状态'),
    ],
    examples: [
      CommandExample('sudo service nginx restart', '重启 nginx'),
      CommandExample('service --status-all', '查看所有服务'),
    ],
  ),
  LinuxCommand(
    name: 'journalctl',
    category: CategoryId.service,
    function: '查看 systemd 日志',
    basicUsage:
        'journalctl 查看 systemd 的 journal 日志，它汇总了内核、服务、启动过程的所有日志，是 systemd 时代排查问题的核心工具。常用用法：journalctl 直接看全部日志（通常需 root），journalctl -u nginx 看某个服务的日志，journalctl -f 实时跟踪（类似 tail -f），journalctl -b 看本次启动以来的日志，journalctl --since "1 hour ago" 按时间过滤，journalctl -p err 只看错误级别以上，journalctl -k 看内核日志。它取代了传统上分散在各文件里的 syslog，把日志集中管理，支持强大的过滤和分页。',
    options: [
      CommandOption('-u <服务>', '查看指定服务日志'),
      CommandOption('-f, --follow', '实时跟踪'),
      CommandOption('-b', '本次启动以来的日志'),
      CommandOption('--since <时间>', '按时间过滤'),
      CommandOption('-p <级别>', '按优先级过滤，如 err'),
      CommandOption('-k', '内核日志'),
    ],
    examples: [
      CommandExample('sudo journalctl -u nginx', '查看 nginx 日志'),
      CommandExample('sudo journalctl -f', '实时跟踪系统日志'),
      CommandExample('sudo journalctl -b', '查看本次启动以来的日志'),
      CommandExample('sudo journalctl --since "1 hour ago"', '看最近一小时日志'),
      CommandExample('sudo journalctl -p err', '只看错误日志'),
      CommandExample('sudo journalctl -k', '查看内核日志'),
    ],
  ),
  LinuxCommand(
    name: 'shutdown',
    category: CategoryId.service,
    function: '关机或重启系统',
    basicUsage:
        'shutdown 以安全的方式关闭或重启系统，会通知所有登录用户、停止服务、同步磁盘。shutdown -h now 立即关机，shutdown -r now 立即重启，shutdown -h +10 10 分钟后关机，shutdown -h 23:00 在指定时间关机，shutdown -c 取消已计划的关机。它比直接断电优雅得多，是管理多用户服务器时"礼貌"的关机方式。reboot 和 poweroff 是它的快捷等价命令。',
    options: [
      CommandOption('-h', '关机（halt）'),
      CommandOption('-r', '重启'),
      CommandOption('now / +分钟 / 时间', '立即 / 延时 / 定时'),
      CommandOption('-c', '取消计划'),
    ],
    examples: [
      CommandExample('sudo shutdown -h now', '立即关机'),
      CommandExample('sudo shutdown -r now', '立即重启'),
      CommandExample('sudo shutdown -h +10', '10 分钟后关机'),
      CommandExample('sudo shutdown -c', '取消关机'),
    ],
  ),
  LinuxCommand(
    name: 'reboot',
    category: CategoryId.service,
    function: '重启系统',
    basicUsage:
        'reboot 立即重启系统，等价于 shutdown -r now。它会正常终止所有进程、卸载文件系统后重新启动。在安装新内核、修改了系统级配置、或系统异常需要重启时使用。加 -f 可强制立即重启（跳过正常的关机流程，一般不建议）。',
    options: [
      CommandOption('-f', '强制重启'),
    ],
    examples: [
      CommandExample('sudo reboot', '重启系统'),
    ],
  ),
  LinuxCommand(
    name: 'poweroff',
    category: CategoryId.service,
    function: '关闭系统电源',
    basicUsage:
        'poweroff 立即关闭系统并切断电源，等价于 shutdown -h now 或 halt -p。它和 halt 的区别在于：halt 传统上只停止系统但不一定断电，poweroff 会请求硬件断电。在现代 systemd 系统上，poweroff、halt、reboot、shutdown 最终都汇聚到 systemd 的统一处理流程。',
    options: [
      CommandOption('-f', '强制关机'),
    ],
    examples: [
      CommandExample('sudo poweroff', '关闭系统'),
    ],
  ),
  LinuxCommand(
    name: 'halt',
    category: CategoryId.service,
    function: '停止系统运行',
    basicUsage:
        'halt 停止系统运行（停机），但不一定切断电源。历史上 halt 用于"停止 CPU、但机器还通着电"的场景，poweroff 则进一步断电。现代 Linux 里 halt、poweroff、reboot 都指向 systemd，行为基本统一，日常用 shutdown 或 reboot 即可。',
    options: [
      CommandOption('-p', '停机后断电'),
    ],
    examples: [
      CommandExample('sudo halt', '停止系统'),
    ],
  ),
  LinuxCommand(
    name: 'init',
    category: CategoryId.service,
    function: '切换运行级别',
    basicUsage:
        'init 是 SysV 风格的进程，是系统启动后的第一个进程（PID 1），也用来切换运行级别（runlevel）。运行级别是传统 Unix 对系统状态的定义：0 关机、1 单用户模式（维护）、3 多用户文本模式、5 图形模式、6 重启。init 3 切到文本模式，init 6 重启，init 0 关机。在 systemd 时代，运行级别的概念被 target 取代（multi-user.target 对应 3，graphical.target 对应 5），init 命令大多只作兼容保留，但理解运行级别对阅读老系统和历史资料仍很重要。',
    options: [
      CommandOption('0-6', '切换到对应运行级别'),
    ],
    examples: [
      CommandExample('sudo init 6', '重启系统'),
      CommandExample('sudo init 0', '关机'),
      CommandExample('sudo init 3', '切换到文本模式'),
    ],
  ),
  LinuxCommand(
    name: 'runlevel',
    category: CategoryId.service,
    function: '查看当前运行级别',
    basicUsage:
        'runlevel 显示系统的当前运行级别和上一个运行级别，输出形如 "N 5"（N 表示从未切换过，5 是当前级别）。它是老式 SysV init 时代的工具，用于确认系统处于哪个运行级别（3 文本、5 图形等）。在 systemd 系统上它的输出已不完全准确，现代等价做法是查看 systemctl get-default 或 who -r。',
    options: [
      CommandOption('（无参数）', '显示当前和上一个运行级别'),
    ],
    examples: [
      CommandExample('runlevel', '查看当前运行级别'),
    ],
  ),
  LinuxCommand(
    name: 'crontab',
    category: CategoryId.service,
    function: '管理定时任务',
    basicUsage:
        'crontab 管理 cron 定时任务，让你在指定的时间自动执行命令，是 Linux 任务调度的基石。crontab -e 编辑当前用户的定时任务表，crontab -l 列出已有任务，crontab -r 删除。任务格式是"分 时 日 月 星期 命令"，五个时间字段用空格分隔，* 表示任意，例如 0 2 * * * backup.sh 表示每天凌晨 2 点执行，*/5 * * * * 表示每 5 分钟执行。cron 守护进程每分钟检查一次任务表，判断是否有到点的任务。定时备份、日志清理、定期同步等自动化场景都靠它。',
    options: [
      CommandOption('-e', '编辑任务表'),
      CommandOption('-l', '列出任务'),
      CommandOption('-r', '删除任务表'),
      CommandOption('-u <用户>', '操作指定用户的任务'),
    ],
    examples: [
      CommandExample('crontab -e', '编辑定时任务'),
      CommandExample('crontab -l', '查看已有任务'),
      CommandExample('0 2 * * * /path/backup.sh', '每天凌晨 2 点备份'),
      CommandExample('*/5 * * * * /path/check.sh', '每 5 分钟执行一次'),
      CommandExample('0 * * * * /path/hourly.sh', '每小时整点执行'),
      CommandExample('@reboot /path/start.sh', '开机自动执行'),
    ],
  ),
  LinuxCommand(
    name: 'at',
    category: CategoryId.service,
    function: '在指定时间执行一次性任务',
    basicUsage:
        'at 安排一个命令在指定的未来时间执行一次，是 cron 的一次性补充（cron 是周期性的）。用法 at 14:30 后输入要执行的命令，Ctrl+D 结束；也可以 echo "command" | at now + 1 hour 直接管道传入。atq 列出待执行的任务，atrm 删除任务。时间表达很灵活，支持 at 10pm、at now + 30 minutes、at tomorrow 等。它适合"过一会儿提醒我"、"延迟执行"这类一次性需求。',
    options: [
      CommandOption('at <时间>', '安排一次性任务'),
      CommandOption('atq', '列出待执行任务'),
      CommandOption('atrm <编号>', '删除任务'),
    ],
    examples: [
      CommandExample('echo "shutdown -h now" | at 23:00', '定时关机'),
      CommandExample('at now + 1 hour', '一小时后执行命令'),
      CommandExample('atq', '查看待执行任务'),
    ],
  ),
  LinuxCommand(
    name: 'systemd-analyze',
    category: CategoryId.service,
    function: '分析系统启动性能',
    basicUsage:
        'systemd-analyze 分析 systemd 的启动过程，找出系统启动耗时在哪里。systemd-analyze 直接显示总启动时间（内核 + 用户空间），systemd-analyze blame 列出各个服务启动耗时排行（谁拖慢了启动），systemd-analyze critical-chain 显示关键路径上的启动依赖链，systemd-analyze time 分解各阶段耗时。优化开机速度、排查"为什么启动这么慢"时，它是利器。',
    options: [
      CommandOption('blame', '按耗时排序各服务'),
      CommandOption('critical-chain', '显示关键依赖链'),
      CommandOption('time', '分解启动各阶段耗时'),
    ],
    examples: [
      CommandExample('systemd-analyze', '查看启动总耗时'),
      CommandExample('systemd-analyze blame', '查看各服务耗时排行'),
      CommandExample('systemd-analyze critical-chain', '查看启动关键路径'),
    ],
  ),
];
