import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:masader/application/live_controller.dart';
import 'package:masader/data/asset_pack_repository.dart';
import 'package:masader/data/lexicon.dart';
import 'package:masader/data/live_engine.dart';
import 'package:masader/domain/pack_models.dart';
import 'package:masader/domain/repositories.dart';

final evidenceSourceProvider = Provider<EvidenceSource>(
  (ref) => const RemoteEvidenceSource(),
);

final packRepositoryProvider = Provider<PackRepository>(
  (ref) => const AssetPackRepository(),
);

final lexiconRepositoryProvider = Provider<LexiconRepository>(
  (ref) => const AssetLexiconRepository(),
);

class ArabicLocaleNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
  void setArabic(bool value) => state = value;
}

final arabicLocaleProvider = NotifierProvider<ArabicLocaleNotifier, bool>(
  ArabicLocaleNotifier.new,
);

final packsProvider = FutureProvider<List<Pack>>((ref) {
  return ref.watch(packRepositoryProvider).loadAll();
});

final liveControllerProvider = NotifierProvider<LiveController, LiveState>(
  LiveController.new,
);
