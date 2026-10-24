import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/canvas/presentation/master_canvas.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/entry/presentation/works_view.dart';
import 'package:lexomasticon/features/trail/trail_cubit.dart';

/// The entry page: shows the viewing trail's current word. Back, forward,
/// links and Recent History swap the word in place; the Canopy and Ground
/// Layer stay put.
class EntryPage extends StatelessWidget {
  const EntryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MasterCanvas(
      // Home empties the trail while this page is still sliding away, so it
      // keeps showing the last word.
      body: BlocBuilder<TrailCubit, TrailState>(
        buildWhen: (_, next) => next.current != null,
        builder: (context, trail) {
          final entry = trail.current;
          return AnimatedSwitcher(
            duration: context.design.motion.noticeFade,
            // Fill the body and pin to the top, so a short entry still
            // starts at the top of the page (the default centres it).
            layoutBuilder: (current, previous) => Stack(
              fit: StackFit.expand,
              alignment: Alignment.topCenter,
              children: <Widget>[...previous, ?current],
            ),
            child: entry == null
                ? const SizedBox.shrink()
                : _EntryView(key: ValueKey<String>(entry.id), entry: entry),
          );
        },
      ),
    );
  }
}

/// The Standard page (The Surface) for one word: title, part of speech,
/// definition line, Related Entries box and the With The Works button, which
/// opens the whole file below it. The body scrolls, from the top for each
/// new word.
class _EntryView extends StatefulWidget {
  const _EntryView({super.key, required this.entry});

  final Entry entry;

  @override
  State<_EntryView> createState() => _EntryViewState();
}

class _EntryViewState extends State<_EntryView> {
  bool _works = false;

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final design = context.design;
    final styles = context.styles;
    final spacing = design.spacing;
    final copy = design.copy;
    final title = entry.displayTitle;
    final pos = entry.partOfSpeech;
    final definition = entry.definition;
    final blockGap = SizedBox(height: spacing.entryBlockGap);
    return SingleChildScrollView(
      key: UiKeys.entryScroll,
      padding: EdgeInsets.symmetric(vertical: spacing.entryTop),
      child: Center(
        child: SizedBox(
          width: design.stageWidthFor(MediaQuery.sizeOf(context).width),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  title,
                  key: UiKeys.entryTitle,
                  textAlign: TextAlign.center,
                  style: styles.entryTitle,
                ),
              ),
              if (pos != null) ...<Widget>[
                SizedBox(height: spacing.entryTitleGap),
                Text(
                  copy.partOfSpeechLine(title, pos),
                  key: UiKeys.entryPartOfSpeech,
                  textAlign: TextAlign.center,
                  style: styles.entryMeta,
                ),
              ],
              blockGap,
              Text.rich(
                key: UiKeys.entryDefinition,
                TextSpan(
                  children: <InlineSpan>[
                    TextSpan(text: title, style: styles.entryHeadword),
                    TextSpan(
                      text: copy.entryHeadwordSeparator,
                      style: styles.entryBody,
                    ),
                    TextSpan(
                      text: copy.definitionLead,
                      style: styles.entryMeta,
                    ),
                    definition == null
                        ? TextSpan(
                            text: copy.entryDefinitionMissing,
                            style: styles.entryMissing,
                          )
                        : TextSpan(text: definition, style: styles.entryBody),
                  ],
                ),
              ),
              if (entry.related.isNotEmpty) ...<Widget>[
                blockGap,
                _FamilyBox(entry: entry),
              ],
              // Structural Bypass: encyclopedia, adage and phrase entries
              // are Surface-only.
              if (!entry.isSurfaceOnly) ...<Widget>[
                blockGap,
                TextButton(
                  key: UiKeys.worksButton,
                  onPressed: () => setState(() => _works = !_works),
                  child: Text(
                    _works ? copy.entryWorksReturn : copy.entryWorksButton,
                    style: styles.canopyLink,
                  ),
                ),
                AnimatedSize(
                  duration: design.motion.noticeFade,
                  alignment: Alignment.topCenter,
                  child: _works
                      ? Padding(
                          padding: EdgeInsets.only(top: spacing.entryBlockGap),
                          child: WorksView(entry: entry),
                        )
                      : const SizedBox(width: double.infinity),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The Lexical Family box. Links are shown as text; they become tappable in
/// Milestone 3.
class _FamilyBox extends StatelessWidget {
  const _FamilyBox({required this.entry});

  final Entry entry;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final styles = context.styles;
    final copy = design.copy;
    return DecoratedBox(
      key: UiKeys.entryRelated,
      decoration: BoxDecoration(
        border: Border.all(
          color: design.colors.familyBoxBorder,
          width: design.sizes.familyBoxBorderWidth,
        ),
        borderRadius: BorderRadius.circular(design.sizes.familyBoxCornerRadius),
      ),
      child: Padding(
        padding: EdgeInsets.all(design.spacing.familyBoxPadding),
        child: Text.rich(
          TextSpan(
            children: <InlineSpan>[
              TextSpan(text: copy.relatedLead, style: styles.entryMeta),
              TextSpan(
                text: entry.related
                    .map((l) => l.label)
                    .join(copy.entryRelatedSeparator),
                style: styles.entryBody,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
