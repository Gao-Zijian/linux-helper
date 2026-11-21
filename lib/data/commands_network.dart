import '../models/command.dart';

/// 网络工具命令
const List<LinuxCommand> networkCommands = [
  LinuxCommand(
    name: 'ping',
    category: CategoryId.network,
    function: '测试主机连通性',
    basicUsage:
        'ping 通过发送 ICMP 回显请求（Echo Request）并等待应答（Echo Reply）来测试到目标主机的网络连通性，是网络排障的第一把锤子。它输出每个包的往返时间（time）、TTL 和丢包统计，让你判断网络通不通、延迟高不高、稳不稳定。ping 8.8.8.8 测到公网 DNS 的连通性，ping 192.168.1.1 测网关，是定位"网断了到底是哪一段断"的标准步骤。-c 指定发包数量（否则会一直 ping 下去，需 Ctrl+C 停止），-i 指定间隔，-s 指定包大小，-W 超时时间，-f 是洪泛模式（需 root，慎用）。值得注意的是，有些服务器会禁用 ICMP 回应，所以 ping 不通不代表主机宕机，只能说明 ICMP 不通。',
    options: [
      CommandOption('-c <次数>', '发送指定数量的包后停止'),
      CommandOption('-i <秒>', '发送间隔'),
      CommandOption('-s <字节>', '指定数据包大小'),
      CommandOption('-W <秒>', '等待应答的超时时间'),
      CommandOption('-f', '洪泛模式，快速发包'),
      CommandOption('-w <秒>', '整个 ping 的总超时时间'),
      CommandOption('-q', '安静模式，只输出汇总结果'),
      CommandOption('-t <ttl>', '设置 IP 的 TTL 值'),
      CommandOption('-4 / -6', '强制使用 IPv4 / IPv6'),
    ],
    examples: [
      CommandExample('ping baidu.com', '持续 ping 直到 Ctrl+C'),
      CommandExample('ping -c 4 8.8.8.8', '发 4 个包测试连通性'),
      CommandExample('ping -c 10 -i 1 host', '每秒一个包发 10 次'),
      CommandExample('ping -c 5 -W 2 host', '发 5 个包，单包超时 2 秒'),
      CommandExample('ping -q -c 10 host', '只输出最终汇总统计'),
      CommandExample('ping -6 -c 4 ::1', '测试 IPv6 回环地址'),
    ],
  ),
  LinuxCommand(
    name: 'ifconfig',
    category: CategoryId.network,
    function: '配置或查看网络接口',
    basicUsage:
        'ifconfig 是 interface configure 的缩写，用于查看和配置网络接口，是老牌的网络工具。不带参数执行会列出所有网络接口的信息：IP 地址、子网掩码、MAC 地址、收发包统计等，常见的接口名有 eth0（有线）、wlan0（无线）、lo（回环）。它还能临时设置 IP（ifconfig eth0 192.168.1.100）、启停接口（ifconfig eth0 up/down）。虽然 ifconfig 正在被更强大的 ip 命令取代（net-tools 包已不再是默认安装），但它简单直观、资料众多，至今仍在大量脚本和老系统里使用。',
    options: [
      CommandOption('-a', '显示所有接口（含未启用的）'),
      CommandOption('<接口> up/down', '启用或停用接口'),
      CommandOption('<接口> <IP>', '临时设置 IP 地址'),
    ],
    examples: [
      CommandExample('ifconfig', '查看所有网络接口'),
      CommandExample('ifconfig eth0', '查看指定接口'),
      CommandExample('sudo ifconfig eth0 192.168.1.100', '临时设置 IP'),
      CommandExample('sudo ifconfig eth0 down', '停用接口'),
    ],
  ),
  LinuxCommand(
    name: 'ip',
    category: CategoryId.network,
    function: '查看和配置网络（iproute2 套件）',
    basicUsage:
        'ip 是 iproute2 套件里的核心命令，是现代 Linux 上替代 ifconfig、route、arp 等老命令的统一网络工具，功能强大且语法规范。它的子命令覆盖了网络配置的方方面面：ip addr 查看和设置 IP 地址（等价 ifconfig）、ip link 管理网络接口状态、ip route 查看和配置路由表、ip neigh 管理邻居（ARP）表。例如 ip addr show 查看所有地址，ip link set eth0 up 启用接口，ip route 查看路由。ip 的输出比 ifconfig 更精确，是 systemd 时代的标准做法，写新脚本和现代运维都应该优先用它。',
    options: [
      CommandOption('addr show', '查看 IP 地址'),
      CommandOption('link show', '查看接口状态'),
      CommandOption('route show', '查看路由表'),
      CommandOption('neigh show', '查看邻居（ARP）表'),
      CommandOption('link set <接口> up/down', '启用/停用接口'),
      CommandOption('addr add <IP> dev <接口>', '添加 IP 地址'),
    ],
    examples: [
      CommandExample('ip addr', '查看所有 IP 地址'),
      CommandExample('ip addr show dev eth0', '查看指定接口的地址'),
      CommandExample('ip link', '查看接口状态'),
      CommandExample('ip route', '查看路由表'),
      CommandExample('ip route get 8.8.8.8', '查看到 8.8.8.8 走哪条路由'),
      CommandExample('ip neigh', '查看邻居（ARP）表'),
      CommandExample('sudo ip link set eth0 up', '启用接口'),
    ],
  ),
  LinuxCommand(
    name: 'netstat',
    category: CategoryId.network,
    function: '查看网络连接、路由和统计',
    basicUsage:
        'netstat 是 network statistics 的缩写，能查看网络连接状态、路由表、接口统计等丰富信息。最常用的组合是 netstat -tlnp：-t 看 TCP、-l 只看出于监听状态的端口、-n 用数字显示地址和端口（不做域名解析）、-p 显示占用端口的进程名和 PID，组合起来就是"哪些服务在监听哪些端口"的完整答案。netstat -an 显示所有连接（含已建立的），netstat -s 显示协议统计。它正在被 ss 取代（两者都属于 net-tools 与 iproute2 的新旧更替），但 netstat 的选项和输出格式深入人心，仍是很多人的习惯用法。',
    options: [
      CommandOption('-a, --all', '显示所有连接'),
      CommandOption('-t, --tcp', '只显示 TCP'),
      CommandOption('-u, --udp', '只显示 UDP'),
      CommandOption('-l, --listening', '只显示监听中的'),
      CommandOption('-n, --numeric', '用数字显示地址和端口'),
      CommandOption('-p, --program', '显示进程名和 PID'),
      CommandOption('-r, --route', '显示路由表'),
      CommandOption('-s, --statistics', '显示统计信息'),
    ],
    examples: [
      CommandExample('netstat -tlnp', '查看监听中的 TCP 端口及进程'),
      CommandExample('netstat -an', '查看所有网络连接'),
      CommandExample('netstat -ant', '查看所有 TCP 连接'),
      CommandExample('netstat -s', '查看协议统计信息'),
      CommandExample('netstat -r', '查看路由表'),
      CommandExample('netstat -tlnp | grep :80', '查看 80 端口被谁占用'),
    ],
  ),
  LinuxCommand(
    name: 'ss',
    category: CategoryId.network,
    function: '查看 socket 连接信息',
    basicUsage:
        'ss 是 socket statistics 的缩写，是 netstat 的现代替代品，直接读取内核数据，速度更快、信息更全。用法和 netstat 高度相似：ss -tlnp 查看监听中的 TCP 端口及进程，ss -an 查看所有连接，ss -s 显示汇总统计。它还支持高级过滤，比如按状态过滤 ss state established 只看已建立的连接，按目标过滤 ss dst :80。在现代系统上 ss 是默认安装的（属于 iproute2），而 netstat 可能反而要额外装包，所以新环境优先用 ss。',
    options: [
      CommandOption('-a, --all', '显示所有 socket'),
      CommandOption('-t, --tcp', '只显示 TCP'),
      CommandOption('-u, --udp', '只显示 UDP'),
      CommandOption('-l, --listening', '只显示监听中的'),
      CommandOption('-n, --numeric', '数字显示地址端口'),
      CommandOption('-p, --processes', '显示进程信息'),
      CommandOption('-s, --summary', '显示统计汇总'),
    ],
    examples: [
      CommandExample('ss -tlnp', '查看监听中的 TCP 端口'),
      CommandExample('ss -an', '查看所有连接'),
      CommandExample('ss -ant', '查看所有 TCP 连接'),
      CommandExample('ss -u', '查看所有 UDP 连接'),
      CommandExample('ss -s', '查看 socket 统计汇总'),
      CommandExample('ss state established', '只看已建立的连接'),
    ],
  ),
  LinuxCommand(
    name: 'traceroute',
    category: CategoryId.network,
    function: '追踪数据包经过的路由路径',
    basicUsage:
        'traceroute 追踪数据包从本机到目标主机所经过的每一跳路由（中间经过的路由器），并测量每一跳的往返延迟。它利用 IP 头的 TTL 字段实现：逐跳递增 TTL，每一跳路由器收到 TTL 过期的包就会回一个 ICMP 超时消息，从而暴露自己的地址。traceroute 的输出是一行一个跃点，能看到数据包绕了哪些节点、在哪一跳开始变慢或丢包，是定位跨网段网络故障（尤其跨国访问慢）的利器。tracepath 是它的轻量变体，功能类似但无需 root。',
    options: [
      CommandOption('-n', '不解析域名，直接用 IP 显示'),
      CommandOption('-m <跳数>', '设置最大跳数'),
      CommandOption('-w <秒>', '设置等待超时'),
      CommandOption('-q <数量>', '每跳发包数量'),
    ],
    examples: [
      CommandExample('traceroute baidu.com', '追踪到目标的路由'),
      CommandExample('traceroute -n 8.8.8.8', '数字显示每跳 IP'),
      CommandExample('traceroute -m 20 host', '最多追踪 20 跳'),
    ],
  ),
  LinuxCommand(
    name: 'tracepath',
    category: CategoryId.network,
    function: '追踪路径并探测 MTU',
    basicUsage:
        'tracepath 是 traceroute 的简化版本，功能类似——追踪到目标的每一跳路由，但它额外会探测路径上的最大传输单元（MTU），这能帮助发现因 MTU 不匹配导致的"大包传不过去"问题。tracepath 不需要 root 权限就能运行，是普通用户快速做路径追踪的方便选择。',
    options: [
      CommandOption('-n', '不解析域名'),
      CommandOption('-m <跳数>', '设置最大跳数'),
    ],
    examples: [
      CommandExample('tracepath baidu.com', '追踪路径并探测 MTU'),
      CommandExample('tracepath -n 8.8.8.8', '数字显示每跳'),
    ],
  ),
  LinuxCommand(
    name: 'nslookup',
    category: CategoryId.network,
    function: '查询 DNS 记录',
    basicUsage:
        'nslookup 是经典的 DNS 查询工具，把域名解析成 IP 地址（正向解析）或反过来（反向解析）。用法 nslookup baidu.com 直接查询该域名对应的 IP，它默认使用系统配置的 DNS 服务器。也可以指定 DNS 服务器查询：nslookup baidu.com 8.8.8.8 表示用 8.8.8.8 来查。nslookup 还能进入交互模式，查 MX 邮件记录、NS 域名服务器等。它虽然被 dig 和 host 超越，但因简单和历史悠久仍广泛使用。',
    options: [
      CommandOption('-type=<类型>', '查询指定记录类型，如 MX、NS、TXT'),
      CommandOption('域名 [DNS服务器]', '指定域名和 DNS 服务器'),
    ],
    examples: [
      CommandExample('nslookup baidu.com', '查询域名对应的 IP'),
      CommandExample('nslookup baidu.com 8.8.8.8', '用指定 DNS 服务器查询'),
      CommandExample('nslookup -type=MX gmail.com', '查询邮件交换记录'),
    ],
  ),
  LinuxCommand(
    name: 'dig',
    category: CategoryId.network,
    function: 'DNS 诊断查询工具',
    basicUsage:
        'dig 是 domain information groper 的缩写，是功能最强大的 DNS 查询和诊断工具，输出详细、适合排障。dig baidu.com 会显示完整的 DNS 应答过程：查询的参数、返回的各条记录（A 记录、权威服务器、TTL 等）。它支持指定记录类型（dig MX baidu.com）、指定 DNS 服务器（dig @8.8.8.8 baidu.com）、反向解析（dig -x 8.8.8.8）。+short 只输出精简的结果（就一个 IP），适合脚本取用；+trace 从根服务器开始逐步追踪整个解析过程，是分析 DNS 故障的终极手段。相比 nslookup，dig 的输出更专业、更受网络工程师青睐。',
    options: [
      CommandOption('@<服务器>', '指定 DNS 服务器查询'),
      CommandOption('<类型>', '指定记录类型，如 A、MX、NS、TXT'),
      CommandOption('+short', '精简输出'),
      CommandOption('+trace', '从根服务器追踪解析过程'),
      CommandOption('-x <IP>', '反向解析'),
    ],
    examples: [
      CommandExample('dig baidu.com', '查询域名解析详情'),
      CommandExample('dig @8.8.8.8 baidu.com', '指定 DNS 服务器查询'),
      CommandExample('dig +short baidu.com', '只输出解析出的 IP'),
      CommandExample('dig MX gmail.com', '查询邮件交换记录'),
      CommandExample('dig NS baidu.com', '查询域名服务器'),
      CommandExample('dig +trace baidu.com', '从根追踪完整解析过程'),
      CommandExample('dig -x 8.8.8.8', '反向解析 IP'),
    ],
  ),
  LinuxCommand(
    name: 'host',
    category: CategoryId.network,
    function: '简洁的 DNS 查询工具',
    basicUsage:
        'host 是一个简洁的 DNS 查询工具，输出比 dig 简短直观，适合快速查一个域名的 IP。host baidu.com 直接给出 A 记录，host -t MX gmail.com 查邮件记录，host 8.8.8.8 反向查域名。它的输出清爽，适合日常快速使用和脚本处理。',
    options: [
      CommandOption('-t <类型>', '指定记录类型'),
      CommandOption('-a', '查询所有记录'),
    ],
    examples: [
      CommandExample('host baidu.com', '查询域名 IP'),
      CommandExample('host -t MX gmail.com', '查询邮件记录'),
      CommandExample('host 8.8.8.8', '反向解析'),
    ],
  ),
  LinuxCommand(
    name: 'curl',
    category: CategoryId.network,
    function: '发送 HTTP 请求、传输数据',
    basicUsage:
        'curl 是 client URL 的缩写，是一个支持 HTTP、HTTPS、FTP 等众多协议的数据传输工具，被誉为"瑞士军刀"，几乎能跟任何网络服务对话。最基础的 curl https://example.com 会输出网页的 HTML 内容。它的选项极其丰富：-o 保存到文件、-O 按远程文件名保存、-I 只取响应头、-X 指定请求方法、-d 发送 POST 数据、-H 自定义请求头、-L 跟随重定向、-u 基本认证、--data-binary 发送原始数据。curl 还常被用来调试 API（curl -X POST -H "Content-Type: application/json" -d \'{"k":"v"}\' url）、测试服务响应、下载文件。它是现代开发者手边最不可或缺的命令行工具之一。',
    options: [
      CommandOption('-o <文件>', '输出保存到文件'),
      CommandOption('-O', '按远程文件名保存'),
      CommandOption('-I, --head', '只显示响应头'),
      CommandOption('-X <方法>', '指定请求方法，如 POST'),
      CommandOption('-d <数据>', '发送 POST 数据'),
      CommandOption('-H <头>', '自定义请求头'),
      CommandOption('-L', '跟随重定向'),
      CommandOption('-u <用户:密码>', '基本认证'),
      CommandOption('-v, --verbose', '详细输出请求与响应过程'),
      CommandOption('-A <UA>', '自定义 User-Agent'),
      CommandOption('-b <cookie>', '发送 cookie'),
      CommandOption('-k, --insecure', '跳过 SSL 证书校验'),
      CommandOption('-F <表单>', '以 multipart 表单提交'),
      CommandOption('-s, --silent', '静默模式不显示进度'),
    ],
    examples: [
      CommandExample('curl https://example.com', '获取网页内容'),
      CommandExample('curl -O https://example.com/file.zip', '下载文件'),
      CommandExample('curl -o name.zip https://example.com/f.zip', '下载并重命名'),
      CommandExample('curl -I https://example.com', '查看响应头'),
      CommandExample('curl -L https://short.url', '跟随重定向'),
      CommandExample('curl -X POST -d "a=1" url', '发送 POST 请求'),
      CommandExample('curl -H "Content-Type: application/json" -d \'{"k":"v"}\' url', '发送 JSON 数据'),
      CommandExample('curl -H "Authorization: Bearer x" url', '带认证头请求'),
      CommandExample('curl -u user:pass https://example.com', '基本认证请求'),
      CommandExample('curl -v https://example.com', '查看完整请求响应过程'),
      CommandExample('curl -A "Mozilla/5.0" https://example.com', '伪装 User-Agent'),
    ],
  ),
  LinuxCommand(
    name: 'wget',
    category: CategoryId.network,
    function: '下载文件或递归抓取网站',
    basicUsage:
        'wget 是一个专注下载的命令行工具，支持 HTTP/HTTPS/FTP，特点是稳定、支持断点续传和递归下载。wget URL 直接下载文件，-c 断点续传（网络中断后接着下），-O 指定输出文件名，-b 后台下载，-r 递归下载整站，-P 指定保存目录，--limit-rate 限速。批量下载一组 URL 时可以用 -i 读取文件列表。wget 和 curl 的区别在于：curl 是通用数据传输工具、以输出到标准输出为主，wget 则专注"把文件存到磁盘"，且断点续传和递归抓站是它的强项。',
    options: [
      CommandOption('-O <文件>', '指定输出文件名'),
      CommandOption('-c, --continue', '断点续传'),
      CommandOption('-b, --background', '后台下载'),
      CommandOption('-r, --recursive', '递归下载'),
      CommandOption('-P <目录>', '保存到指定目录'),
      CommandOption('-i <文件>', '从文件读取 URL 列表'),
      CommandOption('--limit-rate=<速率>', '限速下载'),
    ],
    examples: [
      CommandExample('wget https://example.com/file.zip', '下载文件'),
      CommandExample('wget -c URL', '断点续传'),
      CommandExample('wget -O name.zip URL', '指定文件名下载'),
      CommandExample('wget -b URL', '后台下载'),
      CommandExample('wget -i urls.txt', '按文件里的 URL 列表批量下载'),
      CommandExample('wget --limit-rate=100k URL', '限速 100k 下载'),
      CommandExample('wget -r -P site/ https://example.com', '递归下载整站'),
    ],
  ),
  LinuxCommand(
    name: 'ssh',
    category: CategoryId.network,
    function: '远程登录到其它主机',
    basicUsage:
        'ssh 是 secure shell 的缩写，通过加密通道远程登录到另一台主机，是连接远程服务器的标准方式，几乎取代了不安全的 telnet。基本用法 ssh 用户名@主机，默认端口 22。首次连接会要求确认服务器的指纹（防止中间人攻击），确认后指纹存入 known_hosts。ssh 还支持端口转发（-L/-R）、执行远程命令而不进入交互（ssh host "command"）、指定私钥（-i key.pem）、指定端口（-p 2222）。它既是登录工具，也是整个 SSH 协议生态（scp、sftp、rsync 传输都基于它）的基石。公钥认证（把本地公钥放到服务器 authorized_keys）能实现免密登录，是日常运维的标准配置。',
    options: [
      CommandOption('-p <端口>', '指定端口，默认 22'),
      CommandOption('-i <私钥>', '指定身份文件（私钥）'),
      CommandOption('-L <本地:目标>', '本地端口转发'),
      CommandOption('-R <远程:目标>', '远程端口转发'),
      CommandOption('-v', '调试模式，输出连接细节'),
      CommandOption('-X', '启用 X11 转发'),
    ],
    examples: [
      CommandExample('ssh user@192.168.1.10', '登录远程主机'),
      CommandExample('ssh -p 2222 user@host', '指定端口登录'),
      CommandExample('ssh -i key.pem user@host', '用私钥登录'),
      CommandExample('ssh user@host "df -h"', '远程执行命令'),
      CommandExample('ssh -L 8080:localhost:80 user@host', '本地端口转发'),
      CommandExample('ssh -vv user@host', '调试模式查看连接细节'),
      CommandExample('ssh -o StrictHostKeyChecking=no user@host', '跳过主机指纹确认'),
    ],
  ),
  LinuxCommand(
    name: 'scp',
    category: CategoryId.network,
    function: '在本地与远程之间安全复制文件',
    basicUsage:
        'scp 是 secure copy 的缩写，基于 SSH 协议在本地和远程主机之间安全地复制文件，用法和 cp 类似但路径可以带主机名。scp file.txt user@host:/path/ 把本地文件复制到远程，scp user@host:/path/file.txt . 把远程文件拉回本地，-r 递归复制整个目录，-P 指定端口（注意是大写 P，和 ssh 的 -p 不同），-i 指定私钥。scp 因为基于 SSH，传输全程加密，是服务器间传文件的标准工具。如今 rsync 在很多场景比 scp 更高效（增量传输），但 scp 简单直接，仍大量使用。',
    options: [
      CommandOption('-r', '递归复制目录'),
      CommandOption('-P <端口>', '指定端口（大写 P）'),
      CommandOption('-i <私钥>', '指定私钥'),
      CommandOption('-p', '保留文件属性'),
      CommandOption('-C', '启用压缩'),
    ],
    examples: [
      CommandExample('scp file.txt user@host:/tmp/', '上传文件到远程'),
      CommandExample('scp user@host:/tmp/file.txt .', '从远程下载文件'),
      CommandExample('scp -r dir user@host:/backup/', '递归复制目录'),
      CommandExample('scp -C file user@host:/tmp/', '启用压缩传输'),
      CommandExample('scp -i key.pem file user@host:', '用私钥认证复制'),
      CommandExample('scp -P 2222 file user@host:/tmp/', '指定端口复制'),
    ],
  ),
  LinuxCommand(
    name: 'rsync',
    category: CategoryId.network,
    function: '高效同步文件和目录',
    basicUsage:
        'rsync 是远程同步工具，以增量传输著称——只传输源和目标之间变化的部分，因此同步大文件或大目录时比 scp 快得多。基本用法 rsync -av 源 目标，-a 归档模式（保留权限、时间等）、-v 显示过程；跨主机传输时用 rsync -av file user@host:/path/。最经典的组合是 rsync -avzP：-z 压缩传输、-P 显示进度并支持断点续传。它还支持 --delete 让目标目录严格镜像源目录（删掉目标多出的文件）、--exclude 排除文件。rsync 是备份、部署、镜像站同步的事实标准工具。',
    options: [
      CommandOption('-a, --archive', '归档模式，保留属性'),
      CommandOption('-v, --verbose', '显示详细过程'),
      CommandOption('-z, --compress', '传输时压缩'),
      CommandOption('-P', '显示进度并支持断点续传'),
      CommandOption('--delete', '删除目标多余的文件'),
      CommandOption('--exclude <模式>', '排除匹配的文件'),
    ],
    examples: [
      CommandExample('rsync -av src/ dst/', '同步两个本地目录'),
      CommandExample('rsync -avzP dir user@host:/backup/', '增量同步到远程'),
      CommandExample('rsync -av --delete src/ dst/', '镜像同步（删除多余）'),
    ],
  ),
  LinuxCommand(
    name: 'sftp',
    category: CategoryId.network,
    function: '基于 SSH 的安全文件传输',
    basicUsage:
        'sftp 是基于 SSH 的交互式文件传输程序，登录后进入一个类似 ftp 的命令环境，用 put 上传、get 下载、ls 列目录、cd 切换、mkdir 建目录、rm 删除、lcd 切换本地目录、exit 退出。由于走 SSH 通道，它比传统 ftp 安全（加密且无需额外开端口）。sftp user@host 连接后即可交互操作，适合需要交互式管理远程文件、又不方便用 scp 一条条传的场景。',
    options: [
      CommandOption('-P <端口>', '指定端口'),
      CommandOption('-i <私钥>', '指定私钥'),
      CommandOption('-b <批处理文件>', '执行批处理命令'),
    ],
    examples: [
      CommandExample('sftp user@host', '连接远程主机进入交互'),
      CommandExample('sftp> put local.txt', '（连接后）上传文件'),
      CommandExample('sftp> get remote.txt', '（连接后）下载文件'),
    ],
  ),
  LinuxCommand(
    name: 'ftp',
    category: CategoryId.network,
    function: 'FTP 文件传输客户端',
    basicUsage:
        'ftp 是传统的文件传输协议客户端，连接 FTP 服务器进行文件上传下载。用法 ftp host 连接后进入交互模式，用 get/put 下载上传、ls、cd、binary（切换二进制传输模式）、ascii（文本模式）等命令。FTP 协议明文传输密码、安全性差，如今生产环境基本都被 SFTP/FTPS 取代，但在一些老系统和匿名文件服务器上仍能见到。现代场景应优先使用 sftp。',
    options: [
      CommandOption('-p', '被动模式'),
      CommandOption('-n', '不自动登录'),
      CommandOption('-v', '详细输出'),
    ],
    examples: [
      CommandExample('ftp ftp.example.com', '连接 FTP 服务器'),
      CommandExample('ftp> get file.txt', '（连接后）下载文件'),
      CommandExample('ftp> put local.txt', '（连接后）上传文件'),
    ],
  ),
  LinuxCommand(
    name: 'telnet',
    category: CategoryId.network,
    function: '连接远程主机端口（明文协议）',
    basicUsage:
        'telnet 是古老的远程登录协议客户端，如今它的主要用途已经不再是登录（因为明文传输极不安全），而是作为"测试某台主机的某个端口通不通"的快捷工具：telnet host 80 尝试连接 80 端口，能连上说明端口开放。用法 telnet 主机 端口，例如 telnet 192.168.1.1 22 测试 SSH 端口。现代测试端口更推荐用 nc（netcat），但 telnet 的简单和普遍存在让它仍有价值。',
    options: [
      CommandOption('（主机 端口）', '连接指定主机的端口'),
    ],
    examples: [
      CommandExample('telnet host 80', '测试 80 端口是否开放'),
      CommandExample('telnet 192.168.1.1 22', '测试 SSH 端口'),
    ],
  ),
  LinuxCommand(
    name: 'nc',
    category: CategoryId.network,
    function: '网络瑞士军刀（读写 TCP/UDP）',
    basicUsage:
        'nc 是 netcat 的缩写，被称为网络界的瑞士军刀，能建立 TCP/UDP 连接、监听端口、传输数据，几乎能做任何网络层的杂活。它既可以当客户端连接（nc host port），也可以当服务器监听（nc -l -p port）。经典用途包括：测试端口连通性（nc -zv host port）、搭建临时聊天（两端 nc -l 和 nc 互通）、快速传输文件（nc -l 1234 > file 接收，nc host 1234 < file 发送）、充当简易 HTTP 服务器、以及反弹 shell（安全研究用，需谨慎）。-u 使用 UDP，-z 只扫描不发送数据，-v 详细输出。',
    options: [
      CommandOption('-l', '监听模式'),
      CommandOption('-p <端口>', '指定端口'),
      CommandOption('-u', '使用 UDP'),
      CommandOption('-z', '只测试连通性，不发送数据'),
      CommandOption('-v', '详细输出'),
      CommandOption('-w <秒>', '连接超时'),
    ],
    examples: [
      CommandExample('nc -zv host 80', '测试端口连通性'),
      CommandExample('nc -l 1234', '监听 1234 端口'),
      CommandExample('nc host 1234', '连接远程端口'),
    ],
  ),
  LinuxCommand(
    name: 'nmap',
    category: CategoryId.network,
    function: '网络扫描与主机发现',
    basicUsage:
        'nmap 是 network mapper 的缩写，是功能强大的网络扫描和安全审计工具，能发现网络上的主机、探测它们开放的端口、识别运行的服务和操作系统版本。nmap 192.168.1.1 扫描目标主机，nmap 192.168.1.0/24 扫描整个网段，-p 指定端口范围，-sS 半开扫描（SYN 扫描，快且隐蔽），-sV 探测服务版本，-O 探测操作系统，-A 全面扫描。-sP 只做主机发现（ping 扫描），快速列出网段里有哪些活机。nmap 是网络管理员和安全研究人员的必备工具，但扫描他人主机需要授权，未授权扫描属于违规行为。',
    options: [
      CommandOption('-p <端口>', '指定端口范围，如 -p 1-1000'),
      CommandOption('-sS', 'SYN 半开扫描'),
      CommandOption('-sV', '探测服务版本'),
      CommandOption('-O', '探测操作系统'),
      CommandOption('-A', '全面扫描'),
      CommandOption('-sP, -sn', '只做主机发现'),
    ],
    examples: [
      CommandExample('nmap 192.168.1.1', '扫描单台主机'),
      CommandExample('nmap -p 22,80,443 host', '扫描指定端口'),
      CommandExample('nmap -sn 192.168.1.0/24', '发现网段内活跃主机'),
    ],
  ),
  LinuxCommand(
    name: 'tcpdump',
    category: CategoryId.network,
    function: '抓取和分析网络数据包',
    basicUsage:
        'tcpdump 是经典的命令行抓包工具，捕获网络接口上流经的数据包并实时显示，是网络排障的终极手段。tcpdump -i eth0 抓取指定接口的所有包，配合过滤表达式可以精确筛选，例如 tcpdump port 80 只看 80 端口，tcpdump host 192.168.1.5 只看与某主机的通信，tcpdump -w capture.pcap 把包存成文件供 Wireshark 后续分析。抓包通常需要 root 权限。它能把"数据到底有没有发出去、发的是什么"看得一清二楚，在排查连接被拒、协议异常时无可替代。',
    options: [
      CommandOption('-i <接口>', '指定网络接口'),
      CommandOption('-n', '不解析域名'),
      CommandOption('-w <文件>', '把包保存到文件'),
      CommandOption('-r <文件>', '读取抓包文件'),
      CommandOption('-c <数量>', '抓到 N 个包后停止'),
      CommandOption('port/host <表达式>', '过滤表达式'),
    ],
    examples: [
      CommandExample('sudo tcpdump -i eth0', '抓取接口上的所有包'),
      CommandExample('sudo tcpdump port 80', '只看 80 端口的包'),
      CommandExample('sudo tcpdump -w out.pcap host 1.2.3.4', '保存与某主机的通信'),
    ],
  ),
  LinuxCommand(
    name: 'arp',
    category: CategoryId.network,
    function: '查看和管理 ARP 缓存',
    basicUsage:
        'arp 查看和管理系统的 ARP（地址解析协议）缓存，即 IP 地址到 MAC 地址的映射表。arp -a 列出当前缓存的映射，这在排查局域网内 IP 冲突、确认某 IP 对应哪台物理设备时很有用。它可以手动添加静态条目（arp -s IP MAC）或删除（arp -d IP）。现代系统逐渐用 ip neigh 取代 arp 命令（两者查看的是同一份邻居表），但 arp 依然简洁常用。',
    options: [
      CommandOption('-a', '显示所有 ARP 缓存条目'),
      CommandOption('-d <IP>', '删除某条缓存'),
      CommandOption('-s <IP> <MAC>', '添加静态映射'),
    ],
    examples: [
      CommandExample('arp -a', '查看 ARP 缓存表'),
      CommandExample('arp -n', '数字形式显示缓存'),
    ],
  ),
  LinuxCommand(
    name: 'route',
    category: CategoryId.network,
    function: '查看和管理路由表',
    basicUsage:
        'route 显示和修改系统的路由表，决定数据包往哪条路径转发。route -n 查看当前路由表（-n 用数字显示，不解析域名），其中 default 是默认网关，其它条目指定到某网段走哪个接口。route add default gw 192.168.1.1 添加默认网关，route add -net 添加静态路由，route del 删除。它同样在被 ip route 取代，但简洁的 route -n 查看路由表至今是许多人的习惯。',
    options: [
      CommandOption('-n', '数字显示，不做域名解析'),
      CommandOption('add/del', '添加或删除路由'),
      CommandOption('default gw <网关>', '设置默认网关'),
    ],
    examples: [
      CommandExample('route -n', '查看路由表'),
      CommandExample('sudo route add default gw 192.168.1.1', '添加默认网关'),
    ],
  ),
  LinuxCommand(
    name: 'iwconfig',
    category: CategoryId.network,
    function: '配置无线网络接口',
    basicUsage:
        'iwconfig 是无线网络版的 ifconfig，用于查看和配置无线网卡（WLAN）的参数。不带参数执行会列出无线接口的信号强度、频率、接入点 MAC、传输速率等信息，是检查 Wi-Fi 连接质量（信号好不好、连到哪个 AP）的工具。它还能设置 ESSID（连接的网络名）、信道等，不过现代系统上无线连接大多交给 NetworkManager 或 wpa_supplicant 管理，直接手敲 iwconfig 的场景已经减少。',
    options: [
      CommandOption('（无参数）', '查看所有无线接口信息'),
      CommandOption('<接口> essid <网络名>', '设置要连接的网络'),
    ],
    examples: [
      CommandExample('iwconfig', '查看无线接口状态'),
      CommandExample('iwconfig wlan0', '查看指定无线接口'),
    ],
  ),
  LinuxCommand(
    name: 'getent',
    category: CategoryId.network,
    function: '查询系统数据库条目',
    basicUsage:
        'getent 从系统的各种名称服务数据库（passwd、group、hosts 等）中查询条目，这些数据库的查询顺序由 /etc/nsswitch.conf 决定（本地文件还是 LDAP、DNS）。getent passwd user 查用户信息，getent group 查组，getent hosts hostname 会按系统配置走 DNS 解析。相比直接 cat /etc/passwd，getent 会遵循完整的名称解析规则，能查到 LDAP 等非文件来源的条目，是更"正确"的查询方式。',
    options: [
      CommandOption('passwd/group/hosts', '指定要查询的数据库'),
    ],
    examples: [
      CommandExample('getent passwd root', '查询 root 用户信息'),
      CommandExample('getent hosts baidu.com', '按系统配置解析域名'),
      CommandExample('getent group sudo', '查询 sudo 组信息'),
    ],
  ),
];
