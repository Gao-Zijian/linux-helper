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

  // ---------------- 选项区：解析 Markdown 列表 ----------------
  Widget _buildOptions(BuildContext context, String markdown) {
    final widgets = <Widget>[];
    final lines = markdown.split('\n');
    var i = 0;

    while (i < lines.length) {
      final trimmed = lines[i].trim();

      // 列表项：- `flag`：desc
      if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
        final itemText = trimmed.substring(2);
        final match =
            RegExp(r'^`([^`]+)`\s*[：:]\s*([\s\S]+)$').firstMatch(itemText);
        if (match != null) {
          widgets.add(_optionRow(context, match.group(1)!, match.group(2)!));
        } else {
          // 没有 flag 格式的列表项，按普通行渲染
          widgets.add(Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: MarkdownBlock.inlineRichText(context, itemText,
                fontSize: 14, height: 1.5),
          ));
        }
        i++;
        continue;
      }

      // 空行跳过
      if (trimmed.isEmpty) {
        i++;
        continue;
      }

      // 普通段落（选项区尾注等）
      final para = <String>[];
      while (i < lines.length &&
          lines[i].trim().isNotEmpty &&
          !lines[i].trim().startsWith('- ') &&
          !lines[i].trim().startsWith('* ')) {
        para.add(lines[i]);
        i++;
      }
      widgets.add(Padding(
        padding: const EdgeInsets.only(top: 10),
        child: MarkdownBlock.inlineRichText(context, para.join('\n'),
            fontSize: 14, height: 1.6),
      ));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  Widget _optionRow(BuildContext context, String flag, String desc) {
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
              flag,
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
            child: MarkdownBlock.inlineRichText(context, desc,
                fontSize: 14, height: 1.5),
          ),
        ],
      ),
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
