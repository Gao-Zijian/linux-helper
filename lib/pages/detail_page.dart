import 'package:flutter/material.dart';

import '../models/command.dart';

/// 命令详情内容（嵌入主 Scaffold 的 body 中，不单独建路由，
/// 从而保证左侧抽屉命令列表在任意界面都能划出）
class CommandDetailView extends StatelessWidget {
  const CommandDetailView({super.key, required this.command});

  final LinuxCommand command;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final category = CategoryId.of(command.category);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      children: [
        // 左上角：命令名（大号加粗）+ 分类
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    command.name,
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${category.icon} ${category.name}',
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // 功能（一句话描述）
        _sectionTitle(context, '功能'),
        _card(
          context,
          Text(
            command.function,
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              fontWeight: FontWeight.w500,
              color: scheme.onSurface,
            ),
          ),
        ),

        // 基本用法（详细介绍，自动分段）
        _sectionTitle(context, '基本用法'),
        _card(
          context,
          Text(
            _paragraphify(command.basicUsage),
            style: TextStyle(
              fontSize: 15,
              height: 1.75,
              color: scheme.onSurface,
            ),
          ),
        ),

        // 常用选项
        if (command.options.isNotEmpty) ...[
          _sectionTitle(context, '常用选项'),
          _card(
            context,
            Column(
              children: [
                for (final o in command.options) _optionRow(context, o),
              ],
            ),
          ),
        ],

        // 常用用法示例
        if (command.examples.isNotEmpty) ...[
          _sectionTitle(context, '常用用法示例'),
          _card(
            context,
            Column(
              children: [
                for (final e in command.examples) _exampleRow(context, e),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // 把长段介绍按句号拆成段落，每 2 句一段，便于阅读
  String _paragraphify(String text) {
    final sentences = <String>[];
    final buffer = StringBuffer();
    for (final ch in text.split('')) {
      buffer.write(ch);
      if (ch == '。') {
        sentences.add(buffer.toString());
        buffer.clear();
      }
    }
    if (buffer.isNotEmpty) sentences.add(buffer.toString());

    if (sentences.length <= 3) return text;

    final out = StringBuffer();
    for (var i = 0; i < sentences.length; i++) {
      out.write(sentences[i]);
      if ((i + 1) % 2 == 0 && i + 1 < sentences.length) {
        out.write('\n\n');
      }
    }
    return out.toString();
  }

  Widget _sectionTitle(BuildContext context, String title) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8EAF0)),
      ),
      child: child,
    );
  }

  Widget _optionRow(BuildContext context, CommandOption o) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(minWidth: 90),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              o.flag,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: scheme.primary,
                fontFamily: 'monospace',
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              o.desc,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: scheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 示例：功能/说明在上，命令（黑白代码块）在下
  Widget _exampleRow(BuildContext context, CommandExample e) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 功能 / 说明
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.arrow_right, size: 18, color: scheme.primary),
              const SizedBox(width: 2),
              Expanded(
                child: Text(
                  e.desc,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // 命令（黑白风格代码块）
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F7),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFD9D9D9)),
            ),
            child: SelectableText(
              e.cmd,
              style: const TextStyle(
                fontSize: 14,
                fontFamily: 'monospace',
                color: Color(0xFF1A1A1A),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
