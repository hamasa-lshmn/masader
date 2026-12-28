import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masader/application/live_controller.dart';
import 'package:masader/application/providers.dart';
import 'package:masader/domain/live_models.dart';
import 'package:masader/domain/pack_models.dart';
import 'package:masader/domain/repositories.dart';
import 'package:masader/domain/tokenize.dart';
import 'package:masader/domain/wiki_parser.dart';

class _FakeEvidenceSource implements EvidenceSource {
  Future<LiveResult> Function(String query, LiveScope scope, String? englishQuery) handler;
  final List<({String query, LiveScope scope, String? englishQuery})> calls = [];
  _FakeEvidenceSource(this.handler);

  @override
  Future<LiveResult> search(
    String query, {
    LiveScope scope = LiveScope.all,
    String? englishQuery,
  }) {
    calls.add((query: query, scope: scope, englishQuery: englishQuery));
    return handler(query, scope, englishQuery);
  }
}

class _FakeLexiconRepository implements LexiconRepository {
  bool loaded = false;
  Translation Function(String input) translator;
  _FakeLexiconRepository(this.translator);

  @override
  Future<void> ensureLoaded() async {
    loaded = true;
  }

  @override
  Translation translate(String input) => translator(input);
}

class _FakePackRepository implements PackRepository {
  final List<Pack> packs;
  _FakePackRepository(this.packs);

  @override
  Future<List<Pack>> loadAll() async => packs;
}

