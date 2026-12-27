import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart';

import 'live.dart';
import 'theme.dart';

export 'theme.dart';

// ---------------------------------------------------------------------------
// المصادر — a claim-comparison reader. It never states a verdict. Every
// sentence attributed to a source is a stored verbatim excerpt from that
// source, extracted and checked at pack-build time.
// ---------------------------------------------------------------------------

class Strings {
  final bool ar;
  const Strings(this.ar);
  String get appTitle => ar ? 'المصادر' : 'Sources';
  String get tagline => ar
      ? 'مش بنقول رأينا. بنوريك المصادر بتقول إيه، وتاريخها، وفين بتختلف.'
      : 'We do not give an opinion. We show what the sources say, when they were published, and where they disagree.';
  String get covered => ar ? 'الأسئلة اللي فيها' : 'Questions in this build';
  String get checkableQuestion =>
      ar ? 'السؤال اللي بنجاوب عليه' : 'The question we check';
  String get whatSourcesSaid => ar ? 'اللي المصادر قالته' : 'What the sources say';
  String get notOurVerdict => ar
      ? 'إحنا مش بنقول مين صح. بنعدّ اللي اتنشر، وبنسمّي قواعد العدّ.'
      : 'We are not saying who is right. We count what was published, and we name the counting rules.';
  String get strongest => ar ? 'الأقوى' : 'Strongest';
  String get conflict => ar ? 'فين بيتعارضوا' : 'Where they disagree';
  String get howRanked => ar ? 'إزاي رتبنا القوة' : 'How we ranked strength';
  String get translation => ar ? 'ترجمة' : 'translation';
  String get perSource => ar ? 'العدّ لكل مصدر' : 'counted per source';
  String get doi => ar ? 'رقم المصدر (DOI)' : 'DOI';
  String get copyDoi => ar ? 'نسخ DOI' : 'Copy DOI';
  String get copyUrl => ar ? 'نسخ الرابط' : 'Copy link';
  String get openSource => ar ? 'افتح المصدر' : 'Open';
  String get preprint =>
      ar ? 'مسوّدة بحث مش محكّمة' : 'preprint, not peer reviewed';
  String get sources => ar ? 'مصدر' : 'sources';
  String get askOther => ar ? 'حاجة تانية في دماغك؟' : 'Something else on your mind?';
  String get noPackTitle => ar
      ? 'مفيش عندنا حاجة مراجَعة عن الموضوع ده'
      : 'We hold nothing reviewed on this subject';
  String get noPackBody => ar
      ? 'النسخة دي فيها ٣ أسئلة مراجَعة بس، وكل واحدة اتراجعت مصدر مصدر. مش بنخمّن ومش بنولّد كلام — لكن تقدر تجرّب البحث المباشر على الأبحاث المنشورة، أو تقرا الأسئلة المراجَعة تحت.'
      : 'This build holds three reviewed questions only, each checked source by source. We do not guess and we do not generate text — you can try Live Search across published papers, or read the reviewed questions below.';
  String get noPackCTA =>
      ar ? 'شوف الأسئلة اللي عندنا' : 'See the questions we do hold';
  String get tryLiveSearch => ar ? 'جرّب البحث المباشر' : 'Try Live Search';
  String get about => ar ? 'عن التطبيق' : 'About';
  String get aboutBody => ar
      ? 'في وضع «مراجَع» (شغال من غير إنترنت)، كل اقتباس اتسحب من ملخص البحث المنشور واتأكد إنه موجود بالنص، وكل مصدر اتفحص إنه مش مسحوب في Crossref. وفي «البحث المباشر»، التطبيق بيدوّر لحظيًا في Europe PMC وOpenAlex ويفحص السحب في Crossref بدون توليد ملخصات أو تصنيف مواقف. الاقتباس الإنجليزي هو الأصل، والترجمة تحته ومكتوب عليها ترجمة.'
      : 'In Reviewed mode (works offline), every quote was pulled verbatim from the published abstract and checked for retraction in Crossref. In Live Search, the app queries Europe PMC and OpenAlex directly and checks Crossref for retractions without generating summaries or stance labels. The English quote is the original; the translation sits under it and is labelled.';
  String get refusals =>
      ar ? 'التطبيق بيرفض يعمل إيه' : 'What this app refuses to do';
  String get loading => ar ? 'بنقرا المصادر…' : 'Reading the sources…';
  String get emptyPack => ar
      ? 'الملف موجود، بس مفيش فيه مصادر مراجَعة.'
      : 'The pack exists but holds no reviewed sources.';
  String get sourcesLine => ar ? 'بيانات المصادر' : 'Where the data comes from';
  String get sourcesBody => ar
      ? 'أبحاث من Europe PMC وOpenAlex، وفحص السحب من Crossref وOpenAlex. الخط العربي مرخّص بـOFL.'
      : 'Records from Europe PMC and OpenAlex; retraction checks via Crossref and OpenAlex. Arabic type under the OFL.';
  String get langToggle => ar ? 'EN' : 'ع';
  String get institutionalSection =>
      ar ? 'مصادر مؤسسية' : 'Institutional sources';
  String get noInstitutional => ar
      ? 'مفيش مصادر مؤسسية مراجَعة على السؤال ده في النسخة دي.'
      : 'No institutional sources reviewed for this question in this build.';
  String get institutionalRule => ar
      ? 'المصادر المؤسسية دي مش بتتحسب في العدّ ومش بتتقرا كدليل زي البحث المحكّم.'
      : 'These institutional sources are not counted and not read as evidence the way a peer-reviewed paper is.';
  String get gapTitle => ar ? 'الفجوة في الدليل' : 'Evidence gap';
  String get reviewedTab => ar ? 'مراجَع' : 'Reviewed';
  String get liveTab => ar ? 'بحث مباشر' : 'Live';
  String get absenceLine => ar
      ? 'عدم وجود دليل مش دليل على عدم الوجود. إحنا بنقول اللي لقيناه واللي ملقيناهوش، مش أكتر.'
      : 'Absence of evidence is not evidence of absence. We report what we found and what we did not, nothing more.';
}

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

