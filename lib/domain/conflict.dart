import 'package:masader/domain/pack_models.dart';

String _sourceIdentity(SourceItem s) {
  final d = s.doi.trim().toLowerCase();
  return d.isNotEmpty ? d : s.title.trim().toLowerCase();
}

/// Resolves a cross-study conflict pair (`supports` vs `contradicts`) strictly
/// from two DISTINCT DOIs. Never pits a paper against itself.
ConflictResolution resolveConflict(List<SourceItem> sources) {
  final forQuotes = <AttributedQuote>[];
  final againstQuotes = <AttributedQuote>[];
  for (final src in sources) {
    for (final q in src.quotes) {
      if (q.label == 'supports') forQuotes.add(AttributedQuote(src, q));
      if (q.label == 'contradicts') againstQuotes.add(AttributedQuote(src, q));
    }
  }
  if (forQuotes.isEmpty || againstQuotes.isEmpty) {
    return const ConflictResolution();
  }
  for (final f in forQuotes) {
    final fId = _sourceIdentity(f.source);
    for (final a in againstQuotes) {
      if (_sourceIdentity(a.source) != fId) {
        return ConflictResolution(forQuote: f, againstQuote: a);
      }
    }
  }
  return ConflictResolution(samePaperOnly: forQuotes.first.source);
}
