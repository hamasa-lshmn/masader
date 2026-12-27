import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'theme.dart';

Future<String> rootBundleLoader(String path) => rootBundle.loadString(path);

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
    if ((ch == '.' || ch == '!' || ch == '?') && text[i + 1] == ' ') {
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

class LiveSource {
  final String title;
  final String journal;
  final String year;
  final String doi;
  final String quote;
  final String abstractText;
  final bool isReview;
  final bool isSystematicReview;
  final bool isPreprint;
  final bool isRetracted;
  final String retractionNote;

  const LiveSource(
    this.title,
    this.journal,
    this.year,
    this.doi,
    this.quote,
    this.isReview,
    this.isPreprint,
    this.retractionNote, {
    this.abstractText = '',
    this.isSystematicReview = false,
    this.isRetracted = false,
  });

  String get doiUrl => doi.isEmpty ? '' : 'https://doi.org/$doi';
}

class LiveGap {
  final int kept;
  final int droppedNoAbstract;
  final int droppedDoi;
  final int droppedRetracted;
  final int reviews;
  const LiveGap(
    this.kept,
    this.droppedNoAbstract,
    this.droppedDoi,
    this.droppedRetracted,
    this.reviews,
  );
}

class LiveResult {
  final List<LiveSource> sources;
  final LiveGap gap;
  final String date;
  const LiveResult(this.sources, this.gap, this.date);
}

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

int _reviewTier(LiveSource s) {
  if (s.isSystematicReview) return 2;
  if (s.isReview) return 1;
  return 0;
}

/// BM25F over title (2.5x weight) + abstract (1.0x weight) against the query,
/// with a transitive 10% closeness-band nudge raising review-level papers when
/// relevance scores are within 10% of the top score.
List<LiveSource> bm25Order(
  List<LiveSource> sources,
  Map<String, String> abstracts,
  String query,
) {
  if (sources.isEmpty) return sources;
  final q = tokenize(query);
  if (q.isEmpty) return sources;

  final titleDocs = sources.map((s) => tokenize(s.title)).toList();
  final bodyDocs = sources.map((s) {
    final abs = abstracts[s.doi] ??
        (s.abstractText.isNotEmpty ? s.abstractText : s.quote);
    return tokenize(abs);
  }).toList();

  final rawAvgTitle =
      titleDocs.fold<int>(0, (a, d) => a + d.length) / sources.length;
  final rawAvgBody =
      bodyDocs.fold<int>(0, (a, d) => a + d.length) / sources.length;
  final avgTitle = rawAvgTitle > 0 ? rawAvgTitle : 1.0;
  final avgBody = rawAvgBody > 0 ? rawAvgBody : 1.0;

  final df = <String, int>{};
  for (var i = 0; i < sources.length; i++) {
    final seen = <String>{...titleDocs[i], ...bodyDocs[i]};
    for (final w in seen) {
      df[w] = (df[w] ?? 0) + 1;
    }
  }

  const k1 = 1.4;
  const bTitle = 0.5;
  const bBody = 0.75;
  const titleWeight = 2.5;
  const bodyWeight = 1.0;

  final scores = <double>[];
  for (var i = 0; i < sources.length; i++) {
    final tTf = <String, int>{};
    for (final w in titleDocs[i]) {
      tTf[w] = (tTf[w] ?? 0) + 1;
    }
    final bTf = <String, int>{};
    for (final w in bodyDocs[i]) {
      bTf[w] = (bTf[w] ?? 0) + 1;
    }
    var score = 0.0;
    for (final w in q) {
      final ft = tTf[w] ?? 0;
      final fb = bTf[w] ?? 0;
      if (ft == 0 && fb == 0) continue;
      final n = df[w] ?? 0;
      final idf = math.log(1 + (sources.length - n + 0.5) / (n + 0.5));
      final normT = ft == 0
          ? 0.0
          : ft / (1 - bTitle + bTitle * titleDocs[i].length / avgTitle);
      final normB = fb == 0
          ? 0.0
          : fb / (1 - bBody + bBody * bodyDocs[i].length / avgBody);
      final pseudoTf = titleWeight * normT + bodyWeight * normB;
      score += idf * (pseudoTf * (k1 + 1)) / (pseudoTf + k1);
    }
    scores.add(score.isNaN ? 0.0 : score);
  }

  final idx = List<int>.generate(sources.length, (i) => i);
  idx.sort((i, j) {
    final d = scores[j].compareTo(scores[i]);
    if (d != 0) return d;
    final rt = _reviewTier(sources[j]).compareTo(_reviewTier(sources[i]));
    if (rt != 0) return rt;
    final ya = int.tryParse(sources[i].year) ?? 0;
    final yb = int.tryParse(sources[j].year) ?? 0;
    return yb.compareTo(ya);
  });

  final maxScore = scores[idx.first];
  if (maxScore > 0) {
    final band = maxScore * 0.10;
    for (var pos = 1; pos < idx.length; pos++) {
      final cur = idx[pos];
      final curTier = _reviewTier(sources[cur]);
      if (curTier == 0) continue;
      var k = pos;
      while (k > 0) {
        final prev = idx[k - 1];
        if (_reviewTier(sources[prev]) >= curTier) break;
        if ((scores[prev] - scores[cur]) > band) break;
        idx[k] = prev;
        idx[k - 1] = cur;
        k--;
      }
    }
  }

  return idx.map((i) => sources[i]).toList();
}

class _HttpStatusException implements Exception {
  final int statusCode;
  final String message;
  const _HttpStatusException(this.statusCode, this.message);
  @override
  String toString() => 'HTTP $statusCode: $message';
}

class LiveEngine {
  static const String openAlexApiKey =
      String.fromEnvironment('OPENALEX_API_KEY');
  static const String contactEmail = String.fromEnvironment('CONTACT_EMAIL');

  static String get userAgent {
    if (contactEmail.isNotEmpty) {
      return 'masader/0.8 (Android; https://github.com/hamasa-lshmn/masader; mailto:$contactEmail)';
    }
    return 'masader/0.8 (Android; https://github.com/hamasa-lshmn/masader)';
  }

  static String normalizeDoi(String raw) {
    return raw
        .trim()
        .replaceFirst(
            RegExp(r'^https?://(?:dx\.)?doi\.org/', caseSensitive: false), '')
        .replaceFirst(RegExp(r'^doi:\s*', caseSensitive: false), '')
        .trim()
        .toLowerCase();
  }

  static String escapeEuropePmcQuery(String query) {
    final cleaned = query
        .replaceAll(RegExp(r'[+\-!(){}\[\]^"~*?:\\/&|<>]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return cleaned.isEmpty ? query.trim() : cleaned;
  }

  static final RegExp _sysRevPattern = RegExp(
    r'\b(systematic\s+review|meta-?analysis|umbrella\s+review|'
    r'scoping\s+review|cochrane\s+review|network\s+meta-?analysis)\b',
    caseSensitive: false,
  );
  static final RegExp _genericReviewTitlePattern = RegExp(
    r'\b(?:a\s+)?(?:narrative\s+|critical\s+|literature\s+|clinical\s+|'
    r'comprehensive\s+|updated\s+)?review\b',
    caseSensitive: false,
  );

  static ({bool isReview, bool isSystematicReview}) classifyReview({
    required List<String> pubTypes,
    required String title,
    required String abstractText,
  }) {
    final typeText = pubTypes.join(' ').toLowerCase();
    final absHead =
        abstractText.length > 320 ? abstractText.substring(0, 320) : abstractText;
    final isSys = _sysRevPattern.hasMatch(typeText) ||
        _sysRevPattern.hasMatch(title) ||
        _sysRevPattern.hasMatch(absHead);
    if (isSys) return (isReview: true, isSystematicReview: true);
    final isRev = typeText.contains('review') ||
        (!title.toLowerCase().contains('peer review') &&
            _genericReviewTitlePattern.hasMatch(title));
    return (isReview: isRev, isSystematicReview: false);
  }

  static Future<dynamic> _getJson(HttpClient client, String url) async {
    final req = await client.getUrl(Uri.parse(url));
    req.headers.set('User-Agent', userAgent);
    req.headers.set('Accept', 'application/json');
    final res = await req.close().timeout(const Duration(seconds: 20));
    final body = await res.transform(utf8.decoder).join();
    if (res.statusCode >= 400) {
      throw _HttpStatusException(res.statusCode, 'status ${res.statusCode}');
    }
    return jsonDecode(body);
  }

  static String _str(dynamic v) => v == null ? '' : v.toString();

  static List<LiveSource> fromEuropePmc(dynamic json) {
    final out = <LiveSource>[];
    if (json is! Map) return out;
    final list = json['resultList'];
    if (list is! Map) return out;
    final items = list['result'];
    if (items is! List) return out;
    for (final it in items) {
      if (it is! Map) continue;
      final title = cleanText(_str(it['title']));
      final abstract = cleanText(_str(it['abstractText']));
      final doi = normalizeDoi(_str(it['doi']));
      final journal = it['journalInfo'] is Map
          ? cleanText(_str((it['journalInfo'] as Map)['journal'] is Map
              ? ((it['journalInfo'] as Map)['journal'] as Map)['title']
              : ''))
          : '';
      final types = <String>[];
      final pt = it['pubTypeList'];
      if (pt is Map && pt['pubType'] is List) {
        for (final t in pt['pubType'] as List) {
          types.add(_str(t));
        }
      }
      final rev = classifyReview(
        pubTypes: types,
        title: title,
        abstractText: abstract,
      );
      out.add(LiveSource(
        title,
        journal,
        _str(it['pubYear']),
        doi,
        abstract,
        rev.isReview,
        _str(it['source']) == 'PPR',
        '',
        abstractText: abstract,
        isSystematicReview: rev.isSystematicReview,
      ));
    }
    return out;
  }

  static List<LiveSource> fromOpenAlex(dynamic json) {
    final out = <LiveSource>[];
    if (json is! Map) return out;
    final items = json['results'];
    if (items is! List) return out;
    for (final it in items) {
      if (it is! Map) continue;
      final title = cleanText(_str(it['title']));
      final inv = it['abstract_inverted_index'];
      final buf = <int, String>{};
      if (inv is Map) {
        inv.forEach((word, positions) {
          if (positions is List) {
            for (final p in positions) {
              if (p is int) buf[p] = word.toString();
            }
          }
        });
      }
      final keys = buf.keys.toList()..sort();
      final abstract = cleanText(keys.map((k) => buf[k] ?? '').join(' '));
      final doi = normalizeDoi(_str(it['doi']));
      final loc = it['primary_location'];
      var venue = '';
      if (loc is Map && loc['source'] is Map) {
        venue = cleanText(_str((loc['source'] as Map)['display_name']));
      }
      final type = _str(it['type']).toLowerCase();
      final rev = classifyReview(
        pubTypes: [type],
        title: title,
        abstractText: abstract,
      );
      out.add(LiveSource(
        title,
        venue,
        _str(it['publication_year']),
        doi,
        abstract,
        rev.isReview,
        type == 'preprint',
        '',
        abstractText: abstract,
        isSystematicReview: rev.isSystematicReview,
        isRetracted: it['is_retracted'] == true,
      ));
    }
    return out;
  }

  static String _normUpdateType(String raw) =>
      raw.trim().toLowerCase().replaceAll(RegExp(r'[\s\-]+'), '_');

  static bool _isRetractionType(String t) =>
      t == 'retraction' ||
      t == 'withdrawal' ||
      t == 'removal' ||
      t == 'partial_retraction';

  static bool _isConcernType(String t) => t == 'expression_of_concern';

  /// Inspects a Crossref `message` payload for retractions, withdrawals,
  /// removals, retraction notices (`update-to`), relations, title prefixes,
  /// and expressions of concern.
  static String inspectCrossrefMessage(dynamic msg) {
    if (msg is! Map) return 'clean';
    var hasConcern = false;

    for (final field in const ['updated-by', 'update-to']) {
      final list = msg[field];
      if (list is List) {
        for (final u in list) {
          if (u is! Map) continue;
          final t = _normUpdateType(_str(u['type']));
          final lbl = _normUpdateType(_str(u['label']));
          if (_isRetractionType(t) ||
              _isRetractionType(lbl) ||
              lbl.contains('retract') ||
              lbl.contains('withdraw')) {
            return 'retracted';
          }
          if (_isConcernType(t) ||
              _isConcernType(lbl) ||
              lbl.contains('expression_of_concern')) {
            hasConcern = true;
          }
        }
      }
    }

    final rel = msg['relation'];
    if (rel is Map) {
      final retractedBy = rel['is-retracted-by'];
      if (retractedBy is List && retractedBy.isNotEmpty) {
        return 'retracted';
      }
    }

    final rawTitle = msg['title'];
    String titleText = '';
    if (rawTitle is List && rawTitle.isNotEmpty) {
      titleText = _str(rawTitle.first);
    } else if (rawTitle is String) {
      titleText = rawTitle;
    }
    final lowTitle = titleText.trim().toLowerCase();
    if (lowTitle.startsWith('retraction:') ||
        lowTitle.startsWith('retracted:') ||
        lowTitle.startsWith('withdrawn:') ||
        lowTitle.startsWith('retraction notice') ||
        lowTitle.startsWith('notice of retraction')) {
      return 'retracted';
    }
    if (lowTitle.startsWith('expression of concern')) {
      hasConcern = true;
    }

    return hasConcern ? 'concern' : 'clean';
  }

  static Future<String> _retractionCheck(HttpClient client, String doi) async {
    if (doi.isEmpty) return 'no doi';
    try {
      final params = <String, String>{};
      if (contactEmail.isNotEmpty) params['mailto'] = contactEmail;
      final uri = Uri.https(
        'api.crossref.org',
        '/works/$doi',
        params.isEmpty ? null : params,
      );
      final j = await _getJson(client, uri.toString());
      return inspectCrossrefMessage(j is Map ? j['message'] : null);
    } on _HttpStatusException catch (e) {
      if (e.statusCode == 404) return 'doi unresolved';
      // 429 rate-limited or 5xx transient server failure: do not drop valid DOI.
      return 'unverified';
    } on TimeoutException {
      return 'unverified';
    } on SocketException {
      return 'unverified';
    } catch (_) {
      return 'unverified';
    }
  }

  static final RegExp _conclusionSignal = RegExp(
    r'\b(conclusions?|results?|findings?|in\s+summary|we\s+found|'
    r'showed\s+that|demonstrated\s+that|associated\s+with|'
    r'did\s+not\s+reduce|no\s+significant)\b',
    caseSensitive: false,
  );
  static final RegExp _conclusionHeading = RegExp(
    r'^\s*(?:conclusions?|interpretation|findings)\s*[:.]?\b',
    caseSensitive: false,
  );

  /// Picks a verbatim quote from [abstract], prioritizing Conclusion/Results
  /// sentences and word-boundary query term matches (including short tokens).
  static String pickQuote(String abstract, String query) {
    if (abstract.isEmpty) return '';
    final qTokens = tokenize(query).toSet();
    final sentences = splitSentences(abstract);
    if (sentences.isEmpty) return '';

    String? best;
    var bestScore = -1.0;
    final lastThirdStart = (sentences.length * 2 / 3).floor();
    var afterConclusionHeading = false;

    for (var i = 0; i < sentences.length; i++) {
      final s = sentences[i];
      if (_conclusionHeading.hasMatch(s)) {
        afterConclusionHeading = true;
      }
      final len = s.length;
      if (len < 40) continue;

      final sTokens = tokenize(s).toSet();
      var matches = 0;
      for (final w in qTokens) {
        if (sTokens.contains(w)) matches++;
      }

      var score = matches * 3.0;
      if (len >= 70 && len <= 480) {
        score += 2.0;
      } else if (len > 480) {
        score -= 1.0;
      }
      if (_conclusionHeading.hasMatch(s) || afterConclusionHeading) {
        score += 4.0;
      } else if (_conclusionSignal.hasMatch(s)) {
        score += 2.5;
      }
      if (i >= lastThirdStart) {
        score += 1.5;
      }

      if (score > bestScore) {
        bestScore = score;
        best = s;
      }
    }

    if (best != null && abstract.contains(best)) return best;
    for (final s in sentences) {
      if (s.length >= 70 && s.length <= 480 && abstract.contains(s)) return s;
    }
    return abstract.contains(sentences.first) ? sentences.first : '';
  }

  /// Merges, ranks by BM25F first, takes top 12, and verifies candidates in
  /// parallel batches. Exposed for deterministic unit testing without network.
  static Future<LiveResult> processCandidates({
    required List<LiveSource> europePmc,
    required List<LiveSource> openAlex,
    required String query,
    required Future<String> Function(String doi) verifyDoi,
    int maxVerify = 12,
    int concurrency = 5,
    String? dateOverride,
  }) async {
    final merged = <String, LiveSource>{};
    for (final s in europePmc) {
      final key = s.doi.isEmpty ? s.title.toLowerCase() : s.doi;
      if (key.isEmpty) continue;
      merged[key] = s;
    }
    for (final s in openAlex) {
      final key = s.doi.isEmpty ? s.title.toLowerCase() : s.doi;
      if (key.isEmpty) continue;
      final existing = merged[key];
      if (existing == null) {
        merged[key] = s;
      } else {
        merged[key] = LiveSource(
          existing.title.isNotEmpty ? existing.title : s.title,
          existing.journal.isNotEmpty ? existing.journal : s.journal,
          existing.year.isNotEmpty ? existing.year : s.year,
          existing.doi.isNotEmpty ? existing.doi : s.doi,
          existing.quote.isNotEmpty ? existing.quote : s.quote,
          existing.isReview || s.isReview,
          existing.isPreprint || s.isPreprint,
          existing.retractionNote,
          abstractText: existing.abstractText.isNotEmpty
              ? existing.abstractText
              : s.abstractText,
          isSystematicReview:
              existing.isSystematicReview || s.isSystematicReview,
          isRetracted: existing.isRetracted || s.isRetracted,
        );
      }
    }

    var noAbstract = 0;
    final withAbstract = <LiveSource>[];
    final abstracts = <String, String>{};
    for (final s in merged.values) {
      final abs = s.abstractText.isNotEmpty ? s.abstractText : s.quote;
      if (abs.isEmpty) {
        noAbstract++;
        continue;
      }
      withAbstract.add(s);
      if (s.doi.isNotEmpty) {
        abstracts[s.doi] = abs;
      }
    }

    // Rank ALL merged candidates by BM25F BEFORE slicing top 12 so OpenAlex
    // papers compete fairly with Europe PMC papers.
    final ranked = bm25Order(withAbstract, abstracts, query);
    final top = ranked.take(maxVerify).toList();

    // Verify top candidates in parallel batches.
    final statuses = List<String>.filled(top.length, 'clean');
    for (var start = 0; start < top.length; start += concurrency) {
      final end = math.min(start + concurrency, top.length);
      final futures = <Future<String>>[];
      for (var i = start; i < end; i++) {
        final cand = top[i];
        if (cand.isRetracted) {
          futures.add(Future.value('retracted'));
        } else if (cand.doi.isEmpty) {
          futures.add(Future.value('no doi'));
        } else {
          futures.add(verifyDoi(cand.doi));
        }
      }
      final batch = await Future.wait(futures);
      for (var i = 0; i < batch.length; i++) {
        statuses[start + i] = batch[i];
      }
    }

    var noDoi = 0;
    var retracted = 0;
    final kept = <LiveSource>[];

    for (var i = 0; i < top.length; i++) {
      final s = top[i];
      final status = statuses[i];
      if (status == 'no doi' || status == 'doi unresolved') {
        noDoi++;
        continue;
      }
      if (status == 'retracted') {
        retracted++;
        continue;
      }
      final abs = s.abstractText.isNotEmpty ? s.abstractText : s.quote;
      final quote = pickQuote(abs, query);
      if (quote.isEmpty || !abs.contains(quote)) {
        noAbstract++;
        continue;
      }
      final note = (status == 'concern' || status == 'unverified') ? status : '';
      kept.add(LiveSource(
        s.title,
        s.journal,
        s.year,
        s.doi,
        quote,
        s.isReview,
        s.isPreprint,
        note,
        abstractText: abs,
        isSystematicReview: s.isSystematicReview,
      ));
    }

    final reviews = kept.where((s) => s.isReview).length;
    final now = DateTime.now();
    final date = dateOverride ??
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    return LiveResult(
      kept,
      LiveGap(kept.length, noAbstract, noDoi, retracted, reviews),
      date,
    );
  }

  static Future<LiveResult> search(String query) async {
    final escaped = escapeEuropePmcQuery(query);
    final epmcUrl =
        'https://www.ebi.ac.uk/europepmc/webservices/rest/search?'
        '${Uri(queryParameters: {
          'query': '($escaped) AND HAS_ABSTRACT:y',
          'format': 'json',
          'resultType': 'core',
          'pageSize': '15',
        }).query}';

    final oaParams = <String, String>{
      'search': query,
      'filter': 'has_abstract:true,has_doi:true',
      'per-page': '15',
    };
    if (openAlexApiKey.isNotEmpty) oaParams['api_key'] = openAlexApiKey;
    if (contactEmail.isNotEmpty) oaParams['mailto'] = contactEmail;
    final oaUrl =
        'https://api.openalex.org/works?${Uri(queryParameters: oaParams).query}';

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      dynamic epmcJson;
      dynamic oaJson;
      Object? epmcErr;
      Object? oaErr;

      await Future.wait([
        _getJson(client, epmcUrl).then(
          (v) => epmcJson = v,
          onError: (Object e) => epmcErr = e,
        ),
        _getJson(client, oaUrl).then(
          (v) => oaJson = v,
          onError: (Object e) => oaErr = e,
        ),
      ]);

      if (epmcJson == null && oaJson == null) {
        final bothHttp =
            epmcErr is _HttpStatusException && oaErr is _HttpStatusException;
        if (bothHttp) {
          throw HttpException('Upstream APIs failed: $epmcErr; $oaErr');
        }
        if (epmcErr is SocketException || oaErr is SocketException) {
          throw const SocketException('no network');
        }
        throw HttpException('Search failed: $epmcErr; $oaErr');
      }

      return await processCandidates(
        europePmc: fromEuropePmc(epmcJson),
        openAlex: fromOpenAlex(oaJson),
        query: query,
        verifyDoi: (doi) => _retractionCheck(client, doi),
      );
    } finally {
      client.close(force: true);
    }
  }
}

