import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/corpus/corpus_cubit.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_index.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/poetry/domain/poem_request.dart';
import 'package:lexomasticon/features/poetry/everyday_words.dart';
import 'package:lexomasticon/features/poetry/poetry_cubit.dart';
import 'package:lexomasticon/features/poetry/poetry_labels.dart';

/// The left column: seed, scene, theme, meaning, style, custom style, tones
/// and the Write button (or the "not available" note).
class PoetryForm extends StatelessWidget {
  const PoetryForm({super.key});

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final copy = design.copy.poetry;
    final gap = SizedBox(height: design.spacing.paragraphGap);
    final cubit = context.read<PoetryCubit>();
    final PoemStyle style = context.select(
      (PoetryCubit c) => c.state.request.style,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const _SeedPicker(),
        gap,
        _LimitedField(
          fieldKey: UiKeys.poetrySceneField,
          label: copy.sceneLabel,
          limit: PoemRequest.sceneLimit,
          onChanged: cubit.setScene,
          multiline: true,
        ),
        gap,
        _LimitedField(
          fieldKey: UiKeys.poetryThemeField,
          label: copy.themeLabel,
          limit: PoemRequest.themeLimit,
          onChanged: cubit.setTheme,
        ),
        gap,
        _LimitedField(
          fieldKey: UiKeys.poetryMeaningField,
          label: copy.meaningLabel,
          limit: PoemRequest.meaningLimit,
          onChanged: cubit.setMeaning,
          multiline: true,
        ),
        gap,
        DropdownButtonFormField<PoemStyle>(
          key: UiKeys.poetryStyle,
          initialValue: style,
          decoration: InputDecoration(labelText: copy.styleLabel),
          style: context.styles.entryBody,
          dropdownColor: design.colors.surface,
          items: <DropdownMenuItem<PoemStyle>>[
            for (final PoemStyle s in PoemStyle.values)
              DropdownMenuItem<PoemStyle>(
                key: UiKeys.poetryStyleOption(s.name),
                value: s,
                child: Text(copy.styleName(s)),
              ),
          ],
          onChanged: (PoemStyle? s) => s == null ? null : cubit.setStyle(s),
        ),
        gap,
        TextField(
          key: UiKeys.poetryCustomStyleField,
          // Haiku and Limerick are fixed forms (his §3): greyed out.
          enabled: style.allowsCustomStyle,
          decoration: InputDecoration(labelText: copy.customStyleLabel),
          style: context.styles.entryBody,
          onChanged: cubit.setCustomStyle,
        ),
        gap,
        Text(copy.toneLabel, style: context.styles.entryMeta),
        const _ToneChips(),
        gap,
        const _WriteRow(),
        gap,
        // Their licence asks for this notice wherever the words are used.
        Text(
          copy.wordsCredit,
          key: UiKeys.poetryWordsCredit,
          style: context.styles.entryMeta,
        ),
      ],
    );
  }
}

/// A text field with the muted "[N characters remain]" counter; typing
/// stops at the limit.
class _LimitedField extends StatelessWidget {
  const _LimitedField({
    required this.fieldKey,
    required this.label,
    required this.limit,
    required this.onChanged,
    this.multiline = false,
  });

  final Key fieldKey;
  final String label;
  final int limit;
  final ValueChanged<String> onChanged;
  final bool multiline;

  @override
  Widget build(BuildContext context) {
    final copy = context.design.copy.poetry;
    return TextField(
      key: fieldKey,
      maxLength: limit,
      maxLengthEnforcement: MaxLengthEnforcement.enforced,
      maxLines: multiline ? null : 1,
      keyboardType: multiline ? TextInputType.multiline : TextInputType.text,
      decoration: InputDecoration(labelText: label),
      style: context.styles.entryBody,
      onChanged: onChanged,
      buildCounter:
          (
            BuildContext context, {
            required int currentLength,
            required bool isFocused,
            required int? maxLength,
          }) => Text(
            copy.remaining(limit - currentLength),
            style: context.styles.notice,
          ),
    );
  }
}

