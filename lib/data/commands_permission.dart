import '../models/command.dart';

/// 权限管理命令
const List<LinuxCommand> permissionCommands = [
  LinuxCommand(
    name: 'chmod',
    category: CategoryId.permission,
    function: '修改文件权限',
    basicUsage:
        'chmod 是 change mode 的缩写，用于修改文件或目录的权限。Linux 的权限模型基于三类主体：属主（u）、属组（g）和其他人（o），以及三类权限：读（r，4）、写（w，2）、执行（x，1）。chmod 支持两种表示法：符号法更直观，如 chmod u+x file 给属主加执行权限、chmod g-w file 去掉属组的写权限、chmod a+r file 给所有人加读权限；数字法更常用，用三个八进制数字分别表示 u/g/o 的权限，如 chmod 755 file 表示属主读写执行（7）、属组和其他人读执行（5），chmod 644 file 是文件的标准权限（属主读写、他人只读）。目录的执行权限含义特殊——它代表"能否进入该目录"。递归修改用 -R，如 chmod -R 755 dir。特殊权限有 setuid（4xxx）、setgid（2xxx）、粘滞位（1xxx，常见于 /tmp 的 1777）。chmod 是理解 Unix 权限体系的第一课。',
    options: [
      CommandOption('u/g/o/a', '属主/属组/其他人/所有人'),
      CommandOption('+/-/=', '添加/移除/精确设置权限'),
      CommandOption('-R, --recursive', '递归修改目录下所有文件'),
      CommandOption('-v, --verbose', '打印每个文件的修改'),
      CommandOption('（数字）755/644', '以八进制数字设置权限'),
      CommandOption('（数字）600/700', '仅属主可读写/访问'),
      CommandOption('4755', '设置 setuid，运行时以文件属主身份'),
      CommandOption('2755', '设置 setgid，运行时继承属组'),
    ],
    examples: [
      CommandExample('chmod 755 script.sh', '设置可执行脚本的标准权限'),
      CommandExample('chmod u+x file', '给属主加执行权限'),
      CommandExample('chmod 600 id_rsa', '私钥文件仅属主可读写'),
      CommandExample('chmod -R 644 dir', '递归设置目录下文件为只读'),
      CommandExample('chmod a-w file', '去掉所有人的写权限'),
      CommandExample('chmod u=rwx,g=rx,o= file', '用 = 精确设置三组权限'),
      CommandExample('chmod -x file', '去掉文件的可执行权限'),
      CommandExample('chmod 1777 /tmp', '设置粘滞位（如共享目录）'),
      CommandExample('chmod 4755 /usr/bin/passwd', '设置 setuid 位'),
    ],
  ),
  LinuxCommand(
    name: 'chown',
    category: CategoryId.permission,
    function: '修改文件属主和属组',
    basicUsage:
        'chown 是 change owner 的缩写，修改文件的属主（owner），也可以同时修改属组。用法 chown 用户 文件，例如 chown root file 把属主改成 root；chown 用户:组 文件 同时改属主和属组，chown :组 文件 只改属组。递归修改目录用 -R，-v 打印过程。只有 root 能任意修改属主，普通用户通常没有这个权限（因为把文件送给别人可能破坏配额和审计）。chown 常见于把网站目录交给 www-data 用户、把下载的文件归到自己名下等场景。与 chmod 只管权限不同，chown 管的是"这个文件属于谁"。',
    options: [
      CommandOption('-R, --recursive', '递归修改'),
      CommandOption('-v, --verbose', '打印过程'),
      CommandOption('用户:组', '同时设置属主和属组'),
      CommandOption('--reference=<文件>', '参照另一文件的属主设置'),
    ],
    examples: [
      CommandExample('sudo chown root file', '把属主改为 root'),
      CommandExample('sudo chown user:group file', '同时改属主和属组'),
      CommandExample('sudo chown -R www-data:www-data site/', '递归改目录属主'),
      CommandExample('sudo chown -R user:group dir', '递归修改整个目录'),
      CommandExample('sudo chown :staff file', '只改属组'),
      CommandExample('sudo chown --reference=a.txt b.txt', '让 b.txt 属主同 a.txt'),
    ],
  ),
  LinuxCommand(
    name: 'chgrp',
    category: CategoryId.permission,
    function: '修改文件属组',
    basicUsage:
        'chgrp 是 change group 的缩写，只修改文件的属组（group），不碰属主。用法 chgrp 组名 文件，-R 递归。它本质上是 chown 的一个子集（chown :组 文件 等价），但因为历史原因作为独立命令存在。把一组文件改到某个项目组、让组内成员都能访问时用它。',
    options: [
      CommandOption('-R, --recursive', '递归修改'),
      CommandOption('-v, --verbose', '打印过程'),
    ],
    examples: [
      CommandExample('sudo chgrp staff file', '把文件属组改为 staff'),
      CommandExample('sudo chgrp -R dev team_dir/', '递归修改目录属组'),
    ],
  ),
  LinuxCommand(
    name: 'umask',
    category: CategoryId.permission,
    function: '设置新建文件的默认权限掩码',
    basicUsage:
        'umask 设置创建新文件时的默认权限掩码，决定新文件"默认去掉哪些权限"。它的值是三个八进制数字，代表要从最大权限里减掉的部分：文件的最大权限是 666（不含执行），目录是 777。例如 umask 022 意味着新文件权限是 666-022=644，新目录是 777-022=755，这是最常见的默认设置；umask 077 则让新文件只有属主能访问（600/700），更安全。不带参数执行 umask 会显示当前值。它在 shell 配置文件里设置，影响该会话所有新创建的文件，是系统安全的基础配置之一。',
    options: [
      CommandOption('-S', '以符号形式显示当前掩码'),
      CommandOption('（数字）022/077', '设置新的掩码值'),
    ],
    examples: [
      CommandExample('umask', '查看当前掩码'),
      CommandExample('umask -S', '以符号形式查看当前掩码'),
      CommandExample('umask 022', '设置默认掩码（新文件 644）'),
      CommandExample('umask 002', '允许同组用户写入'),
      CommandExample('umask 077', '设置严格掩码（新文件仅属主可访问）'),
    ],
  ),
  LinuxCommand(
    name: 'su',
    category: CategoryId.permission,
    function: '切换用户身份',
    basicUsage:
        'su 是 switch user 的缩写，切换当前用户身份，默认切换到 root（不跟用户名时）。su root 或 su - root 切到 root，su - username 切到指定用户。关键区别在于是否加 -（或 -l）：su 只切换身份、保留原环境变量和目录，su - 则模拟完整登录，加载目标用户的环境（PATH、HOME 等），这是更推荐也更安全的做法。切换后 exit 或 Ctrl+D 返回原用户。su 需要知道目标用户的密码；而 sudo 则用当前用户的密码（或免密）来提权执行单条命令，二者是互补关系。',
    options: [
      CommandOption('- , -l, --login', '模拟完整登录环境'),
      CommandOption('-c <命令>', '以目标身份执行命令后返回'),
      CommandOption('-s <shell>', '指定登录 shell'),
    ],
    examples: [
      CommandExample('su', '切换到 root'),
      CommandExample('su -', '以 root 完整登录环境切换'),
      CommandExample('su - username', '切换到指定用户'),
      CommandExample('su -c "whoami" username', '以指定用户执行一条命令'),
      CommandExample('su -s /bin/zsh username', '以指定 shell 切换用户'),
    ],
  ),
  LinuxCommand(
    name: 'sudo',
    category: CategoryId.permission,
    function: '以管理员权限执行命令',
    basicUsage:
        'sudo 是 superuser do 的缩写，允许授权用户以 root（或其它用户）身份执行单条命令，是现代 Linux 提权的标准方式，比直接 su 到 root 更安全（不需要长期持有 root shell，每条命令都有审计记录）。sudo command 以 root 执行命令，sudo -u user command 以指定用户执行，sudo -i 进入 root 交互 shell，sudo -l 查看当前用户有哪些 sudo 权限。它通过 /etc/sudoers 文件（用 visudo 编辑）精细控制谁能执行什么。首次使用时要求输入当前用户的密码（而非 root 密码），之后一段时间内免密。sudo 的哲学是"最小权限"：需要时才提权，用完就回到普通身份。',
    options: [
      CommandOption('-u <用户>', '以指定用户身份执行'),
      CommandOption('-i', '进入 root 登录 shell'),
      CommandOption('-l', '列出当前用户的 sudo 权限'),
      CommandOption('-E', '保留环境变量'),
      CommandOption('!!', '（shell 用法）sudo 重新执行上一条命令'),
    ],
    examples: [
      CommandExample('sudo apt update', '以 root 更新软件源'),
      CommandExample('sudo -u www-data php script.php', '以指定用户执行'),
      CommandExample('sudo -i', '进入 root shell'),
      CommandExample('sudo -l', '查看当前用户有哪些 sudo 权限'),
      CommandExample('sudo -E env', '保留环境变量提权'),
      CommandExample('sudo !!', '以 sudo 重新执行上一条命令'),
    ],
  ),
  LinuxCommand(
    name: 'chroot',
    category: CategoryId.permission,
    function: '切换根目录（隔离运行环境）',
    basicUsage:
        'chroot 是 change root 的缩写，把某个进程的根目录切换到指定目录，让它只能看到该目录以内的文件系统，形成一个隔离的"监狱"环境。用法 chroot /newroot /bin/bash 就在新根目录里启动一个 shell。chroot 广泛用于修复损坏的系统（从 LiveCD chroot 进原系统重装引导）、构建系统（编译环境与宿主隔离）、以及早期的服务隔离。需要注意的是 chroot 只隔离文件系统，不隔离进程、网络和内核，所以它不等于完整的容器或虚拟化；现代隔离需求更常用 systemd-nspawn、Docker 等更完善的方案。',
    options: [
      CommandOption('（根目录） [命令]', '在新根目录中执行命令'),
      CommandOption('--userspec=<用户>', '指定执行用户'),
    ],
    examples: [
      CommandExample('sudo chroot /mnt /bin/bash', '进入新根目录的 shell'),
      CommandExample('chroot /newroot /usr/bin/app', '在隔离环境运行程序'),
    ],
  ),
  LinuxCommand(
    name: 'getfacl',
    category: CategoryId.permission,
    function: '查看文件的访问控制列表（ACL）',
    basicUsage:
        'getfacl 显示文件的访问控制列表（ACL）。传统的权限模型只有属主/属组/其他人三类，ACL 是对它的扩展，允许给任意多个用户或组单独授予不同的权限。getfacl file 会输出文件的 ACL 条目，包括标准权限和扩展条目（user:alice:rwx 表示给 alice 单独的权限）。当 ls -l 输出的权限位后面出现 + 号时，就说明该文件设置了 ACL。ACL 解决了"只想给某一个人额外权限，又不想把所有人放进一个组"的痛点，在现代多用户系统上非常重要。',
    options: [
      CommandOption('-R', '递归查看目录下所有文件'),
      CommandOption('-t', '以表格形式输出'),
    ],
    examples: [
      CommandExample('getfacl file', '查看文件的 ACL'),
      CommandExample('getfacl -R dir/', '递归查看目录的 ACL'),
    ],
  ),
  LinuxCommand(
    name: 'setfacl',
    category: CategoryId.permission,
    function: '设置文件的访问控制列表（ACL）',
    basicUsage:
        'setfacl 设置文件的 ACL，给特定用户或组授予额外权限。setfacl -m u:alice:rwx file 给 alice 加读写执行权限，setfacl -m g:team:r file 给 team 组加读权限，setfacl -x u:alice file 删除某条 ACL 条目，setfacl -b file 清除所有 ACL。配合 -R 递归设置。设置后 ls -l 会显示权限位末尾的 + 号，用 getfacl 查看详情。ACL 让权限管理从"三类主体"的粗粒度进化到"任意主体"的细粒度，是共享目录精细授权的利器。',
    options: [
      CommandOption('-m <条目>', '修改或添加 ACL 条目'),
      CommandOption('-x <条目>', '删除某条 ACL'),
      CommandOption('-b', '清除所有 ACL'),
      CommandOption('-R', '递归设置'),
    ],
    examples: [
      CommandExample('setfacl -m u:alice:rwx file', '给 alice 单独授权'),
      CommandExample('setfacl -m g:team:r file', '给 team 组加读权限'),
      CommandExample('setfacl -b file', '清除文件所有 ACL'),
    ],
  ),
  LinuxCommand(
    name: 'visudo',
    category: CategoryId.permission,
    function: '安全地编辑 sudoers 配置',
    basicUsage:
        'visudo 是专门用来编辑 /etc/sudoers 文件的工具。sudoers 是 sudo 的权限配置文件，语法严格，直接编辑一旦出错可能导致整个系统无法提权（甚至锁死管理入口）。visudo 的价值在于它会在保存前做语法校验，发现错误会提示而非直接写入，从而防止配置被写坏。它通常用默认编辑器打开文件，可以在里面添加类似 username ALL=(ALL:ALL) ALL 的授权规则，或 %group ALL=(ALL) NOPASSWD: ALL 这样的免密规则。编辑 sudo 权限务必通过 visudo 而不是直接 vi /etc/sudoers，这是每个 Linux 管理员的基本功。',
    options: [
      CommandOption('-f <文件>', '编辑指定的 sudoers 文件'),
      CommandOption('-c', '检查现有配置语法'),
    ],
    examples: [
      CommandExample('sudo visudo', '安全编辑 sudoers 文件'),
      CommandExample('sudo visudo -c', '校验 sudoers 语法'),
    ],
  ),
];
