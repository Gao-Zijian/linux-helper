import '../models/command.dart';

/// 用户与组管理命令
const List<LinuxCommand> userCommands = [
  LinuxCommand(
    name: 'useradd',
    category: CategoryId.user,
    function: '创建新用户',
    basicUsage:
        'useradd 在系统里创建新用户账号，是用户管理的基础命令。最简单的用法 useradd username 会按系统默认配置创建用户，配合选项可以精细控制：-m 自动创建家目录（很多发行版需要显式加这个）、-s 指定登录 shell（如 /bin/bash）、-g 指定主组、-G 指定附加组、-d 指定家目录、-u 指定 UID、-e 设置账号过期日期。创建用户后还需要 passwd username 设置密码才能登录。它和 adduser 的区别在于：adduser 是 Debian/Ubuntu 系的交互式友好包装，会引导你填信息并自动创建家目录；useradd 则是更底层、更通用的命令，各发行版行为略有差异。',
    options: [
      CommandOption('-m, --create-home', '创建家目录'),
      CommandOption('-s <shell>', '指定登录 shell'),
      CommandOption('-g <组>', '指定主组'),
      CommandOption('-G <组>', '指定附加组'),
      CommandOption('-d <目录>', '指定家目录'),
      CommandOption('-u <UID>', '指定用户 ID'),
      CommandOption('-e <日期>', '设置账号过期日期'),
      CommandOption('-r', '创建系统账号'),
    ],
    examples: [
      CommandExample('sudo useradd -m -s /bin/bash john', '创建带家目录的用户'),
      CommandExample('sudo useradd -G sudo john', '创建并加入 sudo 组'),
      CommandExample('sudo useradd -m -s /bin/bash -u 2000 alice', '指定 UID 创建'),
      CommandExample('sudo useradd -m -s /usr/sbin/nologin bob', '创建不可登录的服务账号'),
    ],
  ),
  LinuxCommand(
    name: 'userdel',
    category: CategoryId.user,
    function: '删除用户账号',
    basicUsage:
        'userdel 删除用户账号。userdel username 删除用户但默认保留其家目录，加 -r 会连同家目录和邮件目录一起删除，是更彻底的清理。-f 强制删除（即使用户已登录）。删除用户前要确认没有重要的残留数据（家目录里可能有文件），以及没有属于该用户的进程还在运行。',
    options: [
      CommandOption('-r, --remove', '连同家目录一起删除'),
      CommandOption('-f, --force', '强制删除'),
    ],
    examples: [
      CommandExample('sudo userdel john', '删除用户'),
      CommandExample('sudo userdel -r john', '删除用户及家目录'),
    ],
  ),
  LinuxCommand(
    name: 'usermod',
    category: CategoryId.user,
    function: '修改用户账号属性',
    basicUsage:
        'usermod 修改已有用户的属性，是用户管理的"改"命令。常用操作包括：-l 改用户名，-d 改家目录，-m 移动家目录内容，-s 改登录 shell，-g 改主组，-G 改附加组（注意 -aG 是追加附加组，直接 -G 会覆盖原有附加组，这是最常见的坑），-L 锁定账号（禁用登录）、-U 解锁。例如 usermod -aG docker username 把用户加入 docker 组是最常见用法之一。',
    options: [
      CommandOption('-l <新名>', '修改用户名'),
      CommandOption('-d <目录>', '修改家目录'),
      CommandOption('-m', '移动家目录内容'),
      CommandOption('-s <shell>', '修改登录 shell'),
      CommandOption('-aG <组>', '追加到附加组（不覆盖）'),
      CommandOption('-L / -U', '锁定 / 解锁账号'),
    ],
    examples: [
      CommandExample('sudo usermod -aG docker john', '把用户加入 docker 组'),
      CommandExample('sudo usermod -s /bin/zsh john', '修改登录 shell'),
      CommandExample('sudo usermod -L john', '锁定账号'),
    ],
  ),
  LinuxCommand(
    name: 'passwd',
    category: CategoryId.user,
    function: '设置或修改用户密码',
    basicUsage:
        'passwd 设置或修改用户的登录密码。普通用户直接执行 passwd 修改自己的密码（需先输入当前密码验证），root 执行 passwd username 可以设置任意用户的密码。修改密码时会交互式提示输入两次新密码，且会校验密码强度（太短或太简单会被拒绝）。passwd 还能锁定/解锁密码（-l/-u）、查看账号状态（-S）、删除密码（-d）。密码在系统里以加密哈希形式存储于 /etc/shadow 文件，从不保存明文。',
    options: [
      CommandOption('-l, --lock', '锁定密码'),
      CommandOption('-u, --unlock', '解锁密码'),
      CommandOption('-d, --delete', '删除密码'),
      CommandOption('-S, --status', '查看账号密码状态'),
      CommandOption('-e, --expire', '强制下次登录改密码'),
    ],
    examples: [
      CommandExample('passwd', '修改自己的密码'),
      CommandExample('sudo passwd john', '管理员设置某用户密码'),
      CommandExample('sudo passwd -S john', '查看账号密码状态'),
      CommandExample('sudo passwd -l john', '锁定账号密码'),
      CommandExample('sudo passwd -u john', '解锁账号密码'),
      CommandExample('sudo passwd -e john', '强制下次登录改密码'),
    ],
  ),
  LinuxCommand(
    name: 'groupadd',
    category: CategoryId.user,
    function: '创建用户组',
    basicUsage:
        'groupadd 创建新的用户组。groupadd team 创建名为 team 的组，-g 指定 GID，-r 创建系统组（GID 较小的系统保留组）。用户组是 Linux 权限管理的重要一环——文件权限按组来授权，把多个用户放进同一个组，就能统一管理他们对共享资源的访问。组信息存储在 /etc/group 文件里。',
    options: [
      CommandOption('-g <GID>', '指定组 ID'),
      CommandOption('-r', '创建系统组'),
    ],
    examples: [
      CommandExample('sudo groupadd dev', '创建 dev 组'),
      CommandExample('sudo groupadd -g 3000 team', '指定 GID 创建组'),
    ],
  ),
  LinuxCommand(
    name: 'groupdel',
    category: CategoryId.user,
    function: '删除用户组',
    basicUsage:
        'groupdel 删除一个用户组。groupdel team 删除名为 team 的组。需要注意的是，如果某个用户仍以该组为主组，则删除会失败，需要先把这些用户的主组改掉。删除组不会自动删除组内的用户，只会解除组关系。',
    options: [
      CommandOption('（无常用选项）', 'groupdel 组名 删除组'),
    ],
    examples: [
      CommandExample('sudo groupdel team', '删除 team 组'),
    ],
  ),
  LinuxCommand(
    name: 'groupmod',
    category: CategoryId.user,
    function: '修改用户组属性',
    basicUsage:
        'groupmod 修改已有组的属性。-g 修改 GID，-n 修改组名（重命名）。例如 groupmod -n newname oldname 把组改名，groupmod -g 4000 team 修改 GID。改 GID 后，原来属于该组的文件不会自动更新，需要手动 chgrp 调整。',
    options: [
      CommandOption('-g <GID>', '修改组 ID'),
      CommandOption('-n <新名>', '重命名组'),
    ],
    examples: [
      CommandExample('sudo groupmod -n newname oldname', '重命名组'),
      CommandExample('sudo groupmod -g 4000 team', '修改 GID'),
    ],
  ),
  LinuxCommand(
    name: 'chage',
    category: CategoryId.user,
    function: '管理账号密码有效期',
    basicUsage:
        'chage 是 change age 的缩写，管理用户密码的时效策略：密码最长使用期限、到期警告、账号过期日期等。-l 查看某账号的时效信息，-M 设置密码最长有效期（天数），-E 设置账号过期日期，-W 设置过期前警告天数，-d 设置上次改密码日期。它常用于安全合规场景，强制用户定期更换密码。',
    options: [
      CommandOption('-l', '查看账号时效信息'),
      CommandOption('-M <天数>', '密码最长有效期'),
      CommandOption('-E <日期>', '账号过期日期'),
      CommandOption('-W <天数>', '过期前警告天数'),
    ],
    examples: [
      CommandExample('sudo chage -l john', '查看账号时效'),
      CommandExample('sudo chage -M 90 john', '密码 90 天过期'),
      CommandExample('sudo chage -E 2025-01-01 john', '设置账号过期日'),
    ],
  ),
  LinuxCommand(
    name: 'finger',
    category: CategoryId.user,
    function: '查看用户信息',
    basicUsage:
        'finger 显示用户的信息：登录名、真实姓名、家目录、shell、登录时间等。finger username 查看指定用户，不带参数则列出当前登录用户。它曾是 Unix 上流行的"找人"工具，甚至衍生出 .plan 文件这种个性签名文化。现代系统出于隐私和安全考虑，很多发行版默认不安装或已停用 finger 服务，但它作为查询用户信息的历史命令仍有了解价值。',
    options: [
      CommandOption('-s', '简短格式'),
      CommandOption('-l', '详细格式'),
    ],
    examples: [
      CommandExample('finger john', '查看用户信息'),
      CommandExample('finger', '列出当前登录用户'),
    ],
  ),
];
