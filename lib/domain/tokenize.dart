
const Set<String> _shortSciTokens = {
  'a', 'b', 'c', 'd', 'e', 'k',
  '3', '6', '12', '19',
  'b6', 'b12', 'mi', 'bp', 'af', 'hf', 'iq', 'ms', 'tb', 'il',
  'ca', 'fe', 'zn', 'mg', 'uv', 'ph', 'hr', 'or', 'rr', 'ci',
  'kg', 'ml', 'dl', 'uk', 'us',
};

const Set<String> _enStopwords = {
  'the', 'and', 'for', 'are', 'but', 'not', 'you', 'all', 'can', 'had',
  'her', 'was', 'one', 'our', 'out', 'has', 'have', 'been', 'were', 'they',
  'this', 'that', 'with', 'from', 'into', 'does', 'did', 'will', 'would',
  'could', 'should', 'about', 'which', 'their', 'there', 'what', 'when',
  'where', 'who', 'how', 'why', 'than', 'then', 'also', 'more', 'most',
  'some', 'such', 'only', 'other', 'over', 'between', 'among', 'through',
  'during', 'after', 'before', 'under', 'above', 'very', 'just', 'its',
};

String _lightStem(String w) {
  if (w.length < 5) return w;
  if (w.endsWith('ies') && w.length >= 6) {
    return '${w.substring(0, w.length - 3)}y';
  }
  if (w.endsWith('sses') || w.endsWith('ches') || w.endsWith('shes') || w.endsWith('xes')) {
    return w.substring(0, w.length - 2);
  }
  if (w.endsWith('s') &&
      !w.endsWith('ss') &&
      !w.endsWith('us') &&
      !w.endsWith('is') &&
      !w.endsWith('osis') &&
      !w.endsWith('itis')) {
    return w.substring(0, w.length - 1);
  }
  return w;
}

/// Tokenizes English scientific text, preserving key short scientific tokens
/// (`d`, `b12`, `mi`, `bp`, `19`, `3`, etc.), dropping stopwords, and applying
/// light plural stemming.
List<String> tokenize(String text) {
  final raw = text.toLowerCase().split(RegExp(r'[^a-z0-9]+'));
  final out = <String>[];
  for (final tok in raw) {
    if (tok.isEmpty) continue;
    if (_enStopwords.contains(tok)) continue;
    if (tok.length <= 2 && !_shortSciTokens.contains(tok)) continue;
    out.add(_lightStem(tok));
  }
  return out;
}
