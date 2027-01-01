import 'package:masader/domain/live_models.dart';
import 'package:masader/domain/live_pipeline.dart';
import 'package:masader/domain/text_clean.dart';
import 'package:masader/domain/tokenize.dart';

/// Query intent inferred from an Arabic query so `LiveScope.all` can prioritize
/// the most authoritative domain providers first (hadith books, Arabic lexicon,
/// structured Wikidata facts, or general encyclopedia/academic sources).
enum QueryIntent { general, hadith, language, mediaOrArts, science }

const Set<String> _hadithSignals = {
  'حديث', 'احاديث', 'الحديث', 'الأحاديث', 'البخاري', 'مسلم', 'الترمذي',
  'النسائي', 'ابن ماجه', 'ابو داود', 'أبو داود', 'مسند', 'صحيح', 'ضعيف',
  'موضوع', 'حسن', 'رواه', 'روي', 'سند', 'متن', 'محدث', 'الالباني', 'الألباني',
  'رسول', 'النبي', 'صلي الله', 'صلى الله', 'الدرر', 'تخريج', 'انما الاعمال',
  'إنما الأعمال', 'اطلبوا العلم', 'سنة', 'السنة',
};

const Set<String> _languageSignals = {
  'نحو', 'اعراب', 'إعراب', 'صرف', 'معنى', 'معني', 'مرادف', 'مضاد', 'جمع',
  'مفرد', 'بلاغة', 'استعارة', 'كناية', 'تشبيه', 'المفعول', 'المبتدأ', 'المبتدا',
  'الخبر', 'الفاعل', 'الفعل', 'المصدر', 'التمييز', 'الحال', 'المنادى', 'النداء',
  'كان واخواتها', 'كان وأخواتها', 'إن وأخواتها', 'ان واخواتها', 'معجم', 'لسان العرب',
};

const Set<String> _mediaSignals = {
  'اغنية', 'أغنية', 'اغاني', 'أغاني', 'البوم', 'ألبوم', 'مطرب', 'مغني', 'فرقة',
  'فيلم', 'افلام', 'أفلام', 'مسلسل', 'مخرج', 'ممثل', 'ممثلة', 'مسرحية',
  'ملحن', 'شاعر', 'قصيدة', 'رواية', 'كتاب', 'برنامج', 'قناة', 'إعلام', 'اعلام',
  'موسيقى', 'موسيقي', 'سينما', 'تاريخ', 'معركة', 'ثورة', 'حرب', 'خليفة', 'ملك',
};

QueryIntent detectQueryIntent(String query, {bool hasTranslatedScience = false}) {
  final raw = query.trim();
  if (raw.isEmpty) return QueryIntent.general;
  final norm = raw
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي');

  bool matchesAny(Set<String> signals) {
    for (final s in signals) {
      final ns = s
          .replaceAll('أ', 'ا')
          .replaceAll('إ', 'ا')
          .replaceAll('آ', 'ا')
          .replaceAll('ة', 'ه')
          .replaceAll('ى', 'ي');
      if (norm.contains(ns)) return true;
    }
    return false;
  }

  if (matchesAny(_hadithSignals)) return QueryIntent.hadith;
  if (matchesAny(_languageSignals)) return QueryIntent.language;
  if (matchesAny(_mediaSignals)) return QueryIntent.mediaOrArts;
  if (hasTranslatedScience) return QueryIntent.science;
  return QueryIntent.general;
}

/// Strips non-hadith prompt words ("هل حديث ... صحيح؟") so hdith.com receives
/// the actual hadith text keywords.
String cleanHadithQuery(String raw) {
  var q = raw.trim().replaceAll(RegExp(r'[؟?!.,،"«»()\[\]:;]'), ' ');
  const stripWords = [
    'هل', 'حديث', 'الحديث', 'صحيح', 'ضعيف', 'موضوع', 'صحة', 'درجة',
    'ما', 'مدى', 'حكم', 'تخريج', 'مصدر', 'من', 'رواه',
  ];
  for (final w in stripWords) {
    q = q.replaceAll(RegExp('(^|\\s)${RegExp.escape(w)}(?=\\s|\$)'), ' ');
  }
  q = q.replaceAll(RegExp(r'\s+'), ' ').trim();
  return q.length >= 4 ? q : raw.trim();
}

/// Pure-Dart parser for `https://hdith.com/api/v1/hadiths/search` JSON responses.
List<LiveSource> parseHdithSearch(dynamic json) {
  final out = <LiveSource>[];
  if (json is! Map) return out;
  final data = json['data'];
  if (data is! List) return out;

  for (final item in data) {
    if (item is! Map) continue;
    final excerpt = cleanText((item['excerpt'] ?? item['text'] ?? '').toString());
    if (excerpt.isEmpty) continue;

    final bookMap = item['book'];
    final bookTitle = bookMap is Map
        ? cleanText((bookMap['title'] ?? '').toString())
        : cleanText((item['book_title'] ?? '').toString());
    final number = (item['number'] ?? '').toString().trim();
    final url = (item['url'] ?? '').toString().trim();
    final grade = cleanText((item['grade'] ?? item['verdict'] ?? '').toString());

    final title = bookTitle.isNotEmpty
        ? (number.isNotEmpty ? '$bookTitle — حديث رقم $number' : bookTitle)
        : 'حديث نبوي (hdith.com)';
    final journal = bookTitle.isNotEmpty
        ? '$bookTitle · موسوعة الحديث (hdith.com)'
        : 'موسوعة الحديث (hdith.com)';

    var quote = excerpt;
    if (quote.length > 460) {
      quote = '${quote.substring(0, 457).trimRight()}…';
    }

    out.add(LiveSource(
      title,
      journal,
      '',
      '',
      quote,
      false,
      false,
      '',
      abstractText: excerpt,
      sourceUrl: url.isNotEmpty ? url : 'https://hdith.com',
      sourceKind: 'hadith',
      grade: grade,
    ));
  }
  return out;
}