class Translation {
  final String english;
  final List<String> unknown;
  final bool wasArabic;
  const Translation(this.english, this.unknown, this.wasArabic);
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

class LiveScreen extends StatefulWidget {
  final bool arabic;
  final VoidCallback onToggleLang;
  const LiveScreen({
    super.key,
    required this.arabic,
    required this.onToggleLang,
  });

  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _englishController = TextEditingController();
  bool _loading = false;
  String _error = '';
  LiveResult? _result;
  String _englishQuery = '';
  List<String> _unknownWords = const [];
  bool _showEnglishStep = false;
  int _searchGen = 0;

  @override
  void initState() {
    super.initState();
    Lexicon.load(rootBundleLoader);
  }

  @override
  void dispose() {
    _controller.dispose();
    _englishController.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (_loading) return;
    final typed = _controller.text.trim();
    if (typed.isEmpty) return;
    await Lexicon.load(rootBundleLoader);
    if (!mounted) return;
    final t = Lexicon.translate(typed);
    if (t.wasArabic) {
      setState(() {
        _englishQuery = t.english;
        _englishController.text = t.english;
        _unknownWords = t.unknown;
        _showEnglishStep = true;
        _result = null;
        _error = '';
      });
      return;
    }
    await _run(t.english);
  }

  Future<void> _run(String q) async {
    if (_loading) return;
    final trimmed = q.trim();
    if (trimmed.isEmpty) return;
    final gen = ++_searchGen;
    setState(() {
      _loading = true;
      _error = '';
      _result = null;
      _showEnglishStep = false;
    });
    try {
      final r = await LiveEngine.search(trimmed);
      if (!mounted || gen != _searchGen) return;
      setState(() {
        _result = r;
        _loading = false;
      });
    } on SocketException {
      if (!mounted || gen != _searchGen) return;
      setState(() {
        _loading = false;
        _error = 'offline';
      });
    } catch (_) {
      if (!mounted || gen != _searchGen) return;
      setState(() {
        _loading = false;
        _error = 'failed';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.arabic;
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      ar ? 'بحث مباشر' : 'Live search',
                      style: TextStyle(
                        fontFamily: ar ? 'Ruqaa' : null,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: kInk,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: ar ? 'التبديل للإنجليزية' : 'Switch to Arabic',
                    child: Material(
                      color: kPaper,
                      child: InkWell(
                        onTap: widget.onToggleLang,
                        borderRadius: BorderRadius.circular(2),
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: kHair),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Text(
                            ar ? 'EN' : 'ع',
                            style: const TextStyle(fontSize: 13, color: kInk),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: const BoxDecoration(
                  color: kCard,
                  border: BorderDirectional(
                    start: BorderSide(color: kConflict, width: 3),
                  ),
                ),
                child: Text(
                  ar
                      ? 'بيبحث دلوقتي في Europe PMC وOpenAlex، وبيتشيك على كل مصدر في Crossref قبل ما يعرضه. النتايج دي مش مراجَعة: مفيش مواقف مصنّفة، ومفيش ملخص متولّد.'
                      : 'Searches Europe PMC and OpenAlex now, and checks each source in Crossref before showing it. These results are not reviewed: no stance labels, no generated summary.',
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.75,
                    color: kInk,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                ar
                    ? 'ليه مش بحث جوجل: جوجل بيرجع أي حاجة من أي حد. هنا بندور في أوراق ليها DOI ومجلة، وبنقولك لما مفيش بدل ما نطلّع حاجة شكلها إجابة.'
                    : 'Why not a web search: a web search returns anything from anyone. Here we search papers with a DOI and a journal, and we say nothing was found rather than produce something that looks like an answer.',
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.7,
                  color: kMuted,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) {
                        if (!_loading) _start();
                      },
                      style: const TextStyle(fontSize: 15, color: kInk),
                      decoration: InputDecoration(
                        hintText: ar
                            ? 'اكتب الموضوع، زي: القهوة وأمراض القلب'
                            : 'Type a subject, e.g. coffee and heart disease',
                        hintStyle: const TextStyle(fontSize: 14, color: kMuted),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.5),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        border: const OutlineInputBorder(
                          borderRadius: BorderRadius.zero,
                          borderSide: BorderSide(color: kHair),
                        ),
                        enabledBorder: const OutlineInputBorder(
                          borderRadius: BorderRadius.zero,
                          borderSide: BorderSide(color: kHair),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderRadius: BorderRadius.zero,
                          borderSide: BorderSide(color: kInk),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Semantics(
                    button: true,
                    label: ar ? 'ابحث' : 'Search',
                    child: Material(
                      color: _loading ? kHair : kInk,
                      child: InkWell(
                        onTap: _loading ? null : _start,
                        child: Container(
                          constraints: const BoxConstraints(
                            minHeight: 48,
                            minWidth: 64,
                          ),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          child: Text(
                            ar ? 'دوّر' : 'Search',
                            style: const TextStyle(fontSize: 14, color: kPaper),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              if (_showEnglishStep) _englishStep(ar),
              if (_loading)
                Column(
                  children: [
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.6,
                        color: kMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      ar ? 'بندوّر وبنشيك…' : 'Searching and checking…',
                      style: const TextStyle(fontSize: 13, color: kMuted),
                    ),
                  ],
                ),
              if (_error == 'offline')
                _Notice(
                  title: ar
                      ? 'الوضع المباشر محتاج إنترنت'
                      : 'Live mode needs a network',
                  body: ar
                      ? 'مفيش اتصال دلوقتي. التبويب التاني (مراجَع) شغال من غير إنترنت عادي.'
                      : 'No connection right now. The reviewed tab works offline.',
                ),
              if (_error == 'failed')
                _Notice(
                  title: ar ? 'البحث مارجعش' : 'The search did not return',
                  body: ar
                      ? 'حاول تاني بعد شوية. لو استمر، المشكلة في الاتصال أو في الخدمة نفسها.'
                      : 'Try again shortly. If it keeps failing, the connection or the service is the problem.',
                ),
              if (_result != null) _buildResult(ar, _result!),
            ],
          ),
        ),
      ),
    );
  }

  Widget _englishStep(bool ar) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      decoration: const BoxDecoration(
        color: kCard,
        border: BorderDirectional(
          start: BorderSide(color: kInk, width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ar ? 'الاستعلام اللي هيتدوّر بيه' : 'The query that will be searched',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: kInk,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            ar
                ? 'قواعد البحث العلمي كلها إنجليزي، فبنترجم كلامك الأول. عدّل الإنجليزية لو الترجمة مش دقيقة، والبحث بيمشي على اللي مكتوب هنا بالظبط.'
                : 'Scientific indexes are English, so your words are translated first. Edit the English if the translation is off; the search uses exactly what is written here.',
            style: const TextStyle(fontSize: 13, height: 1.75, color: kMuted),
          ),
          const SizedBox(height: 12),
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              controller: _englishController,
              onChanged: (v) => _englishQuery = v,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) {
                if (!_loading && _englishQuery.trim().isNotEmpty) {
                  _run(_englishQuery.trim());
                }
              },
              style: const TextStyle(fontSize: 15, color: kInk),
              decoration: const InputDecoration(
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: kHair),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: kHair),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: kInk),
                ),
              ),
            ),
          ),
          if (_unknownWords.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              '${ar ? 'كلمات مالقيناش ليها ترجمة: ' : 'Words with no translation: '}${_unknownWords.join(ar ? '، ' : ', ')}',
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.7,
                color: kConflict,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Semantics(
                button: true,
                label: ar ? 'دوّر بالإنجليزي ده' : 'Search this English',
                child: Material(
                  color: _loading ? kHair : kInk,
                  child: InkWell(
                    onTap: _loading
                        ? null
                        : () {
                            final q = _englishQuery.trim();
                            if (q.isNotEmpty) _run(q);
                          },
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Text(
                        ar ? 'دوّر بالإنجليزي ده' : 'Search this English',
                        style: const TextStyle(fontSize: 13.5, color: kPaper),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    _searchGen++;
                    setState(() => _showEnglishStep = false);
                  },
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: 48,
                      minWidth: 48,
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      ar ? 'رجوع' : 'Back',
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: kMuted,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResult(bool ar, LiveResult r) {
    final g = r.gap;
    final lines = <String>[];
    if (g.kept == 0) {
      lines.add(
        ar
            ? 'مفيش ولا مصدر عدّى الفحص على البحث ده. ده مش معناه إن مفيش دليل موجود، معناه إن اللي رجع مكنش كفاية.'
            : 'No source passed the checks for this search. That does not mean no evidence exists; it means what came back was not enough.',
      );
    } else {
      if (g.kept < 3) {
        lines.add(
          ar
              ? 'أقل من ٣ مصادر عدّت الفحص، فالتغطية ضعيفة على البحث ده.'
              : 'Fewer than 3 sources passed the checks, so coverage is thin for this search.',
        );
      }
      if (g.reviews == 0) {
        lines.add(
          ar
              ? 'مفيش مراجعة منهجية أو تحليل مجمّع في اللي رجع، فأقوى مستوى دليل ناقص.'
              : 'No systematic review or meta-analysis came back, so the strongest level of evidence is missing.',
        );
      }
      if (lines.isEmpty) {
        lines.add(
          ar
              ? 'اللي رجع فيه مصادر كفاية ومراجعات. ده وصف للي لقيناه، مش حكم على صحة الفكرة.'
              : 'What came back includes enough sources and reviews. That describes what we found, not whether the claim is true.',
        );
      }
    }
    final dropped = g.droppedNoAbstract + g.droppedDoi + g.droppedRetracted;
    final summaryLine = ar
        ? 'عدّى الفحص ${num_(g.kept, true)} مصدر · مراجعات ${num_(g.reviews, true)} · اتشال ${num_(dropped, true)} (مفيش ملخص ${num_(g.droppedNoAbstract, true)}، مسحوب ${num_(g.droppedRetracted, true)}، DOI غير متاح ${num_(g.droppedDoi, true)})'
        : 'Passed ${g.kept} · reviews ${g.reviews} · dropped $dropped (no abstract ${g.droppedNoAbstract}, retracted ${g.droppedRetracted}, unresolved/no DOI ${g.droppedDoi})';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
          decoration: const BoxDecoration(
            color: kCard,
            border: BorderDirectional(
              start: BorderSide(color: kInk, width: 3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ar ? 'الفجوة في الدليل' : 'Evidence gap',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: kInk,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                summaryLine,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.7,
                  color: kMuted,
                ),
              ),
              const SizedBox(height: 10),
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '— ',
                        style: TextStyle(fontSize: 14, color: kConflict),
                      ),
                      Expanded(
                        child: Text(
                          line,
                          style: const TextStyle(fontSize: 14, height: 1.8),
                        ),
                      ),
                    ],
                  ),
                ),
              Text(
                ar
                    ? 'بحثنا: استعلام واحد على Europe PMC وOpenAlex وCrossref بتاريخ ${r.date}.'
                    : 'Searched: one query across Europe PMC, OpenAlex and Crossref on ${r.date}.',
                style: const TextStyle(
                  fontSize: 12,
                  color: kMuted,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                ar
                    ? 'عدم وجود دليل مش دليل على عدم الوجود. إحنا بنقول اللي لقيناه واللي ملقيناهوش، مش أكتر.'
                    : 'Absence of evidence is not evidence of absence. We report what we found and what we did not.',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: kMuted,
                  height: 1.7,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        for (final s in r.sources) _LiveSourceCard(ar: ar, source: s),
      ],
    );
  }
}

class _LiveSourceCard extends StatefulWidget {
  final bool ar;
  final LiveSource source;
  const _LiveSourceCard({required this.ar, required this.source});

  @override
  State<_LiveSourceCard> createState() => _LiveSourceCardState();
}

class _LiveSourceCardState extends State<_LiveSourceCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final ar = widget.ar;
    final s = widget.source;
    final hasLongAbstract =
        s.abstractText.isNotEmpty && s.abstractText.length > s.quote.length + 20;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: const BoxDecoration(
        border: BorderDirectional(
          top: BorderSide(color: kHair),
          bottom: BorderSide(color: kHair),
          start: BorderSide(color: kMuted, width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                color: kMuted,
                child: Text(
                  ar ? 'مش مراجَع' : 'not reviewed',
                  style: const TextStyle(fontSize: 11, color: kPaper),
                ),
              ),
              if (s.isSystematicReview)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(border: Border.all(color: kCalm)),
                  child: Text(
                    ar ? 'مراجعة منهجية / تحليل مجمّع' : 'systematic review',
                    style: const TextStyle(fontSize: 11, color: kCalm),
                  ),
                )
              else if (s.isReview)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(border: Border.all(color: kCalm)),
                  child: Text(
                    ar ? 'مراجعة' : 'review',
                    style: const TextStyle(fontSize: 11, color: kCalm),
                  ),
                ),
              if (s.isPreprint)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: kConflict),
                  ),
                  child: Text(
                    ar ? 'مسوّدة بحث' : 'preprint',
                    style: const TextStyle(fontSize: 11, color: kConflict),
                  ),
                ),
              if (s.retractionNote == 'concern')
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  color: kConflict,
                  child: Text(
                    ar ? 'تنبيه تحريري' : 'expression of concern',
                    style: const TextStyle(fontSize: 11, color: kPaper),
                  ),
                ),
              if (s.retractionNote == 'unverified')
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(border: Border.all(color: kMixed)),
                  child: Text(
                    ar ? 'تعذّر فحص السحب' : 'retraction check unavailable',
                    style: const TextStyle(fontSize: 11, color: kMixed),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                    color: kInk,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${s.journal} · ${s.year}',
                  style: const TextStyle(fontSize: 12.5, color: kMuted),
                ),
                const SizedBox(height: 10),
                SelectableText(
                  '"${s.quote}"',
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.75,
                    color: kInk,
                  ),
                ),
                if (_expanded && hasLongAbstract) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    color: kCard,
                    child: SelectableText(
                      s.abstractText,
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.7,
                        color: kInk,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (hasLongAbstract) ...[
            const SizedBox(height: 4),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => setState(() => _expanded = !_expanded),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      _expanded
                          ? (ar ? 'إخفاء الملخص الكامل' : 'Hide full abstract')
                          : (ar ? 'اعرض الملخص كامل' : 'Show full abstract'),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: kMuted,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 4),
          Directionality(
            textDirection: TextDirection.ltr,
            child: SelectableText(
              s.doi,
              style: const TextStyle(fontSize: 11.5, color: kMuted),
            ),
          ),
          if (s.doi.isNotEmpty)
            Wrap(
              spacing: 4,
              children: [
                EditorialActionButton(
                  icon: Icons.copy_outlined,
                  label: ar ? 'نسخ DOI' : 'Copy DOI',
                  semanticLabel: ar ? 'نسخ رقم المصدر DOI' : 'Copy DOI',
                  onTap: () => copyToClipboard(
                    context,
                    s.doi,
                    ar: ar,
                    labelAr: 'اتنسخ رقم المصدر (DOI)',
                    labelEn: 'DOI copied',
                  ),
                ),
                EditorialActionButton(
                  icon: Icons.open_in_new,
                  label: ar ? 'افتح المصدر' : 'Open',
                  semanticLabel: ar ? 'افتح رابط المصدر' : 'Open source link',
                  onTap: () => openSourceUrl(context, s.doiUrl, ar: ar),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  final String title;
  final String body;
  const _Notice({required this.title, required this.body});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: kConflict),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: kConflict,
            ),
          ),
          const SizedBox(height: 8),
          Text(body, style: const TextStyle(fontSize: 14, height: 1.8)),
        ],
      ),
    );
  }
}
