import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/core/design/design_config.dart';
import 'package:lexomasticon/core/design/design_config_loader.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';

Future<DesignConfig> _load(AssetStringReader reader) =>
    DesignConfigLoader(readAsset: reader).load();

void main() {
  const defaults = kDefaultDesignConfig;

  test('reads the override asset path', () async {
    final requested = <String>[];
    await _load((path) async {
      requested.add(path);
      return '{}';
    });
    expect(requested, <String>[kDesignOverridesAssetPath]);
  });

  test('an empty object gives the defaults', () async {
    final config = await _load((_) async => '{}');
    expect(config.accent, defaults.accent);
    expect(config.typography.titleFontSize, defaults.typography.titleFontSize);
    expect(config.copy.tagline, defaults.copy.tagline);
  });

  test('an override is applied', () async {
    final config = await _load(
      (_) async => '{"accent":"purple","copy":{"homeLabel":"Start"}}',
    );
    expect(config.accent, AccentChoice.purple);
    expect(config.copy.homeLabel, 'Start');
    expect(config.copy.tagline, defaults.copy.tagline);
  });

  test('a throwing reader gives the defaults', () async {
    final config = await _load(
      (_) async => throw const FormatException('asset missing'),
    );
    expect(config, same(defaults));
  });

  test('malformed JSON gives the defaults', () async {
    final config = await _load((_) async => '{"accent": ');
    expect(config, same(defaults));
  });

  test('a non-object root gives the defaults', () async {
    final config = await _load((_) async => '["purple"]');
    expect(config, same(defaults));
  });

  test('out-of-range numbers fall back to the defaults', () async {
    final config = await _load(
      (_) async =>
          '{"layout":{"flavourMaxLines":0,"maxTextScale":0.5,'
          '"searchWidthFraction":1.5,"centerStageBiasPortrait":-2},'
          '"motion":{"noticeFadeMs":-1},'
          '"spacing":{"canopyTop":-8},'
          '"typography":{"titleFontSize":-40}}',
    );
    expect(config.layout.flavourMaxLines, defaults.layout.flavourMaxLines);
    expect(config.layout.maxTextScale, defaults.layout.maxTextScale);
    expect(
      config.layout.searchWidthFraction,
      defaults.layout.searchWidthFraction,
    );
    expect(
      config.layout.centerStageBiasPortrait,
      defaults.layout.centerStageBiasPortrait,
    );
    expect(config.motion.noticeFadeMs, defaults.motion.noticeFadeMs);
    expect(config.spacing.canopyTop, defaults.spacing.canopyTop);
    expect(config.typography.titleFontSize, defaults.typography.titleFontSize);
  });
}