/// Pure-Dart parser for `https://hdith.com/api/v1/hadiths/check` (live Dorar.net verdicts).
/// Defensive against field naming variations while attributing every verdict to
/// its scholar and Dorar.net (الدرر السنية).
List<LiveSource> parseHdithVerdictCheck(dynamic json) {
  final out = <LiveSource>[];
  final items = switch (json) {
    Map m when m['data'] is List => m['data'] as List,
    Map m when m['verdicts'] is List => m['verdicts'] as List,
    Map m when m['results'] is List => m['results'] as List,
    List l => l,
    _ => const [],
  };

  for (final item in items) {
    if (item is! Map) continue;
    final text = cleanText(
      (item['hadith'] ?? item['text'] ?? item['matn'] ?? item['excerpt'] ?? '')
          .toString(),
    );
    if (text.isEmpty) continue;

    final rawGrade = cleanText(
      (item['grade'] ?? item['verdict'] ?? item['hukm'] ?? item['ruling'] ?? '')
          .toString(),
    );
    final scholar = cleanText(
      (item['scholar'] ?? item['mohdith'] ?? item['muhaddith'] ?? '').toString(),
    );
    final rawi = cleanText((item['narrator'] ?? item['rawi'] ?? '').toString());
    final source = cleanText((item['source'] ?? item['book'] ?? '').toString());
    final url = (item['url'] ?? '').toString().trim();

    final metaParts = <String>[
      if (rawi.isNotEmpty) 'الراوي: $rawi',
      if (scholar.isNotEmpty) 'المحدّث: $scholar',
      if (source.isNotEmpty) 'المصدر: $source',
      'الدرر السنية (Dorar.net)',
    ];
    final title = rawGrade.isNotEmpty
        ? 'حكم المحدّث: $rawGrade${scholar.isNotEmpty ? ' ($scholar)' : ''}'
        : (source.isNotEmpty ? source : 'تخريج الحديث · الدرر السنية');

    var quote = text;
    if (quote.length > 460) {
      quote = '${quote.substring(0, 457).trimRight()}…';
    }

    out.add(LiveSource(
      title,
      metaParts.join(' · '),
      '',
      '',
      quote,
      false,
      false,
      '',
      abstractText: text,
      sourceUrl: url.isNotEmpty ? url : 'https://dorar.net/hadith',
      sourceKind: 'hadith',
      grade: rawGrade,
    ));
  }
  return out;
}

/// Pure-Dart parser for Wikidata `action=wbsearchentities` JSON responses,
/// providing crisp structured fact cards for songs, artists, films, books,
/// historical figures, and concepts in Arabic or English.
List<LiveSource> parseWikidataSearch(
  dynamic json, {
  required bool arabic,
}) {
  final out = <LiveSource>[];
  if (json is! Map) return out;
  final items = json['search'];
  if (items is! List) return out;

  for (final item in items) {
    if (item is! Map) continue;
    final id = (item['id'] ?? '').toString().trim();
    final label = cleanText((item['label'] ?? '').toString());
    final desc = cleanText((item['description'] ?? '').toString());
    final conceptUri = (item['concepturi'] ?? '').toString().trim();
    if (label.isEmpty || desc.isEmpty) continue;

    final url = conceptUri.isNotEmpty
        ? conceptUri
        : (id.isNotEmpty ? 'https://www.wikidata.org/wiki/$id' : '');
    final quote = '$label — $desc.';

    out.add(LiveSource(
      label,
      arabic ? 'ويكي بيانات (Wikidata · $id)' : 'Wikidata ($id)',
      '',
      '',
      quote,
      false,
      false,
      '',
      abstractText: quote,
      sourceUrl: url,
      sourceKind: 'fact_card',
    ));
  }
  return out;
}

/// Builds a concise, 100%-grounded extractive summary ("خلاصة سريعة من المصادر")
/// from the top returned sources without hallucinating a single word.
/// Every bullet is copied directly from a returned source and carries its 1-based
/// citation index `[1]`, `[2]`, `[3]`.
List<SummaryPoint> buildExtractiveSummary(
  List<LiveSource> sources,
  String query, {
  int maxPoints = 3,
}) {
  if (sources.isEmpty) return const [];
  final out = <SummaryPoint>[];
  final seenFingerprints = <String>{};

  for (var i = 0; i < sources.length && out.length < maxPoints; i++) {
    final s = sources[i];
    final candidateRaw = s.sourceKind == 'fact_card' || s.sourceKind == 'hadith'
        ? s.quote
        : _firstCrispSentence(s.quote, query);
    final text = candidateRaw.trim();
    if (text.length < 18) continue;

    final fp = tokenize(text).take(6).join(' ');
    if (fp.isNotEmpty && !seenFingerprints.add(fp)) continue;

    final clipped = text.length > 220
        ? '${text.substring(0, 217).trimRight()}…'
        : text;

    out.add(SummaryPoint(
      text: clipped,
      sourceIndex: i + 1,
      sourceLabel: s.journal.isNotEmpty ? s.journal : s.title,
      sourceKind: s.sourceKind,
      grade: s.grade,
    ));
  }
  return out;
}

String _firstCrispSentence(String quote, String query) {
  final picked = pickQuote(quote, query);
  final sents = splitSentences(picked.isNotEmpty ? picked : quote);
  if (sents.isEmpty) return quote;
  return sents.first;
}
