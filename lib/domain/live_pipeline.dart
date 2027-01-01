import 'dart:math' as math;

import 'package:masader/domain/live_models.dart';
import 'package:masader/domain/source_ranking.dart';
import 'package:masader/domain/text_clean.dart';
import 'package:masader/domain/tokenize.dart';

String _str(dynamic v) => v == null ? '' : v.toString();

String normalizeDoi(String raw) {
  return raw
      .trim()
      .replaceFirst(
        RegExp(r'^https?://(?:dx\.)?doi\.org/', caseSensitive: false),
        '',
      )
      .replaceFirst(RegExp(r'^doi:\s*', caseSensitive: false), '')
      .trim()
      .toLowerCase();
}

String escapeEuropePmcQuery(String query) {
  final cleaned = query
      .replaceAll(RegExp(r'[+\-!(){}\[\]^"~*?:\\/&|<>]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return cleaned.isEmpty ? query.trim() : cleaned;
}

final RegExp _sysRevPattern = RegExp(
  r'\b(systematic\s+review|meta-?analysis|umbrella\s+review|'
  r'scoping\s+review|cochrane\s+review|network\s+meta-?analysis)\b',
  caseSensitive: false,
);
final RegExp _genericReviewTitlePattern = RegExp(
  r'\b(?:a\s+)?(?:narrative\s+|critical\s+|literature\s+|clinical\s+|'
  r'comprehensive\s+|updated\s+)?review\b',
  caseSensitive: false,
);

({bool isReview, bool isSystematicReview}) classifyReview({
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

String _normUpdateType(String raw) =>
    raw.trim().toLowerCase().replaceAll(RegExp(r'[\s\-]+'), '_');

bool _isRetractionType(String t) =>
    t == 'retraction' ||
    t == 'withdrawal' ||
    t == 'removal' ||
    t == 'partial_retraction';

bool _isConcernType(String t) => t == 'expression_of_concern';

/// Inspects a Crossref `message` payload for retractions, withdrawals,
/// removals, retraction notices (`update-to`), relations, title prefixes,
/// and expressions of concern.
String inspectCrossrefMessage(dynamic msg) {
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
  var titleText = '';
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

final RegExp _conclusionSignal = RegExp(
  r'\b(conclusions?|results?|findings?|in\s+summary|we\s+found|'
  r'showed\s+that|demonstrated\s+that|associated\s+with|'
  r'did\s+not\s+reduce|no\s+significant)\b',
  caseSensitive: false,
);
final RegExp _conclusionHeading = RegExp(
  r'^\s*(?:conclusions?|interpretation|findings)\s*[:.]?\b',
  caseSensitive: false,
);

/// Picks a verbatim quote from [abstract], prioritizing Conclusion/Results
/// sentences and word-boundary query term matches (including short tokens).
String pickQuote(String abstract, String query) {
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

/// Merges, ranks by BM25F first, takes top [maxVerify], and verifies candidates
/// in parallel batches. Pure Dart and deterministic for unit testing.
Future<LiveResult> processLiveCandidates({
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

  final ranked = bm25Order(withAbstract, abstracts, query);
  final top = ranked.take(maxVerify).toList();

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
