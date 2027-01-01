import 'dart:convert';

import 'package:masader/data/asset_loader.dart';
import 'package:masader/data/pack_parser.dart';
import 'package:masader/domain/pack_models.dart';
import 'package:masader/domain/repositories.dart';

/// Loads bundled JSON claim packs via an injectable asset reader.
class AssetPackRepository implements PackRepository {
  final Future<String> Function(String path) reader;
  final List<String> assetPaths;

  const AssetPackRepository({
    this.reader = rootBundleLoader,
    this.assetPaths = defaultPackAssets,
  });

  static const List<String> defaultPackAssets = [
    'assets/packs/evolution.json',
    'assets/packs/coffee.json',
    'assets/packs/vitamind.json',
  ];

  @override
  Future<List<Pack>> loadAll() async {
    final out = <Pack>[];
    for (final path in assetPaths) {
      final raw = await reader(path);
      out.add(parsePack(jsonDecode(raw) as Map<String, dynamic>));
    }
    return out;
  }
}
