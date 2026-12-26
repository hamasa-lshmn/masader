import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart';

import 'live.dart';

// ---------------------------------------------------------------------------
// المصادر — a claim-comparison reader. It never states a verdict. Every
// sentence attributed to a source is a stored verbatim excerpt from that
// source, extracted and checked at pack-build time.
// ---------------------------------------------------------------------------

const Color kPaper = Color(0xFFF6F3EC);
const Color kCard = Color(0xFFEFEADF);
const Color kInk = Color(0xFF17140F);
const Color kMuted = Color(0xFF6B6355);
const Color kHair = Color(0xFFD9D2C2);
const Color kConflict = Color(0xFFA3351F);
const Color kCalm = Color(0xFF3F5B45);

const String kArDigits = '٠١٢٣٤٥٦٧٨٩';

String num_(int n, bool ar) {
  final s = n.toString();
  if (!ar) return s;
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final d = int.tryParse(ch);
    b.write(d == null ? ch : kArDigits[d]);
  }
  return b.toString();
}

class Strings {
  final bool ar;
  const Strings(this.ar);
  String get appTitle => ar ? 'المصادر' : 'Sources';
  String get tagline => ar
      ? 'مش بنقول رأينا. بنوريك المصادر بتقول إيه، وتاريخها، وفين بتختلف.'
      : 'We do not give an opinion. We show what the sources say, when they were published, and where they disagree.';
  String get covered => ar ? 'الأسئلة اللي فيها' : 'Questions in this build';
  String get whatPeopleSay => ar ? 'اللي الناس بتقوله' : 'The claim people argue about';
  String get checkableQuestion => ar ? 'السؤال اللي بنجاوب عليه' : 'The question we check';
  String get whatSourcesSaid => ar ? 'اللي المصادر قالته' : 'What the sources say';
  String get notOurVerdict => ar
      ? 'إحنا مش بنقول مين صح. بنعدّ اللي اتنشر، وبنسمّي قواعد العدّ.'
      : 'We are not saying who is right. We count what was published, and we name the counting rules.';
  String get strongest => ar ? 'الأقوى' : 'Strongest';
  String get conflict => ar ? 'فين بيتعارضوا' : 'Where they disagree';
  String get howRanked => ar ? 'إزاي رتبنا القوة' : 'How we ranked strength';
  String get allSources => ar ? 'المصادر كلها' : 'All sources';
  String get translation => ar ? 'ترجمة' : 'translation';
  String get original => ar ? 'النص الأصلي' : 'original text';
  String get perSource => ar ? 'العدّ لكل مصدر' : 'counted per source';
  String get doi => ar ? 'رقم المصدر (DOI)' : 'DOI';
  String get preprint => ar ? 'مسوّدة بحث مش محكّمة' : 'preprint, not peer reviewed';
  String get sources => ar ? 'مصدر' : 'sources';
  String get reviewedOn => ar ? 'اتقرأ واتراجع' : 'reviewed';
  String get askOther => ar ? 'حاجة تانية في دماغك؟' : 'Something else on your mind?';
  String get noPackTitle => ar ? 'مفيش عندنا حاجة مراجَعة عن الموضوع ده' : 'We hold nothing reviewed on this subject';
  String get noPackBody => ar
      ? 'النسخة دي فيها ٣ أسئلة بس، وكل واحدة اتراجعت مصدر مصدر. مش بنخمّن ومش بنولّد كلام، فالأحسن نقولك مفيش بدل ما نطلّع حاجة شكلها كلام.'
      : 'This build holds three questions only, each reviewed source by source. We do not guess and we do not generate text, so we tell you we have nothing rather than show something that looks like an answer.';
  String get noPackCTA => ar ? 'شوف الأسئلة اللي عندنا' : 'See the questions we do hold';
  String get about => ar ? 'عن التطبيق' : 'About';
  String get aboutBody => ar
      ? 'كل اقتباس في التطبيق اتسحب من ملخص البحث المنشور، واتأكد إنه موجود بالنص. كل مصدر اتشيك إنه مش مسحوب من النشر (Crossref). الاقتباس الإنجليزي هو الأصل، والترجمة تحته ومكتوب عليها ترجمة.'
      : 'Every quote here was pulled from the published abstract and checked to appear verbatim. Every source was checked for retraction in Crossref. The English quote is the original; the translation sits under it and is labelled.';
  String get refusals => ar ? 'التطبيق بيرفض يعمل إيه' : 'What this app refuses to do';
  String get loading => ar ? 'بنقرا المصادر…' : 'Reading the sources…';
  String get emptyPack => ar ? 'الملف موجود، بس مفيش فيه مصادر مراجَعة.' : 'The pack exists but holds no reviewed sources.';
  String get sourcesLine => ar ? 'بيانات المصادر' : 'Where the data comes from';
  String get sourcesBody => ar
      ? 'أبحاث من Europe PMC وOpenAlex، وفحص السحب من Crossref وRetraction Watch. الخط عربي مرخّص بـOFL.'
      : 'Records from Europe PMC and OpenAlex; retraction checks from Crossref and Retraction Watch. Arabic type under the OFL.';
  String get langToggle => ar ? 'EN' : 'ع';
  String get institutionalSection => ar ? 'مصادر مؤسسية' : 'Institutional sources';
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
  Quote(this.en, this.ar, this.label);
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
  final List<Quote> quotes;
  SourceItem({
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
    required this.quotes,
  });
}

