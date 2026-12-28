import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:masader/app.dart';
import 'package:masader/data/lexicon.dart';
import 'package:masader/data/live_engine.dart';
import 'package:masader/data/pack_parser.dart';
import 'package:masader/domain/conflict.dart';
import 'package:masader/domain/live_models.dart';
import 'package:masader/domain/pack_models.dart';
import 'package:masader/domain/source_ranking.dart';
import 'package:masader/domain/text_clean.dart';
import 'package:masader/domain/tokenize.dart';
import 'package:masader/l10n/strings.dart';
import 'package:masader/theme.dart';
import 'package:masader/ui/claim_screen.dart';
import 'package:masader/ui/live_screen.dart';
import 'package:masader/main.dart';

Map<String, dynamic> _loadJsonFile(String relativePath) {
  final raw = File(relativePath).readAsStringSync();
  return jsonDecode(raw) as Map<String, dynamic>;
}

List<Pack> _loadAllAssetPacks() {
  return [
    parsePack(_loadJsonFile('assets/packs/evolution.json')),
    parsePack(_loadJsonFile('assets/packs/coffee.json')),
    parsePack(_loadJsonFile('assets/packs/vitamind.json')),
  ];
}

void main() {
  group('Curated packs parsing and data integrity', () {
    const packFiles = [
      'assets/packs/coffee.json',
      'assets/packs/evolution.json',
      'assets/packs/vitamind.json',
    ];

    for (final path in packFiles) {
      test('$path parses cleanly with exact counts and English fields', () {
        final raw = _loadJsonFile(path);
        expect(raw.containsKey('levels'), isFalse,
            reason: 'Dead build-time levels.searches logs should be stripped');

        final pack = parsePack(raw);
        expect(pack.claimAr, isNotEmpty);
        expect(pack.claimEn, isNotEmpty);
        expect(pack.claimNoteAr, isNotEmpty);
        expect(pack.claimNoteEn, isNotEmpty);
        expect(pack.subs, isNotEmpty);

        // Labels have both AR and EN.
        for (final key in [
          'supports',
          'contradicts',
          'mixed',
          'no_position',
          'assumes',
        ]) {
          expect(pack.labels[key]?.ar, isNotEmpty);
          expect(pack.labels[key]?.en, isNotEmpty);
          expect(pack.labels[key]?.en, isNot(key));
        }

        final rawSubs = raw['subquestions'] as Map<String, dynamic>;
        for (final sub in pack.subs) {
          expect(sub.questionAr, isNotEmpty,
              reason: '${sub.id} questionAr must be populated from narrowed_questions');
          expect(sub.questionEn, isNotEmpty,
              reason: '${sub.id} questionEn must be populated from narrowed_questions');

          final rawSub = rawSubs[sub.id] as Map<String, dynamic>;
          final rawSources = rawSub['sources'] as List<dynamic>;
          for (final rs in rawSources) {
            expect((rs as Map)['study_type'], isA<List>(),
                reason: 'study_type must be standardized to List<String>');
          }

          // Recompute exact counts and verify match.
          final expectedPos = {
            'supports': 0,
            'contradicts': 0,
            'mixed': 0,
            'no_position': 0,
            'assumes': 0,
          };
          final expectedQPos = {
            'supports': 0,
            'contradicts': 0,
            'mixed': 0,
            'no_position': 0,
            'assumes': 0,
          };
          var directCount = 0;
          var relatedCount = 0;
          var sysRevCount = 0;
          var opposingCount = 0;

          for (final src in sub.sources) {
            expectedPos[src.label] = (expectedPos[src.label] ?? 0) + 1;
            if (src.bucket == 'related') {
              relatedCount++;
            } else {
              directCount++;
            }
            if (src.designRank == 6) sysRevCount++;
            if (src.label == 'contradicts') opposingCount++;
            expect(src.quotes, isNotEmpty);
            for (final q in src.quotes) {
              expectedQPos[q.label] = (expectedQPos[q.label] ?? 0) + 1;
              expect(q.en, isNot(contains('p Conclusion')));
            }
          }

          expect(sub.coverage.sourcesReviewed, sub.sources.length);
          expect(sub.coverage.positions, expectedPos);
          expect(sub.coverage.quotePositions, expectedQPos);
          expect(sub.coverage.oppositionNoteEn, isNotEmpty);

          final rawCov = rawSub['coverage'] as Map<String, dynamic>;
          final bucketCounts = rawCov['bucket_counts'] as Map<String, dynamic>;
          expect(bucketCounts['direct'], directCount);
          expect(bucketCounts['related'], relatedCount);

          final gap = sub.gap!;
          expect(gap.direct, directCount);
          expect(gap.related, relatedCount);
          expect(gap.reviews, sysRevCount);
          expect(gap.opposing, opposingCount);
          expect(gap.institutional, sub.institutional.length);
          expect(gap.statements, isNotEmpty);
          expect(gap.statementsEn, isNotEmpty);
        }
      });
    }

    test('specific content bug fixes in coffee, vitamind, and evolution packs', () {
      final coffeeRaw = File('assets/packs/coffee.json').readAsStringSync();
      expect(coffeeRaw, isNot(contains('p Conclusion')));
      expect(coffeeRaw, contains('p [...]'));
      expect(coffeeRaw, isNot(contains('بزود')));
      expect(coffeeRaw, contains('بيزود'));

      final vitRaw = File('assets/packs/vitamind.json').readAsStringSync();
      expect(vitRaw, contains('I² = 41.52%'));
      expect(vitRaw, contains('I² = 37.92%'));
      expect(vitRaw, isNot(contains('أقوى نوع دليل في السؤال ده')));

      final evoRaw = File('assets/packs/evolution.json').readAsStringSync();
      expect(evoRaw, isNot(contains('أقدم من النتيجة المجمّعة')));
      expect(evoRaw, isNot(contains('المراجعة اللي فوق')));
      expect(evoRaw, contains('أحدث من النتيجة المجمّعة'));

      final evo = parsePack(jsonDecode(evoRaw) as Map<String, dynamic>);
      expect(evo.uniqueSourceCount, 8);
      final sq1 = evo.subs.firstWhere((s) => s.id == 'sq1-common-ancestor');
      final zenodo = sq1.sources.firstWhere((s) => s.isPreprint);
      expect(zenodo.designRank, 0);

      final sq2 = evo.subs.firstWhere((s) => s.id == 'sq2-divergence-time');
      expect(sq2.sources.first.journal, 'Primates');
      expect(sq2.sources.first.designRank, 6);
    });

    test('parsePack accepts study_type as both String and List', () {
      final pack = parsePack({
        'claim_id': 'test',
        'claim_ar': 'ادعاء',
        'claim_en': 'Claim',
        'claim_checkable': true,
        'narrowed_questions': [
          {'id': 'sq1', 'question_ar': 'سؤال', 'question_en': 'Question'}
        ],
        'labels': {
          'supports': {'ar': 'يدعم', 'en': 'Supports', 'def_ar': ''}
        },
        'subquestions': {
          'sq1': {
            'coverage': {'sources_reviewed': 2},
            'sources': [
              {
                'doi': '10.1000/a',
                'title': 'Paper A',
                'journal': 'J1',
                'year': '2025',
                'study_type': 'review',
                'label': 'supports',
                'rubric': {'design_rank': 4, 'design_label': 'review'},
                'quotes': [
                  {'en': 'Quote A.', 'ar': 'اقتباس أ', 'label': 'supports'}
                ],
              },
              {
                'doi': '10.1000/b',
                'title': 'Paper B',
                'journal': 'J2',
                'year': '2025',
                'study_type': ['randomized controlled trial'],
                'label': 'supports',
                'rubric': {'design_rank': 5, 'design_label': 'rct'},
                'quotes': [
                  {'en': 'Quote B.', 'ar': 'اقتباس ب', 'label': 'supports'}
                ],
              },
            ],
          }
        },
      });
      expect(pack.subs.first.sources[0].studyType, ['randomized controlled trial']);
      expect(pack.subs.first.sources[1].studyType, ['review']);
    });
  });

  group('cleanText and splitSentences', () {
    test('cleanText preserves inequalities while stripping allowlisted tags and decoding entities', () {
      const input =
          '<p>Pooled risk (OR: 1.48; <i>p</i> &lt; 0.05; intake > 3 cups/day; '
          'I<sup>2</sup> = 41.52%; &le; 5 &plusmn; 1 &ge; 2).</p>'
          '<sec><title>Conclusion</title><p>It &quot;works&quot; &apos;fine&apos; '
          '&amp; stays &#39;safe&#39; with CO<sub>2</sub>&nbsp;levels.</p></sec>';
      final cleaned = cleanText(input);
      expect(cleaned, contains('p < 0.05'));
      expect(cleaned, contains('intake > 3 cups/day'));
      expect(cleaned, contains('I² = 41.52%'));
      expect(cleaned, contains('≤ 5 ± 1 ≥ 2'));
      expect(cleaned, contains('Conclusion'));
      expect(cleaned, contains('"works"'));
      expect(cleaned, contains("'fine' & stays 'safe'"));
      expect(cleaned, contains('CO2 levels'));
      expect(cleaned, isNot(contains('<p>')));
      expect(cleaned, isNot(contains('<i>')));
      expect(cleaned, isNot(contains('<sup>')));

      // Raw literal `<` in math expression must not eat following text up to `</p>`.
      const rawInequality =
          '<p>Significant risk (OR: 1.48; p < 0.05).</p><sec><title>Conclusion</title><p>Higher intake.</p></sec>';
      final fixed = cleanText(rawInequality);
      expect(fixed, contains('p < 0.05).'));
      expect(fixed, contains('Conclusion Higher intake.'));
    });

    test('splitSentences respects scientific abbreviations and splits normal sentences', () {
      const text =
          'Smith et al. reported a reduction (e.g. in adults, Fig. 1). '
          'Group A vs. Group B differed in Dr. Lee study (ca. 2020, p. 12). '
          'Adults took vitamin D. No major side effects were seen.';
      final sentences = splitSentences(text);
      expect(sentences.length, 4);
      expect(sentences[0], 'Smith et al. reported a reduction (e.g. in adults, Fig. 1).');
      expect(sentences[1], 'Group A vs. Group B differed in Dr. Lee study (ca. 2020, p. 12).');
      expect(sentences[2], 'Adults took vitamin D.');
      expect(sentences[3], 'No major side effects were seen.');
    });
  });

  group('BM25F ranking and quote selection', () {
    test('tokenize preserves short scientific tokens and drops stopwords', () {
      expect(tokenize('vitamin D and B12 for MI and COVID-19 with omega-3'),
          containsAll(['vitamin', 'd', 'b12', 'mi', 'covid', '19', 'omega', '3']));
      expect(tokenize('the and for with'), isEmpty);
      expect(tokenize('fractures studies'), containsAll(['fracture', 'study']));
    });

    test('bm25Order weights titles higher than abstracts', () {
      const titleMatch = LiveSource(
        'Vitamin D supplementation reduces fractures',
        'J1',
        '2025',
        '10.1/title',
        'A randomized trial among older adults evaluating outcomes.',
        false,
        false,
        '',
        abstractText: 'A randomized trial among older adults evaluating outcomes.',
      );
      const abstractMatch = LiveSource(
        'Nutritional factors in aging adults',
        'J2',
        '2025',
        '10.1/abs',
        'Vitamin D supplementation reduces fractures in older adults.',
        false,
        false,
        '',
        abstractText: 'Vitamin D supplementation reduces fractures in older adults.',
      );
      final ordered = bm25Order(
        [abstractMatch, titleMatch],
        {
          titleMatch.doi: titleMatch.abstractText,
          abstractMatch.doi: abstractMatch.abstractText,
        },
        'vitamin D fractures',
      );
      expect(ordered.first.doi, '10.1/title');
    });

    test('bm25Order review closeness nudge fires within 10% band and not beyond', () {
      const regular = LiveSource(
        'Coffee consumption and cardiovascular disease risk in cohort',
        'J1',
        '2026',
        '10.1/reg',
        'Coffee consumption and cardiovascular disease risk evaluated in adults.',
        false,
        false,
        '',
        abstractText:
            'Coffee consumption and cardiovascular disease risk evaluated in adults.',
      );
      const closeReview = LiveSource(
        'Coffee consumption and cardiovascular disease risk overview',
        'J2',
        '2026',
        '10.1/rev',
        'Coffee consumption and cardiovascular disease evaluated across cohorts.',
        true,
        false,
        '',
        abstractText:
            'Coffee consumption and cardiovascular disease evaluated across cohorts.',
        isSystematicReview: true,
      );
      const farReview = LiveSource(
        'Sleep habits and general health',
        'J3',
        '2026',
        '10.1/far',
        'Coffee mentioned once in background.',
        true,
        false,
        '',
        abstractText: 'Coffee mentioned once in background.',
        isSystematicReview: true,
      );
      final ordered = bm25Order(
        [regular, closeReview, farReview],
        {
          regular.doi: regular.abstractText,
          closeReview.doi: closeReview.abstractText,
          farReview.doi: farReview.abstractText,
        },
        'coffee cardiovascular disease risk',
      );
      expect(ordered.first.doi, '10.1/rev');
      expect(ordered.last.doi, '10.1/far');
    });

    test('bm25Order guards avg == 0 against NaN', () {
      const emptyA = LiveSource('', 'J', '2025', '10.1/a', '', false, false, '');
      const emptyB = LiveSource('', 'J', '2026', '10.1/b', '', true, false, '');
      final ordered = bm25Order([emptyA, emptyB], {}, 'vitamin D');
      expect(ordered.length, 2);
      expect(ordered.first.doi, '10.1/b');
    });

    test('pickQuote prefers Conclusion sentence with query match', () {
      const abs =
          'Background: Vitamin D has been studied extensively over several decades in many populations worldwide. '
          'Methods: We enrolled 2000 adults and tracked dietary intake over five years using questionnaires. '
          'Conclusion: Vitamin D supplementation did not significantly reduce cardiovascular events in healthy adults.';
      final q = LiveEngine.pickQuote(abs, 'vitamin D cardiovascular');
      expect(q, startsWith('Conclusion:'));
      expect(abs.contains(q), isTrue);
    });
  });

  group('Arabic-English Lexicon', () {
    setUpAll(() {
      Lexicon.resetForTest();
      final raw = File('assets/lexicon_ar_en.json').readAsStringSync();
      Lexicon.loadFromJsonString(raw);
    });

    test('translates core Arabic queries accurately without false matches', () {
      final t1 = Lexicon.translate('هل القهوة مضرة للقلب؟');
      expect(t1.english, 'coffee harmful heart');
      expect(t1.unknown, isEmpty);

      final t2 = Lexicon.translate('القهوة وأمراض القلب');
      expect(t2.english, 'coffee cardiovascular disease');
      expect(t2.unknown, isEmpty);

      final t3 = Lexicon.translate('فوايد القهوة');
      expect(t3.english, contains('benefits'));
      expect(t3.english, isNot(contains('interest')));
      expect(t3.unknown, isEmpty);

      final t4 = Lexicon.translate('انفعال');
      expect(t4.english, isNot(contains('effective')));
      expect(t4.unknown, contains('انفعال'));

      final t5 = Lexicon.translate('فيتامين D');
      expect(t5.english, 'vitamin D');
      expect(t5.unknown, isEmpty);

      final t6 = Lexicon.translate('أوميغا ٣');
      expect(t6.english, 'omega-3');
      expect(t6.unknown, isEmpty);

      final t7 = Lexicon.translate('السكتة الدماغية');
      expect(t7.english, 'stroke');
      expect(t7.unknown, isEmpty);

      final t8 = Lexicon.translate('تضخم القلب');
      expect(t8.english, contains('hypertrophy'));
      expect(t8.english, isNot(contains('inflation')));

      // Prefixed stopwords and ماء vs ما distinction.
      final t9 = Lexicon.translate('وفي القهوة ومن القلب');
      expect(t9.english, 'coffee heart');
      expect(t9.unknown, isEmpty);

      final t10 = Lexicon.translate('ما هي فوائد شرب الماء؟');
      expect(t10.english, 'benefits consumption water');
      expect(t10.unknown, isEmpty);
    });
  });

  group('LiveEngine parsing, retraction detection, and pipeline', () {
    test('fromEuropePmc and fromOpenAlex safely handle null', () {
      expect(LiveEngine.fromEuropePmc(null), isEmpty);
      expect(LiveEngine.fromOpenAlex(null), isEmpty);
    });

    test('fromOpenAlex normalizes DOI, cleans title, detects meta-analysis & is_retracted', () {
      final items = LiveEngine.fromOpenAlex({
        'results': [
          {
            'title': '<i>Coffee</i> intake: a systematic review and meta-analysis',
            'doi': 'https://dx.doi.org/10.1000/OA1',
            'publication_year': 2026,
            'type': 'article',
            'is_retracted': true,
            'primary_location': {
              'source': {'display_name': 'Heart Journal'}
            },
            'abstract_inverted_index': {
              'Coffee': [0],
              'intake': [1],
              'was': [2],
              'evaluated.': [3],
            },
          }
        ]
      });
      expect(items.length, 1);
      expect(items.first.title, 'Coffee intake: a systematic review and meta-analysis');
      expect(items.first.doi, '10.1000/oa1');
      expect(items.first.isReview, isTrue);
      expect(items.first.isSystematicReview, isTrue);
      expect(items.first.isRetracted, isTrue);
    });

    test('inspectCrossrefMessage catches updated-by, update-to, relation, title prefixes, and concern', () {
      expect(
        LiveEngine.inspectCrossrefMessage({
          'updated-by': [
            {'type': 'withdrawal'}
          ]
        }),
        'retracted',
      );
      expect(
        LiveEngine.inspectCrossrefMessage({
          'updated-by': [
            {'type': 'expression-of-concern'}
          ]
        }),
        'concern',
      );
      expect(
        LiveEngine.inspectCrossrefMessage({
          'update-to': [
            {'type': 'retraction'}
          ]
        }),
        'retracted',
      );
      expect(
        LiveEngine.inspectCrossrefMessage({
          'relation': {
            'is-retracted-by': [
              {'id': '10.1000/notice'}
            ]
          }
        }),
        'retracted',
      );
      expect(
        LiveEngine.inspectCrossrefMessage({
          'title': ['Retraction: Original study on supplements']
        }),
        'retracted',
      );
      expect(
        LiveEngine.inspectCrossrefMessage({
          'title': ['Normal study title']
        }),
        'clean',
      );
    });

    test('processCandidates ranks before slicing top 12, separates no-doi from retracted, and preserves unverified', () async {
      final lowEpmc = List.generate(
        14,
        (i) => LiveSource(
          'Unrelated botany article $i',
          'Botany J',
          '2025',
          '10.1/epmc$i',
          'General plant biology methods without relevant topic terms.',
          false,
          false,
          '',
          abstractText:
              'General plant biology methods without relevant topic terms.',
        ),
      );
      const topOpenAlex = LiveSource(
        'Vitamin D supplementation and fracture prevention meta-analysis',
        'BMJ',
        '2026',
        '10.1/oa-best',
        'Conclusion: Vitamin D supplementation was evaluated for fracture risk in older adults across randomized trials.',
        true,
        false,
        '',
        abstractText:
            'Conclusion: Vitamin D supplementation was evaluated for fracture risk in older adults across randomized trials.',
        isSystematicReview: true,
      );
      const noDoiPaper = LiveSource(
        'Vitamin D supplementation without DOI',
        'Local J',
        '2026',
        '',
        'Conclusion: Vitamin D supplementation trial in adults evaluating fractures.',
        false,
        false,
        '',
        abstractText:
            'Conclusion: Vitamin D supplementation trial in adults evaluating fractures.',
      );
      const retractedOa = LiveSource(
        'Vitamin D supplementation retracted trial',
        'Bad J',
        '2025',
        '10.1/retracted',
        'Conclusion: Vitamin D supplementation trial that was later retracted.',
        false,
        false,
        '',
        abstractText:
            'Conclusion: Vitamin D supplementation trial that was later retracted.',
        isRetracted: true,
      );
      const rateLimited = LiveSource(
        'Vitamin D supplementation rate-limited verification',
        'Good J',
        '2026',
        '10.1/429',
        'Conclusion: Vitamin D supplementation trial whose Crossref check hit 429.',
        false,
        false,
        '',
        abstractText:
            'Conclusion: Vitamin D supplementation trial whose Crossref check hit 429.',
      );

      final result = await LiveEngine.processCandidates(
        europePmc: [...lowEpmc, noDoiPaper],
        openAlex: [topOpenAlex, retractedOa, rateLimited],
        query: 'vitamin D supplementation fracture',
        verifyDoi: (doi) async {
          if (doi == '10.1/429') return 'unverified';
          return 'clean';
        },
      );

      expect(result.sources.first.doi, '10.1/oa-best');
      expect(result.gap.droppedDoi, 1, reason: 'no doi must count in droppedDoi, not retracted');
      expect(result.gap.droppedRetracted, 1, reason: 'is_retracted must count in droppedRetracted');
      final unv = result.sources.firstWhere((s) => s.doi == '10.1/429');
      expect(unv.retractionNote, 'unverified');
    });
  });

  group('Conflict resolution', () {
    test('coffee and vitamind packs resolve cross-study conflicts from two distinct DOIs', () {
      final coffee = parsePack(_loadJsonFile('assets/packs/coffee.json'));
      final coffeeRes = resolveConflict(coffee.subs.first.sources);
      expect(coffeeRes.hasCrossStudyConflict, isTrue);
      expect(
        coffeeRes.forQuote!.source.doi.toLowerCase(),
        isNot(coffeeRes.againstQuote!.source.doi.toLowerCase()),
      );

      final vitamind = parsePack(_loadJsonFile('assets/packs/vitamind.json'));
      final vitRes = resolveConflict(vitamind.subs.first.sources);
      expect(vitRes.hasCrossStudyConflict, isTrue);
      expect(
        vitRes.forQuote!.source.doi.toLowerCase(),
        isNot(vitRes.againstQuote!.source.doi.toLowerCase()),
      );
    });

    test('never pits a single paper against itself', () {
      const single = SourceItem(
        doi: '10.1000/self',
        title: 'One Paper Both Sides',
        journal: 'J Test',
        year: '2026',
        url: 'https://doi.org/10.1000/self',
        label: 'mixed',
        bucket: 'direct',
        studyType: ['review'],
        isPreprint: false,
        citedBy: 10,
        designRank: 4,
        designLabel: 'review',
        labelNoteAr: '',
        quoteTextNoteAr: '',
        quotes: [
          Quote('Supports side.', 'يدعم', 'supports'),
          Quote('Contradicts side.', 'يعارض', 'contradicts'),
        ],
      );
      final res = resolveConflict([single]);
      expect(res.hasCrossStudyConflict, isFalse);
      expect(res.samePaperOnly?.doi, '10.1000/self');
    });
  });

  group('Widget tests', () {
    testWidgets('HomeScreen shows subquestions, unique counts, English toggle, and NoPackScreen -> Live tab',
        (tester) async {
      final packs = _loadAllAssetPacks();
      await tester.pumpWidget(MasaderApp(packsFuture: Future.value(packs)));
      await tester.pumpAndSettle();

      // Arabic HomeScreen shows claim, narrowed question, and unique count (8 for evolution).
      expect(find.text('المصادر'), findsOneWidget);
      expect(find.text('هل البشر والشمبانزي ليهم سلف مشترك؟'), findsOneWidget);
      expect(find.textContaining('٨ مصدر'), findsOneWidget);

      // Toggle to English.
      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();
      expect(find.text('Sources'), findsOneWidget);
      expect(find.text('Coffee is harmful to the heart'), findsOneWidget);
      expect(
        find.text('Is coffee consumption associated with cardiovascular disease risk?'),
        findsOneWidget,
      );

      // Open NoPackScreen and tap "Try Live Search" CTA -> pops and switches to Live tab.
      await tester.scrollUntilVisible(find.text('Something else on your mind?'), 200);
      await tester.tap(find.text('Something else on your mind?'));
      await tester.pumpAndSettle();
      expect(find.text('Try Live Search'), findsOneWidget);

      await tester.tap(find.text('Try Live Search'));
      await tester.pumpAndSettle();
      expect(find.text('Live search'), findsOneWidget);
    });

    testWidgets('ClaimScreen renders subquestion title, paper title, all quotes, استشهاد, and attributed distinct conflict',
        (tester) async {
      final coffee = parsePack(_loadJsonFile('assets/packs/coffee.json'));
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: ClaimScreen(pack: coffee, strings: const Strings(true)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Subquestion title is visible (not blank).
      expect(
        find.text('هل شرب القهوة بيزود خطر أمراض القلب والأوعية؟'),
        findsOneWidget,
      );

      final listScrollable = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ).first;

      // Scroll to BMC 2026 QuoteCard and verify paper title and BOTH quotes render.
      await tester.scrollUntilVisible(
        find.textContaining('navigating risks and benefits').first,
        300,
        scrollable: listScrollable,
      );
      expect(find.textContaining('navigating risks and benefits'), findsWidgets);
      await tester.scrollUntilVisible(
        find.textContaining('CVD mortality in hypertensive patients').first,
        300,
        scrollable: listScrollable,
      );
      expect(
        find.textContaining('CVD mortality in hypertensive patients'),
        findsOneWidget,
      );

      // Citation label uses استشهاد, not اقتباس.
      expect(find.textContaining('استشهاد'), findsWidgets);
      expect(find.textContaining('٠ اقتباس'), findsNothing);

      // Scroll down to conflict block and check attribution of both distinct DOIs.
      await tester.scrollUntilVisible(
        find.text('فين بيتعارضوا'),
        300,
        scrollable: listScrollable,
      );
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('10.1186/s12872-026-05693-0'),
        findsWidgets,
      );
      expect(
        find.textContaining('10.1161/circulationaha.113.005925'),
        findsWidgets,
      );
    });

    testWidgets('ClaimScreen explains when opposing quotes come from one single paper', (tester) async {
      const single = SourceItem(
        doi: '10.1000/only-one',
        title: 'Single Mixed Paper',
        journal: 'J One',
        year: '2026',
        url: 'https://doi.org/10.1000/only-one',
        label: 'mixed',
        bucket: 'direct',
        studyType: ['review'],
        isPreprint: false,
        citedBy: 5,
        designRank: 4,
        designLabel: 'review',
        labelNoteAr: '',
        quoteTextNoteAr: '',
        quotes: [
          Quote('Supports finding.', 'يدعم', 'supports'),
          Quote('Contradicts finding.', 'يعارض', 'contradicts'),
        ],
      );
      const pack = Pack(
        'single',
        'ادعاء واحد',
        '',
        true,
        {
          'supports': LabelDef('يدعم', 'Supports', ''),
          'contradicts': LabelDef('يعارض', 'Contradicts', ''),
          'mixed': LabelDef('مختلط', 'Mixed', ''),
        },
        [
          SubQ(
            'sq1',
            'سؤال تجريبي',
            'Test question',
            Coverage(1, 1, {'mixed': 1}, {'supports': 1, 'contradicts': 1}, '', '', '', ''),
            [single],
            [],
            null,
          ),
        ],
        claimEn: 'Single claim',
      );
      await tester.pumpWidget(
        const MaterialApp(
          home: ClaimScreen(pack: pack, strings: Strings(false)),
        ),
      );
      await tester.pumpAndSettle();
      final listScrollable = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ).first;
      await tester.scrollUntilVisible(
        find.textContaining('same single paper'),
        300,
        scrollable: listScrollable,
      );
      expect(find.textContaining('Single Mixed Paper'), findsWidgets);
      expect(find.textContaining('same single paper'), findsOneWidget);
    });

    testWidgets('ClaimScreen handles >= 10 subquestions without RangeError', (tester) async {
      final manySubs = List.generate(
        12,
        (i) => SubQ(
          'sq-$i',
          'سؤال رقم ${i + 1}',
          'Question ${i + 1}',
          const Coverage(0, 0, {}, {}, '', '', '', ''),
          const [],
          const [],
          null,
        ),
      );
      final pack = Pack('many', 'ادعاء', '', true, const {}, manySubs, claimEn: 'Claim');
      await tester.pumpWidget(
        MaterialApp(
          home: ClaimScreen(pack: pack, strings: const Strings(true)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('سؤال رقم 1'), findsOneWidget);
    });

    testWidgets('LiveScreen renders in AR & EN and disposes controllers cleanly', (tester) async {
      Lexicon.resetForTest();
      Lexicon.loadFromJsonString(
        File('assets/lexicon_ar_en.json').readAsStringSync(),
      );

      var arabic = true;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: StatefulBuilder(
              builder: (context, setState) => Directionality(
                textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
                child: Scaffold(
                  backgroundColor: kPaper,
                  body: LiveScreen(
                    arabic: arabic,
                    onToggleLang: () => setState(() => arabic = !arabic),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('بحث مباشر'), findsOneWidget);
      await tester.tap(find.text('أبحاث علمية'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'القهوة وأمراض القلب');
      await tester.tap(find.text('دوّر'));
      await tester.pumpAndSettle();

      // Editable English translation step appears with accurate translation.
      expect(find.text('الاستعلام اللي هيتدوّر بيه'), findsOneWidget);
      expect(find.text('coffee cardiovascular disease'), findsOneWidget);

      // Toggle language to English.
      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();
      expect(find.text('Live search'), findsOneWidget);

      // Unmount cleanly to exercise dispose().
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });
  });
}
