import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_config.dart';
import 'package:lexomasticon/core/design/design_config_cubit.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/core/design/design_panel_spec.dart';
import 'package:lexomasticon/core/design/json_readers.dart';
import 'package:lexomasticon/features/corpus/corpus_importer.dart';
import 'package:lexomasticon/features/corpus/domain/corpus_import.dart';
import 'package:lexomasticon/features/entries/entry_counter_cubit.dart';

/// Opens the hidden Design Panel (long-press the title). It covers only the
/// lower part of the screen and dims nothing, so each change can be judged
/// on the canvas as it happens.
Future<void> showDesignPanel(BuildContext context) {
  final double height =
      MediaQuery.sizeOf(context).height * DesignPanelChrome.heightFraction;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    barrierColor: Colors.transparent,
    constraints: BoxConstraints(maxHeight: height),
    builder: (_) => SizedBox(height: height, child: const DesignPanel()),
  );
}

/// Every control listed in `kDesignPanelSections`. Each change goes through
/// [DesignConfigCubit.edit], which applies and saves it.
class DesignPanel extends StatefulWidget {
  const DesignPanel({super.key});

  @override
  State<DesignPanel> createState() => _DesignPanelState();
}

class _DesignPanelState extends State<DesignPanel> {
  // Bumped on reset so text fields re-read their (now default) values.
  int _generation = 0;

  void _reset() {
    context.read<DesignConfigCubit>().resetEdits();
    setState(() => _generation++);
  }

  @override
  Widget build(BuildContext context) {
    final DesignConfig design = context.design;
    final TextTheme text = Theme.of(context).textTheme;
    const double pad = DesignPanelChrome.padding;
    return Column(
      key: UiKeys.designPanel,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(pad, pad, pad, 0),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(DesignPanelChrome.title, style: text.titleLarge),
              ),
              TextButton(
                key: UiKeys.designPanelReset,
                onPressed: _reset,
                child: const Text(DesignPanelChrome.reset),
              ),
              TextButton(
                key: UiKeys.designPanelDone,
                onPressed: () => Navigator.of(context).pop(),
                child: Semantics(
                  label: DesignPanelChrome.done,
                  excludeSemantics: true,
                  child: Icon(
                    context.design.exitIcon,
                    size: context.design.sizes.exitIconSize,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            key: ValueKey<int>(_generation),
            padding: const EdgeInsets.all(pad),
            children: <Widget>[
              Text(DesignPanelChrome.note, style: text.bodySmall),
              for (final PanelSection section in kDesignPanelSections) ...[
                const SizedBox(height: DesignPanelChrome.sectionGap),
                Text(section.title, style: text.titleMedium),
                for (final PanelControl control in section.controls)
                  Padding(
                    padding: const EdgeInsets.only(
                      top: DesignPanelChrome.rowGap,
                    ),
                    child: _ControlRow(control: control, design: design),
                  ),
              ],
              const SizedBox(height: DesignPanelChrome.sectionGap),
              const _LibrarySection(),
            ],
          ),
        ),
      ],
    );
  }
}

/// Adding word files from the iPad, and the See Images key. Not design
/// values, so "Reset all changes" leaves them alone.
class _LibrarySection extends StatefulWidget {
  const _LibrarySection();

  @override
  State<_LibrarySection> createState() => _LibrarySectionState();
}

class _LibrarySectionState extends State<_LibrarySection> {
  bool _busy = false;