Map<String, int> _counts(dynamic m) {
  final out = <String, int>{};
  if (m is Map) {
    m.forEach((k, v) {
      out[k.toString()] = _int(v);
    });
  }
  return out;
}

String _str(dynamic v) {
  if (v == null) return '';
  return v.toString();
}

int _int(dynamic v) {
  if (v is int) return v;
  if (v == null) return 0;
  return int.tryParse(v.toString()) ?? 0;
}

List<String> _strList(dynamic raw) {
  final out = <String>[];
  if (raw is List) {
    for (final x in raw) {
      final t = _str(x);
      if (t.isNotEmpty) out.add(t);
    }
  }
  return out;
}

Pack parsePack(Map<String, dynamic> j) {
  final labels = <String, LabelDef>{};
  final rawLabels = j['labels'];
  if (rawLabels is Map) {
    rawLabels.forEach((key, value) {
      final name = key.toString();
      if (value is Map) {
        final ar = _str(value['ar']);
        final en = _str(value['en']);
        labels[name] = LabelDef(
          ar.isEmpty ? name : ar,
          en.isEmpty ? name : en,
          _str(value['def_ar']),
          defEn: _str(value['def_en']),
        );
      }
    });
  }

  final narrowedAr = <String, String>{};
  final narrowedEn = <String, String>{};
  final rawNarrowed = j['narrowed_questions'];
  if (rawNarrowed is List) {
    for (final nq in rawNarrowed) {
      if (nq is Map) {
        final id = _str(nq['id']);
        if (id.isEmpty) continue;
        final qAr = _str(nq['question_ar']);
        final qEn = _str(nq['question_en']);
        if (qAr.isNotEmpty) narrowedAr[id] = qAr;
        if (qEn.isNotEmpty) narrowedEn[id] = qEn;
      }
    }
  }

  final subs = <SubQ>[];
  final rawSubs = j['subquestions'];
  if (rawSubs is Map) {
    rawSubs.forEach((key, value) {
      if (value is Map) {
        final id = key.toString();
        subs.add(_parseSub(
          id,
          value,
          narrowedQuestionAr: narrowedAr[id] ?? '',
          narrowedQuestionEn: narrowedEn[id] ?? '',
        ));
      }
    });
  }

  return Pack(
    _str(j['claim_id']),
    _str(j['claim_ar']),
    _str(j['claim_note_ar']),
    j['claim_checkable'] == true,
    labels,
    subs,
    claimEn: _str(j['claim_en']),
    claimNoteEn: _str(j['claim_note_en']),
  );
}

SubQ _parseSub(
  String id,
  Map value, {
  String narrowedQuestionAr = '',
  String narrowedQuestionEn = '',
}) {
  final sources = <SourceItem>[];
  final list = value['sources'];
  if (list is List) {
    for (final item in list) {
      if (item is Map) sources.add(_parseSource(item));
    }
  }
  sources.sort((a, b) {
    final c = b.designRank.compareTo(a.designRank);
    if (c != 0) return c;
    final y = (int.tryParse(b.year) ?? 0).compareTo(int.tryParse(a.year) ?? 0);
    if (y != 0) return y;
    return b.citedBy.compareTo(a.citedBy);
  });

  final rawCov = value['coverage'];
  final cov = rawCov is Map ? rawCov : const <String, dynamic>{};
  final reviewed = cov['sources_reviewed'] is int
      ? cov['sources_reviewed'] as int
      : sources.length;

  var positions = _counts(cov['positions']);
  if (positions.isEmpty && sources.isNotEmpty) {
    positions = {
      'supports': 0,
      'contradicts': 0,
      'mixed': 0,
      'no_position': 0,
      'assumes': 0,
    };
    for (final s in sources) {
      positions[s.label] = (positions[s.label] ?? 0) + 1;
    }
  }

  var quotePositions = _counts(cov['quote_positions']);
  if (quotePositions.isEmpty && sources.isNotEmpty) {
    quotePositions = {
      'supports': 0,
      'contradicts': 0,
      'mixed': 0,
      'no_position': 0,
      'assumes': 0,
    };
    for (final s in sources) {
      for (final q in s.quotes) {
        quotePositions[q.label] = (quotePositions[q.label] ?? 0) + 1;
      }
    }
  }

  final coverage = Coverage(
    _int(cov['sources_found']),
    reviewed,
    positions,
    quotePositions,
    _str(cov['opposition_state']),
    _str(cov['opposition_note_ar']),
    _str(cov['assumes_note_ar']),
    _str(cov['counting_note_ar']),
    oppositionNoteEn: _str(cov['opposition_note_en']),
    assumesNoteEn: _str(cov['assumes_note_en']),
  );

  final institutional = <InstItem>[];
  final rawInst = value['institutional'];
  if (rawInst is List) {
    for (final it in rawInst) {
      if (it is! Map) continue;
      institutional.add(InstItem(
        _str(it['title']),
        _str(it['publisher']),
        _str(it['url']),
        _str(it['year']),
        _str(it['note_ar']),
        noteEn: _str(it['note_en']),
      ));
    }
  }

  GapInfo? gap;
  final gapRaw = cov['evidence_gap'];
  if (gapRaw is Map) {
    final st = _strList(gapRaw['statements']);
    final stEn = _strList(gapRaw['statements_en']);
    final searchedRaw = gapRaw['searched'];
    final searchedMap =
        searchedRaw is Map ? searchedRaw : const <String, dynamic>{};
    final dbs = _strList(searchedMap['databases']);
    gap = GapInfo(
      st,
      _int(searchedMap['queries']),
      _int(gapRaw['direct_count']),
      _int(gapRaw['systematic_reviews']),
      _int(gapRaw['opposing_sources']),
      _int(gapRaw['related_count']),
      _int(gapRaw['institutional_count']),
      dbs,
      _str(searchedMap['date']),
      statementsEn: stEn,
    );
  }

  final gapQuestionAr = gapRaw is Map ? _str(gapRaw['question_ar']) : '';
  final gapQuestionEn = gapRaw is Map ? _str(gapRaw['question_en']) : '';
  final questionAr = narrowedQuestionAr.isNotEmpty
      ? narrowedQuestionAr
      : (_str(value['question_ar']).isNotEmpty
          ? _str(value['question_ar'])
          : gapQuestionAr);
  final questionEn = narrowedQuestionEn.isNotEmpty
      ? narrowedQuestionEn
      : (_str(value['question_en']).isNotEmpty
          ? _str(value['question_en'])
          : gapQuestionEn);

  return SubQ(
    id,
    questionAr,
    questionEn,
    coverage,
    sources,
    institutional,
    gap,
  );
}