class Coverage {
  final int sourcesFound, sourcesReviewed;
  final Map<String, int> positions, quotePositions;
  final String oppositionState, oppositionNoteAr, assumesNoteAr, countingNoteAr;
  Coverage(this.sourcesFound, this.sourcesReviewed, this.positions,
      this.quotePositions, this.oppositionState, this.oppositionNoteAr,
      this.assumesNoteAr, this.countingNoteAr);
}

class InstItem {
  final String title, publisher, url, year, noteAr;
  InstItem(this.title, this.publisher, this.url, this.year, this.noteAr);
}

class GapInfo {
  final List<String> statements;
  final int queries, direct, reviews, opposing, related, institutional;
  final List<String> databases;
  final String date;
  GapInfo(this.statements, this.queries, this.direct, this.reviews,
      this.opposing, this.related, this.institutional, this.databases, this.date);
}

class SubQ {
  final String id, questionAr, questionEn;
  final Coverage coverage;
  final List<SourceItem> sources;
  final List<InstItem> institutional;
  final GapInfo? gap;
  SubQ(this.id, this.questionAr, this.questionEn, this.coverage, this.sources,
      this.institutional, this.gap);
}

class LabelDef {
  final String ar, en, defAr;
  LabelDef(this.ar, this.en, this.defAr);
}

