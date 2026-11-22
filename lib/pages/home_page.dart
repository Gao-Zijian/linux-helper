import 'package:flutter/material.dart';

import '../data/all_commands.dart';
import '../models/command.dart';
import 'detail_page.dart';

/// 排序方式
enum SortMode {
  alphabetical, // 按命令字典序升序
  byCategory, // 按功能分组
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // 列表条目固定高度（dense ListTile）与分类头固定高度，用于计算偏移
  static const _tileHeight = 64.0;
  static const _headerHeight = 36.0;

  // 根 Scaffold 的 key：欢迎页「打开命令列表」按钮与 _openCommand
  // 都在 Scaffold 之下，Scaffold.of(context) 找不到根 Scaffold，
  // 必须用 key 直接打开抽屉。
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  SortMode _sortMode = SortMode.alphabetical;
  String _keyword = '';
  final _searchController = TextEditingController();

  // 按功能分组时的折叠状态（true = 已展开）；默认全部折叠
  final Set<String> _expandedCats = {};

  // 命令列表滚动控制器 + 各命令条目相对列表顶部的累计偏移，
  // 用于从详情页再次打开抽屉时滚动到当前命令的位置。
  // offset 在 build 内同步重建，抽屉打开动画期间不变，定位稳定。
  final _drawerScrollCtrl = ScrollController();
  final Map<String, double> _tileOffsets = {};
  bool _pendingScrollToCurrent = false;
  double _listExtent = 0; // 列表可视高度，用于 clamp

  // 当前查看的命令；为 null 时显示欢迎页
  LinuxCommand? _current;

  @override
  void dispose() {
    _searchController.dispose();
    _drawerScrollCtrl.dispose();
    super.dispose();
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
    _scheduleScrollAfterOpen();
  }

  /// 抽屉打开动画（约 250ms）结束后再定位到当前命令
  void _scheduleScrollAfterOpen() {
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted && _pendingScrollToCurrent) _onDrawerOpened();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        title: Text(
          _current == null ? 'linux-helper' : '命令详情',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        // 有抽屉时左侧自动显示汉堡图标；详情页额外提供「返回首页」按钮
        actions: _current == null
            ? null
            : [
                IconButton(
                  tooltip: '返回首页',
                  icon: const Icon(Icons.home_outlined),
                  onPressed: () => setState(() => _current = null),
                ),
              ],
      ),
      // 唯一的抽屉，位于根 Scaffold，任意界面（首页/详情）都能从左侧划出
      drawer: Drawer(
        width: 300,
        child: SafeArea(
          child: Column(
            children: [
              _buildDrawerHeader(context),
              _buildSortSwitcher(context),
              _buildSearchField(context),
              const Divider(height: 1),
              Expanded(child: _buildCommandList(context)),
            ],
          ),
        ),
      ),
      // 左侧 1/3 屏宽为手势热区：从这里任意位置右划都划出命令列表。
      // translucent 不拦截点击/竖向滚动，仅接管水平右划手势。
      body: Stack(
        children: [
          _current == null
              ? _buildWelcome(context)
              : CommandDetailView(command: _current!),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = MediaQuery.sizeOf(context).width / 3;
                return SizedBox(
                  width: width,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onHorizontalDragEnd: (details) {
                      final v = details.primaryVelocity ?? 0;
                      if (v > 200) {
                        // 右划速度超过阈值：打开抽屉并定位到当前命令
                        _pendingScrollToCurrent = _current != null;
                        _scaffoldKey.currentState?.openDrawer();
                        _scheduleScrollAfterOpen();
                      }
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openCommand(LinuxCommand cmd) {
    // 点选命令后清空搜索词，避免抽屉重开时列表仍被过滤
    _keyword = '';
    _searchController.clear();
    Navigator.pop(context); // 关闭抽屉
    setState(() => _current = cmd);
    // 预先请求：等抽屉（无论按钮还是手势）下次打开时定位到该命令
    _pendingScrollToCurrent = true;
    Future.delayed(const Duration(milliseconds: 1800), () {
      // 兜底：若 1.8s 内抽屉没被打开（含打开动画），放弃定位标记，
      // 避免稍后用户随手划开抽屉时列表突然跳动
      if (mounted) _pendingScrollToCurrent = false;
    });
  }

  /// 抽屉打开后滚动到当前命令；此时布局已完成、偏移已记录
  void _onDrawerOpened() {
    if (!_pendingScrollToCurrent) return;
    _pendingScrollToCurrent = false;
    _scrollToCurrent();
  }

  void _scrollToCurrent() {
    final cmd = _current;
    if (cmd == null) return;
    final offset = _tileOffsets[cmd.name];
    if (offset == null) return; // 被折叠/被过滤，不可见，保持原位
    // 抽屉打开动画期间控制器可能还没挂载，稍后重试一次
    if (!_drawerScrollCtrl.hasClients) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _scrollToCurrent();
      });
      return;
    }
    final target = (offset - _listExtent / 3).clamp(
      0.0,
      _drawerScrollCtrl.position.maxScrollExtent,
    );
    _drawerScrollCtrl.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  // ---------------- 抽屉头部 ----------------
  Widget _buildDrawerHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Theme.of(context).colorScheme.primary,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Linux 命令手册',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '共收录 $totalCommands 条命令 · 支持离线使用',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ---------------- 排序切换 ----------------
  Widget _buildSortSwitcher(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Row(
        children: [
          _sortChip('按字典序', SortMode.alphabetical, Icons.sort_by_alpha),
          const SizedBox(width: 8),
          _sortChip('按功能分组', SortMode.byCategory, Icons.category),
        ],
      ),
    );
  }

  Widget _sortChip(String label, SortMode mode, IconData icon) {
    final selected = _sortMode == mode;
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => setState(() => _sortMode = mode),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? scheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  color: selected ? Colors.white : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- 搜索框 ----------------
  Widget _buildSearchField(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _keyword = v.trim()),
        decoration: InputDecoration(
          hintText: '搜索命令…',
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: _keyword.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  tooltip: '清除搜索',
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _keyword = '');
                  },
                ),
          isDense: true,
          filled: true,
          fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // ---------------- 命令列表 ----------------
  Widget _buildCommandList(BuildContext context) {
    final filtered = allCommands
        .where((c) => c.name.toLowerCase().contains(_keyword.toLowerCase()))
        .toList();

    if (filtered.isEmpty) {
      return const Center(child: Text('未找到匹配的命令'));
    }

    // 先重建命令偏移表（供重开抽屉时定位当前命令）
    _tileOffsets.clear();

    if (_sortMode == SortMode.alphabetical) {
      filtered.sort((a, b) => a.name.compareTo(b.name));
      for (var i = 0; i < filtered.length; i++) {
        _tileOffsets[filtered[i].name] = i * _tileHeight;
      }
      return _measuredList(
        ListView.builder(
          controller: _drawerScrollCtrl,
          itemCount: filtered.length,
          itemBuilder: (context, i) => _commandTile(filtered[i]),
        ),
      );
    }

    // 按功能分组：分类可折叠，默认全部折叠
    final grouped = <String, List<LinuxCommand>>{};
    for (final c in filtered) {
      grouped.putIfAbsent(c.category, () => []).add(c);
    }
    final categories = CategoryId.all
        .where((cat) => grouped.containsKey(cat.id))
        .toList();

    // 搜索时自动展开所有匹配分类，否则用户会以为搜不到
    if (_keyword.isNotEmpty) {
      for (final cat in categories) {
        _expandedCats.add(cat.id);
      }
    }

    final items = <Widget>[];
    double top = 0;
    for (final cat in categories) {
      final list = grouped[cat.id]!;
      list.sort((a, b) => a.name.compareTo(b.name));
      final expanded = _expandedCats.contains(cat.id);
      items.add(_categoryHeader(cat, list.length, expanded));
      top += _headerHeight; // 每个分类头都占位（无论折叠与否）
      if (expanded) {
        for (var i = 0; i < list.length; i++) {
          items.add(_commandTile(list[i]));
          _tileOffsets[list[i].name] = top + i * _tileHeight;
        }
        top += list.length * _tileHeight;
      }
    }
    return _measuredList(
      ListView(
        controller: _drawerScrollCtrl,
        children: items,
      ),
    );
  }

