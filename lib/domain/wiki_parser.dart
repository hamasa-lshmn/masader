import 'package:masader/domain/live_models.dart';
import 'package:masader/domain/live_pipeline.dart';
import 'package:masader/domain/text_clean.dart';

/// Pure-Dart parser for MediaWiki `action=query&generator=search` responses
/// (Arabic/English Wikipedia & Arabic Wikisource).
List<LiveSource> parseMediaWikiSearch(
  dynamic json, {
  required String query,
  required String journal,
  required String sourceKind,
}) {
  final out = <LiveSource>[];
  if (json is! Map) return out;
  final q = json['query'];
  if (q is! Map) return out;
  final pages = q['pages'];
  if (pages is! Map) return out;

  final entries = <({int index, LiveSource source})>[];
  for (final v in pages.values) {
    if (v is! Map) continue;
    final title = cleanText((v['title'] ?? '').toString());
    final extract = cleanText((v['extract'] ?? '').toString());
    final url = (v['fullurl'] ?? '').toString().trim();
    if (title.isEmpty || extract.isEmpty || url.isEmpty) continue;

    var year = '';
    final revs = v['revisions'];
    if (revs is List && revs.isNotEmpty && revs.first is Map) {
      final ts = ((revs.first as Map)['timestamp'] ?? '').toString();
      if (ts.length >= 4) year = ts.substring(0, 4);
    }

    var quote = pickQuote(extract, query);
    if (quote.isEmpty) {
      final sents = splitSentences(extract);
      quote = sents.isNotEmpty ? sents.first : extract;
    }
    if (quote.length > 460) {
      quote = '${quote.substring(0, 457).trimRight()}…';
    }
    if (quote.isEmpty) continue;

    final idx = (v['index'] is int) ? v['index'] as int : 999;
    entries.add((
      index: idx,
      source: LiveSource(
        title,
        journal,
        year,
        '',
        quote,
        false,
        false,
        '',
        abstractText: extract,
        sourceUrl: url,
        sourceKind: sourceKind,
      ),
    ));
  }

  entries.sort((a, b) => a.index.compareTo(b.index));
  for (final e in entries) {
    out.add(e.source);
  }
  return out;
}
