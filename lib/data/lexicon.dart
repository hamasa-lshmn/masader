import 'dart:async';
import 'dart:convert';

import 'package:masader/data/asset_loader.dart';
import 'package:masader/domain/live_models.dart';
import 'package:masader/domain/repositories.dart';

export 'package:masader/domain/live_models.dart' show Translation;

/// Concrete [LexiconRepository] backed by the bundled JSON lexicon asset.
class AssetLexiconRepository implements LexiconRepository {
  final Future<String> Function(String path) reader;
  const AssetLexiconRepository({this.reader = rootBundleLoader});

  @override
  Future<void> ensureLoaded() => Lexicon.load(reader);

  @override
  Translation translate(String input) => Lexicon.translate(input);
}

class Lexicon {
  static Map<String, String> _terms = {};
  static Set<String> _stop = {};
  static bool _loaded = false;

  static void resetForTest() {
    _terms = {};
    _stop = {};
    _loaded = false;
  }

  static Future<void> load(Future<String> Function(String) reader) async {
    if (_loaded) return;
    final raw = await reader('assets/lexicon_ar_en.json');
    loadFromJsonString(raw);
  }

  static void loadFromJsonString(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final terms = <String, String>{};
    final rawTerms = map['terms'];
    if (rawTerms is Map) {
      rawTerms.forEach((k, v) {
        terms[normalize(k.toString())] = v.toString();
      });
    }
    final stop = <String>{};
    final rawStop = map['stopwords'];
    if (rawStop is List) {
      for (final w in rawStop) {
        stop.add(normalize(w.toString()));
      }
    }
    _terms = terms;
    _stop = stop;
    _loaded = true;
  }

  static final RegExp _outerPunct = RegExp(
    r'''^[؟?،,\.!()\[\]{}"'«»:;…\-]+|[؟?،,\.!()\[\]{}"'«»:;…\-]+$''',
  );
  static final RegExp _latinToken = RegExp(r'^[A-Za-z0-9][A-Za-z0-9\-\+\.]*$');

  static String _convertDigits(String s) {
    final buf = StringBuffer();
    for (final code in s.codeUnits) {
      if (code >= 0x0660 && code <= 0x0669) {
        buf.writeCharCode(0x30 + (code - 0x0660));
      } else if (code >= 0x06F0 && code <= 0x06F9) {
        buf.writeCharCode(0x30 + (code - 0x06F0));
      } else {
        buf.writeCharCode(code);
      }
    }
    return buf.toString();
  }

  static String _stripPunct(String token) =>
      token.trim().replaceAll(_outerPunct, '').trim();

  static final RegExp _maaWord = RegExp(
    r'^(?:وال|فال|بال|كال|لل|ال|[وفبلك])?ماء$',
  );

  static String _normWord(String w) {
    var s = _convertDigits(_stripPunct(w));
    s = s.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');
    s = s
        .replaceAll('\u0623', '\u0627') // أ -> ا
        .replaceAll('\u0625', '\u0627') // إ -> ا
        .replaceAll('\u0622', '\u0627') // آ -> ا
        .replaceAll('\u0671', '\u0627') // ٱ -> ا
        .replaceAll('\u0649', '\u064A') // ى -> ي
        .replaceAll('\u06CC', '\u064A') // Persian ی -> ي
        .replaceAll('\u06A9', '\u0643') // Persian ک -> ك
        .replaceAll('\u0629', '\u0647') // ة -> ه
        .replaceAll('\u0624', '\u0648') // ؤ -> و
        .replaceAll('\u0626', '\u064A'); // ئ -> ي
    // Strip standalone hamza except on ماء / الماء / بالماء so it stays distinct from stopword ما.
    if (s.contains('\u0621') && !_maaWord.hasMatch(s)) {
      s = s.replaceAll('\u0621', '');
    }
    return s;
  }

  static String normalize(String text) {
    return text
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .map(_normWord)
        .where((w) => w.isNotEmpty)
        .join(' ');
  }

