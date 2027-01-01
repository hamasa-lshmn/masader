import 'dart:math' as math;
import 'package:masader/domain/live_models.dart';
import 'package:masader/domain/tokenize.dart';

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