void main() {
  const sampleResult = LiveResult(
    [
      LiveSource(
        'Coffee consumption and cardiovascular mortality',
        'BMJ',
        '2025',
        '10.1000/coffee',
        'Conclusion: Moderate coffee intake was associated with lower mortality.',
        true,
        false,
        '',
        isSystematicReview: true,
      ),
    ],
    LiveGap(1, 0, 0, 0, 1),
    '2026-12-28',
  );

  group('Arabic multi-domain tokenization & MediaWiki parsing', () {
    test('tokenize normalizes Arabic words and strips stopwords while preserving English terms', () {
      final tokens = tokenize('المتنبي في الأدب العربي و vitamin D');
      expect(tokens, containsAll(['متنبي', 'ادب', 'عربي', 'vitamin', 'd']));
      expect(tokens, isNot(contains('في')));
    });

    test('parseMediaWikiSearch parses Arabic Wikipedia & Wikisource excerpts with canonical URLs', () {
      final payload = {
        'query': {
          'pages': {
            '123': {
              'index': 1,
              'title': 'أبو الطيب المتنبي',
              'extract': 'أبو الطيب المتنبي شاعر عربي من أبرز شعراء العصر العباسي. وُلد في الكوفة سنة 303 هـ.',
              'fullurl': 'https://ar.wikipedia.org/wiki/%D8%A3%D8%A8%D9%88_%D8%A7%D9%84%D8%B7%D9%8A%D8%A8_%D8%A7%D9%84%D9%85%D8%AA%D9%86%D8%A8%D9%8A',
              'revisions': [
                {'timestamp': '2026-11-10T00:00:00Z'}
              ],
            },
          },
        },
      };
      final items = parseMediaWikiSearch(
        payload,
        query: 'المتنبي',
        journal: 'ويكيبيديا العربية',
        sourceKind: 'encyclopedia',
      );
      expect(items, hasLength(1));
      expect(items.first.title, 'أبو الطيب المتنبي');
      expect(items.first.year, '2026');
      expect(items.first.sourceKind, 'encyclopedia');
      expect(items.first.linkUrl, startsWith('https://ar.wikipedia.org/'));
      expect(items.first.quote, contains('المتنبي'));
    });
  });

  group('LiveController (Riverpod application layer)', () {
    test('LiveScope.all searches Arabic directly without blocking on lexicon', () async {
      final source = _FakeEvidenceSource((_, __, ___) async => sampleResult);
      final lexicon = _FakeLexiconRepository(
        (input) => const Translation('', ['المتنبي'], true),
      );
      final container = ProviderContainer(
        overrides: [
          evidenceSourceProvider.overrideWithValue(source),
          lexiconRepositoryProvider.overrideWithValue(lexicon),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(liveControllerProvider.notifier)
          .submitRawQuery('المتنبي');

      final st = container.read(liveControllerProvider);
      expect(st.showEnglishStep, isFalse);
      expect(st.result, isNotNull);
      expect(source.calls.single.query, 'المتنبي');
      expect(source.calls.single.scope, LiveScope.all);
    });

    test('LiveScope.academic opens editable English step for Arabic query', () async {
      final source = _FakeEvidenceSource((_, __, ___) async => sampleResult);
      final lexicon = _FakeLexiconRepository(
        (input) => const Translation('coffee heart disease', ['عشوائي'], true),
      );
      final container = ProviderContainer(
        overrides: [
          evidenceSourceProvider.overrideWithValue(source),
          lexiconRepositoryProvider.overrideWithValue(lexicon),
        ],
      );
      addTearDown(container.dispose);

      final ctrl = container.read(liveControllerProvider.notifier);
      ctrl.setScope(LiveScope.academic);
      await ctrl.submitRawQuery('القهوة والقلب عشوائي');

      final st = container.read(liveControllerProvider);
      expect(lexicon.loaded, isTrue);
      expect(st.showEnglishStep, isTrue);
      expect(st.englishQuery, 'coffee heart disease');
      expect(st.unknownWords, ['عشوائي']);
      expect(source.calls, isEmpty);

      await ctrl.runEnglishQuery('coffee cardiovascular disease');
      final after = container.read(liveControllerProvider);
      expect(after.loading, isFalse);
      expect(after.showEnglishStep, isFalse);
      expect(after.error, LiveErrorKind.none);
      expect(after.result?.sources.length, 1);
      expect(source.calls.single.query, 'coffee cardiovascular disease');
    });

    test('English query skips translation step and executes search directly', () async {
      final source = _FakeEvidenceSource((_, __, ___) async => sampleResult);
      final lexicon = _FakeLexiconRepository(
        (input) => Translation(input, const [], false),
      );
      final container = ProviderContainer(
        overrides: [
          evidenceSourceProvider.overrideWithValue(source),
          lexiconRepositoryProvider.overrideWithValue(lexicon),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(liveControllerProvider.notifier)
          .submitRawQuery('vitamin D fractures');

      final st = container.read(liveControllerProvider);
      expect(st.showEnglishStep, isFalse);
      expect(st.result, isNotNull);
      expect(source.calls.single.query, 'vitamin D fractures');
    });

    test('maps EvidenceOfflineException to LiveErrorKind.offline', () async {
      final source = _FakeEvidenceSource(
        (_, __, ___) async => throw const EvidenceOfflineException(),
      );
      final lexicon = _FakeLexiconRepository(
        (input) => Translation(input, const [], false),
      );
      final container = ProviderContainer(
        overrides: [
          evidenceSourceProvider.overrideWithValue(source),
          lexiconRepositoryProvider.overrideWithValue(lexicon),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(liveControllerProvider.notifier)
          .runEnglishQuery('coffee');

      final st = container.read(liveControllerProvider);
      expect(st.loading, isFalse);
      expect(st.error, LiveErrorKind.offline);
      expect(st.result, isNull);
    });

    test('maps EvidenceFetchException to LiveErrorKind.failed', () async {
      final source = _FakeEvidenceSource(
        (_, __, ___) async => throw const EvidenceFetchException('HTTP 503'),
      );
      final lexicon = _FakeLexiconRepository(
        (input) => Translation(input, const [], false),
      );
      final container = ProviderContainer(
        overrides: [
          evidenceSourceProvider.overrideWithValue(source),
          lexiconRepositoryProvider.overrideWithValue(lexicon),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(liveControllerProvider.notifier)
          .runEnglishQuery('coffee');

      final st = container.read(liveControllerProvider);
      expect(st.loading, isFalse);
      expect(st.error, LiveErrorKind.failed);
    });

    test('dismissEnglishStep cancels stale in-flight request via generation guard', () async {
      final completer = Completer<LiveResult>();
      final source = _FakeEvidenceSource((_, __, ___) => completer.future);
      final lexicon = _FakeLexiconRepository(
        (input) => Translation(input, const [], false),
      );
      final container = ProviderContainer(
        overrides: [
          evidenceSourceProvider.overrideWithValue(source),
          lexiconRepositoryProvider.overrideWithValue(lexicon),
        ],
      );
      addTearDown(container.dispose);

      final ctrl = container.read(liveControllerProvider.notifier);
      final inflight = ctrl.runEnglishQuery('slow query');
      expect(container.read(liveControllerProvider).loading, isTrue);

      ctrl.dismissEnglishStep();
      completer.complete(sampleResult);
      await inflight;

      expect(container.read(liveControllerProvider).result, isNull);
    });
  });

  group('Packs & Locale providers', () {
    test('packsProvider loads via injectable PackRepository', () async {
      const fakePack = Pack(
        'test-pack',
        'ادعاء تجريبي',
        '2026-12-28',
        true,
        {},
        [],
        claimEn: 'Test claim',
      );
      final container = ProviderContainer(
        overrides: [
          packRepositoryProvider.overrideWithValue(_FakePackRepository([fakePack])),
        ],
      );
      addTearDown(container.dispose);

      final loaded = await container.read(packsProvider.future);
      expect(loaded, hasLength(1));
      expect(loaded.first.claimId, 'test-pack');
    });

    test('arabicLocaleProvider toggles cleanly between Arabic and English', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(arabicLocaleProvider), isTrue);
      container.read(arabicLocaleProvider.notifier).toggle();
      expect(container.read(arabicLocaleProvider), isFalse);
      container.read(arabicLocaleProvider.notifier).setArabic(true);
      expect(container.read(arabicLocaleProvider), isTrue);
    });
  });
}
