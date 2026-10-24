import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/canvas/presentation/master_canvas.dart';
import 'package:lexomasticon/features/corpus/domain/blocks.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/entry/presentation/editorial_flag.dart';
import 'package:lexomasticon/features/entry/presentation/markdown_body.dart';
import 'package:lexomasticon/features/entry/presentation/works_view.dart';
import 'package:lexomasticon/features/trail/trail_cubit.dart';

/// The entry page: shows the viewing trail's current stop, on The Surface
/// or in The Works. Back, forward, links and Recent History swap it in
/// place; the Canopy and Ground Layer stay put.
class EntryPage extends StatelessWidget {
  const EntryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // The iOS edge swipe leaves for Home: the trail ends, as with X.
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          context.read<TrailCubit>().clear();
        }
      },
      child: MasterCanvas(
        // Home empties the trail while this page is still sliding away, so
        // it keeps showing the last stop.
        body: BlocBuilder<TrailCubit, TrailState>(
          buildWhen: (_, next) => next.current != null,
          builder: (context, trail) {
            final stop = trail.current;
            return AnimatedSwitcher(
              duration: context.design.motion.pageTransition,
              // Fill the body and pin to the top, so a short entry still
              // starts at the top of the page (the default centres it).
              layoutBuilder: (current, previous) => Stack(
                fit: StackFit.expand,
                alignment: Alignment.topCenter,
                children: <Widget>[...previous, ?current],
              ),
              child: stop == null
                  ? const SizedBox.shrink()
                  // A new key per word and view: each starts at the top.
                  : _EntryView(
                      key: ValueKey<(String, bool)>((
                        stop.entry.id,
                        stop.works,
                      )),
                      entry: stop.entry,
                      works: stop.works && !stop.entry.isSurfaceOnly,
                    ),
            );
          },
        ),
      ),
    );
  }
}

/// One stop: the header (title and part of speech), then either The
/// Surface (definition line, Related Entries, the With The Works button) or
/// The Works (the button, every section, the button again).
class _EntryView extends StatelessWidget {
  const _EntryView({super.key, required this.entry, required this.works});

  final Entry entry;
  final bool works;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final styles = context.styles;
    final spacing = design.spacing;
    final copy = design.copy;
    final title = entry.displayTitle;
    final pos = entry.partOfSpeech;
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
              if (works) ...<Widget>[
                // At the top too, so a long page never needs a scroll back.
                const _WorksButton(
                  works: true,
                  buttonKey: UiKeys.worksButtonTop,
                ),
                blockGap,
                WorksView(entry: entry),
                blockGap,
                const _WorksButton(works: true, buttonKey: UiKeys.worksButton),
              ] else ...<Widget>[
                _DefinitionLine(entry: entry),
                if (entry.related.isNotEmpty) ...<Widget>[
                  blockGap,
                  _FamilyBox(entry: entry),
                ],
                // Structural Bypass: encyclopedia, adage and phrase entries
                // are Surface-only.
                if (!entry.isSurfaceOnly) ...<Widget>[
                  blockGap,
                  const _WorksButton(
                    works: false,
                    buttonKey: UiKeys.worksButton,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The crimson headword run into the definition, or, when the file has no
/// definition, the headword over the Editorial Flag (Drought Flag).
class _DefinitionLine extends StatelessWidget {
  const _DefinitionLine({required this.entry});

  final Entry entry;

  @override
  Widget build(BuildContext context) {
    final styles = context.styles;
    final copy = context.design.copy;
    final definition = entry.definition;
    final runIn = Text.rich(
      key: UiKeys.entryDefinition,
      TextSpan(
        children: <InlineSpan>[
          TextSpan(text: entry.displayTitle, style: styles.entryHeadword),
          if (definition != null) ...<InlineSpan>[
            TextSpan(
              text: copy.entryHeadwordSeparator,
              style: styles.entryBody,
            ),
            TextSpan(text: copy.definitionLead, style: styles.entryMeta),
            TextSpan(text: definition, style: styles.entryBody),
          ],
        ],
      ),
    );
    return SizedBox(
      width: double.infinity,
      child: definition != null
          ? runIn
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                runIn,
                SizedBox(height: context.design.spacing.paragraphGap),
                EditorialFlag(text: copy.entryDefinitionMissing),
              ],
            ),
    );
  }
}

/// The Lexical Family box. Each word opens its entry in The Works; words
/// with no file yet are dimmed.
class _FamilyBox extends StatelessWidget {
  const _FamilyBox({required this.entry});

  final Entry entry;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final copy = design.copy;
    final related = entry.related;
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
        child: LinkedText(
          leading: <InlineSpan>[
            TextSpan(text: copy.relatedLead, style: context.styles.entryMeta),
          ],
          runs: <MdRun>[
            for (var i = 0; i < related.length; i++) ...<MdRun>[
              if (i > 0) MdRun(copy.entryRelatedSeparator),
              MdRun(related[i].label, link: related[i]),
            ],
          ],
        ),
      ),
    );
  }
}

/// "View With The Works" ⇄ "Return to The Surface": flips the current stop.
class _WorksButton extends StatelessWidget {
  const _WorksButton({required this.works, required this.buttonKey});

  final bool works;
  final Key buttonKey;

  @override
  Widget build(BuildContext context) {
    final copy = context.design.copy;
    return TextButton(
      key: buttonKey,
      onPressed: () => context.read<TrailCubit>().toggleWorks(),
      child: Text(
        works ? copy.entryWorksReturn : copy.entryWorksButton,
        style: context.styles.canopyLink,
      ),
    );
  }
}
