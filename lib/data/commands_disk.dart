import '../models/command.dart';

/// 磁盘与文件系统命令
const List<LinuxCommand> diskCommands = [
  LinuxCommand(
    name: 'df',
    category: CategoryId.disk,
    function: '查看磁盘空间使用情况',
    basicUsage:
        'df 是 disk free 的缩写，显示文件系统的磁盘空间使用情况：每个挂载的文件系统有多大、已用多少、剩余多少、挂载点在哪。最常用的 df -h 用人类可读的 G/M 单位显示，比裸字节直观得多。-T 显示文件系统类型（ext4、xfs、tmpfs 等），-i 查看 inode 使用情况（有时空间没满但 inode 耗尽也会导致无法创建文件）。df 和 du 是一对常被混淆的命令：df 看的是文件系统整体的空间分配，du 看的是具体目录占用了多少，二者角度不同、结果也可能不一致（比如已删除但仍被进程占用的文件，df 里还占着空间，du 里已经看不到）。排查"磁盘满了"问题，df -h 是第一步。',
    options: [
      CommandOption('-h, --human-readable', '人类可读单位显示'),
      CommandOption('-T, --print-type', '显示文件系统类型'),
      CommandOption('-i, --inodes', '查看 inode 使用情况'),
      CommandOption('-a, --all', '显示所有文件系统'),
      CommandOption('-k / -m', '以 KB / MB 为单位显示'),
      CommandOption('-x <类型>', '排除指定类型的文件系统'),
      CommandOption('--total', '显示汇总行'),
    ],
    examples: [
      CommandExample('df -h', '查看磁盘空间使用'),
      CommandExample('df -h /home', '查看 /home 所在文件系统'),
      CommandExample('df -i', '查看 inode 使用情况'),
      CommandExample('df -hT', '查看空间和文件系统类型'),
      CommandExample('df -h --total', '查看各分区及总计'),
      CommandExample('df -h -x tmpfs -x devtmpfs', '只看真实磁盘分区'),
    ],
  ),
  LinuxCommand(
    name: 'du',
    category: CategoryId.disk,
    function: '查看目录或文件的磁盘占用',
    basicUsage:
        'du 是 disk usage 的缩写，统计目录或文件占用了多少磁盘空间。最常用的是 du -sh 目录：-s 只显示总计、-h 人类可读单位，例如 du -sh /var/log 看日志目录总占用。不带 -s 时会递归列出每个子目录的占用，du -sh * 则是看当前目录下每个条目的占用，du -h --max-depth=1 限制显示层级，是"找出谁在占磁盘"的标准做法。du 常配合 sort 找出空间大户：du -sh * | sort -rh | head。它和 df 的区别前面说过，du 是从下往上数文件，df 是从上往下看分区。',
    options: [
      CommandOption('-s, --summarize', '只显示总计'),
      CommandOption('-h, --human-readable', '人类可读单位'),
      CommandOption('-a, --all', '包含文件而不只是目录'),
      CommandOption('--max-depth=<层数>', '限制显示深度'),
      CommandOption('-c', '显示汇总'),
      CommandOption('--exclude <模式>', '排除匹配的文件'),
      CommandOption('-x', '不跨文件系统统计'),
    ],
    examples: [
      CommandExample('du -sh dir', '查看目录总占用'),
      CommandExample('du -sh *', '查看当前目录各条目占用'),
      CommandExample('du -h --max-depth=1', '只看一层子目录的占用'),
      CommandExample('du -sh * | sort -rh | head', '找出占用最大的几个'),
      CommandExample('du -ah dir | sort -rh | head', '含文件，按大小排行'),
      CommandExample('du -sh --exclude="*.log" dir', '统计时排除日志文件'),
    ],
  ),
  LinuxCommand(
    name: 'mount',
    category: CategoryId.disk,
    function: '挂载文件系统',
    basicUsage:
        'mount 把文件系统挂载到目录树上的某个挂载点，让存储设备（磁盘分区、U 盘、网络盘）可以被访问。不带参数执行 mount 会列出当前所有已挂载的文件系统。挂载操作用法 mount 设备 挂载点，例如 mount /dev/sdb1 /mnt 把分区挂到 /mnt；mount -o 可以指定挂载选项，如 -o ro 只读挂载、-o loop 挂载 ISO 镜像文件（mount -o loop file.iso /mnt）。挂载本质上是把设备的文件系统"接入"到统一的目录树——Linux 一切皆文件，所有存储都体现在 / 根目录下的某个挂载点上。U 盘插入后往往由系统自动挂载，手动挂载则需要 root 权限。',
    options: [
      CommandOption('-t <类型>', '指定文件系统类型'),
      CommandOption('-o <选项>', '挂载选项，如 ro、rw、loop'),
      CommandOption('-a', '挂载 /etc/fstab 中的所有条目'),
      CommandOption('--bind', '绑定挂载（目录到目录）'),
    ],
    examples: [
      CommandExample('mount', '查看所有挂载'),
      CommandExample('sudo mount /dev/sdb1 /mnt', '挂载分区'),
      CommandExample('sudo mount -o loop file.iso /mnt', '挂载 ISO 镜像'),
      CommandExample('sudo mount -o ro /dev/sdb1 /mnt', '只读挂载'),
      CommandExample('sudo mount -t vfat /dev/sdb1 /mnt', '按类型挂载 U 盘'),
      CommandExample('sudo mount --bind /src /dst', '绑定挂载目录'),
    ],
  ),
  LinuxCommand(
    name: 'umount',
    category: CategoryId.disk,
    function: '卸载文件系统',
    basicUsage:
        'umount（注意拼写没有 n）卸载已挂载的文件系统，用法 umount 挂载点 或 umount 设备。卸载前需要确保没有进程正在使用该文件系统（否则会报 device is busy），可以用 lsof 或 fuser 找出占用进程。拔 U 盘前务必先 umount，否则可能造成数据未写入、文件损坏。常用选项 -l 懒卸载（lazy，立即从目录树摘除、后台真正卸载）、-f 强制卸载。安全移除可移动设备的标准流程就是 sync + umount。',
    options: [
      CommandOption('-l, --lazy', '懒卸载，立即从目录树摘除'),
      CommandOption('-f, --force', '强制卸载'),
      CommandOption('-a', '卸载 /etc/fstab 中的条目'),
    ],
    examples: [
      CommandExample('sudo umount /mnt', '卸载挂载点'),
      CommandExample('sudo umount /dev/sdb1', '按设备卸载'),
      CommandExample('sudo umount -l /mnt', '懒卸载'),
    ],
  ),
  LinuxCommand(
    name: 'fdisk',
    category: CategoryId.disk,
    function: '磁盘分区管理工具',
    basicUsage:
        'fdisk 是传统的磁盘分区工具，用于查看和创建、删除、调整磁盘分区表（MBR 和 GPT）。sudo fdisk /dev/sda 进入交互式界面，用 p 打印分区表、n 新建分区、d 删除分区、w 写入并退出、q 不保存退出。fdisk -l 列出所有磁盘和分区信息。fdisk 的历史可以追溯到 IBM PC 时代，是最古老的分区工具之一。它的操作是交互式的、破坏性的，误操作会毁掉数据，务必谨慎。现代更友好的替代有 parted（支持更多分区表类型）和图形化工具 gparted。',
    options: [
      CommandOption('-l', '列出所有磁盘分区'),
      CommandOption('（交互命令）p/n/d/w/q', '打印/新建/删除/写入/退出'),
    ],
    examples: [
      CommandExample('sudo fdisk -l', '列出磁盘和分区'),
      CommandExample('sudo fdisk -l /dev/sda', '列出指定磁盘的分区'),
      CommandExample('sudo fdisk /dev/sda', '进入分区交互界面'),
    ],
  ),
  LinuxCommand(
    name: 'parted',
    category: CategoryId.disk,
    function: '磁盘分区管理（支持 GPT）',
    basicUsage:
        'parted 是 GNU 的分区工具，比 fdisk 更现代，对 GPT 分区表和大容量磁盘支持更好。parted -l 列出分区，sudo parted /dev/sda 进入交互，print 查看、mklabel gpt 创建 GPT 分区表、mkpart 创建分区、rm 删除。它支持脚本化的非交互操作，例如 parted /dev/sda mklabel gpt 一步创建 GPT 表。parted 同样是破坏性工具，操作前要确认目标磁盘无误。',
    options: [
      CommandOption('-l', '列出所有磁盘分区'),
      CommandOption('mklabel <类型>', '创建分区表（gpt/msdos）'),
      CommandOption('mkpart', '创建分区'),
      CommandOption('print', '查看分区表'),
    ],
    examples: [
      CommandExample('sudo parted -l', '列出所有分区'),
      CommandExample('sudo parted /dev/sda mklabel gpt', '创建 GPT 分区表'),
      CommandExample('sudo parted /dev/sda print', '查看分区表'),
    ],
  ),
  LinuxCommand(
    name: 'mkfs',
    category: CategoryId.disk,
    function: '创建文件系统（格式化）',
    basicUsage:
        'mkfs 是 make filesystem 的缩写，在分区上创建文件系统，即俗称的"格式化"。mkfs 本身是各种具体工具的入口，通过 -t 指定类型，mkfs -t ext4 /dev/sdb1 在分区上建 ext4 文件系统；也可以直接用具体命令 mkfs.ext4、mkfs.xfs、mkfs.vfat 等。格式化会清空分区上的数据，操作前必须确认目标设备正确。新磁盘的使用流程通常是：fdisk/parted 分区 → mkfs 格式化 → mount 挂载。',
    options: [
      CommandOption('-t <类型>', '指定文件系统类型'),
      CommandOption('-V', '显示详细信息'),
    ],
    examples: [
      CommandExample('sudo mkfs.ext4 /dev/sdb1', '格式化为 ext4'),
      CommandExample('sudo mkfs -t xfs /dev/sdb1', '格式化为 xfs'),
      CommandExample('sudo mkfs.vfat /dev/sdb1', '格式化为 FAT32'),
    ],
  ),
  LinuxCommand(
    name: 'mkfs.ext4',
    category: CategoryId.disk,
    function: '创建 ext4 文件系统',
    basicUsage:
        'mkfs.ext4 在分区上创建 Linux 最常用的 ext4 文件系统。ext4 是 ext3 的继任者，支持更大的文件和卷、延迟分配、日志等功能，是多数发行版的默认文件系统。用法 mkfs.ext4 /dev/sdb1，-L 设置卷标（label），-m 设置保留空间百分比（默认 5% 预留给 root）。它是 mkfs -t ext4 的直接等价命令。',
    options: [
      CommandOption('-L <卷标>', '设置卷标'),
      CommandOption('-m <百分比>', '设置 root 保留空间比例'),
      CommandOption('-b <块大小>', '设置块大小'),
    ],
    examples: [
      CommandExample('sudo mkfs.ext4 /dev/sdb1', '创建 ext4 文件系统'),
      CommandExample('sudo mkfs.ext4 -L data /dev/sdb1', '带卷标创建'),
    ],
  ),
  LinuxCommand(
    name: 'fsck',
    category: CategoryId.disk,
    function: '检查并修复文件系统',
    basicUsage:
        'fsck 是 filesystem check 的缩写，检查和修复文件系统的一致性，类似 Windows 的磁盘检查。文件系统因突然断电、非正常卸载而出现错误时，fsck 能修复损坏。用法 fsck /dev/sda1，也可以调用具体版本 fsck.ext4。检查前必须先卸载目标文件系统（不能在挂载状态下检查），-y 自动对所有问题回答"是"，-n 只检查不修复（模拟），-f 强制检查。系统启动时若检测到异常会自动运行 fsck。它是文件系统急救箱里的核心工具。',
    options: [
      CommandOption('-y', '自动修复，对所有问题回答是'),
      CommandOption('-n', '只检查不修改'),
      CommandOption('-f', '强制检查'),
      CommandOption('-a', '自动修复'),
    ],
    examples: [
      CommandExample('sudo fsck /dev/sda1', '检查文件系统'),
      CommandExample('sudo fsck -y /dev/sda1', '自动修复错误'),
      CommandExample('sudo fsck -n /dev/sda1', '只检查不修改'),
    ],
  ),
  LinuxCommand(
    name: 'blkid',
    category: CategoryId.disk,
    function: '查看块设备的 UUID 和文件系统类型',
    basicUsage:
        'blkid 显示块设备（分区、磁盘）的 UUID、文件系统类型、卷标等属性，是定位和识别磁盘的权威工具。UUID 是文件系统的唯一标识符，比 /dev/sdb1 这种会随插拔变化的设备名更稳定，所以 /etc/fstab 挂载配置通常用 UUID 来标识设备。blkid 不带参数列出所有设备，blkid /dev/sdb1 查指定设备。装机、写 fstab、排查"挂载对不上"问题时都要靠它拿到 UUID。',
    options: [
      CommandOption('（无参数）', '列出所有块设备信息'),
      CommandOption('-s <标签>', '只显示指定属性'),
      CommandOption('-o <格式>', '指定输出格式'),
    ],
    examples: [
      CommandExample('sudo blkid', '查看所有设备的 UUID'),
      CommandExample('sudo blkid /dev/sdb1', '查看指定分区信息'),
    ],
  ),
  LinuxCommand(
    name: 'swapon',
    category: CategoryId.disk,
    function: '启用交换分区',
    basicUsage:
        'swapon 启用交换空间（swap）。swap 是磁盘上划出的一块区域，当物理内存不足时系统会把不常用的内存页交换到磁盘，作为内存的"后备"。swapon -s 查看当前启用的交换空间，swapon /dev/sdb2 启用某个交换分区，swapon -a 启用 fstab 里定义的所有交换。swap 的管理在现代系统里常由 systemd 或 swapfile 完成。内存紧张时检查 swap 是否启用、是否需要扩容，就会用到它。',
    options: [
      CommandOption('-s, --show', '显示交换空间状态'),
      CommandOption('-a', '启用所有已定义的交换'),
    ],
    examples: [
      CommandExample('swapon -s', '查看交换空间'),
      CommandExample('sudo swapon /dev/sdb2', '启用交换分区'),
    ],
  ),
  LinuxCommand(
    name: 'swapoff',
    category: CategoryId.disk,
    function: '停用交换分区',
    basicUsage:
        'swapoff 停用交换空间，是 swapon 的反操作。swapoff /dev/sdb2 停用某交换分区，swapoff -a 停用所有交换。它常用于调整交换配置前先关闭、或临时释放内存压力。',
    options: [
      CommandOption('-a', '停用所有交换空间'),
    ],
    examples: [
      CommandExample('sudo swapoff /dev/sdb2', '停用交换分区'),
      CommandExample('sudo swapoff -a', '停用所有交换'),
    ],
  ),
  LinuxCommand(
    name: 'sync',
    category: CategoryId.disk,
    function: '把内存缓冲数据写入磁盘',
    basicUsage:
        'sync 强制把内存中尚未写入磁盘的缓冲数据立即刷到磁盘。Linux 为提高性能会把写操作缓存在内存里、延迟真正落盘，这带来一个风险：突然断电或拔设备可能丢失还没落盘的数据。sync 就是那个"把脏数据冲下去"的保险。拔 U 盘前先 sync 是好习惯（虽然现代系统 umount 时也会自动 sync）。sync 命令本身不带参数，执行完即返回。',
    options: [
      CommandOption('（无参数）', '将缓冲数据同步到磁盘'),
      CommandOption('-d', '只同步数据不同步元数据'),
    ],
    examples: [
      CommandExample('sync', '立即刷新缓冲到磁盘'),
      CommandExample('sync && umount /mnt', '同步后卸载设备'),
    ],
  ),
  LinuxCommand(
    name: 'e2fsck',
    category: CategoryId.disk,
    function: '检查和修复 ext 文件系统',
    basicUsage:
        'e2fsck 专门检查和修复 ext2/ext3/ext4 文件系统，是 fsck 针对 ext 家族的底层实现。用法 e2fsck /dev/sda1，-y 自动修复、-f 强制检查、-p 自动修复（不询问）、-n 只读检查。它通常在系统崩溃后或定期维护时使用，能修复 inode、目录结构、日志等各类损坏。',
    options: [
      CommandOption('-y', '自动回答是'),
      CommandOption('-p', '自动修复'),
      CommandOption('-f', '强制检查'),
      CommandOption('-n', '只读检查不修改'),
    ],
    examples: [
      CommandExample('sudo e2fsck /dev/sda1', '检查 ext 文件系统'),
      CommandExample('sudo e2fsck -f /dev/sda1', '强制检查'),
    ],
  ),
  LinuxCommand(
    name: 'resize2fs',
    category: CategoryId.disk,
    function: '调整 ext 文件系统大小',
    basicUsage:
        'resize2fs 调整 ext2/ext3/ext4 文件系统的大小，使其匹配分区的新大小。典型场景是扩容：先用 fdisk/parted 把分区扩大，再用 resize2fs /dev/sda1 让文件系统填满新分区。不带参数时它自动扩展到分区大小，也可以指定目标大小 resize2fs /dev/sda1 20G。缩小文件系统需要先卸载。配合 LVM 在线扩容是它的高光时刻。',
    options: [
      CommandOption('（设备） [大小]', '调整到指定大小，默认扩展到分区'),
      CommandOption('-p', '显示进度'),
    ],
    examples: [
      CommandExample('sudo resize2fs /dev/sda1', '扩展到整个分区'),
      CommandExample('sudo resize2fs /dev/sda1 20G', '调整到 20G'),
    ],
  ),
];