  /// 列表高度测量 + 抽屉打开后触发定位
  Widget _measuredList(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _listExtent = constraints.maxHeight;
        return NotificationListener<ScrollNotification>(
          onNotification: (_) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && _pendingScrollToCurrent) _onDrawerOpened();
            });
            return false;
          },
          child: child,
        );
      },
    );
  }

  Widget _categoryHeader(CommandCategory cat, int count, bool expanded) {
    final scheme = Theme.of(context).colorScheme;
    // 分类头固定高度，用于计算列表偏移
    return SizedBox(
      height: _headerHeight,
      child: InkWell(
        onTap: () => setState(() {
          if (!_expandedCats.remove(cat.id)) _expandedCats.add(cat.id);
        }),
        child: Container(
          width: double.infinity,
          color: scheme.surfaceContainerHighest,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Text(cat.icon, style: const TextStyle(fontSize: 14)),
              const SizedBox(width: 6),
              Text(
                cat.name,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$count',
                style: TextStyle(fontSize: 12, color: scheme.outline),
              ),
              const Spacer(),
              Icon(
                expanded ? Icons.expand_less : Icons.expand_more,
                size: 18,
                color: scheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _commandTile(LinuxCommand cmd) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: _tileHeight,
      child: ListTile(
        dense: true,
        leading: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            cmd.name.characters.first,
            style: TextStyle(
              color: scheme.primary,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
        title: Text(
          cmd.name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: 'monospace',
          ),
        ),
        subtitle: Text(
          cmd.function,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12),
        ),
        onTap: () => _openCommand(cmd),
      ),
    );
  }

  // ---------------- 欢迎页 ----------------
  Widget _buildWelcome(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.terminal,
                size: 44,
                color: Color(0xFF1E88E5),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Linux 命令手册',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '共收录 $totalCommands 条常用 Linux 命令，支持离线查阅。\n从屏幕左侧 1/3 区域右划，或点左上角菜单打开命令列表。',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _openDrawer,
              icon: const Icon(Icons.menu),
              label: const Text('打开命令列表'),
            ),
          ],
        ),
      ),
    );
  }
}
