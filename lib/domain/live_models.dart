enum LiveScope { all, general, heritage, academic }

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
  final String sourceUrl;
  final String sourceKind; // 'paper' | 'encyclopedia' | 'primary_text'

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
    this.sourceUrl = '',
    this.sourceKind = 'paper',
  });

  String get doiUrl => doi.isEmpty ? '' : 'https://doi.org/$doi';
  String get linkUrl => sourceUrl.isNotEmpty ? sourceUrl : doiUrl;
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
  final List<String> searchedProviders;
  const LiveResult(
    this.sources,
    this.gap,
    this.date, {
    this.searchedProviders = const ['Europe PMC', 'OpenAlex', 'Crossref'],
  });
}

class Translation {
  final String english;
  final List<String> unknown;
  final bool wasArabic;
  const Translation(this.english, this.unknown, this.wasArabic);
}