/// Any word, with every library word offered as you type. The page can open
/// before the library has loaded, so it follows [CorpusCubit]; a word typed
/// before then stands on its own until it is picked from the list.
class _SeedPicker extends StatefulWidget {
  const _SeedPicker();

  @override
  State<_SeedPicker> createState() => _SeedPickerState();
}

class _SeedPickerState extends State<_SeedPicker> {
  List<String> _everyday = const <String>[];
  bool _loading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loading) {
      return;
    }
    _loading = true;
    // Until the list arrives the drop-down offers library words only.
    loadEverydayWords(DefaultAssetBundle.of(context)).then((
      List<String> words,
    ) {
      if (mounted) {
        setState(() => _everyday = words);
      }
    }, onError: (Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.design.copy.poetry;
    final CorpusState corpus = context.watch<CorpusCubit>().state;
    final CorpusIndex? index = switch (corpus) {
      CorpusReady(:final index) => index,
      _ => null,
    };
    final List<Entry> entries = index?.entries ?? const <Entry>[];
    final cubit = context.read<PoetryCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Autocomplete<String>(
          optionsBuilder: (TextEditingValue value) => seedSuggestions(
            value.text,
            entries.map((Entry e) => e.displayTitle),
            _everyday,
          ),
          onSelected: (String w) => cubit.setSeed(seedFromTyped(w, index)),
          fieldViewBuilder:
              (
                BuildContext context,
                TextEditingController controller,
                FocusNode focusNode,
                VoidCallback onSubmitted,
              ) => TextField(
                key: UiKeys.poetrySeedField,
                controller: controller,
                focusNode: focusNode,
                decoration: InputDecoration(
                  labelText: copy.seedLabel,
                  hintText: copy.seedHint,
                ),
                style: context.styles.entryBody,
                // Any typed word is the seed; choosing from the list sets
                // the library word with its related words.
                onChanged: (String text) =>
                    cubit.setSeed(seedFromTyped(text, index)),
              ),
        ),
        if (corpus is CorpusLoading)
          Text(
            copy.seedLoading,
            key: UiKeys.poetrySeedLoading,
            style: context.styles.notice,
          ),
      ],
    );
  }
}

class _ToneChips extends StatelessWidget {
  const _ToneChips();

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final copy = design.copy.poetry;
    final Set<PoemTone> tones = context.select(
      (PoetryCubit c) => c.state.request.tones,
    );
    return Wrap(
      spacing: design.spacing.chipGap,
      children: <Widget>[
        for (final PoemTone t in PoemTone.values)
          FilterChip(
            key: UiKeys.poetryTone(t.name),
            label: Text(copy.toneName(t)),
            selected: tones.contains(t),
            onSelected: (_) => context.read<PoetryCubit>().toggleTone(t),
          ),
      ],
    );
  }
}

/// Write (enabled when the theme is filled and the model can run), or the
/// "not available" note with Check again.
class _WriteRow extends StatelessWidget {
  const _WriteRow();

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final copy = design.copy.poetry;
    final PoetryState state = context.watch<PoetryCubit>().state;
    final cubit = context.read<PoetryCubit>();
    final String? unavailable = copy.unavailable(state.availability);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FilledButton(
          key: UiKeys.poetryWrite,
          style: FilledButton.styleFrom(
            // Dark text on the brighter crimson reads at 4.5:1 or better.
            backgroundColor: design.colors.entryHeadword,
            foregroundColor: design.colors.background,
          ),
          onPressed: state.canWrite
              ? () {
                  // Close the keyboard so the poem has the screen.
                  FocusManager.instance.primaryFocus?.unfocus();
                  cubit.write();
                }
              : null,
          child: Text(copy.writeButton),
        ),
        if (unavailable != null) ...<Widget>[
          SizedBox(height: design.spacing.paragraphGap),
          Text(
            unavailable,
            key: UiKeys.poetryUnavailable,
            style: context.styles.entryMeta,
          ),
          TextButton(
            key: UiKeys.poetryCheckAgain,
            onPressed: cubit.checkAvailability,
            child: Text(copy.checkAgain, style: context.styles.canopyLink),
          ),
        ],
      ],
    );
  }
}
