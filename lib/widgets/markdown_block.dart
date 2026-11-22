import 'package:flutter/material.dart';

/// 轻量 Markdown 渲染器：支持代码块、粗体、行内代码、列表、段落。
/// 只覆盖本项目文档用到的 Markdown 子集，不引第三方包。
class MarkdownBlock extends StatelessWidget {
  const MarkdownBlock({
    super.key,
    required this.text,
    this.fontSize = 15,
    this.height = 1.75,
  });

  final String text;
  final double fontSize;
  final double height;

  @override
  Widget build(BuildContext context) {
    final blocks = _parse(text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final b in blocks) _buildBlock(context, b)],
    );
  }

  // ---- 解析 ----

  List<_Block> _parse(String src) {
    final blocks = <_Block>[];
    final lines = src.split('\n');
    var i = 0;
    while (i < lines.length) {
      final line = lines[i];
      final trimmed = line.trimLeft();

      if (trimmed.startsWith('```')) {
        final lang = trimmed.substring(3).trim();
        final code = <String>[];
        i++;
        while (i < lines.length && !lines[i].trimLeft().startsWith('```')) {
          code.add(lines[i]);
          i++;
        }
        i++; // 跳过闭合 ```
        blocks.add(_Block(_BlockType.code, code.join('\n'), lang));
      } else if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
        blocks.add(_Block(_BlockType.listItem, trimmed.substring(2)));
        i++;
      } else if (line.trim().isEmpty) {
        i++;
      } else {
        final para = <String>[];
        while (i < lines.length &&
            lines[i].trim().isNotEmpty &&
            !lines[i].trimLeft().startsWith('```') &&
            !lines[i].trimLeft().startsWith('- ') &&
            !lines[i].trimLeft().startsWith('* ')) {
          para.add(lines[i]);
          i++;
        }
        blocks.add(_Block(_BlockType.paragraph, para.join('\n')));
      }
    }
    return blocks;
  }

  // ---- 渲染 ----

  Widget _buildBlock(BuildContext context, _Block b) {
    switch (b.type) {
      case _BlockType.code:
        return _codeBlock(b.content);
      case _BlockType.listItem:
        return _listItem(context, b.content);
      case _BlockType.paragraph:
        return _paragraph(context, b.content);
    }
  }

  Widget _codeBlock(String code) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD9D9D9)),
      ),
      child: SelectableText(
        code,
        style: const TextStyle(
          fontSize: 14,
          fontFamily: 'monospace',
          color: Color(0xFF1A1A1A),
          height: 1.4,
        ),
      ),
    );
  }

  Widget _listItem(BuildContext context, String content) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('•  ',
              style: TextStyle(fontSize: fontSize, height: height)),
          Expanded(child: inlineRichText(context, content,
              fontSize: fontSize, height: height)),
        ],
      ),
    );
  }

  Widget _paragraph(BuildContext context, String content) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: inlineRichText(context, content, fontSize: fontSize, height: height),
    );
  }

  /// 行内格式：**粗体**、`行内代码`。可被外部复用。
  static Widget inlineRichText(
    BuildContext context,
    String text, {
    double fontSize = 15,
    double height = 1.75,
  }) {
    final spans = <TextSpan>[];
    final pattern = RegExp(r'\*\*(.+?)\*\*|`([^`]+)`');
    var last = 0;
    for (final m in pattern.allMatches(text)) {
      if (m.start > last) {
        spans.add(TextSpan(text: text.substring(last, m.start)));
      }
      if (m.group(1) != null) {
        spans.add(TextSpan(
          text: m.group(1),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ));
      } else {
        spans.add(TextSpan(
          text: m.group(2),
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: fontSize - 1,
            backgroundColor: const Color(0xFFF0F0F0),
          ),
        ));
      }
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));

    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: fontSize,
          height: height,
          color: Theme.of(context).colorScheme.onSurface,
        ),
        children: spans,
      ),
    );
  }
}

enum _BlockType { code, listItem, paragraph }

class _Block {
  final _BlockType type;
  final String content;
  final String lang;
  const _Block(this.type, this.content, [this.lang = '']);
}
