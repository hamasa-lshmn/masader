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

const Set<String> _arStopwords = {
  'في', 'من', 'علي', 'الي', 'عن', 'مع', 'او', 'ثم', 'هل', 'ما', 'لا',
  'ان', 'كان', 'كانت', 'هذا', 'هذه', 'ذلك', 'تلك', 'التي', 'الذي',
  'الذين', 'بين', 'بعد', 'قبل', 'عند', 'حتي', 'هو', 'هي', 'هم', 'كما',
  'لقد', 'وقد', 'فيه', 'فيها', 'منه', 'منها', 'عليه', 'عليها', 'به',
  'بها', 'له', 'لها', 'كل', 'اي', 'ايه', 'اللي', 'ده', 'دي', 'يعني',
};

final RegExp _arDiacritics = RegExp(r'[\u064B-\u065F\u0670\u0640]');
final RegExp _hasArabicRe = RegExp(r'[\u0600-\u06FF]');

bool containsArabic(String s) => _hasArabicRe.hasMatch(s);

String _normalizeArabicToken(String w) {
  var s = w
      .replaceAll(_arDiacritics, '')
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ٱ', 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي');
  if (s.length > 4 && s.startsWith('ال')) {
    s = s.substring(2);
  }
  return s;
}

String _lightStem(String w) {
  if (w.length < 5) return w;
  if (w.endsWith('ies') && w.length >= 6) {
    return '${w.substring(0, w.length - 3)}y';
  }
  if (w.endsWith('sses') ||
      w.endsWith('ches') ||
      w.endsWith('shes') ||
      w.endsWith('xes')) {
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

/// Tokenizes both English and Arabic text: preserves short scientific English
/// tokens (`d`, `b12`, `mi`, `19`, etc.), normalizes Arabic letters & definite
/// article `ال`, and drops stopwords in both languages.
List<String> tokenize(String text) {
  final raw = text.toLowerCase().split(RegExp(r'[^a-z0-9\u0600-\u06FF]+'));
  final out = <String>[];
  for (final tok in raw) {
    if (tok.isEmpty) continue;
    if (_hasArabicRe.hasMatch(tok)) {
      final ar = _normalizeArabicToken(tok);
      if (ar.length < 2 || _arStopwords.contains(ar)) continue;
      out.add(ar);
      continue;
    }
    if (_enStopwords.contains(tok)) continue;
    if (tok.length <= 2 && !_shortSciTokens.contains(tok)) continue;
    out.add(_lightStem(tok));
  }
  return out;
}
