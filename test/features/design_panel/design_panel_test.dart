import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_config.dart';
import 'package:lexomasticon/core/design/design_panel_spec.dart';

import '../../helpers/pump_app.dart';

final DesignConfig _defaults = kCanopyOnConfig;

Future<void> _openPanel(WidgetTester tester) async {
  await tester.longPress(find.byKey(UiKeys.title));
  await tester.pumpAndSettle();
  expect(find.byKey(UiKeys.designPanel), findsOneWidget);
}

Finder _control(List<String> path) =>
    find.byKey(UiKeys.designControl(path), skipOffstage: false);

Future<void> _showControl(WidgetTester tester, List<String> path) async {
  await tester.scrollUntilVisible(
    _control(path),
    200,
    scrollable: find
        .descendant(
          of: find.byKey(UiKeys.designPanel),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

void main() {
  // Every control writes the setting it reads: set a non-default value
  // through the control's path and read it back through its getter.
  group('every panel control round-trips through its path', () {
    for (final PanelSection section in kDesignPanelSections) {
      for (final PanelControl control in section.controls) {
        test('${section.title}: ${control.label}', () {
          final (Object json, Object expected) = switch (control) {
            final PanelSlider s => (s.encode(s.max), s.max),
            final PanelSwitch s => (!s.read(_defaults), !s.read(_defaults)),
            final PanelText t => (
              t.encode?.call(_defaults, 'Changed') ?? 'Changed',
              'Changed',
            ),
            PanelColor() => ('#123456', '#123456'),
            final PanelChoice c => (c.options.last, c.options.last),
          };
          Map<String, Object?> wrap(List<String> path, Object value) =>
              path.length == 1
              ? <String, Object?>{path.single: value}
              : <String, Object?>{path.first: wrap(path.sublist(1), value)};
          final config = DesignConfig.fromJson(
            wrap(control.path, json),
            fallback: _defaults,
          );
          final Object actual = switch (control) {
            final PanelSlider s => s.read(config),
            final PanelSwitch s => s.read(config),
            final PanelText t => t.read(config),
            final PanelColor c => PanelColor.hex(c.read(config)),
            final PanelChoice c => c.read(config),
          };
          expect(actual, expected);
          if (control is PanelSlider) {
            expect(
              control.read(_defaults),
              inInclusiveRange(control.min, control.max),
              reason: 'default must sit inside the slider range',
            );
          }
        });
      }
    }
  });

  testWidgets('long-press on the title opens the panel; Done closes it', (
    tester,
  ) async {
    await pumpLexomasticon(tester, config: _defaults, size: kIpadLandscape);
    await _openPanel(tester);
    await tester.tap(find.byKey(UiKeys.designPanelDone));
    await tester.pumpAndSettle();
    expect(find.byKey(UiKeys.designPanel), findsNothing);
  });

  testWidgets('switching flavour text off hides it and saves the edit', (
    tester,
  ) async {
    final saved = <Map<String, Object?>>[];
    await pumpLexomasticon(
      tester,
      config: _defaults,
      size: kIpadLandscape,
      saveDesignEdits: (edits) async => saved.add(edits),
    );
    expect(find.byKey(UiKeys.flavourText), findsOneWidget);

    await _openPanel(tester);
    const path = <String>['toggles', 'showFlavourText'];
    await _showControl(tester, path);
    await tester.tap(_control(path));
    await tester.pumpAndSettle();

    expect(find.byKey(UiKeys.flavourText), findsNothing);
    expect(saved.last, <String, Object?>{
      'toggles': <String, Object?>{'showFlavourText': false},
    });
  });

  testWidgets('typing a tagline updates the canvas; reset restores it', (
    tester,
  ) async {
    await pumpLexomasticon(tester, config: _defaults, size: kIpadLandscape);
    await _openPanel(tester);

    const path = <String>['copy', 'tagline'];
    await _showControl(tester, path);
    await tester.enterText(_control(path), 'A new tagline');
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(UiKeys.tagline)).data,
      'A new tagline',
    );

    await tester.tap(find.byKey(UiKeys.designPanelReset));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(UiKeys.tagline)).data,
      _defaults.copy.tagline,
    );
  });

  testWidgets('saved edits are applied when the app starts', (tester) async {
    await pumpLexomasticon(
      tester,
      config: _defaults,
      size: kIpadPortrait,
      designEdits: const <String, Object?>{
        'copy': <String, Object?>{'tagline': 'Saved tagline'},
      },
    );
    expect(
      tester.widget<Text>(find.byKey(UiKeys.tagline)).data,
      'Saved tagline',
    );
  });
}
