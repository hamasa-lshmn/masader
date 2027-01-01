
class Quote {
  final String en;
  final String ar;
  final String label;
  const Quote(this.en, this.ar, this.label);
}

class SourceItem {
  final String doi, title, journal, year, url, label, bucket;
  final List<String> studyType;
  final bool isPreprint;
  final int citedBy;
  final int designRank;
  final String designLabel;
  final String labelNoteAr;
  final String quoteTextNoteAr;
  final String quoteTextNoteEn;
  final List<Quote> quotes;

  const SourceItem({
    required this.doi,
    required this.title,
    required this.journal,
    required this.year,
    required this.url,
    required this.label,
    required this.bucket,
    required this.studyType,
    required this.isPreprint,
    required this.citedBy,
    required this.designRank,
    required this.designLabel,
    required this.labelNoteAr,
    required this.quoteTextNoteAr,
    this.quoteTextNoteEn = '',
    required this.quotes,
  });

  String get resolvedUrl =>
      url.isNotEmpty ? url : (doi.isNotEmpty ? 'https://doi.org/$doi' : '');
}

class Coverage {
  final int sourcesFound, sourcesReviewed;
  final Map<String, int> positions, quotePositions;
  final String oppositionState,
      oppositionNoteAr,
      oppositionNoteEn,
      assumesNoteAr,
      assumesNoteEn,
      countingNoteAr;

  const Coverage(
    this.sourcesFound,
    this.sourcesReviewed,
    this.positions,
    this.quotePositions,
    this.oppositionState,
    this.oppositionNoteAr,
    this.assumesNoteAr,
    this.countingNoteAr, {
    this.oppositionNoteEn = '',
    this.assumesNoteEn = '',
  });
}

class InstItem {
  final String title, publisher, url, year, noteAr, noteEn;
  const InstItem(
    this.title,
    this.publisher,
    this.url,
    this.year,
    this.noteAr, {
    this.noteEn = '',
  });
}

class GapInfo {
  final List<String> statements;
  final List<String> statementsEn;
  final int queries, direct, reviews, opposing, related, institutional;
  final List<String> databases;
  final String date;

  const GapInfo(
    this.statements,
    this.queries,
    this.direct,
    this.reviews,
    this.opposing,
    this.related,
    this.institutional,
    this.databases,
    this.date, {
    this.statementsEn = const [],
  });
}

class SubQ {
  final String id, questionAr, questionEn;
  final Coverage coverage;
  final List<SourceItem> sources;
  final List<InstItem> institutional;
  final GapInfo? gap;

  const SubQ(
    this.id,
    this.questionAr,
    this.questionEn,
    this.coverage,
    this.sources,
    this.institutional,
    this.gap,
  );

  String question(bool ar) =>
      ar ? (questionAr.isNotEmpty ? questionAr : questionEn) : (questionEn.isNotEmpty ? questionEn : questionAr);
}

class LabelDef {
  final String ar, en, defAr, defEn;
  const LabelDef(this.ar, this.en, this.defAr, {this.defEn = ''});
}

class Pack {
  final String claimId, claimAr, claimEn, claimNoteAr, claimNoteEn;
  final bool claimCheckable;
  final Map<String, LabelDef> labels;
  final List<SubQ> subs;

  const Pack(
    this.claimId,
    this.claimAr,
    this.claimNoteAr,
    this.claimCheckable,
    this.labels,
    this.subs, {
    this.claimEn = '',
    this.claimNoteEn = '',
  });

  String claim(bool ar) =>
      ar ? claimAr : (claimEn.isNotEmpty ? claimEn : claimAr);

  String claimNote(bool ar) =>
      ar ? claimNoteAr : (claimNoteEn.isNotEmpty ? claimNoteEn : claimNoteAr);

  /// Counts unique reviewed sources across all subquestions by normalized DOI
  /// (falling back to normalized title if DOI is empty).
  int get uniqueSourceCount {
    final keys = <String>{};
    for (final sq in subs) {
      for (final x in sq.sources) {
        final key = x.doi.trim().isNotEmpty
            ? x.doi.trim().toLowerCase()
            : x.title.trim().toLowerCase();
        if (key.isNotEmpty) keys.add(key);
      }
    }
    return keys.length;
  }
}

class AttributedQuote {
  final SourceItem source;
  final Quote quote;
  const AttributedQuote(this.source, this.quote);
}

class ConflictResolution {
  final AttributedQuote? forQuote;
  final AttributedQuote? againstQuote;
  final SourceItem? samePaperOnly;
  const ConflictResolution({
    this.forQuote,
    this.againstQuote,
    this.samePaperOnly,
  });

  bool get hasCrossStudyConflict => forQuote != null && againstQuote != null;
}