  Future<void> _addWords(CorpusImporter importer) async {
    setState(() => _busy = true);
    ImportPlan? plan;
    bool failed = false;
    try {
      plan = await importer.run();
    } catch (_) {
      failed = true; // Logged by the importer.
    }
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
    if (plan != null && plan.writes.isNotEmpty) {
      unawaited(context.read<EntryCounterCubit>().load());
    }
    if (failed || plan != null) {
      await showDialog<void>(
        context: context,
        builder: (_) => _ImportReport(plan: failed ? null : plan),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final CorpusImporter? importer = context.read<CorpusImporter?>();
    if (importer == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(DesignPanelChrome.library, style: text.titleMedium),
        Padding(
          padding: const EdgeInsets.only(top: DesignPanelChrome.rowGap),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton(
              key: UiKeys.addWords,
              onPressed: _busy ? null : () => _addWords(importer),
              child: Text(
                _busy
                    ? DesignPanelChrome.addWordsBusy
                    : DesignPanelChrome.addWords,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// What "Add words" did, one line per word or per file it couldn't use.
class _ImportReport extends StatelessWidget {
  const _ImportReport({required this.plan});

  /// Null when saving failed.
  final ImportPlan? plan;

  static String _line(ImportItem item) {
    final String what = switch (item.outcome) {
      ImportOutcome.added => DesignPanelChrome.outcomeAdded,
      ImportOutcome.updated => DesignPanelChrome.outcomeUpdated,
      ImportOutcome.unchanged => DesignPanelChrome.outcomeUnchanged,
      ImportOutcome.rejected => switch (item.problem) {
        ImportProblem.notMarkdown => DesignPanelChrome.problemNotMarkdown,
        ImportProblem.notAnEntry => DesignPanelChrome.problemNotAnEntry,
        ImportProblem.unreadable || null => DesignPanelChrome.problemUnreadable,
      },
    };
    return DesignPanelChrome.reportLine(item.title ?? item.name, what);
  }

  @override
  Widget build(BuildContext context) {
    final ImportPlan? report = plan;
    return AlertDialog(
      key: UiKeys.importReport,
      title: const Text(DesignPanelChrome.reportTitle),
      content: report == null
          ? const Text(DesignPanelChrome.reportFailed)
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    DesignPanelChrome.reportSummary(
                      report.count(ImportOutcome.added),
                      report.count(ImportOutcome.updated),
                      report.count(ImportOutcome.unchanged),
                      report.count(ImportOutcome.rejected),
                    ),
                  ),
                  const SizedBox(height: DesignPanelChrome.rowGap),
                  for (final ImportItem item in report.items) Text(_line(item)),
                ],
              ),
            ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(DesignPanelChrome.done),
        ),
      ],
    );
  }
}

class _ControlRow extends StatelessWidget {
  const _ControlRow({required this.control, required this.design});

  final PanelControl control;
  final DesignConfig design;

  void _edit(BuildContext context, Object? value) =>
      context.read<DesignConfigCubit>().edit(control.path, value);

  @override
  Widget build(BuildContext context) {
    final Key key = UiKeys.designControl(control.path);
    return switch (control) {
      final PanelSlider slider => Row(
        key: key,
        children: <Widget>[
          Expanded(child: Text(slider.label)),
          SizedBox(
            width: DesignPanelChrome.valueWidth,
            child: Text(
              slider.format(slider.read(design)),
              textAlign: TextAlign.end,
            ),
          ),
          Expanded(
            flex: DesignPanelChrome.sliderFlex,
            child: Slider(
              value: slider.read(design).clamp(slider.min, slider.max),
              min: slider.min,
              max: slider.max,
              divisions: slider.divisions,
              onChanged: (double value) => _edit(context, slider.encode(value)),
            ),
          ),
        ],
      ),
      final PanelSwitch toggle => SwitchListTile(
        key: key,
        contentPadding: EdgeInsets.zero,
        title: Text(toggle.label),
        value: toggle.read(design),
        onChanged: (bool value) => _edit(context, value),
      ),
      final PanelText field => TextFormField(
        key: key,
        initialValue: field.read(design),
        decoration: InputDecoration(labelText: field.label),
        onChanged: (String value) => _edit(
          context,
          field.encode?.call(context.designRead, value) ?? value,
        ),
      ),
      final PanelColor colour => TextFormField(
        key: key,
        initialValue: PanelColor.hex(colour.read(design)),
        decoration: InputDecoration(
          labelText: colour.label,
          hintText: DesignPanelChrome.hexHint,
          suffixIcon: Padding(
            padding: const EdgeInsets.all(DesignPanelChrome.rowGap),
            child: SizedBox.square(
              dimension: DesignPanelChrome.swatchSize,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colour.read(design),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
              ),
            ),
          ),
        ),
        onChanged: (String value) {
          final String hex = value.trim();
          if (colorFromHex(hex) != null) {
            _edit(context, hex);
          }
        },
      ),
      final PanelChoice choice => Row(
        key: key,
        children: <Widget>[
          Expanded(child: Text(choice.label)),
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: <ButtonSegment<String>>[
              for (final String option in choice.options)
                ButtonSegment<String>(value: option, label: Text(option)),
            ],
            selected: <String>{choice.read(design)},
            onSelectionChanged: (Set<String> picked) =>
                _edit(context, picked.single),
          ),
        ],
      ),
    };
  }
}
