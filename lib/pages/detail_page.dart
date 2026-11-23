import 'package:flutter/material.dart';

import '../models/command.dart';
import '../widgets/markdown_block.dart';

/// 命令详情内容（嵌入主 Scaffold 的 body 中，不单独建路由，
/// 从而保证左侧抽屉命令列表在任意界面都能划出）
class CommandDetailView extends StatefulWidget {
  const CommandDetailView({super.key, required this.command});

  final LinuxCommand command;

  @override
  State<CommandDetailView> createState() => _CommandDetailViewState();
}

class _CommandDetailViewState extends State<CommandDetailView> {
  final _scrollCtrl = ScrollController();

  @override
  void didUpdateWidget(covariant CommandDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 切换到另一条命令时滚动位置归顶
    if (oldWidget.command.name != widget.command.name) {
      _scrollCtrl.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final category = CategoryId.of(widget.command.category);

    return Scrollbar(
      controller: _scrollCtrl,
      thumbVisibility: false, // 不滑动时隐藏，滚动时才显示
      child: ListView(
        controller: _scrollCtrl,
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
                    widget.command.name,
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
            widget.command.function,
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              fontWeight: FontWeight.w500,
              color: scheme.onSurface,
            ),
          ),
        ),

        // 基本用法（Markdown）
        if (widget.command.basicUsage.isNotEmpty) ...[
          _sectionTitle(context, '基本用法'),
          _card(
            context,
            MarkdownBlock(text: widget.command.basicUsage),
          ),
        ],

        // 常用选项（Markdown 列表 → flag chip + 说明）
        if (widget.command.options.isNotEmpty) ...[
          _sectionTitle(context, '常用选项'),
          _card(
            context,
            _buildOptions(context, widget.command.options),
          ),
        ],

        // 常用用法示例（Markdown）
        if (widget.command.examples.isNotEmpty) ...[
          _sectionTitle(context, '常用用法示例'),
          _card(
            context,
            MarkdownBlock(text: widget.command.examples),
          ),
        ],
      ],
      ),
    );
  }

  // ---------------- 选项区：代码块样式，选项间留白 ----------------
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
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F7F7),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFD9D9D9)),
          ),
          child: SelectableText(
            content,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.5,
              fontFamily: 'monospace',
              color: optionColor,
            ),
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
