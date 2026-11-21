import '../models/command.dart';
import 'commands_file.dart';
import 'commands_text.dart';
import 'commands_search.dart';
import 'commands_system.dart';
import 'commands_process.dart';
import 'commands_network.dart';
import 'commands_permission.dart';
import 'commands_archive.dart';
import 'commands_disk.dart';
import 'commands_user.dart';
import 'commands_package.dart';
import 'commands_service.dart';
import 'commands_shell.dart';

/// 全部 Linux 命令数据（离线内置，无需网络）
final List<LinuxCommand> allCommands = [
  ...fileCommands,
  ...textCommands,
  ...searchCommands,
  ...systemCommands,
  ...processCommands,
  ...networkCommands,
  ...permissionCommands,
  ...archiveCommands,
  ...diskCommands,
  ...userCommands,
  ...packageCommands,
  ...serviceCommands,
  ...shellCommands,
];

/// 命令总数
int get totalCommands => allCommands.length;
