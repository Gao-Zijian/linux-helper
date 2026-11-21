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
  SortMode _sortMode = SortMode.alphabetical;
  String _keyword = '';
  final _searchController = TextEditingController();

  // 当前查看的命令；为 null 时显示欢迎页
  LinuxCommand? _current;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
      body: _current == null
          ? _buildWelcome(context)
          : CommandDetailView(command: _current!),
    );
  }

  void _openCommand(LinuxCommand cmd) {
    // 点选命令后清空搜索词，避免抽屉重开时列表仍被过滤
    _keyword = '';
    _searchController.clear();
    Navigator.pop(context); // 关闭抽屉
    setState(() => _current = cmd);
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

    if (_sortMode == SortMode.alphabetical) {
      filtered.sort((a, b) => a.name.compareTo(b.name));
      return ListView.builder(
        itemCount: filtered.length,
        itemBuilder: (context, i) => _commandTile(filtered[i]),
      );
    }

    // 按功能分组
    final grouped = <String, List<LinuxCommand>>{};
    for (final c in filtered) {
      grouped.putIfAbsent(c.category, () => []).add(c);
    }
    final categories = CategoryId.all
        .where((cat) => grouped.containsKey(cat.id))
        .toList();

    final items = <Widget>[];
    for (final cat in categories) {
      final list = grouped[cat.id]!;
      list.sort((a, b) => a.name.compareTo(b.name));
      items.add(_categoryHeader(cat, list.length));
      items.addAll(list.map(_commandTile));
    }
    return ListView(children: items);
  }

  Widget _categoryHeader(CommandCategory cat, int count) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: scheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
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
        ],
      ),
    );
  }

  Widget _commandTile(LinuxCommand cmd) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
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
              '共收录 $totalCommands 条常用 Linux 命令，支持离线查阅。\n从左侧划出命令列表，点击任意命令查看详情。',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => Scaffold.of(context).openDrawer(),
              icon: const Icon(Icons.menu),
              label: const Text('打开命令列表'),
            ),
          ],
        ),
      ),
    );
  }
}
