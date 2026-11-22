import 'dart:io';

import 'package:linux_helper/data/all_commands.dart';
import 'package:linux_helper/models/command.dart';

/// 生成命令文档骨架：
/// 工作区 docs/<分组中文名>/<命令名>.md，每个文件含空的四节骨架。
void main() {
  final root = Directory('docs');
  if (root.existsSync()) {
    root.deleteSync(recursive: true);
  }

  final byCat = <String, List<String>>{};
  for (final c in allCommands) {
    byCat.putIfAbsent(c.category, () => []).add(c.name);
  }

  var files = 0;
  for (final cat in CategoryId.all) {
    final names = byCat[cat.id];
    if (names == null) continue;
    names.sort();
    final dir = Directory('${root.path}/${cat.name}');
    dir.createSync(recursive: true);
    for (final name in names) {
      final f = File('${dir.path}/$name.md');
      f.writeAsStringSync(
        '# $name\n'
        '\n'
        '## 功能\n'
        '\n'
        '## 基本用法\n'
        '\n'
        '## 常用选项\n'
        '\n'
        '## 常用用法示例\n'
        '\n',
      );
      files++;
    }
  }
  print('generated $files files in ${byCat.length} folders');
}