  static List<String> _prefixStrips(String tok) {
    final cands = <String>[tok];
    for (final pre in const ['وال', 'فال', 'بال', 'كال', 'لل', 'ال']) {
      if (tok.startsWith(pre) && tok.length > pre.length + 1) {
        cands.add(tok.substring(pre.length));
      }
    }
    for (final p in const ['و', 'ف', 'ب', 'ل', 'ك']) {
      if (tok.startsWith(p) && tok.length > 3) {
        final rest = tok.substring(1);
        cands.add(rest);
        if (rest.startsWith('ال') && rest.length > 3) {
          cands.add(rest.substring(2));
        }
      }
    }
    return cands;
  }

  static String? _lookupPhrase(List<String> normWords) {
    final exact = normWords.join(' ');
    final directHit = _terms[exact];
    if (directHit != null) return directHit;
    if (normWords.length == 1) return null;

    final firstCands = _prefixStrips(normWords.first);
    final restExact = normWords.sublist(1);
    final restNoAl = restExact
        .map((w) => w.startsWith('ال') && w.length > 3 ? w.substring(2) : w)
        .toList();

    for (final fc in firstCands) {
      final hit1 = _terms[[fc, ...restExact].join(' ')];
      if (hit1 != null) return hit1;
      final hit2 = _terms[[fc, ...restNoAl].join(' ')];
      if (hit2 != null) return hit2;
    }
    return null;
  }

  static bool _isStopword(String normTok) {
    if (_stop.contains(normTok)) return true;
    if (normTok.length >= 3 &&
        (normTok.startsWith('و') || normTok.startsWith('ف')) &&
        _stop.contains(normTok.substring(1))) {
      return true;
    }
    return false;
  }

  /// Arabic attaches particles (`و ف ب ل ك` and `ال`) to word fronts and light
  /// plural suffixes (`ات`, `ين`, `ون`) to ends. We only strip documented
  /// prefixes/suffixes — never blind substrings — so unknown words stay honest.
  static String? _lookupSingle(String tok) {
    final baseCands = _prefixStrips(tok);
    if (tok.length > 4 && tok.startsWith('ب') && 'يتن'.contains(tok[1])) {
      baseCands.add(tok.substring(2));
    }

    final expanded = <String>[...baseCands];
    for (final c in baseCands) {
      for (final suf in const ['ات', 'ين', 'ون']) {
        if (c.endsWith(suf) && c.length > suf.length + 2) {
          final stem = c.substring(0, c.length - suf.length);
          expanded.add(stem);
          if (suf == 'ات') {
            expanded.add('$stemه');
          }
        }
      }
    }

    for (final c in expanded) {
      final hit = _terms[c];
      if (hit != null) return hit;
    }
    return null;
  }

  static bool hasArabic(String text) =>
      RegExp(r'[\u0600-\u06FF]').hasMatch(text);

  /// Word-by-word glossary translation. It never invents: anything it does not
  /// know is reported back so the reader can fix the English query directly.
  static Translation translate(String query) {
    final wasArabic = hasArabic(query);
    if (!wasArabic) return Translation(query.trim(), const [], false);

    final rawTokens =
        query.split(RegExp(r'\s+')).where((t) => t.trim().isNotEmpty).toList();
    final cleaned = <String>[];
    final normed = <String>[];
    for (final t in rawTokens) {
      final stripped = _stripPunct(t);
      if (stripped.isEmpty) continue;
      cleaned.add(stripped);
      normed.add(_normWord(stripped));
    }

    final out = <String>[];
    final unknown = <String>[];
    var i = 0;
    while (i < cleaned.length) {
      var matched = false;
      for (var span = 3; span >= 2; span--) {
        if (i + span > normed.length) continue;
        final hit = _lookupPhrase(normed.sublist(i, i + span));
        if (hit != null) {
          out.add(hit);
          i += span;
          matched = true;
          break;
        }
      }
      if (matched) continue;

      final orig = _convertDigits(cleaned[i]);
      if (!hasArabic(orig) && _latinToken.hasMatch(orig)) {
        out.add(orig);
        i += 1;
        continue;
      }

      final single = normed[i];
      if (_isStopword(single)) {
        i += 1;
        continue;
      }

      final hit = _lookupSingle(single);
      if (hit != null) {
        out.add(hit);
      } else {
        unknown.add(cleaned[i]);
      }
      i += 1;
    }
    return Translation(out.join(' '), unknown, true);
  }
}
