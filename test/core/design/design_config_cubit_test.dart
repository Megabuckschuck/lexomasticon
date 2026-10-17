import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/core/design/design_config.dart';
import 'package:lexomasticon/core/design/design_config_cubit.dart';
import 'package:lexomasticon/core/design/design_defaults.dart';

void main() {
  const base = kDefaultDesignConfig;

  test('saved edits are applied at start-up', () {
    final cubit = DesignConfigCubit(
      base,
      edits: const <String, Object?>{'accent': 'purple'},
    );
    expect(cubit.state.accent, AccentChoice.purple);
  });

  test('edit applies, merges nested paths and saves', () async {
    final saved = <Map<String, Object?>>[];
    final cubit = DesignConfigCubit(
      base,
      save: (edits) async => saved.add(edits),
    );

    cubit
      ..edit(<String>['typography', 'titleFontSize'], 60)
      ..edit(<String>['typography', 'taglineItalic'], false);

    expect(cubit.state.typography.titleFontSize, 60);
    expect(cubit.state.typography.taglineItalic, isFalse);
    expect(saved.last, <String, Object?>{
      'typography': <String, Object?>{
        'titleFontSize': 60,
        'taglineItalic': false,
      },
    });
  });

  test('an out-of-range edit keeps the base value', () {
    final cubit = DesignConfigCubit(base)
      ..edit(<String>['layout', 'flavourMaxLines'], 0);
    expect(cubit.state.layout.flavourMaxLines, base.layout.flavourMaxLines);
  });

  test('reset drops every edit and saves the empty set', () async {
    final saved = <Map<String, Object?>>[];
    final cubit = DesignConfigCubit(
      base,
      edits: const <String, Object?>{'accent': 'purple'},
      save: (edits) async => saved.add(edits),
    )..resetEdits();
    expect(cubit.state.accent, base.accent);
    expect(cubit.edits, isEmpty);
    expect(saved.single, isEmpty);
  });
}
