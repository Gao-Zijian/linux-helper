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
  bool _showToTop = false; // 离开顶部时显示置顶按钮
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
    // 离开顶部（超过约 200px）才显示置顶按钮
    final shouldShow = pos.pixels > 200;
    if (shouldShow != _showToTop && mounted) {
      setState(() => _showToTop = shouldShow);
    }
    if (pos.maxScrollExtent <= 0) return;
    final p = (pos.pixels / pos.maxScrollExtent).clamp(0.0, 1.0);
    if ((p - _progress).abs() > 0.001 && mounted) {
      setState(() => _progress = p);
    }
  }

  void _scrollToTop() {
    _scrollCtrl.animateTo(
      0,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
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
        _showToTop = false;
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

            // 右下角置顶按钮：置顶时隐藏，否则显示
            Positioned(
              right: 16,
              bottom: 20,
              child: AnimatedOpacity(
                opacity: _showToTop ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: IgnorePointer(
                  ignoring: !_showToTop,
                  child: FloatingActionButton.small(
                    heroTag: 'scroll_to_top',
                    onPressed: _scrollToTop,
                    backgroundColor: scheme.primary,
                    foregroundColor: Colors.white,
                    child: const Icon(Icons.keyboard_arrow_up, size: 26),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ---------------- 选项区：单段文字流（flag 灰白块 + 冒号 + 解释顶格） ----------------
  Widget _buildOptions(BuildContext context, String markdown) {
    final widgets = <Widget>[];

    for (final raw in markdown.split('\n')) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) continue;

      // 去掉无序列表前缀；保留反引号，交给 inlineRichText 渲染成灰白块
      final content =
          (trimmed.startsWith('- ') || trimmed.startsWith('* '))
              ? trimmed.substring(2)
              : trimmed;

      // 整段一个文字流：flag 灰白块、冒号、解释顺序排列，
      // 换行时顶格对齐（不缩进），inlineRichText 自动处理反引号高亮
      widgets.add(Padding(
        padding: const EdgeInsets.only(bottom: 12), // 选项间一个空行间距
        child: MarkdownBlock.inlineRichText(
          context,
          content,
          fontSize: 14,
          height: 1.6,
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