SourceItem _parseSource(Map x) {
  final rawRubric = x['rubric'];
  final rub = rawRubric is Map ? rawRubric : const <String, dynamic>{};
  final label = _str(x['label']);
  final isPreprint = x['is_preprint'] == true;

  final types = <String>[];
  final rawTypes = x['study_type'];
  if (rawTypes is List) {
    for (final t in rawTypes) {
      final s = _str(t).trim();
      if (s.isNotEmpty) types.add(s);
    }
  } else if (rawTypes is String) {
    final s = rawTypes.trim();
    if (s.isNotEmpty) types.add(s);
  }

  final quotes = <Quote>[];
  final rawQuotes = x['quotes'];
  if (rawQuotes is List) {
    for (final q in rawQuotes) {
      if (q is! Map) continue;
      final quoteLabel = _str(q['label']);
      final resolved = quoteLabel.isNotEmpty
          ? quoteLabel
          : (label.isNotEmpty ? label : 'mixed');
      quotes.add(Quote(_str(q['en']), _str(q['ar']), resolved));
    }
  }

  final bucket = _str(x['bucket']);
  return SourceItem(
    doi: _str(x['doi']),
    title: _str(x['title']),
    journal: _str(x['journal']),
    year: _str(x['year']),
    url: _str(x['url']),
    label: label.isEmpty ? 'mixed' : label,
    bucket: bucket.isEmpty ? 'direct' : bucket,
    studyType: types,
    isPreprint: isPreprint,
    citedBy: _int(x['cited_by']),
    designRank: rub['design_rank'] is int
        ? rub['design_rank'] as int
        : (isPreprint ? 0 : 1),
    designLabel: _str(rub['design_label']),
    labelNoteAr: _str(x['label_note_ar']),
    quoteTextNoteAr: _str(x['quote_text_note_ar']),
    quoteTextNoteEn: _str(x['quote_text_note_en']),
    quotes: quotes,
  );
}

// ---------------------------------------------------------------------------
// App shell
// ---------------------------------------------------------------------------

void main() => runApp(const MasaderApp());

class MasaderApp extends StatefulWidget {
  final Future<List<Pack>>? packsFuture;
  const MasaderApp({super.key, this.packsFuture});
  @override
  State<MasaderApp> createState() => _MasaderAppState();
}

class _MasaderAppState extends State<MasaderApp> {
  bool _arabic = true;
  late Future<List<Pack>> _future;
  @override
  void initState() {
    super.initState();
    _future = widget.packsFuture ?? _loadPacks();
  }

  void _toggle() => setState(() => _arabic = !_arabic);

  @override
  Widget build(BuildContext context) {
    final s = Strings(_arabic);
    return MaterialApp(
      title: s.appTitle,
      debugShowCheckedModeBanner: false,
      locale: Locale(_arabic ? 'ar' : 'en'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: kPaper,
        fontFamily: 'PlexArabic',
        colorScheme: ColorScheme.fromSeed(
          seedColor: kConflict,
          brightness: Brightness.light,
          surface: kPaper,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: kInk, fontSize: 16, height: 1.85),
          bodySmall: TextStyle(color: kMuted, fontSize: 13, height: 1.7),
        ),
      ),
      builder: (context, child) => Directionality(
        textDirection: _arabic ? TextDirection.rtl : TextDirection.ltr,
        child: child ?? const SizedBox.shrink(),
      ),
      home: FutureBuilder<List<Pack>>(
        future: _future,
        builder: (context, snap) {
          if (snap.hasError) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Text('${snap.error}', textAlign: TextAlign.center),
                ),
              ),
            );
          }
          if (!snap.hasData) {
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.6,
                        color: kMuted,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      s.loading,
                      style: const TextStyle(color: kMuted, fontSize: 14),
                    ),
                  ],
                ),
              ),
            );
          }
          return Shell(
            packs: snap.data!,
            strings: s,
            arabic: _arabic,
            onToggleLang: _toggle,
          );
        },
      ),
    );
  }

  Future<List<Pack>> _loadPacks() async {
    const files = [
      'assets/packs/evolution.json',
      'assets/packs/coffee.json',
      'assets/packs/vitamind.json',
    ];
    final out = <Pack>[];
    for (final f in files) {
      final raw = await rootBundle.loadString(f);
      out.add(parsePack(jsonDecode(raw) as Map<String, dynamic>));
    }
    return out;
  }
}

