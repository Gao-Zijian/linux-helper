import 'package:flutter_test/flutter_test.dart';

import 'package:linux_helper/main.dart';
import 'package:linux_helper/data/all_commands.dart';

void main() {
  testWidgets('App 启动并显示标题', (WidgetTester tester) async {
    await tester.pumpWidget(const LinuxHelperApp());
    expect(find.text('linux-helper'), findsOneWidget);
    expect(find.text('Linux 命令手册'), findsOneWidget);
  });

  test('命令数据完整性校验', () {
    expect(totalCommands, greaterThan(150));
    final names = allCommands.map((c) => c.name).toSet();
    expect(names.length, allCommands.length, reason: '命令名不应重复');
    for (final c in allCommands) {
      expect(c.name, isNotEmpty);
      expect(c.function, isNotEmpty);
      expect(c.basicUsage, isNotEmpty);
    }
  });
}
