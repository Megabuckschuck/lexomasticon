import 'dart:ui' show SemanticsFlag;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_config.dart';
import 'package:lexomasticon/core/design/design_config_cubit.dart';
import 'package:lexomasticon/core/design/tokens_copy.dart';
import 'package:lexomasticon/features/canvas/presentation/canopy/canopy_link_row.dart';
import 'package:lexomasticon/features/entries/entry_count_repository.dart';
import 'package:lexomasticon/features/entry/presentation/entry_page.dart';
import 'package:lexomasticon/features/home/presentation/home_page.dart';

import '../../helpers/pump_app.dart';

final DesignConfig _defaults = kCanopyOnConfig;

/// The colour a Text inside [ancestor] is actually rendered with.
Color? _renderedColor(WidgetTester tester, Finder ancestor, String text) {
  final richText = tester.widget<RichText>(
    find.descendant(
      of: find.descendant(of: ancestor, matching: find.text(text)),
      matching: find.byType(RichText),
    ),
  );
  return richText.text.style?.color;
}

TextField _searchField(WidgetTester tester) =>
    tester.widget<TextField>(find.byKey(UiKeys.searchField));

void main() {
  group('config-driven', () {
    testWidgets('custom copy, links and background are what appear', (
      tester,
    ) async {
      final custom = _defaults.copyWith(
        colors: _defaults.colors.copyWith(background: const Color(0xFF102030)),
        copy: _defaults.copy.copyWith(
          title: 'Wordhoard',
          tagline: 'Custom tagline',
          homeLabel: 'Base',
          canopyLinks: const <CanopyLinkSpec>[
            CanopyLinkSpec(id: 'a', label: 'Alpha'),
            CanopyLinkSpec(id: 'b', label: 'Beta'),
          ],
        ),
      );
      await pumpLexomasticon(tester, size: kIpadPortrait, config: custom);

      expect(find.text('WORDHOARD'), findsOneWidget);
      expect(find.text('LEXOMASTICON'), findsNothing);
      expect(find.text('Custom tagline'), findsOneWidget);
      expect(find.text(_defaults.copy.tagline), findsNothing);
      expect(find.text('Base'), findsOneWidget);
      expect(find.text(_defaults.copy.homeLabel), findsNothing);
      expect(find.byKey(UiKeys.canopyLink('a')), findsOneWidget);
      expect(find.byKey(UiKeys.canopyLink('b')), findsOneWidget);
      expect(find.byKey(UiKeys.canopyLink('link1')), findsNothing);
      expect(
        find.descendant(
          of: find.byType(CanopyLinkRow),
          matching: find.byType(TextButton),
        ),
        findsNWidgets(2),
      );
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        const Color(0xFF102030),
      );
    });

    testWidgets('showFlavourText=false removes the flavour text', (
      tester,
    ) async {
      await pumpLexomasticon(
        tester,
        size: kIpadPortrait,
        config: _defaults.copyWith(
          toggles: _defaults.toggles.copyWith(showFlavourText: false),
        ),
      );
      expect(find.byKey(UiKeys.flavourText), findsNothing);
      expect(find.byKey(UiKeys.canopyLink('link1')), findsOneWidget);
    });

    testWidgets('showEntryCounter=false removes the counter', (tester) async {
      await pumpLexomasticon(
        tester,
        size: kIpadPortrait,
        config: _defaults.copyWith(
          toggles: _defaults.toggles.copyWith(showEntryCounter: false),
        ),
      );
      expect(find.byKey(UiKeys.entryCounter), findsNothing);
      expect(find.byKey(UiKeys.homeAnchor), findsOneWidget);
    });
  });

  group('accent', () {
    for (final accent in AccentChoice.values) {
      testWidgets('${accent.name}: only accent consumers change', (
        tester,
      ) async {
        final config = _defaults.copyWith(accent: accent);
        await pumpLexomasticon(tester, size: kIpadPortrait, config: config);
        final colors = config.colors;

        final tagline = tester.widget<Text>(find.byKey(UiKeys.tagline));
        expect(tagline.style?.color, config.accentColor);
        expect(tagline.style?.fontStyle, FontStyle.italic);

        expect(
          _renderedColor(
            tester,
            find.byKey(UiKeys.canopyLink('link1')),
            config.copy.canopyLinks.first.label,
          ),
          colors.textSecondary,
        );
        expect(
          _renderedColor(
            tester,
            find.byKey(UiKeys.homeAnchor),
            config.copy.homeLabel,
          ),
          colors.textSecondary,
        );
      });
    }

    testWidgets('purple turns the tagline purple', (tester) async {
      await pumpLexomasticon(
        tester,
        size: kIpadPortrait,
        config: _defaults.copyWith(accent: AccentChoice.purple),
      );
      final tagline = tester.widget<Text>(find.byKey(UiKeys.tagline));
      expect(tagline.style?.color, _defaults.colors.accentPurple);
    });

    testWidgets('title letter spacing equals titleTrackingPx', (tester) async {
      await pumpLexomasticon(tester, config: _defaults, size: kIpadPortrait);
      final title = tester.widget<Text>(
        find.descendant(
          of: find.byKey(UiKeys.title),
          matching: find.byType(Text),
        ),
      );
      expect(title.data, 'LEXOMASTICON');
      expect(title.style?.letterSpacing, _defaults.titleTrackingPx);
    });
  });

  testWidgets('semantics: title reads as one word, one text field', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpLexomasticon(tester, config: _defaults, size: kIpadPortrait);

    expect(
      find.bySemanticsLabel(_defaults.copy.titleSemanticsLabel),
      findsOneWidget,
    );
    expect(find.semantics.byFlag(SemanticsFlag.isTextField), findsOne);

    handle.dispose();
  });

  testWidgets('semantics: Home is a tappable "Return home" button', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpLexomasticon(tester, config: _defaults, size: kIpadPortrait);

    expect(
      tester.getSemantics(find.byKey(UiKeys.homeAnchor)),
      isSemantics(
        label: _defaults.copy.homeSemanticsLabel,
        isButton: true,
        hasTapAction: true,
      ),
    );

    handle.dispose();
  });

  group('semantics: counter label', () {
    for (final (int? count, String expected) in <(int?, String)>[
      (null, _defaults.copy.entryCounterSemanticsPlaceholder),
      (1, '1 entry in the library'),
      (2, '2 entries in the library'),
    ]) {
      testWidgets('count $count reads "$expected"', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpLexomasticon(
          tester,
          config: _defaults,
          size: kIpadPortrait,
          repo: FixedEntryCountRepository(count),
        );
        expect(find.bySemanticsLabel(expected), findsOneWidget);
        handle.dispose();
      });
    }
  });

  testWidgets('replacing the config updates the canvas live', (tester) async {
    await pumpLexomasticon(tester, config: _defaults, size: kIpadPortrait);
    final context = tester.element(find.byType(HomePage));
    context.read<DesignConfigCubit>().replace(
      _defaults.copyWith(
        accent: AccentChoice.purple,
        copy: _defaults.copy.copyWith(tagline: 'Changed tagline'),
      ),
    );
    await tester.pumpAndSettle();

    final tagline = tester.widget<Text>(find.byKey(UiKeys.tagline));
    expect(tagline.data, 'Changed tagline');
    expect(tagline.style?.color, _defaults.colors.accentPurple);
  });

  group('search', () {
    testWidgets('a missed search shows the notice; Home clears it', (
      tester,
    ) async {
      await pumpLexomasticon(tester, config: _defaults, size: kIpadPortrait);
      final message = _defaults.copy.notFoundLine('xyz');
      expect(find.text(message), findsNothing);

      await tester.enterText(find.byKey(UiKeys.searchField), 'xyz');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      expect(find.byKey(UiKeys.searchNotice), findsOneWidget);

      await tester.tap(find.byKey(UiKeys.homeAnchor));
      await tester.pumpAndSettle();

      final field = _searchField(tester);
      expect(field.controller!.text, isEmpty);
      expect(field.focusNode!.hasFocus, isFalse);
      expect(find.text(message), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a pasted wall of text echoes as one line', (tester) async {
      await pumpLexomasticon(tester, config: _defaults, size: kIpadLandscape);
      await tester.enterText(find.byKey(UiKeys.searchField), 'zq ' * 1000);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      final notice = tester.getRect(find.byKey(UiKeys.searchNotice));
      final style = tester.widget<Text>(find.byKey(UiKeys.searchNotice)).style!;
      expect(notice.height, lessThan(style.fontSize! * 2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a plural or a full stop still opens the word', (tester) async {
      await pumpLexomasticon(tester, config: _defaults, size: kIpadPortrait);
      await tester.enterText(find.byKey(UiKeys.searchField), 'deceptions.');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.byKey(UiKeys.searchNotice), findsNothing);
      expect(find.byType(EntryPage), findsOneWidget);
    });

    testWidgets('Home clears unsubmitted text', (tester) async {
      await pumpLexomasticon(tester, config: _defaults, size: kIpadPortrait);

      await tester.enterText(find.byKey(UiKeys.searchField), 'abc');
      await tester.pumpAndSettle();
      expect(_searchField(tester).controller!.text, 'abc');

      await tester.tap(find.byKey(UiKeys.homeAnchor));
      await tester.pumpAndSettle();

      final field = _searchField(tester);
      expect(field.controller!.text, isEmpty);
      expect(field.focusNode!.hasFocus, isFalse);
    });

    testWidgets('autocorrect and suggestions are off', (tester) async {
      await pumpLexomasticon(tester, config: _defaults, size: kIpadPortrait);
      final field = _searchField(tester);
      expect(field.autocorrect, isFalse);
      expect(field.enableSuggestions, isFalse);
    });
  });

  testWidgets('canopy link is inert: no SnackBar, no route change', (
    tester,
  ) async {
    await pumpLexomasticon(tester, config: _defaults, size: kIpadPortrait);

    await tester.tap(find.byKey(UiKeys.canopyLink('link1')));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byKey(UiKeys.title), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('entry counter', () {
    testWidgets('an unknown count shows the placeholder', (tester) async {
      await pumpLexomasticon(
        tester,
        config: _defaults,
        size: kIpadPortrait,
        repo: const PlaceholderEntryCountRepository(),
      );
      expect(find.text(_defaults.copy.entryCounterPlaceholder), findsOneWidget);
      expect(find.text('— entries'), findsOneWidget);
    });

    testWidgets('a repository returning 42 shows "42 entries"', (tester) async {
      await pumpLexomasticon(
        tester,
        config: _defaults,
        size: kIpadPortrait,
        repo: const FixedEntryCountRepository(42),
      );
      expect(find.text('42 entries'), findsOneWidget);
    });

    testWidgets('shows the real library size once it has loaded', (
      tester,
    ) async {
      await pumpLexomasticon(tester, config: _defaults, size: kIpadPortrait);
      expect(kTestCorpus.entryCount, greaterThan(1));
      expect(find.text('${kTestCorpus.entryCount} entries'), findsOneWidget);
    });
  });
}
