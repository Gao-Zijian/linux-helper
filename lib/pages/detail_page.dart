import 'package:flutter/material.dart';

import '../models/command.dart';
import '../widgets/markdown_block.dart';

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
      key: ValueKey(command.name), // 切换命令时重建列表，滚动位置归顶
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

        // 基本用法（Markdown）
        if (command.basicUsage.isNotEmpty) ...[
          _sectionTitle(context, '基本用法'),
          _card(
            context,
            MarkdownBlock(text: command.basicUsage),
          ),
        ],

        // 常用选项（Markdown 列表 → flag chip + 说明）
        if (command.options.isNotEmpty) ...[
          _sectionTitle(context, '常用选项'),
          _card(
            context,
            _buildOptions(context, command.options),
          ),
        ],

        // 常用用法示例（Markdown）
        if (command.examples.isNotEmpty) ...[
          _sectionTitle(context, '常用用法示例'),
          _card(
            context,
            MarkdownBlock(text: command.examples),
          ),
        ],
      ],
    );
  }

  // ---------------- 选项区：统一灰色、无缩进、选项间留白 ----------------
  Widget _buildOptions(BuildContext context, String markdown) {
    const optionColor = Color(0xFF555555); // 统一灰色
    final widgets = <Widget>[];
    final lines = markdown.split('\n');

    for (final raw in lines) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) continue;

      String content;
      if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
        // 列表项：去掉 "- " 前缀
        content = trimmed.substring(2);
      } else {
        // 尾注段落等普通行
        content = trimmed;
      }
      // 去掉行内代码反引号，保留文字本身
      content = content.replaceAllMapped(
        RegExp(r'`([^`]+)`'),
        (m) => m.group(1) ?? '',
      );

      widgets.add(Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          content,
          style: const TextStyle(
            fontSize: 14,
            height: 1.6,
            color: optionColor,
          ),
        ),
      ));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  // ---------------- 通用组件 ----------------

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
}
