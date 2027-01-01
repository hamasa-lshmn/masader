import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masader/application/providers.dart';
import 'package:masader/data/live_engine.dart';
import 'package:masader/domain/live_models.dart';
import 'package:masader/domain/repositories.dart';
import 'package:masader/domain/specialized_parsers.dart';
import 'package:masader/domain/wiki_parser.dart';
import 'package:masader/ui/live_result_view.dart';
import 'package:masader/ui/live_screen.dart';
import 'package:masader/ui/live_source_card.dart';

class _StubEvidenceSource implements EvidenceSource {
  final LiveResult result;
  final List<String> queries = [];
  _StubEvidenceSource(this.result);

  @override
  Future<LiveResult> search(
    String query, {
    LiveScope scope = LiveScope.all,
    String? englishQuery,
  }) async {
    queries.add(query);
    return result;
  }
}

class _StubLexicon implements LexiconRepository {
  @override
  Future<void> ensureLoaded() async {}

  @override
  Translation translate(String input) => Translation('', [input], true);
}

void main() {
  group('MediaWiki URL & list=search parser', () {
    test('mediaWikiExtractUrl includes exlimit=max and redirects=1', () {
      final uri = Uri.parse(
        LiveEngine.mediaWikiExtractUrl('ar.wikipedia.org', 'أم كلثوم'),
      );
      expect(uri.queryParameters['exlimit'], 'max');
      expect(uri.queryParameters['redirects'], '1');
      expect(uri.queryParameters['exintro'], '1');
      expect(uri.queryParameters['gsrlimit'], '6');
    });

    test('parseMediaWikiListSearch strips searchmatch HTML and builds curid URL', () {
      final payload = {
        'query': {
          'search': [
            {
              'title': 'صحيح البخاري/كتاب بدء الوحي',
              'pageid': 4201,
              'snippet':
                  '<span class="searchmatch">إنما</span> الأعمال بالنيات وإنما لكل امرئ ما نوى.',
              'timestamp': '2025-04-12T10:00:00Z',
            },
          ],
        },
      };
      final items = parseMediaWikiListSearch(
        payload,
        host: 'ar.wikisource.org',
        journal: 'ويكي مصدر (نص أصلي)',
        sourceKind: 'primary_text',
      );
      expect(items, hasLength(1));
      expect(items.first.title, 'صحيح البخاري/كتاب بدء الوحي');
      expect(items.first.quote, contains('إنما الأعمال بالنيات'));
      expect(items.first.quote, isNot(contains('<span')));
      expect(items.first.linkUrl, 'https://ar.wikisource.org/?curid=4201');
      expect(items.first.year, '2025');
      expect(items.first.sourceKind, 'primary_text');
    });
  });

  group('Intent detection & specialized Arabic/global parsers', () {
    test('detectQueryIntent classifies hadith, language, media/history, and science', () {
      expect(detectQueryIntent('هل حديث إنما الأعمال بالنيات صحيح؟'), QueryIntent.hadith);
      expect(detectQueryIntent('إعراب المفعول لأجله في النحو'), QueryIntent.language);
      expect(detectQueryIntent('أغنية إنت عمري أم كلثوم'), QueryIntent.mediaOrArts);
      expect(detectQueryIntent('حرب أكتوبر 1973'), QueryIntent.mediaOrArts);
      expect(
        detectQueryIntent('فيتامين د', hasTranslatedScience: true),
        QueryIntent.science,
      );
      expect(detectQueryIntent('Quantum mechanics'), QueryIntent.general);
    });

    test('cleanHadithQuery strips prompt words while keeping hadith matn', () {
      expect(
        cleanHadithQuery('هل حديث إنما الأعمال بالنيات صحيح؟'),
        'إنما الأعمال بالنيات',
      );
      expect(cleanHadithQuery('حديث'), 'حديث');
    });

    test('parseHdithSearch parses hdith.com search response', () {
      final payload = {
        'total': 1,
        'data': [
          {
            'id': 1,
            'book': {'id': 1, 'title': 'صحيح البخاري', 'url': 'https://hdith.com/book/1'},
            'number': '1',
            'excerpt': 'سمعت رسول الله صلى الله عليه وسلم يقول: إنما الأعمال بالنيات.',
            'url': 'https://hdith.com/hadith/1',
          },
        ],
      };
      final items = parseHdithSearch(payload);
      expect(items, hasLength(1));
      expect(items.first.title, 'صحيح البخاري — حديث رقم 1');
      expect(items.first.sourceKind, 'hadith');
      expect(items.first.linkUrl, 'https://hdith.com/hadith/1');
      expect(items.first.quote, contains('إنما الأعمال بالنيات'));
    });

    test('parseHdithVerdictCheck preserves scholar verdict and Dorar.net attribution', () {
      final payload = {
        'data': [
          {
            'hadith': 'إنما الأعمال بالنيات وإنما لكل امرئ ما نوى.',
            'grade': 'صحيح',
            'mohdith': 'البخاري',
            'rawi': 'عمر بن الخطاب',
            'source': 'صحيح البخاري',
            'url': 'https://dorar.net/hadith/1',
          },
        ],
      };
      final items = parseHdithVerdictCheck(payload);
      expect(items, hasLength(1));
      expect(items.first.sourceKind, 'hadith');
      expect(items.first.grade, 'صحيح');
      expect(items.first.title, contains('صحيح'));
      expect(items.first.title, contains('البخاري'));
      expect(items.first.journal, contains('الدرر السنية'));
      expect(items.first.journal, contains('عمر بن الخطاب'));
    });

    test('parseWikidataSearch builds crisp structured fact cards', () {
      final payload = {
        'search': [
          {
            'id': 'Q180753',
            'label': 'أم كلثوم',
            'description': 'مغنية وممثلة مصرية (1898–1975)',
            'concepturi': 'http://www.wikidata.org/entity/Q180753',
          },
          {
            'id': 'Q999',
            'label': 'عنصر بلا وصف',
            'description': '',
          },
        ],
      };
      final items = parseWikidataSearch(payload, arabic: true);
      expect(items, hasLength(1));
      expect(items.first.title, 'أم كلثوم');
      expect(items.first.sourceKind, 'fact_card');
      expect(items.first.quote, 'أم كلثوم — مغنية وممثلة مصرية (1898–1975).');
      expect(items.first.journal, contains('Q180753'));
    });

    test('buildExtractiveSummary deduplicates and preserves 1-based source indices & grades', () {
      const sources = [
        LiveSource(
          'حكم المحدّث: صحيح (البخاري)',
          'الدرر السنية (Dorar.net)',
          '',
          '',
          'إنما الأعمال بالنيات وإنما لكل امرئ ما نوى.',
          false,
          false,
          '',
          sourceKind: 'hadith',
          grade: 'صحيح',
        ),
        LiveSource(
          'صحيح البخاري — حديث رقم 1',
          'موسوعة الحديث (hdith.com)',
          '',
          '',
          'إنما الأعمال بالنيات وإنما لكل امرئ ما نوى.',
          false,
          false,
          '',
          sourceKind: 'hadith',
        ),
        LiveSource(
          'المفعول لأجله',
          'ويكاموس العربي',
          '2025',
          '',
          'المفعول لأجله اسم منصوب يُذكر لبيان سبب وقوع الفعل في الجملة الفعلية.',
          false,
          false,
          '',
          sourceKind: 'lexicon',
        ),
      ];

      final summary = buildExtractiveSummary(sources, 'إنما الأعمال بالنيات');
      expect(summary, hasLength(2));
      expect(summary[0].sourceIndex, 1);
      expect(summary[0].grade, 'صحيح');
      expect(summary[1].sourceIndex, 3);
      expect(summary[1].sourceKind, 'lexicon');
    });
  });

  group('Adaptive UI & Summary rendering', () {
    testWidgets('LiveResultView shows grounded summary and non-academic coverage for hadith/general',
        (tester) async {
      const sources = [
        LiveSource(
          'حكم المحدّث: صحيح (البخاري)',
          'الراوي: عمر بن الخطاب · الدرر السنية (Dorar.net)',
          '',
          '',
          'إنما الأعمال بالنيات وإنما لكل امرئ ما نوى.',
          false,
          false,
          '',
          sourceUrl: 'https://dorar.net/hadith/1',
          sourceKind: 'hadith',
          grade: 'صحيح',
        ),
        LiveSource(
          'أم كلثوم',
          'ويكي بيانات (Wikidata · Q180753)',
          '',
          '',
          'أم كلثوم — مغنية وممثلة مصرية.',
          false,
          false,
          '',
          sourceUrl: 'https://www.wikidata.org/wiki/Q180753',
          sourceKind: 'fact_card',
        ),
      ];
      final res = LiveResult(
        sources,
        const LiveGap(2, 0, 0, 0, 0),
        '2026-12-28',
        searchedProviders: const ['الدرر السنية (Dorar)', 'ويكي بيانات'],
        scope: LiveScope.all,
        summary: buildExtractiveSummary(sources, 'إنما الأعمال بالنيات'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: SingleChildScrollView(
                child: LiveResultView(ar: true, result: res),
              ),
            ),
          ),
        ),
      );

      expect(find.text('خلاصة سريعة من المصادر'), findsOneWidget);
      expect(find.text('خريطة المصادر'), findsOneWidget);
      expect(find.text('الحكم: صحيح'), findsOneWidget);
      expect(find.text('نسخ التوثيق'), findsNWidgets(2));
      // Must NOT nag about systematic reviews or scientific gaps on non-academic results!
      expect(find.text('الفجوة في الدليل العلمي'), findsNothing);
      expect(find.textContaining('مراجعة منهجية'), findsNothing);
    });

    testWidgets('LiveResultView keeps academic gap panel for scientific-only results',
        (tester) async {
      const paper = LiveSource(
        'Effect of vitamin D on immunity',
        'Lancet',
        '2025',
        '10.1000/vitd',
        'Vitamin D supplementation showed modest benefit in deficient adults.',
        false,
        false,
        '',
        sourceKind: 'paper',
      );
      const res = LiveResult(
        [paper],
        LiveGap(1, 0, 0, 0, 0),
        '2026-12-28',
        searchedProviders: ['OpenAlex', 'Europe PMC'],
        scope: LiveScope.academic,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: SingleChildScrollView(
                child: LiveResultView(ar: true, result: res),
              ),
            ),
          ),
        ),
      );

      expect(find.text('الفجوة في الدليل العلمي'), findsOneWidget);
      expect(find.textContaining('مراجعة منهجية'), findsOneWidget);
    });

    testWidgets('LiveScreen displays Arabic starter chips and records recent searches',
        (tester) async {
      const stubRes = LiveResult(
        [
          LiveSource(
            'أم كلثوم',
            'ويكيبيديا العربية',
            '2026',
            '',
            'أم كلثوم مطربة مصرية من أبرز رموز الغناء العربي في القرن العشرين.',
            false,
            false,
            '',
            sourceUrl: 'https://ar.wikipedia.org/wiki/أم_كلثوم',
            sourceKind: 'encyclopedia',
          ),
        ],
        LiveGap(1, 0, 0, 0, 0),
        '2026-12-28',
        searchedProviders: ['ويكيبيديا العربية'],
        scope: LiveScope.all,
      );
      final stubSource = _StubEvidenceSource(stubRes);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            evidenceSourceProvider.overrideWithValue(stubSource),
            lexiconRepositoryProvider.overrideWithValue(_StubLexicon()),
          ],
          child: MaterialApp(
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: LiveScreen(arabic: true, onToggleLang: () {}),
              ),
            ),
          ),
        ),
      );

      expect(find.text('إنما الأعمال بالنيات'), findsOneWidget);
      expect(find.text('المفعول لأجله'), findsOneWidget);
      expect(find.text('أم كلثوم'), findsOneWidget);

      await tester.tap(find.text('أم كلثوم'));
      await tester.pumpAndSettle();

      expect(stubSource.queries, ['أم كلثوم']);
      expect(find.byType(LiveSourceCard), findsOneWidget);
    });
  });
}
