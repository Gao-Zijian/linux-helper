import 'dart:async';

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

  // 自定义滚动条：长度固定，位置随滚动变化，静止后隐藏
  static const _thumbH = 56.0;
  bool _barVisible = false;
  double _progress = 0;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScrollChanged);
  }

  void _onScrollChanged() {
    if (!_scrollCtrl.hasClients) return;
    final pos = _scrollCtrl.position;
    if (pos.maxScrollExtent <= 0) return;
    final p = (pos.pixels / pos.maxScrollExtent).clamp(0.0, 1.0);
    if ((p - _progress).abs() > 0.001 && mounted) {
      setState(() => _progress = p);
    }
  }

  bool _onScrollNotification(ScrollNotification n) {
    if (n is ScrollUpdateNotification || n is ScrollStartNotification) {
      if (!mounted) return false;
      if (!_barVisible) setState(() => _barVisible = true);
      _hideTimer?.cancel();
      _hideTimer = Timer(const Duration(milliseconds: 1200), () {
        if (mounted) setState(() => _barVisible = false);
      });
    }
    return false;
  }

  @override
  void didUpdateWidget(covariant CommandDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 切换到另一条命令时滚动位置归顶
    if (oldWidget.command.name != widget.command.name && mounted) {
      _scrollCtrl.jumpTo(0);
      setState(() {
        _progress = 0;
        _barVisible = false;
      });
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _scrollCtrl.removeListener(_onScrollChanged);
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final category = CategoryId.of(widget.command.category);

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewH = constraints.maxHeight;
        final thumbTop = _progress * (viewH - _thumbH).clamp(0.0, double.infinity);

        return Stack(
          children: [
            NotificationListener<ScrollNotification>(
              onNotification: _onScrollNotification,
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

                  // 常用选项（flag 代码块 + 普通正文解释）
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
            ),

            // 右侧固定长度滚动指示器：滑动时显示、静止后隐藏
            Positioned(
              right: 2,
              top: thumbTop,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _barVisible ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    width: 4,
                    height: _thumbH,
                    decoration: BoxDecoration(
                      color: const Color(0x99000000),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ---------------- 选项区：flag 灰白代码块 + 解释普通正文 ----------------
  Widget _buildOptions(BuildContext context, String markdown) {
    const textColor = Color(0xFF333333); // 解释：普通正文色
    const flagColor = Color(0xFF444444); // flag：代码块内文字色
    final widgets = <Widget>[];

    for (final raw in markdown.split('\n')) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) continue;

      final isList = trimmed.startsWith('- ') || trimmed.startsWith('* ');
      final content = isList ? trimmed.substring(2) : trimmed;
      final plain = content.replaceAllMapped(
        RegExp(r'`([^`]+)`'),
        (m) => m.group(1) ?? '',
      );

      if (!isList) {
        // 尾注段落：整段普通正文
        widgets.add(Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            plain,
            style: const TextStyle(fontSize: 14, height: 1.6, color: textColor),
          ),
        ));
        continue;
      }

      // 以中文冒号（或英文冒号）分隔 flag 与解释
      var sep = content.indexOf('：');
      if (sep == -1) sep = content.indexOf(':');
      final flagText = (sep == -1 ? content : content.substring(0, sep))
          .replaceAll('`', '')
          .trim();
      final desc = sep == -1 ? '' : content.substring(sep + 1).trim();

      widgets.add(Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // flag：灰白代码块效果
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 170),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F7F7),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFD9D9D9)),
                ),
                child: Text(
                  flagText,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    fontFamily: 'monospace',
                    color: flagColor,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // 解释：普通正文样式
            Expanded(
              child: Text(
                desc,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: textColor,
                ),
              ),
            ),
          ],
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
