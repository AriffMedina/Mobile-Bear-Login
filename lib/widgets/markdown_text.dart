import 'package:flutter/material.dart';

/// Renders the small Markdown subset the assistant uses: bullet and numbered
/// lists, headings, **bold** and *italic*. Anything else shows as plain text.
class MarkdownText extends StatelessWidget {
  const MarkdownText(this.source, {super.key, required this.style});

  final String source;
  final TextStyle style;

  static final _bullet = RegExp(r'^\s*[*\-•]\s+');
  static final _numbered = RegExp(r'^\s*(\d+)[.)]\s+');
  static final _heading = RegExp(r'^\s*#{1,6}\s+');
  static final _inline = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*|_(.+?)_');

  /// Splits **bold** / *italic* markers into styled spans.
  static List<TextSpan> spans(String text, TextStyle base) {
    final out = <TextSpan>[];
    var last = 0;
    for (final m in _inline.allMatches(text)) {
      if (m.start > last) out.add(TextSpan(text: text.substring(last, m.start)));
      final bold = m.group(1);
      out.add(TextSpan(
        text: bold ?? m.group(2) ?? m.group(3),
        style: bold != null ? const TextStyle(fontWeight: FontWeight.w700) : const TextStyle(fontStyle: FontStyle.italic),
      ));
      last = m.end;
    }
    if (last < text.length) out.add(TextSpan(text: text.substring(last)));
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (final raw in source.trim().split('\n')) {
      if (raw.trim().isEmpty) {
        rows.add(const SizedBox(height: 6));
        continue;
      }
      final bullet = _bullet.firstMatch(raw);
      final number = _numbered.firstMatch(raw);
      final heading = _heading.firstMatch(raw);
      if (bullet != null || number != null) {
        final marker = bullet != null ? '•' : '${number!.group(1)}.';
        final text = raw.substring((bullet ?? number)!.end);
        rows.add(Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 20, child: Text(marker, style: style.copyWith(fontWeight: FontWeight.w700))),
              Expanded(child: Text.rich(TextSpan(style: style, children: spans(text, style)))),
            ],
          ),
        ));
      } else {
        final text = heading != null ? raw.substring(heading.end) : raw;
        final lineStyle = heading != null ? style.copyWith(fontWeight: FontWeight.w700) : style;
        rows.add(Text.rich(TextSpan(style: lineStyle, children: spans(text, lineStyle))));
      }
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows);
  }
}