class Pack {
  final String claimId, claimAr, claimNoteAr;
  final bool claimCheckable;
  final Map<String, LabelDef> labels;
  final List<SubQ> subs;
  Pack(this.claimId, this.claimAr, this.claimNoteAr, this.claimCheckable,
      this.labels, this.subs);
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
        );
      }
    });
  }

  final subs = <SubQ>[];
  final rawSubs = j['subquestions'];
  if (rawSubs is Map) {
    rawSubs.forEach((key, value) {
      if (value is Map) {
        subs.add(_parseSub(key.toString(), value));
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
  );
}

SubQ _parseSub(String id, Map value) {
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

  final coverage = Coverage(
    _int(cov['sources_found']),
    reviewed,
    _counts(cov['positions']),
    _counts(cov['quote_positions']),
    _str(cov['opposition_state']),
    _str(cov['opposition_note_ar']),
    _str(cov['assumes_note_ar']),
    _str(cov['counting_note_ar']),
  );

  final institutional = <InstItem>[];
  final rawInst = value['institutional'];
  if (rawInst is List) {
    for (final it in rawInst) {
      if (it is! Map) continue;
      institutional.add(InstItem(_str(it['title']), _str(it['publisher']),
          _str(it['url']), _str(it['year']), _str(it['note_ar'])));
    }
  }

  GapInfo? gap;
  final gapRaw = cov['evidence_gap'];
  if (gapRaw is Map) {
    final st = <String>[];
    final rawSt = gapRaw['statements'];
    if (rawSt is List) {
      for (final x in rawSt) {
        final t = _str(x);
        if (t.isNotEmpty) st.add(t);
      }
    }
    final dbs = <String>[];
    final searchedRaw = gapRaw['searched'];
    if (searchedRaw is Map) {
      final rawDbs = searchedRaw['databases'];
      if (rawDbs is List) {
        for (final d in rawDbs) {
          dbs.add(_str(d));
        }
      }
    }
    final searchedMap = searchedRaw is Map ? searchedRaw : const <String, dynamic>{};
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
    );
  }

  return SubQ(
    id,
    _str(value['question_ar']),
    _str(value['question_en']),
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

  final types = <String>[];
  final rawTypes = x['study_type'];
  if (rawTypes is List) {
    for (final t in rawTypes) {
      types.add(_str(t));
    }
  }

  final quotes = <Quote>[];
  final rawQuotes = x['quotes'];
  if (rawQuotes is List) {
    for (final q in rawQuotes) {
      if (q is! Map) continue;
      final quoteLabel = _str(q['label']);
      String resolved;
      if (quoteLabel.isNotEmpty) {
        resolved = quoteLabel;
      } else if (label.isNotEmpty) {
        resolved = label;
      } else {
        resolved = 'mixed';
      }
      quotes.add(Quote(_str(q['en']), _str(q['ar']), resolved));
    }
  }

  return SourceItem(
    doi: _str(x['doi']),
    title: _str(x['title']),
    journal: _str(x['journal']),
    year: _str(x['year']),
    url: _str(x['url']),
    label: label.isEmpty ? 'mixed' : label,
    bucket: _str(x['bucket']).isEmpty ? 'direct' : _str(x['bucket']),
    studyType: types,
    isPreprint: x['is_preprint'] == true,
    citedBy: _int(x['cited_by']),
    designRank: rub['design_rank'] is int ? rub['design_rank'] as int : 1,
    designLabel: _str(rub['design_label']),
    labelNoteAr: _str(x['label_note_ar']),
    quoteTextNoteAr: _str(x['quote_text_note_ar']),
    quotes: quotes,
  );
}

// ---------------------------------------------------------------------------
// App shell
// ---------------------------------------------------------------------------

void main() => runApp(const MasaderApp());

class MasaderApp extends StatefulWidget {
  const MasaderApp({super.key});
  @override
  State<MasaderApp> createState() => _MasaderAppState();
}

class _MasaderAppState extends State<MasaderApp> {
  bool _arabic = true;
  late Future<List<Pack>> _future;
  @override
  void initState() {
    super.initState();
    _future = _loadPacks();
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
                      child: CircularProgressIndicator(strokeWidth: 1.6, color: kMuted),
                    ),
                    const SizedBox(height: 18),
                    Text(s.loading, style: const TextStyle(color: kMuted, fontSize: 14)),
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
            Text(index!,
                style: const TextStyle(
                    fontSize: 12, color: kMuted, letterSpacing: 1.2)),
            const SizedBox(width: 8),
          ],
          Text(text,
              style: const TextStyle(
                  fontSize: 13.5,
                  color: kInk,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4)),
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
            width: 92,
            child: Text(label,
                style: TextStyle(
                    fontSize: 14.5,
                    color: count == 0 ? kMuted : kInk,
                    fontWeight: count == 0 ? FontWeight.w400 : FontWeight.w600)),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => Stack(
                children: [
                  Container(height: 9, color: kHair.withValues(alpha: 0.55)),
                  Container(
                      height: 9,
                      width: box.maxWidth * frac,
                      color: count == 0 ? kHair : color),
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
                  fontWeight: FontWeight.w600),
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
  const Shell(
      {super.key,
      required this.packs,
      required this.strings,
      required this.arabic,
      required this.onToggleLang});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;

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
          ),
          LiveScreen(
            arabic: widget.arabic,
            onToggleLang: widget.onToggleLang,
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: kPaper,
          border: Border(top: BorderSide(color: kHair)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _index = 0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(s.reviewedTab,
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: _index == 0
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                color: _index == 0 ? kInk : kMuted)),
                        const SizedBox(height: 3),
                        Container(
                          height: 2,
                          width: 26,
                          color: _index == 0 ? kInk : Colors.transparent,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _index = 1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(s.liveTab,
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: _index == 1
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                color: _index == 1 ? kInk : kMuted)),
                        const SizedBox(height: 3),
                        Container(
                          height: 2,
                          width: 26,
                          color: _index == 1 ? kInk : Colors.transparent,
                        ),
                      ],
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

class HomeScreen extends StatelessWidget {
  final List<Pack> packs;
  final Strings strings;
  final VoidCallback onToggleLang;
  const HomeScreen(
      {super.key, required this.packs, required this.strings, required this.onToggleLang});

  @override
  Widget build(BuildContext context) {
    final s = strings;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 40),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(s.appTitle,
                          style: const TextStyle(
                              fontFamily: 'Ruqaa',
                              fontSize: 34,
                              height: 1.25,
                              color: kInk,
                              fontWeight: FontWeight.w700)),
                    ),
                    InkWell(
                      onTap: onToggleLang,
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                        decoration: BoxDecoration(
                            border: Border.all(color: kHair),
                            borderRadius: BorderRadius.circular(2)),
                        child: Text(s.langToggle,
                            style: const TextStyle(fontSize: 13, color: kInk)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(s.tagline,
                    style: const TextStyle(
                        fontSize: 15.5, height: 1.85, color: kMuted)),
                const SizedBox(height: 26),
                const Rule(),
                const SizedBox(height: 22),
                SectionLabel(s.covered),
                ...packs.map((p) => _ClaimCard(pack: p, strings: s)),
                const SizedBox(height: 6),
                InkWell(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => NoPackScreen(strings: s, packs: packs))),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        border: Border.all(color: kHair),
                        borderRadius: BorderRadius.circular(3)),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(s.askOther,
                              style: const TextStyle(
                                  fontSize: 15, color: kInk)),
                        ),
                        const Icon(Icons.arrow_back, size: 16, color: kMuted),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                const Rule(),
                const SizedBox(height: 14),
                InkWell(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => AboutScreen(strings: s))),
                  child: Text(s.about,
                      style: const TextStyle(
                          fontSize: 13.5,
                          color: kMuted,
                          decoration: TextDecoration.underline)),
                ),
              ],
            ),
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
    final reviewed = pack.subs.fold<int>(0, (a, b) => a + b.coverage.sourcesReviewed);
    final years = <int>[];
    for (final sq in pack.subs) {
      for (final x in sq.sources) {
        final y = int.tryParse(x.year);
        if (y != null) years.add(y);
      }
    }
    years.sort();
    final span = years.isEmpty ? '' : '${years.first}–${years.last}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => ClaimScreen(pack: pack, strings: s))),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
          decoration: BoxDecoration(
              color: kCard, borderRadius: BorderRadius.circular(3)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(pack.claimAr,
                  style: const TextStyle(
                      fontSize: 19,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                      color: kInk)),
              const SizedBox(height: 6),
              Text(
                pack.subs.isEmpty ? '' : pack.subs.first.questionAr,
                style: const TextStyle(fontSize: 14, height: 1.7, color: kMuted),
              ),
              const SizedBox(height: 10),
              Text(
                '${num_(reviewed, s.ar)} ${s.sources} · $span',
                style: const TextStyle(
                    fontSize: 12.5, color: kMuted, letterSpacing: 0.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NoPackScreen extends StatelessWidget {
  final Strings strings;
  final List<Pack> packs;
  const NoPackScreen({super.key, required this.strings, required this.packs});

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
                    borderRadius: BorderRadius.circular(3)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.noPackTitle,
                        style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: kConflict,
                            height: 1.5)),
                    const SizedBox(height: 10),
                    Text(s.noPackBody,
                        style: const TextStyle(
                            fontSize: 15, height: 1.9, color: kInk)),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              SectionLabel(s.noPackCTA),
              ...packs.map((p) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text('— ${p.subs.isEmpty ? p.claimAr : p.subs.first.questionAr}',
                        style: const TextStyle(fontSize: 15, height: 1.8, color: kInk)),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class QuoteCard extends StatelessWidget {
  final SourceItem item;
  final Strings strings;
  final Pack pack;
  const QuoteCard(
      {super.key, required this.item, required this.strings, required this.pack});

  Color _labelColor(String key) {
    switch (key) {
      case 'contradicts':
        return kConflict;
      case 'supports':
        return kCalm;
      case 'mixed':
        return const Color(0xFF8A6A2F);
      default:
        return kMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final q = item.quotes.isEmpty ? null : item.quotes.first;
    final def = pack.labels[item.label];
    final citationWord = s.ar ? 'اقتباس' : 'citations';
    final citationTag = num_(item.citedBy, s.ar) + ' ' + citationWord;
    final labelText = def == null ? item.label : (s.ar ? def.ar : def.en);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.45),
          border: Border(
              top: BorderSide(color: kHair),
              bottom: BorderSide(color: kHair),
              right: BorderSide(color: _labelColor(item.label), width: 3))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                color: _labelColor(item.label),
                child: Text(labelText,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${item.journal} · ${item.year}',
                  style: const TextStyle(fontSize: 12.5, color: kMuted),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (q != null) ...[
            SelectableText(
              '"${q.en}"',
              style: const TextStyle(
                  fontSize: 15.5, height: 1.75, color: kInk, letterSpacing: 0.1),
            ),
            if (s.ar && q.ar.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    color: kCard,
                    child: Text(s.translation,
                        style: const TextStyle(fontSize: 11, color: kMuted)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(q.ar,
                        style: const TextStyle(
                            fontSize: 15, height: 1.9, color: kInk)),
                  ),
                ],
              ),
            ],
          ],
          if (item.labelNoteAr.isNotEmpty && s.ar) ...[
            const SizedBox(height: 10),
            Text(item.labelNoteAr,
                style: const TextStyle(fontSize: 13, height: 1.75, color: kMuted)),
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
          if (item.quoteTextNoteAr.isNotEmpty && s.ar) ...[
            const SizedBox(height: 10),
            Text('* ${item.quoteTextNoteAr}',
                style: const TextStyle(fontSize: 12.5, height: 1.7, color: kMuted)),
          ],
          const SizedBox(height: 8),
          SelectableText(item.doi,
              style: const TextStyle(fontSize: 12, color: kMuted, letterSpacing: 0.2)),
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
          border: Border.all(color: warn ? kConflict : kHair)),
      child: Text(text,
          style: TextStyle(fontSize: 11.5, color: warn ? kConflict : kMuted)),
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
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPaper,
        elevation: 0,
        foregroundColor: kInk,
        title: Text(s.appTitle,
            style: const TextStyle(fontFamily: 'Ruqaa', fontSize: 20)),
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
              Text(pack.claimAr,
                  style: const TextStyle(
                      fontFamily: 'Ruqaa',
                      fontSize: 26,
                      height: 1.55,
                      color: kInk,
                      fontWeight: FontWeight.w700)),
              if (pack.claimNoteAr.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(pack.claimNoteAr,
                    style: const TextStyle(fontSize: 14, height: 1.8, color: kMuted)),
              ],
              const SizedBox(height: 22),
              for (var i = 0; i < pack.subs.length; i++)
                _SubQBlock(
                  sub: pack.subs[i],
                  pack: pack,
                  strings: s,
                  index: s.ar ? kArDigits[i + 1] : '0${i + 1}',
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
  const _SubQBlock(
      {required this.sub,
      required this.pack,
      required this.strings,
      required this.index});

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final cov = sub.coverage;
    final q = s.ar ? sub.questionAr : sub.questionEn;
    final positions = cov.positions;
    var maxCount = 1;
    for (final v in positions.values) {
      if (v > maxCount) maxCount = v;
    }
    final orderedKeys = ['supports', 'contradicts', 'mixed', 'no_position', 'assumes'];
    final directSources = sub.sources.where((x) => x.bucket != 'related').toList();
    final relatedSources = sub.sources.where((x) => x.bucket == 'related').toList();
    final qSupports = cov.quotePositions['supports'] ?? 0;
    final qAgainst = cov.quotePositions['contradicts'] ?? 0;
    final qMixed = cov.quotePositions['mixed'] ?? 0;
    final quoteCountLine = s.ar
        ? 'وبالاقتباس: يدعم ' +
            num_(qSupports, true) +
            ' · يعارض ' +
            num_(qAgainst, true) +
            ' · مختلط ' +
            num_(qMixed, true)
        : 'per quote: supports ' +
            qSupports.toString() +
            ' · contradicts ' +
            qAgainst.toString() +
            ' · mixed ' +
            qMixed.toString();
    final total = positions.values.fold<int>(0, (a, b) => a + b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Rule(),
        const SizedBox(height: 22),
        SectionLabel(s.checkableQuestion, index: index),
        Text(q,
            style: const TextStyle(
                fontSize: 20, height: 1.6, fontWeight: FontWeight.w600, color: kInk)),
        const SizedBox(height: 22),
        SectionLabel(s.whatSourcesSaid),
        Text(s.notOurVerdict,
            style: const TextStyle(fontSize: 13.5, height: 1.75, color: kMuted)),
        const SizedBox(height: 14),
        for (final k in orderedKeys)
          if (positions.containsKey(k) || cov.sourcesReviewed > 0)
            PositionBar(
              label: pack.labels[k] == null
                  ? k
                  : (s.ar ? pack.labels[k]!.ar : pack.labels[k]!.en),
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
          style: const TextStyle(fontSize: 12.5, color: kMuted, letterSpacing: 0.3),
        ),
        if (cov.quotePositions.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            quoteCountLine,
            style: const TextStyle(fontSize: 12, color: kMuted, height: 1.6),
          ),
        ],
        if (sub.gap != null) GapPanel(gap: sub.gap!, strings: s),
        if (cov.oppositionNoteAr.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
                border: Border(
                    right: BorderSide(color: kConflict, width: 3),
                    top: BorderSide(color: kHair),
                    bottom: BorderSide(color: kHair))),
            child: Text(cov.oppositionNoteAr,
                style: const TextStyle(fontSize: 14.5, height: 1.9, color: kInk)),
          ),
        ],
        if (cov.assumesNoteAr.isNotEmpty && s.ar) ...[
          const SizedBox(height: 10),
          Text(cov.assumesNoteAr,
              style: const TextStyle(fontSize: 13.5, height: 1.8, color: kMuted)),
        ],
        const SizedBox(height: 26),
        SectionLabel(s.strongest),
        if (directSources.isNotEmpty) ...[
          BucketLabel(s.ar ? 'دليل مباشر' : 'Direct evidence', s.ar ? 'بيجاوب على السؤال نفسه' : 'answers this question'),
          ...directSources.map((x) => QuoteCard(item: x, strings: s, pack: pack)),
        ],
        if (relatedSources.isNotEmpty) ...[
          BucketLabel(s.ar ? 'دليل قريب' : 'Related evidence', s.ar ? 'بيتكلم في حاجة قريبة، مش السؤال نفسه' : 'nearby, not the same question'),
          ...relatedSources.map((x) => QuoteCard(item: x, strings: s, pack: pack)),
        ],
        SectionLabel(s.institutionalSection),
        if (sub.institutional.isEmpty)
          Text(s.noInstitutional, style: const TextStyle(fontSize: 14, height: 1.8, color: kMuted))
        else ...[
          for (final it in sub.institutional) InstitutionalCard(item: it, strings: s),
          Text(s.institutionalRule, style: const TextStyle(fontSize: 12.5, height: 1.7, color: kMuted)),
        ],
        const SizedBox(height: 10),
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
  const _ConflictBlock(
      {required this.sub, required this.pack, required this.strings});

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final forQuotes = <Quote>[];
    final againstQuotes = <Quote>[];
    for (final src in sub.sources) {
      for (final q in src.quotes) {
        if (q.label == 'supports') forQuotes.add(q);
        if (q.label == 'contradicts') againstQuotes.add(q);
      }
    }
    if (forQuotes.isEmpty || againstQuotes.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(border: Border.all(color: kHair)),
        child: Text(
          s.ar
              ? 'المصادر المراجَعة على السؤال ده مفيش فيها اقتباسين على طرفين متضادين بشكل صريح، فمفيش تعارض نعرضه. غياب التعارض مش دليل إن الفكرة صح.'
              : 'The reviewed sources on this question contain no two quotes on opposite sides stated explicitly, so there is no conflict to show. The absence of conflict is not proof that the claim is right.',
          style: const TextStyle(fontSize: 14, height: 1.85, color: kInk),
        ),
      );
    }
    return Column(
      children: [
        _sideQuote(s, forQuotes.first, kCalm),
        const SizedBox(height: 10),
        _sideQuote(s, againstQuotes.first, kConflict),
      ],
    );
  }

  Widget _sideQuote(Strings s, Quote q, Color color) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
          border: Border(right: BorderSide(color: color, width: 3), top: BorderSide(color: kHair), bottom: BorderSide(color: kHair))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('"${q.en}"',
              style: const TextStyle(fontSize: 14.5, height: 1.7, color: kInk)),
          if (s.ar && q.ar.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(q.ar,
                style: const TextStyle(fontSize: 14, height: 1.9, color: kMuted)),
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
            ['١', 'مراجعة منهجية أو تحليل مجمّع لدراسات'],
            ['٢', 'تجربة عشوائية محكّمة'],
            ['٣', 'مراجعة عامة'],
            ['٤', 'دراسة رصدية (أتراب أو حالات وشواهد)'],
            ['٥', 'دراسة مقطعية أو نمذجة'],
            ['٦', 'رأي أو افتتاحية'],
            ['٠', 'مسوّدة بحث مش محكّمة (تتحسب بس، وتتعلّم)'],
          ]
        : const [
            ['1', 'Systematic review or meta-analysis'],
            ['2', 'Randomised controlled trial'],
            ['3', 'Review'],
            ['4', 'Observational study (cohort, case-control)'],
            ['5', 'Cross-sectional or modelling'],
            ['6', 'Opinion or editorial'],
            ['0', 'Preprint, not peer reviewed (counted, marked)'],
          ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.howRanked,
                style: const TextStyle(
                    fontFamily: 'Ruqaa',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: kInk)),
            const SizedBox(height: 12),
            Text(
              s.ar
                  ? 'الترتيب مش رأينا، دي قواعد منشورة: نوع الدراسة الأول، وبعدها حداثة النشر، وبعدها حجم العينة لو مذكور، وبعدها عدد الاقتباسات. القواعد دي مكتوبة هنا عشان تقدر تعترض عليها.'
                  : 'The order is not our opinion; it is a published rule: study design first, then recency, then sample size where stated, then citation count. The rule is written here so you can argue with it.',
              style: const TextStyle(fontSize: 14, height: 1.85, color: kMuted),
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
                        child: Text(r[0],
                            style: const TextStyle(
                                fontSize: 13, color: kMuted))),
                    Expanded(
                        child: Text(r[1],
                            style: const TextStyle(fontSize: 14.5, height: 1.7))),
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
            'لو المصادر أقل من ٣، مفيش إجابة.',
            'مفيش نص متولّد: كل اقتباس حرفي من مصدره.',
            'مفيش نصايح طبية أو قانونية أو مالية.',
            'مفيش كلام عن أشخاص بأسمائهم.',
            'مفيش ترجمة بدل الأصل: الأصل دايماً ظاهر.',
          ]
        : const [
            'We never say a claim is true or false.',
            'Fewer than 3 verified sources: no answer.',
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
              Text(s.aboutBody,
                  style: const TextStyle(fontSize: 15, height: 1.9, color: kInk)),
              const SizedBox(height: 24),
              SectionLabel(s.refusals),
              for (final r in refusals)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('— ',
                          style: TextStyle(fontSize: 15, color: kConflict)),
                      Expanded(
                          child: Text(r,
                              style:
                                  const TextStyle(fontSize: 15, height: 1.8))),
                    ],
                  ),
                ),
              const SizedBox(height: 22),
              SectionLabel(s.sourcesLine),
              Text(s.sourcesBody,
                  style: const TextStyle(fontSize: 14, height: 1.9, color: kMuted)),
              const SizedBox(height: 28),
              const Rule(),
              const SizedBox(height: 12),
              const Text('0.3.0 · build 3',
                  style: TextStyle(fontSize: 12, color: kMuted, letterSpacing: 0.4)),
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
          Text(title,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700, color: kInk)),
          const SizedBox(height: 2),
          Text(subtitle,
              style: const TextStyle(fontSize: 12.5, color: kMuted)),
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
    final parts = <String>[];
    parts.add(num_(gap.direct, s.ar) + ' ' + (s.ar ? 'مصدر مباشر' : 'direct'));
    parts.add(num_(gap.related, s.ar) + ' ' + (s.ar ? 'قريب' : 'related'));
    parts.add(num_(gap.institutional, s.ar) + ' ' + (s.ar ? 'مؤسسي' : 'institutional'));
    final counts = parts.join(' · ');
    final searchedLine = s.ar
        ? 'بحثنا: ' + num_(gap.queries, true) + ' استعلام على ' + gap.databases.join('، ') + (gap.date.isEmpty ? '' : ' بتاريخ ' + gap.date) + '.'
        : 'Searched: ' + gap.queries.toString() + ' queries across ' + gap.databases.join(', ') + (gap.date.isEmpty ? '' : ' on ' + gap.date) + '.';
    return Container(
      margin: const EdgeInsets.only(top: 18, bottom: 4),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      decoration: BoxDecoration(
        color: kCard,
        border: Border(right: BorderSide(color: kInk, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.gapTitle,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700, color: kInk)),
          const SizedBox(height: 8),
          Text(counts,
              style: const TextStyle(fontSize: 13, color: kMuted, letterSpacing: 0.2)),
          const SizedBox(height: 10),
          for (final st in gap.statements)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('— ',
                      style: TextStyle(fontSize: 14, color: kConflict)),
                  Expanded(
                      child: Text(st,
                          style: const TextStyle(fontSize: 14, height: 1.8))),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Text(searchedLine,
              style: const TextStyle(fontSize: 12, color: kMuted, height: 1.6)),
          const SizedBox(height: 6),
          Text(s.absenceLine,
              style: const TextStyle(fontSize: 12.5, color: kMuted, height: 1.7)),
        ],
      ),
    );
  }
}

class InstitutionalCard extends StatelessWidget {
  final InstItem item;
  final Strings strings;
  const InstitutionalCard({super.key, required this.item, required this.strings});

  @override
  Widget build(BuildContext context) {
    final s = strings;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        border: Border(
            top: BorderSide(color: kHair),
            bottom: BorderSide(color: kHair),
            right: BorderSide(color: kMuted, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.publisher,
              style: const TextStyle(fontSize: 12, color: kMuted, letterSpacing: 0.3)),
          const SizedBox(height: 4),
          Text(item.title,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w600, height: 1.5)),
          if (s.ar && item.noteAr.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(item.noteAr,
                style: const TextStyle(fontSize: 13.5, height: 1.8, color: kInk)),
          ],
          const SizedBox(height: 6),
          SelectableText(item.url,
              style: const TextStyle(fontSize: 11.5, color: kMuted)),
        ],
      ),
    );
  }
}
