import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:lexomasticon/core/design/design_config.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';

/// Asset path of the optional JSON override. Ships as `{}`.
const String kDesignOverridesAssetPath = 'assets/config/design_overrides.json';

/// Reads a text asset. Bootstrap passes `rootBundle.loadString`; tests pass
/// a closure.
typedef AssetStringReader = Future<String> Function(String path);

/// Loads the design config: defaults, plus whatever the override asset
/// changes. It never throws: any failure falls back to the defaults.
class DesignConfigLoader {
  const DesignConfigLoader({
    required this.readAsset,
    this.fallback = kDefaultDesignConfig,
  });

  final AssetStringReader readAsset;
  final DesignConfig fallback;

  Future<DesignConfig> load() async {
    try {
      final String raw = await readAsset(kDesignOverridesAssetPath);
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, Object?>) {
        return DesignConfig.fromJson(decoded, fallback: fallback);
      }
      debugPrint(
        'DesignConfigLoader: override root is not a JSON object; '
        'using defaults.',
      );
    } catch (error) {
      debugPrint('DesignConfigLoader: $error; using defaults.');
    }
    return fallback;
  }
}
