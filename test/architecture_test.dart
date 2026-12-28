import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masader/application/live_controller.dart';
import 'package:masader/application/providers.dart';
import 'package:masader/domain/live_models.dart';
import 'package:masader/domain/pack_models.dart';
import 'package:masader/domain/repositories.dart';

class _FakeEvidenceSource implements EvidenceSource {
  Future<LiveResult> Function(String query) handler;
  final List<String> calls = [];
  _FakeEvidenceSource(this.handler);

  @override
  Future<LiveResult> search(String query) {
    calls.add(query);
    return handler(query);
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

  group('LiveController (Riverpod application layer)', () {
    test('Arabic query opens editable English step before calling EvidenceSource', () async {
      final source = _FakeEvidenceSource((_) async => sampleResult);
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
      expect(source.calls, ['coffee cardiovascular disease']);
    });

    test('English query skips translation step and executes search directly', () async {
      final source = _FakeEvidenceSource((_) async => sampleResult);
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
      expect(source.calls, ['vitamin D fractures']);
    });

    test('maps EvidenceOfflineException to LiveErrorKind.offline', () async {
      final source = _FakeEvidenceSource(
        (_) async => throw const EvidenceOfflineException(),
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
        (_) async => throw const EvidenceFetchException('HTTP 503'),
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
      final source = _FakeEvidenceSource((_) => completer.future);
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
