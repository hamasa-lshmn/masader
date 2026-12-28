
final RegExp _sup2Tag = RegExp(
  r'<(?:jats:)?sup\b[^>]*>\s*2\s*</(?:jats:)?sup>',
  caseSensitive: false,
);
final RegExp _sup3Tag = RegExp(
  r'<(?:jats:)?sup\b[^>]*>\s*3\s*</(?:jats:)?sup>',
  caseSensitive: false,
);
final RegExp _blockTags = RegExp(
  r'</?(?:p|sec|title|h[1-6]|br|div|li|ul|ol|tr|td|th|table|abstract|'
  r'jats:p|jats:sec|jats:title|jats:list|jats:list-item)\b(?:\s+[^>]*)?/?>',
  caseSensitive: false,
);
final RegExp _inlineTags = RegExp(
  r'</?(?:i|b|u|em|strong|sub|sup|span|xref|italic|bold|underline|monospace|'
  r'sc|ext-link|named-content|styled-content|jats:[a-z0-9-]+)\b(?:\s+[^>]*)?/?>',
  caseSensitive: false,
);
final RegExp _decEntity = RegExp(r'&#(\d+);');
final RegExp _hexEntity = RegExp(r'&#x([0-9a-fA-F]+);');

/// Cleans JATS/HTML markup from scientific titles and abstracts without
/// destroying mathematical inequalities like `p < 0.05` or `> 3 cups`.
String cleanText(String raw) {
  if (raw.isEmpty) return '';
  var t = raw.replaceAll(_sup2Tag, '²').replaceAll(_sup3Tag, '³');
  t = t.replaceAll(_blockTags, ' ');
  t = t.replaceAll(_inlineTags, '');
  t = t
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&le;', '≤')
      .replaceAll('&leq;', '≤')
      .replaceAll('&ge;', '≥')
      .replaceAll('&geq;', '≥')
      .replaceAll('&plusmn;', '±')
      .replaceAll('&ndash;', '–')
      .replaceAll('&mdash;', '—')
      .replaceAll('&minus;', '−')
      .replaceAll('&times;', '×')
      .replaceAll('&mu;', 'μ')
      .replaceAll('&alpha;', 'α')
      .replaceAll('&beta;', 'β');
  t = t.replaceAllMapped(_decEntity, (m) {
    final code = int.tryParse(m.group(1) ?? '');
    if (code == null || code <= 0 || code > 0x10FFFF) return m.group(0)!;
    return String.fromCharCode(code);
  });
  t = t.replaceAllMapped(_hexEntity, (m) {
    final code = int.tryParse(m.group(1) ?? '', radix: 16);
    if (code == null || code <= 0 || code > 0x10FFFF) return m.group(0)!;
    return String.fromCharCode(code);
  });
  t = t
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&amp;', '&');
  t = t.replaceAll('\u00ad', '');
  return t.replaceAll(RegExp(r'\s+'), ' ').trim();
}

final RegExp _abbrevEnding = RegExp(
  r'(?:\bet\s+al|\be\.g|\bi\.e|\bvs|\bfigs?|\bca|\bdr|\bmr|\bmrs|\bms|'
  r'\bprof|\bno|\bst|\bpp?|\bapprox|\brefs?|\bvol|\bed)\.$',
  caseSensitive: false,
);

/// Splits scientific prose into sentences while respecting common scholarly
/// abbreviations such as `et al.`, `e.g.`, `i.e.`, `vs.`, `Fig.`, `Dr.`, `No.`.
List<String> splitSentences(String text) {
  if (text.isEmpty) return const [];
  final out = <String>[];
  var start = 0;
  for (var i = 0; i < text.length - 1; i++) {
    final ch = text[i];
    final next = text[i + 1];
    if (ch == '\n') {
      final piece = text.substring(start, i).trim();
      if (piece.isNotEmpty) out.add(piece);
      start = i + 1;
      continue;
    }
    if ((ch == '.' || ch == '!' || ch == '?' || ch == '؟' || ch == '؛') &&
        (next == ' ' || next == '\n')) {
      if (ch == '.') {
        final soFar = text.substring(start, i + 1);
        if (_abbrevEnding.hasMatch(soFar)) continue;
      }
      final piece = text.substring(start, i + 1).trim();
      if (piece.isNotEmpty) out.add(piece);
      start = i + 2;
    }
  }
  final tail = text.substring(start).trim();
  if (tail.isNotEmpty) out.add(tail);
  return out;
}
