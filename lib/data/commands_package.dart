import '../models/command.dart';

/// 软件包管理命令
const List<LinuxCommand> packageCommands = [
  LinuxCommand(
    name: 'apt',
    category: CategoryId.package,
    function: 'Debian/Ubuntu 软件包管理（高层）',
    basicUsage:
        'apt 是 Debian 及 Ubuntu 等衍生发行版的软件包管理命令，是 apt-get 和 apt-cache 的现代整合版本，语法更简洁、带进度条和彩色输出，面向普通用户的日常操作。apt update 更新软件源索引，apt upgrade 升级所有已安装软件，apt install 包名 安装软件，apt remove 卸载，apt purge 卸载并删除配置文件，apt search 关键词 搜索软件，apt show 查看软件详情，apt autoremove 清理不再需要的依赖。apt 的底层是 dpkg，apt 负责从软件源（repository）下载 .deb 包、解决依赖关系并安装。用 apt 之前必须先 update，这是很多新手装不上软件的常见原因。',
    options: [
      CommandOption('update', '更新软件源索引'),
      CommandOption('upgrade', '升级所有软件'),
      CommandOption('install <包>', '安装软件'),
      CommandOption('remove <包>', '卸载软件'),
      CommandOption('purge <包>', '卸载并删除配置'),
      CommandOption('search <关键词>', '搜索软件'),
      CommandOption('show <包>', '查看软件详情'),
      CommandOption('list', '列出软件包（可加 --installed / --upgradable）'),
      CommandOption('full-upgrade', '完整升级，可处理依赖变更'),
      CommandOption('autoremove', '清理无用依赖'),
      CommandOption('autoclean / clean', '清理下载的软件包缓存'),
    ],
    examples: [
      CommandExample('sudo apt update', '更新软件源索引'),
      CommandExample('sudo apt install nginx', '安装 nginx'),
      CommandExample('sudo apt install -y nginx', '安装并自动确认'),
      CommandExample('sudo apt search vim', '搜索 vim 相关软件'),
      CommandExample('apt list --installed | grep nginx', '查询已安装的包'),
      CommandExample('apt list --upgradable', '查看可升级的包'),
      CommandExample('sudo apt remove nginx', '卸载 nginx'),
      CommandExample('sudo apt upgrade', '升级所有软件'),
      CommandExample('sudo apt full-upgrade', '完整升级系统'),
      CommandExample('sudo apt autoremove', '清理无用依赖'),
    ],
  ),
  LinuxCommand(
    name: 'apt-get',
    category: CategoryId.package,
    function: 'Debian 软件包管理（传统命令）',
    basicUsage:
        'apt-get 是 Debian 系历史悠久的软件包管理命令，功能与 apt 高度重合但更底层、输出更稳定，因此在脚本里更推荐用 apt-get（apt 的输出格式可能随版本变化，且官方提醒 apt 的接口尚未稳定）。apt-get update 更新索引、apt-get install 安装、apt-get upgrade 升级、apt-get dist-upgrade 完整升级（可处理依赖变更和内核升级）、apt-get remove/purge 卸载、apt-get autoremove 清理。还有一个重要子命令 apt-get install -f 可以修复依赖破损。日常手动操作用 apt，写脚本用 apt-get，这是两者的经典分工。',
    options: [
      CommandOption('update', '更新索引'),
      CommandOption('install <包>', '安装'),
      CommandOption('upgrade', '升级'),
      CommandOption('dist-upgrade', '完整升级'),
      CommandOption('remove/purge', '卸载'),
      CommandOption('install -f', '修复依赖'),
    ],
    examples: [
      CommandExample('sudo apt-get update && sudo apt-get install git', '更新并安装'),
      CommandExample('sudo apt-get dist-upgrade', '完整升级系统'),
      CommandExample('sudo apt-get install -f', '修复破损依赖'),
    ],
  ),
  LinuxCommand(
    name: 'apt-cache',
    category: CategoryId.package,
    function: '查询软件包信息',
    basicUsage:
        'apt-cache 查询本地软件包索引里的信息，不实际安装。apt-cache search 关键词 搜索包，apt-cache show 包名 查看包的详细描述、依赖、大小等，apt-cache policy 包名 查看可安装的版本和来源，apt-cache depends 查看依赖关系，apt-cache rdepends 查看反向依赖（谁依赖它）。它读取的是 apt update 拉下来的本地缓存，所以信息是离线的、即时的。',
    options: [
      CommandOption('search <关键词>', '搜索软件包'),
      CommandOption('show <包>', '查看包详情'),
      CommandOption('policy <包>', '查看版本和来源'),
      CommandOption('depends <包>', '查看依赖'),
    ],
    examples: [
      CommandExample('apt-cache search node', '搜索 node 相关包'),
      CommandExample('apt-cache show nginx', '查看 nginx 详情'),
      CommandExample('apt-cache policy python3', '查看 python3 版本来源'),
    ],
  ),
  LinuxCommand(
    name: 'dpkg',
    category: CategoryId.package,
    function: 'Debian 包底层管理工具',
    basicUsage:
        'dpkg 是 Debian 系最底层的包管理工具，直接操作 .deb 文件，apt 最终也是调用它。dpkg -i 包.deb 安装本地 deb 包，dpkg -r 卸载（保留配置），dpkg -P 彻底卸载，dpkg -l 列出所有已安装的包（常配合 grep 查询），dpkg -L 列出某包安装的文件清单，dpkg -S 文件 反查文件属于哪个包，dpkg -s 查看包状态。注意 dpkg 不处理依赖关系（装了缺依赖的包会报错，需要 apt-get install -f 修复），所以日常安装优先用 apt，只有装本地 deb 文件时才直接用 dpkg -i。',
    options: [
      CommandOption('-i <deb文件>', '安装本地 deb 包'),
      CommandOption('-r / -P', '卸载 / 彻底卸载'),
      CommandOption('-l', '列出所有包'),
      CommandOption('-L <包>', '列出包安装的文件'),
      CommandOption('-S <文件>', '反查文件属于哪个包'),
      CommandOption('-s <包>', '查看包状态'),
    ],
    examples: [
      CommandExample('sudo dpkg -i package.deb', '安装本地 deb 包'),
      CommandExample('dpkg -l | grep nginx', '查询已安装的包'),
      CommandExample('dpkg -L nginx', '查看 nginx 装了哪些文件'),
      CommandExample('dpkg -S /usr/bin/ls', '查 ls 属于哪个包'),
      CommandExample('dpkg -s nginx', '查看包的状态'),
      CommandExample('sudo dpkg -r nginx', '卸载包（保留配置）'),
    ],
  ),
  LinuxCommand(
    name: 'yum',
    category: CategoryId.package,
    function: 'RedHat/CentOS 软件包管理',
    basicUsage:
        'yum 是 Yellowdog Updater Modified 的缩写，是 RedHat、CentOS、Fedora（旧版）等 RPM 系发行版的软件包管理工具，对应 Debian 系的 apt。yum install 包名 安装，yum remove 卸载，yum update 升级，yum search 搜索，yum info 查看信息，yum list 列出可用/已装包，yum clean all 清理缓存，yum provides 文件 反查提供某文件的包。yum 能自动解决依赖并下载安装，比底层 rpm 命令方便。它正在被新一代的 dnf 取代（dnf 是 yum 的重写版本），但大量老系统仍在使用 yum。',
    options: [
      CommandOption('install <包>', '安装'),
      CommandOption('remove <包>', '卸载'),
      CommandOption('update', '升级'),
      CommandOption('search <关键词>', '搜索'),
      CommandOption('info <包>', '查看信息'),
      CommandOption('list', '列出软件包'),
      CommandOption('provides <文件>', '反查提供文件的包'),
    ],
    examples: [
      CommandExample('sudo yum install httpd', '安装 httpd'),
      CommandExample('sudo yum update', '升级系统'),
      CommandExample('yum search nginx', '搜索软件'),
      CommandExample('yum provides /usr/bin/curl', '查哪个包提供 curl'),
    ],
  ),
  LinuxCommand(
    name: 'dnf',
    category: CategoryId.package,
    function: '新一代 RPM 软件包管理',
    basicUsage:
        'dnf 是 Dandified YUM 的缩写，是 yum 的重写和继任者，成为 Fedora、RHEL 8+、CentOS 8+ 的默认包管理器。它解决了 yum 在依赖解析速度、内存占用、API 方面的问题，用法和 yum 基本一致：dnf install、dnf remove、dnf update/upgrade、dnf search、dnf info、dnf list。它还支持事务回滚（dnf history）、模块化（module）等新特性。如果你用的是新版本的 RPM 系系统，dnf 就是 yum 的现代替身。',
    options: [
      CommandOption('install <包>', '安装'),
      CommandOption('remove <包>', '卸载'),
      CommandOption('update', '升级'),
      CommandOption('search <关键词>', '搜索'),
      CommandOption('info <包>', '查看信息'),
      CommandOption('history', '查看操作历史'),
    ],
    examples: [
      CommandExample('sudo dnf install nginx', '安装 nginx'),
      CommandExample('sudo dnf update', '升级系统'),
      CommandExample('dnf search python', '搜索 python 相关包'),
    ],
  ),
  LinuxCommand(
    name: 'rpm',
    category: CategoryId.package,
    function: 'RPM 包底层管理工具',
    basicUsage:
        'rpm 是 RPM 系发行版的底层包管理工具，直接操作 .rpm 文件，对应 Debian 系的 dpkg。rpm -i 包.rpm 安装，rpm -e 卸载，rpm -U 升级，rpm -qa 列出所有已安装包（常配合 grep），rpm -ql 列出包的文件，rpm -qf 文件 反查文件属于哪个包，rpm -qi 查看包信息。rpm 同样不自动处理依赖，日常安装用 yum/dnf 更省心，但查看本地 rpm 包信息、反查文件归属时 rpm 不可替代。RPM 这个名字既是 Red Hat Package Manager 也是递归缩写 RPM Package Manager。',
    options: [
      CommandOption('-i <rpm文件>', '安装'),
      CommandOption('-e <包>', '卸载'),
      CommandOption('-U <rpm文件>', '升级'),
      CommandOption('-qa', '列出所有已安装包'),
      CommandOption('-ql <包>', '列出包的文件'),
      CommandOption('-qf <文件>', '反查文件归属'),
      CommandOption('-qi <包>', '查看包信息'),
    ],
    examples: [
      CommandExample('sudo rpm -i package.rpm', '安装 rpm 包'),
      CommandExample('rpm -qa | grep nginx', '查询已装包'),
      CommandExample('rpm -qf /usr/bin/curl', '查 curl 属于哪个包'),
    ],
  ),
  LinuxCommand(
    name: 'pacman',
    category: CategoryId.package,
    function: 'Arch Linux 软件包管理',
    basicUsage:
        'pacman 是 Arch Linux 及其衍生发行版的包管理器，以速度快、设计简洁著称。pacman -S 包名 安装，pacman -Syu 同步软件源并升级整个系统（Arch 的滚动更新就用它），pacman -R 卸载，pacman -Ss 搜索，pacman -Q 查询已安装包，pacman -Ql 列出包的文件，pacman -Qo 反查文件归属，pacman -Syy 强制刷新源。pacman 采用滚动发布模型，系统通过持续的 -Syu 保持最新，没有固定的版本号。它也是 Linux 各包管理器里公认性能最出色的之一。',
    options: [
      CommandOption('-S <包>', '安装'),
      CommandOption('-Syu', '同步源并升级系统'),
      CommandOption('-R <包>', '卸载'),
      CommandOption('-Ss <关键词>', '搜索'),
      CommandOption('-Q', '查询已安装包'),
      CommandOption('-Qo <文件>', '反查文件归属'),
    ],
    examples: [
      CommandExample('sudo pacman -S nginx', '安装 nginx'),
      CommandExample('sudo pacman -Syu', '升级整个系统'),
      CommandExample('pacman -Ss firefox', '搜索 firefox'),
      CommandExample('pacman -Qo /usr/bin/bash', '查 bash 属于哪个包'),
    ],
  ),
  LinuxCommand(
    name: 'snap',
    category: CategoryId.package,
    function: '通用软件包管理（Snapcraft）',
    basicUsage:
        'snap 是 Canonical 推出的通用 Linux 软件打包格式，把软件及其所有依赖打包成一个自包含的 snap 包，跨发行版运行，解决"不同发行版打包格式不统一"的问题。snap install 包名 安装，snap remove 卸载，snap list 列出已装，snap find 搜索，snap refresh 更新。snap 包运行在隔离的沙箱里，安全性好但启动较慢、占空间，社区对此有争议。与之竞争的同类方案是 Flatpak。',
    options: [
      CommandOption('install <包>', '安装'),
      CommandOption('remove <包>', '卸载'),
      CommandOption('list', '列出已装'),
      CommandOption('find <关键词>', '搜索'),
      CommandOption('refresh', '更新'),
    ],
    examples: [
      CommandExample('sudo snap install vlc', '安装 vlc'),
      CommandExample('snap list', '查看已装的 snap 包'),
      CommandExample('snap find spotify', '搜索 spotify'),
    ],
  ),
  LinuxCommand(
    name: 'pip',
    category: CategoryId.package,
    function: 'Python 包管理工具',
    basicUsage:
        'pip 是 Python 的包管理工具，从 Python Package Index（PyPI）安装和管理 Python 第三方库。pip install 包名 安装，pip uninstall 卸载，pip list 列出已装包，pip show 查看包信息，pip freeze 导出已装包及版本（常用于生成 requirements.txt），pip install -r requirements.txt 按清单批量安装。pip 和系统包管理器（apt/yum）是两套体系，混用容易出问题，现代最佳实践是用虚拟环境（venv）隔离每个项目的依赖。升级 pip 自己用 pip install --upgrade pip。',
    options: [
      CommandOption('install <包>', '安装'),
      CommandOption('uninstall <包>', '卸载'),
      CommandOption('list', '列出已装包'),
      CommandOption('show <包>', '查看包信息'),
      CommandOption('freeze', '导出包版本清单'),
      CommandOption('install -r <文件>', '按清单批量安装'),
      CommandOption('install --upgrade <包>', '升级包'),
    ],
    examples: [
      CommandExample('pip install requests', '安装 requests 库'),
      CommandExample('pip freeze > requirements.txt', '导出依赖清单'),
      CommandExample('pip install -r requirements.txt', '按清单安装依赖'),
      CommandExample('pip uninstall requests', '卸载包'),
    ],
  ),
  LinuxCommand(
    name: 'make',
    category: CategoryId.package,
    function: '构建工具（自动化编译）',
    basicUsage:
        'make 是经典的构建自动化工具，根据 Makefile 里定义的规则自动执行编译、链接、安装等任务。它的核心是依赖关系：只有当源文件比目标文件新时，才重新编译对应目标，从而避免重复劳动。典型用法：./configure 生成配置 → make 编译 → sudo make install 安装，这是源码安装软件的经典三步曲。make 的名字常让人误以为它只用于 C 编译，实际上它能自动化几乎任何"由输入生成输出"的任务，是 Unix 世界里最古老也最通用的构建工具之一。make -j4 用 4 个并行任务加速编译。',
    options: [
      CommandOption('-j <数量>', '并行执行任务加速'),
      CommandOption('-C <目录>', '在指定目录执行'),
      CommandOption('-f <文件>', '指定 Makefile'),
      CommandOption('install', '执行安装目标'),
      CommandOption('clean', '执行清理目标'),
    ],
    examples: [
      CommandExample('make', '执行默认构建'),
      CommandExample('make -j4', '4 线程并行编译'),
      CommandExample('make -C build', '在 build 目录执行'),
      CommandExample('make -f custom.mk', '指定 Makefile 文件'),
      CommandExample('sudo make install', '安装'),
      CommandExample('make clean', '清理构建产物'),
    ],
  ),
  LinuxCommand(
    name: 'gcc',
    category: CategoryId.package,
    function: 'GNU C 编译器',
    basicUsage:
        'gcc 是 GNU Compiler Collection 的核心，最初是 GNU C Compiler，用于把 C 语言源码编译成可执行程序。最基础用法 gcc source.c -o program 编译出名为 program 的可执行文件。常用选项：-Wall 开启所有警告、-g 生成调试信息、-O2 优化、-c 只编译不链接（生成 .o 目标文件）、-l 链接库、-I 指定头文件目录、-L 指定库目录。gcc 是 Linux 生态的基石——内核本身、以及绝大多数的系统软件都由它编译而来，是理解"源码到程序"过程的必修课。',
    options: [
      CommandOption('-o <文件>', '指定输出文件名'),
      CommandOption('-Wall', '开启所有警告'),
      CommandOption('-g', '生成调试信息'),
      CommandOption('-O2', '优化级别'),
      CommandOption('-c', '只编译不链接'),
      CommandOption('-l <库>', '链接库'),
      CommandOption('-I <目录>', '头文件搜索路径'),
    ],
    examples: [
      CommandExample('gcc hello.c -o hello', '编译 C 程序'),
      CommandExample('gcc -Wall -g main.c -o main', '带警告和调试编译'),
      CommandExample('gcc -c foo.c', '只编译生成目标文件'),
    ],
  ),
  LinuxCommand(
    name: 'g++',
    category: CategoryId.package,
    function: 'GNU C++ 编译器',
    basicUsage:
        'g++ 是 GNU 的 C++ 编译器，用法和 gcc 基本一致，用于编译 .cpp 源码。g++ main.cpp -o program 编译 C++ 程序，选项 -std=c++17 指定 C++ 标准，-Wall、-g、-O2、-l、-I 等和 gcc 通用。g++ 会自动链接 C++ 标准库，而用 gcc 编译 C++ 代码则需要手动加 -lstdc++，所以编译 C++ 程序直接选 g++ 更省事。',
    options: [
      CommandOption('-o <文件>', '指定输出文件名'),
      CommandOption('-std=c++17', '指定 C++ 标准'),
      CommandOption('-Wall', '开启警告'),
      CommandOption('-g', '调试信息'),
      CommandOption('-O2', '优化'),
    ],
    examples: [
      CommandExample('g++ main.cpp -o app', '编译 C++ 程序'),
      CommandExample('g++ -std=c++17 -O2 main.cpp -o app', '指定标准并优化'),
    ],
  ),
  LinuxCommand(
    name: 'cmake',
    category: CategoryId.package,
    function: '跨平台构建系统生成器',
    basicUsage:
        'cmake 是一个跨平台的构建系统生成器，根据 CMakeLists.txt 文件生成对应平台的构建文件（如 Makefile 或 Ninja），再交给 make 或 ninja 实际编译。它解决了传统 autotools 在不同平台上的兼容难题，是现代 C/C++ 项目的标准构建方式。典型流程：cmake .. 生成构建文件 → make 编译 → make install 安装，或直接 cmake --build . 编译。cmake -D 选项用于配置编译参数，cmake -DCMAKE_BUILD_TYPE=Release 设置发布版构建。如今大多数开源 C/C++ 项目都用 cmake 管理构建。',
    options: [
      CommandOption('-D <变量>=<值>', '设置配置变量'),
      CommandOption('-S <源目录>', '指定源码目录'),
      CommandOption('-B <构建目录>', '指定构建目录'),
      CommandOption('--build <目录>', '执行构建'),
      CommandOption('-G <生成器>', '指定生成器，如 Ninja'),
    ],
    examples: [
      CommandExample('cmake ..', '在构建目录生成构建文件'),
      CommandExample('cmake -DCMAKE_BUILD_TYPE=Release ..', '配置发布版'),
      CommandExample('cmake --build .', '执行编译'),
    ],
  ),
];
