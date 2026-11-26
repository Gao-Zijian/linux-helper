/// Linux 命令数据模型
library;

/// 命令的常用选项（渲染时从 Markdown 列表解析）
class CommandOption {
  final String flag; // 选项，如 "-l" / "--all"
  final String desc; // 选项说明

  const CommandOption(this.flag, this.desc);
}

/// 一条 Linux 命令的完整教程信息
class LinuxCommand {
  final String name; // 命令名，如 "ls"
  final String category; // 所属功能分类 id（对应 CategoryId）
  final String function; // 一句话功能描述
  final String basicUsage; // 基本用法（Markdown 格式）
  final String options; // 常用选项（Markdown 格式）
  final String examples; // 常用用法示例（Markdown 格式）

  const LinuxCommand({
    required this.name,
    required this.category,
    required this.function,
    required this.basicUsage,
    this.options = '',
    this.examples = '',
  });
}

/// 命令功能分类
class CommandCategory {
  final String id;
  final String name; // 中文名
  final String icon; // 图标字符

  const CommandCategory(this.id, this.name, this.icon);
}

/// 分类 id 常量
class CategoryId {
  static const file = 'file';
  static const text = 'text';
  static const search = 'search';
  static const system = 'system';
  static const process = 'process';
  static const network = 'network';
  static const permission = 'permission';
  static const archive = 'archive';
  static const disk = 'disk';
  static const user = 'user';
  static const package = 'package';
  static const service = 'service';
  static const shell = 'shell';
  static const monitor = 'monitor';
  static const build = 'build';

  static const all = [
    CommandCategory(file, '文件与目录', '📁'),
    CommandCategory(text, '文本处理', '📝'),
    CommandCategory(search, '搜索与查找', '🔍'),
    CommandCategory(system, '系统信息', '🖥️'),
    CommandCategory(process, '进程管理', '⚙️'),
    CommandCategory(network, '网络工具', '🌐'),
    CommandCategory(permission, '权限管理', '🔐'),
    CommandCategory(archive, '压缩与归档', '🗜️'),
    CommandCategory(disk, '磁盘与文件系统', '💾'),
    CommandCategory(user, '用户与组', '👤'),
    CommandCategory(package, '软件包管理', '📦'),
    CommandCategory(service, '系统服务', '🔧'),
    CommandCategory(shell, 'Shell 内建', '🐚'),
    CommandCategory(monitor, '系统监控与排障', '📊'),
    CommandCategory(build, '编译与构建', '🔨'),
  ];

  /// 根据 id 找分类中文名
  static String nameOf(String id) {
    for (final c in all) {
      if (c.id == id) return c.name;
    }
    return '其他';
  }

  static CommandCategory of(String id) {
    for (final c in all) {
      if (c.id == id) return c;
    }
    return CommandCategory(id, id, '❓');
  }
}