// ---------------------------------------------------------------------------
// Shared pieces
// ---------------------------------------------------------------------------

class SectionLabel extends StatelessWidget {
  final String text;
  final String? index;
  const SectionLabel(this.text, {super.key, this.index});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(width: 18, height: 1, color: kInk),
          const SizedBox(width: 10),
          if (index != null) ...[
            Text(
              index!,
              style: const TextStyle(
                fontSize: 12,
                color: kMuted,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13.5,
                color: kInk,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Rule extends StatelessWidget {
  final Color color;
  final double height;
  const Rule({super.key, this.color = kHair, this.height = 1});
  @override
  Widget build(BuildContext context) => Container(height: height, color: color);
}

class PositionBar extends StatelessWidget {
  final String label;
  final int count;
  final int max;
  final Color color;
  final bool ar;
  const PositionBar({
    super.key,
    required this.label,
    required this.count,
    required this.max,
    required this.color,
    required this.ar,
  });
  @override
  Widget build(BuildContext context) {
    final frac = max == 0 ? 0.0 : (count / max).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14.5,
                color: count == 0 ? kMuted : kInk,
                fontWeight: count == 0 ? FontWeight.w400 : FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => Stack(
                children: [
                  Container(height: 9, color: kHair.withValues(alpha: 0.55)),
                  Container(
                    height: 9,
                    width: box.maxWidth * frac,
                    color: count == 0 ? kHair : color,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 34,
            child: Text(
              num_(count, ar),
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 15,
                color: count == 0 ? kMuted : kInk,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Shell extends StatefulWidget {
  final List<Pack> packs;
  final Strings strings;
  final bool arabic;
  final VoidCallback onToggleLang;
  const Shell({
    super.key,
    required this.packs,
    required this.strings,
    required this.arabic,
    required this.onToggleLang,
  });
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;

  void _openLiveTab() => setState(() => _index = 1);

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    return Scaffold(
      backgroundColor: kPaper,
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            packs: widget.packs,
            strings: s,
            onToggleLang: widget.onToggleLang,
            onOpenLive: _openLiveTab,
          ),
          LiveScreen(
            arabic: widget.arabic,
            onToggleLang: widget.onToggleLang,
          ),
        ],
      ),
      bottomNavigationBar: Material(
        color: kPaper,
        child: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: kHair)),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                _navTab(
                  label: s.reviewedTab,
                  selected: _index == 0,
                  onTap: () => setState(() => _index = 0),
                ),
                _navTab(
                  label: s.liveTab,
                  selected: _index == 1,
                  onTap: () => setState(() => _index = 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navTab({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    color: selected ? kInk : kMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  height: 2,
                  width: 26,
                  color: selected ? kInk : Colors.transparent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final List<Pack> packs;
  final Strings strings;
  final VoidCallback onToggleLang;
  final VoidCallback? onOpenLive;
  const HomeScreen({
    super.key,
    required this.packs,
    required this.strings,
    required this.onToggleLang,
    this.onOpenLive,
  });

  @override
  Widget build(BuildContext context) {
    final s = strings;
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 40),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      s.appTitle,
                      style: TextStyle(
                        fontFamily: s.ar ? 'Ruqaa' : null,
                        fontSize: 34,
                        height: 1.25,
                        color: kInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: s.ar ? 'التبديل للإنجليزية' : 'Switch to Arabic',
                    child: Material(
                      color: kPaper,
                      child: InkWell(
                        onTap: onToggleLang,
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
                            s.langToggle,
                            style: const TextStyle(fontSize: 13, color: kInk),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                s.tagline,
                style: const TextStyle(
                  fontSize: 15.5,
                  height: 1.85,
                  color: kMuted,
                ),
              ),
              const SizedBox(height: 26),
              const Rule(),
              const SizedBox(height: 22),
              SectionLabel(s.covered),
              ...packs.map((p) => _ClaimCard(pack: p, strings: s)),
              const SizedBox(height: 6),
              Semantics(
                button: true,
                label: s.askOther,
                child: Material(
                  color: kPaper,
                  borderRadius: BorderRadius.circular(3),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(3),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => NoPackScreen(
                          strings: s,
                          packs: packs,
                          onOpenLive: onOpenLive,
                        ),
                      ),
                    ),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 52),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: kHair),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              s.askOther,
                              style: const TextStyle(fontSize: 15, color: kInk),
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward,
                            size: 16,
                            color: kMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              const Rule(),
              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Semantics(
                  button: true,
                  label: s.about,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AboutScreen(strings: s),
                        ),
                      ),
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: 48,
                          minWidth: 48,
                        ),
                        alignment: AlignmentDirectional.centerStart,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          s.about,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: kMuted,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClaimCard extends StatelessWidget {
  final Pack pack;
  final Strings strings;
  const _ClaimCard({required this.pack, required this.strings});

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final reviewed = pack.uniqueSourceCount;
    final years = <int>[];
    for (final sq in pack.subs) {
      for (final x in sq.sources) {
        final y = int.tryParse(x.year);
        if (y != null) years.add(y);
      }
    }
    years.sort();
    final span = years.isEmpty ? '' : '${years.first}–${years.last}';
    final title = pack.claim(s.ar);
    final subtitle = pack.subs.isEmpty ? '' : pack.subs.first.question(s.ar);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        button: true,
        label: title,
        child: Material(
          color: kCard,
          borderRadius: BorderRadius.circular(3),
          child: InkWell(
            borderRadius: BorderRadius.circular(3),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ClaimScreen(pack: pack, strings: s),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 19,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                      color: kInk,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.7,
                        color: kMuted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Text(
                    span.isEmpty
                        ? '${num_(reviewed, s.ar)} ${s.sources}'
                        : '${num_(reviewed, s.ar)} ${s.sources} · $span',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: kMuted,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NoPackScreen extends StatelessWidget {
  final Strings strings;
  final List<Pack> packs;
  final VoidCallback? onOpenLive;
  const NoPackScreen({
    super.key,
    required this.strings,
    required this.packs,
    this.onOpenLive,
  });

  @override
  Widget build(BuildContext context) {
    final s = strings;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPaper,
        elevation: 0,
        foregroundColor: kInk,
        title: Text(s.askOther, style: const TextStyle(fontSize: 16)),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 40),
            children: [
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  border: Border.all(color: kConflict, width: 1.2),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.noPackTitle,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: kConflict,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      s.noPackBody,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.9,
                        color: kInk,
                      ),
                    ),
                    if (onOpenLive != null) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        button: true,
                        label: s.tryLiveSearch,
                        child: Material(
                          color: kInk,
                          borderRadius: BorderRadius.circular(2),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(2),
                            onTap: () {
                              Navigator.of(context).pop();
                              onOpenLive!();
                            },
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 48),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    s.tryLiveSearch,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: kPaper,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.arrow_forward,
                                    size: 16,
                                    color: kPaper,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 26),
              SectionLabel(s.noPackCTA),
              ...packs.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Semantics(
                    button: true,
                    label: p.claim(s.ar),
                    child: Material(
                      color: kCard,
                      borderRadius: BorderRadius.circular(3),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(3),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ClaimScreen(pack: p, strings: s),
                          ),
                        ),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 52),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.claim(s.ar),
                                      style: const TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w600,
                                        height: 1.5,
                                        color: kInk,
                                      ),
                                    ),
                                    if (p.subs.isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        p.subs.first.question(s.ar),
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          height: 1.6,
                                          color: kMuted,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.arrow_forward,
                                size: 16,
                                color: kMuted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Color _stanceColor(String key) {
  switch (key) {
    case 'contradicts':
      return kConflict;
    case 'supports':
      return kCalm;
    case 'mixed':
      return kMixed;
    default:
      return kMuted;
  }
}

String _stanceLabel(Pack pack, String key, bool ar) {
  final def = pack.labels[key];
  if (def == null) return key;
  return ar ? def.ar : def.en;
}

class QuoteCard extends StatelessWidget {
  final SourceItem item;
  final Strings strings;
  final Pack pack;
  const QuoteCard({
    super.key,
    required this.item,
    required this.strings,
    required this.pack,
  });

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final citationWord = s.ar
        ? 'استشهاد'
        : (item.citedBy == 1 ? 'citation' : 'citations');
    final citationTag = '${num_(item.citedBy, s.ar)} $citationWord';
    final labelText = _stanceLabel(pack, item.label, s.ar);
    final multiQuote = item.quotes.length > 1;
    final quoteTextNote = s.ar
        ? item.quoteTextNoteAr
        : (item.quoteTextNoteEn.isNotEmpty
            ? item.quoteTextNoteEn
            : item.quoteTextNoteAr);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.45),
        border: BorderDirectional(
          top: const BorderSide(color: kHair),
          bottom: const BorderSide(color: kHair),
          start: BorderSide(color: _stanceColor(item.label), width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                color: _stanceColor(item.label),
                child: Text(
                  labelText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '${item.journal} · ${item.year}',
                    style: const TextStyle(fontSize: 12.5, color: kMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          if (item.title.isNotEmpty) ...[
            const SizedBox(height: 10),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                item.title,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.45,
                  fontWeight: FontWeight.w600,
                  color: kInk,
                ),
              ),
            ),
          ],
          for (var i = 0; i < item.quotes.length; i++) ...[
            if (i > 0) ...[
              const SizedBox(height: 12),
              const Rule(),
            ],
            const SizedBox(height: 12),
            if (multiQuote) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  border: Border.all(color: _stanceColor(item.quotes[i].label)),
                ),
                child: Text(
                  _stanceLabel(pack, item.quotes[i].label, s.ar),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _stanceColor(item.quotes[i].label),
                  ),
                ),
              ),
            ],
            Directionality(
              textDirection: TextDirection.ltr,
              child: SelectableText(
                '"${item.quotes[i].en}"',
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.75,
                  color: kInk,
                  letterSpacing: 0.1,
                ),
              ),
            ),
            if (s.ar && item.quotes[i].ar.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    color: kCard,
                    child: Text(
                      s.translation,
                      style: const TextStyle(fontSize: 11, color: kMuted),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.quotes[i].ar,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.9,
                        color: kInk,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
          if (item.labelNoteAr.isNotEmpty && s.ar) ...[
            const SizedBox(height: 10),
            Text(
              item.labelNoteAr,
              style: const TextStyle(
                fontSize: 13,
                height: 1.75,
                color: kMuted,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _Tag(item.designLabel),
              if (item.isPreprint) _Tag(s.preprint, warn: true),
              _Tag(citationTag),
            ],
          ),
          if (quoteTextNote.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              '* $quoteTextNote',
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.7,
                color: kMuted,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: SelectableText(
              item.doi,
              style: const TextStyle(
                fontSize: 12,
                color: kMuted,
                letterSpacing: 0.2,
              ),
            ),
          ),
          if (item.doi.isNotEmpty || item.resolvedUrl.isNotEmpty)
            Wrap(
              spacing: 4,
              children: [
                if (item.doi.isNotEmpty)
                  EditorialActionButton(
                    icon: Icons.copy_outlined,
                    label: s.copyDoi,
                    semanticLabel: '${s.copyDoi} ${s.doi}',
                    onTap: () => copyToClipboard(
                      context,
                      item.doi,
                      ar: s.ar,
                      labelAr: 'اتنسخ رقم المصدر (DOI)',
                      labelEn: 'DOI copied',
                    ),
                  ),
                if (item.resolvedUrl.isNotEmpty)
                  EditorialActionButton(
                    icon: Icons.open_in_new,
                    label: s.openSource,
                    semanticLabel: s.openSource,
                    onTap: () => openSourceUrl(
                      context,
                      item.resolvedUrl,
                      ar: s.ar,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final bool warn;
  const _Tag(this.text, {this.warn = false});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: warn ? kConflict : kHair),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11.5, color: warn ? kConflict : kMuted),
      ),
    );
  }
}

class ClaimScreen extends StatelessWidget {
  final Pack pack;
  final Strings strings;
  const ClaimScreen({super.key, required this.pack, required this.strings});

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final claimTitle = pack.claim(s.ar);
    final claimNote = pack.claimNote(s.ar);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPaper,
        elevation: 0,
        foregroundColor: kInk,
        title: Text(
          s.appTitle,
          style: TextStyle(
            fontFamily: s.ar ? 'Ruqaa' : null,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            tooltip: s.howRanked,
            icon: const Icon(Icons.balance, size: 20),
            onPressed: () => showModalBottomSheet(
              context: context,
              backgroundColor: kPaper,
              isScrollControlled: true,
              builder: (_) => RubricSheet(strings: s),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 48),
            children: [
              Text(
                claimTitle,
                style: TextStyle(
                  fontFamily: s.ar ? 'Ruqaa' : null,
                  fontSize: 26,
                  height: 1.55,
                  color: kInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (claimNote.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  claimNote,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.8,
                    color: kMuted,
                  ),
                ),
              ],
              const SizedBox(height: 22),
              if (pack.subs.isEmpty)
                Text(
                  s.emptyPack,
                  style: const TextStyle(fontSize: 15, color: kMuted),
                )
              else
                for (var i = 0; i < pack.subs.length; i++)
                  _SubQBlock(
                    sub: pack.subs[i],
                    pack: pack,
                    strings: s,
                    index: s.ar
                        ? num_(i + 1, true)
                        : (i + 1).toString().padLeft(2, '0'),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubQBlock extends StatelessWidget {
  final SubQ sub;
  final Pack pack;
  final Strings strings;
  final String index;
  const _SubQBlock({
    required this.sub,
    required this.pack,
    required this.strings,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final cov = sub.coverage;
    final q = sub.question(s.ar);
    final positions = cov.positions;
    var maxCount = 1;
    for (final v in positions.values) {
      if (v > maxCount) maxCount = v;
    }
    const orderedKeys = [
      'supports',
      'contradicts',
      'mixed',
      'no_position',
      'assumes',
    ];
    final directSources =
        sub.sources.where((x) => x.bucket != 'related').toList();
    final relatedSources =
        sub.sources.where((x) => x.bucket == 'related').toList();

    final quoteParts = <String>[];
    for (final k in orderedKeys) {
      final count = cov.quotePositions[k] ?? 0;
      if (count > 0 || k == 'supports' || k == 'contradicts' || k == 'mixed') {
        final lbl = _stanceLabel(pack, k, s.ar);
        final displayLbl = s.ar ? lbl : lbl.toLowerCase();
        quoteParts.add('$displayLbl ${num_(count, s.ar)}');
      }
    }
    final quoteCountLine =
        '${s.ar ? 'وبالاقتباس: ' : 'Per quote: '}${quoteParts.join(' · ')}';
    final total = positions.values.fold<int>(0, (a, b) => a + b);

    final oppositionNote = s.ar
        ? cov.oppositionNoteAr
        : (cov.oppositionNoteEn.isNotEmpty
            ? cov.oppositionNoteEn
            : cov.oppositionNoteAr);
    final assumesNote = s.ar
        ? cov.assumesNoteAr
        : (cov.assumesNoteEn.isNotEmpty ? cov.assumesNoteEn : cov.assumesNoteAr);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Rule(),
        const SizedBox(height: 22),
        SectionLabel(s.checkableQuestion, index: index),
        Text(
          q,
          style: const TextStyle(
            fontSize: 20,
            height: 1.6,
            fontWeight: FontWeight.w600,
            color: kInk,
          ),
        ),
        const SizedBox(height: 22),
        SectionLabel(s.whatSourcesSaid),
        Text(
          s.notOurVerdict,
          style: const TextStyle(fontSize: 13.5, height: 1.75, color: kMuted),
        ),
        const SizedBox(height: 14),
        for (final k in orderedKeys)
          if (positions.containsKey(k) || cov.sourcesReviewed > 0)
            PositionBar(
              label: _stanceLabel(pack, k, s.ar),
              count: positions[k] ?? 0,
              max: maxCount,
              color: k == 'contradicts'
                  ? kConflict
                  : (k == 'supports' ? kCalm : kInk),
              ar: s.ar,
            ),
        const SizedBox(height: 8),
        Text(
          '${s.perSource} · ${num_(total, s.ar)} ${s.sources}',
          style: const TextStyle(
            fontSize: 12.5,
            color: kMuted,
            letterSpacing: 0.3,
          ),
        ),
        if (cov.quotePositions.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            quoteCountLine,
            style: const TextStyle(fontSize: 12, color: kMuted, height: 1.6),
          ),
        ],
        if (sub.gap != null) GapPanel(gap: sub.gap!, strings: s),
        if (oppositionNote.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: const BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(color: kConflict, width: 3),
                top: BorderSide(color: kHair),
                bottom: BorderSide(color: kHair),
              ),
            ),
            child: Text(
              oppositionNote,
              style: const TextStyle(fontSize: 14.5, height: 1.9, color: kInk),
            ),
          ),
        ],
        if (assumesNote.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            assumesNote,
            style: const TextStyle(fontSize: 13.5, height: 1.8, color: kMuted),
          ),
        ],
        const SizedBox(height: 26),
        SectionLabel(s.strongest),
        if (directSources.isNotEmpty) ...[
          BucketLabel(
            s.ar ? 'دليل مباشر' : 'Direct evidence',
            s.ar ? 'بيجاوب على السؤال نفسه' : 'answers this question',
          ),
          ...directSources.map((x) => QuoteCard(item: x, strings: s, pack: pack)),
        ],
        if (relatedSources.isNotEmpty) ...[
          BucketLabel(
            s.ar ? 'دليل قريب' : 'Related evidence',
            s.ar
                ? 'بيتكلم في حاجة قريبة، مش السؤال نفسه'
                : 'nearby, not the same question',
          ),
          ...relatedSources.map((x) => QuoteCard(item: x, strings: s, pack: pack)),
        ],
        SectionLabel(s.institutionalSection),
        if (sub.institutional.isEmpty)
          Text(
            s.noInstitutional,
            style: const TextStyle(fontSize: 14, height: 1.8, color: kMuted),
          )
        else ...[
          for (final it in sub.institutional)
            InstitutionalCard(item: it, strings: s),
          Text(
            s.institutionalRule,
            style: const TextStyle(fontSize: 12.5, height: 1.7, color: kMuted),
          ),
        ],
        const SizedBox(height: 14),
        SectionLabel(s.conflict),
        _ConflictBlock(sub: sub, pack: pack, strings: s),
        const SizedBox(height: 30),
      ],
    );
  }
}

class _ConflictBlock extends StatelessWidget {
  final SubQ sub;
  final Pack pack;
  final Strings strings;
  const _ConflictBlock({
    required this.sub,
    required this.pack,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final resolution = resolveConflict(sub.sources);
    if (!resolution.hasCrossStudyConflict) {
      final same = resolution.samePaperOnly;
      final message = same != null
          ? (s.ar
              ? 'الاقتباسات المتضادة الموجودة على السؤال ده كلها من نفس الورقة الواحدة (${same.title})، مش تعارض بين دراستين مختلفتين.'
              : 'The opposing quotes on this question all come from the same single paper (${same.title}), not a conflict between two independent studies.')
          : (s.ar
              ? 'المصادر المراجَعة على السؤال ده مفيش فيها اقتباسين على طرفين متضادين بشكل صريح، فمفيش تعارض نعرضه. غياب التعارض مش دليل إن الفكرة صح.'
              : 'The reviewed sources on this question contain no two quotes on opposite sides stated explicitly, so there is no conflict to show. The absence of conflict is not proof that the claim is right.');
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(border: Border.all(color: kHair)),
        child: Text(
          message,
          style: const TextStyle(fontSize: 14, height: 1.85, color: kInk),
        ),
      );
    }

    return Column(
      children: [
        _sideQuote(s, resolution.forQuote!, kCalm),
        const SizedBox(height: 10),
        _sideQuote(s, resolution.againstQuote!, kConflict),
      ],
    );
  }

  Widget _sideQuote(Strings s, AttributedQuote aq, Color color) {
    final src = aq.source;
    final q = aq.quote;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: color, width: 3),
          top: const BorderSide(color: kHair),
          bottom: const BorderSide(color: kHair),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            color: color,
            child: Text(
              _stanceLabel(pack, q.label, s.ar),
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  src.title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    height: 1.45,
                    color: kInk,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${src.journal} · ${src.year}${src.doi.isNotEmpty ? ' · ${src.doi}' : ''}',
                  style: const TextStyle(fontSize: 11.5, color: kMuted),
                ),
                const SizedBox(height: 8),
                SelectableText(
                  '"${q.en}"',
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.7,
                    color: kInk,
                  ),
                ),
              ],
            ),
          ),
          if (s.ar && q.ar.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              q.ar,
              style: const TextStyle(
                fontSize: 14,
                height: 1.9,
                color: kMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class RubricSheet extends StatelessWidget {
  final Strings strings;
  const RubricSheet({super.key, required this.strings});

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final rows = s.ar
        ? const [
            ['٦', 'مراجعة منهجية أو تحليل مجمّع أو مراجعة شاملة'],
            ['٥', 'تجربة عشوائية محكّمة'],
            ['٤', 'مراجعة عامة'],
            ['٣', 'دراسة رصدية (أتراب أو حالات وشواهد) أو ورقة بحثية'],
            ['٢', 'دراسة مقطعية أو نمذجة'],
            ['١', 'رأي أو افتتاحية'],
            ['٠', 'مسوّدة بحث مش محكّمة (تتحسب بس، وتتعلّم)'],
          ]
        : const [
            ['6', 'Systematic review, meta-analysis, or umbrella review'],
            ['5', 'Randomised controlled trial'],
            ['4', 'Review (narrative / general)'],
            ['3', 'Observational study (cohort, case-control) or research article'],
            ['2', 'Cross-sectional or modelling'],
            ['1', 'Opinion or editorial'],
            ['0', 'Preprint, not peer reviewed (counted, marked)'],
          ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.howRanked,
              style: TextStyle(
                fontFamily: s.ar ? 'Ruqaa' : null,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: kInk,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              s.ar
                  ? 'الترتيب مش رأينا، دي قواعد منشورة: نوع الدراسة الأول (من ٦ لـ٠)، وبعدها حداثة النشر، وبعدها عدد الاستشهادات. القواعد دي مكتوبة هنا عشان تقدر تعترض عليها.'
                  : 'The order is not our opinion; it is a published rule: study design first (rank 6 down to 0), then recency, then citation count. The rule is written here so you can argue with it.',
              style: const TextStyle(
                fontSize: 14,
                height: 1.85,
                color: kMuted,
              ),
            ),
            const SizedBox(height: 16),
            const Rule(),
            const SizedBox(height: 12),
            for (final r in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 26,
                      child: Text(
                        r[0],
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: kMuted,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        r[1],
                        style: const TextStyle(fontSize: 14.5, height: 1.7),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  final Strings strings;
  const AboutScreen({super.key, required this.strings});

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final refusals = s.ar
        ? const [
            'مش بنقول إن الفكرة صح أو غلط.',
            'لو المصادر أقل من ٣، بننبّه إن التغطية ضعيفة ومبنطلعش خلاصة.',
            'مفيش نص متولّد: كل اقتباس حرفي من مصدره.',
            'مفيش نصايح طبية أو قانونية أو مالية.',
            'مفيش كلام عن أشخاص بأسمائهم.',
            'مفيش ترجمة بدل الأصل: الأصل دايماً ظاهر.',
          ]
        : const [
            'We never say a claim is true or false.',
            'Fewer than 3 verified sources: we flag thin coverage and draw no conclusion.',
            'No generated text: every quote is verbatim from its source.',
            'No medical, legal or financial advice.',
            'Nothing about named individuals.',
            'No translation instead of the original: the original is always shown.',
          ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPaper,
        elevation: 0,
        foregroundColor: kInk,
        title: Text(s.about, style: const TextStyle(fontSize: 16)),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
            children: [
              SectionLabel(s.appTitle),
              Text(
                s.aboutBody,
                style: const TextStyle(fontSize: 15, height: 1.9, color: kInk),
              ),
              const SizedBox(height: 24),
              SectionLabel(s.refusals),
              for (final r in refusals)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '— ',
                        style: TextStyle(fontSize: 15, color: kConflict),
                      ),
                      Expanded(
                        child: Text(
                          r,
                          style: const TextStyle(fontSize: 15, height: 1.8),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 22),
              SectionLabel(s.sourcesLine),
              Text(
                s.sourcesBody,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.9,
                  color: kMuted,
                ),
              ),
              const SizedBox(height: 28),
              const Rule(),
              const SizedBox(height: 12),
              const Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '0.8.0 · build 8',
                  style: TextStyle(
                    fontSize: 12,
                    color: kMuted,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BucketLabel extends StatelessWidget {
  final String title;
  final String subtitle;
  const BucketLabel(this.title, this.subtitle, {super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: kInk,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12.5, color: kMuted),
          ),
        ],
      ),
    );
  }
}

class GapPanel extends StatelessWidget {
  final GapInfo gap;
  final Strings strings;
  const GapPanel({super.key, required this.gap, required this.strings});

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final parts = [
      '${num_(gap.direct, s.ar)} ${s.ar ? 'مصدر مباشر' : 'direct'}',
      '${num_(gap.related, s.ar)} ${s.ar ? 'قريب' : 'related'}',
      '${num_(gap.institutional, s.ar)} ${s.ar ? 'مؤسسي' : 'institutional'}',
    ];
    final counts = parts.join(' · ');
    final statements = s.ar
        ? gap.statements
        : (gap.statementsEn.isNotEmpty ? gap.statementsEn : gap.statements);
    final searchedLine = s.ar
        ? 'بحثنا: ${num_(gap.queries, true)} استعلام على ${gap.databases.join('، ')}${gap.date.isEmpty ? '' : ' بتاريخ ${gap.date}'}.'
        : 'Searched: ${gap.queries} queries across ${gap.databases.join(', ')}${gap.date.isEmpty ? '' : ' on ${gap.date}'}.';
    return Container(
      margin: const EdgeInsets.only(top: 18, bottom: 4),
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
            s.gapTitle,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: kInk,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            counts,
            style: const TextStyle(
              fontSize: 13,
              color: kMuted,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 10),
          for (final st in statements)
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
                      st,
                      style: const TextStyle(fontSize: 14, height: 1.8),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Text(
            searchedLine,
            style: const TextStyle(fontSize: 12, color: kMuted, height: 1.6),
          ),
          const SizedBox(height: 6),
          Text(
            s.absenceLine,
            style: const TextStyle(fontSize: 12.5, color: kMuted, height: 1.7),
          ),
        ],
      ),
    );
  }
}

class InstitutionalCard extends StatelessWidget {
  final InstItem item;
  final Strings strings;
  const InstitutionalCard({
    super.key,
    required this.item,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final note = s.ar
        ? item.noteAr
        : (item.noteEn.isNotEmpty ? item.noteEn : '');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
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
          Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.year.isEmpty
                      ? item.publisher
                      : '${item.publisher} · ${item.year}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: kMuted,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                    color: kInk,
                  ),
                ),
              ],
            ),
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              note,
              style: const TextStyle(fontSize: 13.5, height: 1.8, color: kInk),
            ),
          ],
          const SizedBox(height: 6),
          Directionality(
            textDirection: TextDirection.ltr,
            child: SelectableText(
              item.url,
              style: const TextStyle(fontSize: 11.5, color: kMuted),
            ),
          ),
          if (item.url.isNotEmpty)
            Wrap(
              spacing: 4,
              children: [
                EditorialActionButton(
                  icon: Icons.copy_outlined,
                  label: s.copyUrl,
                  semanticLabel: s.copyUrl,
                  onTap: () => copyToClipboard(
                    context,
                    item.url,
                    ar: s.ar,
                    labelAr: 'اتنسخ الرابط',
                    labelEn: 'Link copied',
                  ),
                ),
                EditorialActionButton(
                  icon: Icons.open_in_new,
                  label: s.openSource,
                  semanticLabel: s.openSource,
                  onTap: () => openSourceUrl(context, item.url, ar: s.ar),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
