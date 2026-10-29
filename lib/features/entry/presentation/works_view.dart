import 'package:flutter/material.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/core/markdown/section_reading.dart';
import 'package:lexomasticon/features/corpus/domain/blocks.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/entry/presentation/editorial_flag.dart';
import 'package:lexomasticon/features/entry/presentation/markdown_body.dart';

/// With The Works: every section of the entry's file in file order, as
/// clean text with live links. Definitions and Usage read as labelled
/// rows, separate level sections as one Definitions Matrix, Morse code and
/// translations as folded accordions, the Continuum Trail as a row of
/// words. An empty section shows the Editorial Flag.
class WorksView extends StatelessWidget {
  const WorksView({super.key, required this.entry});

  final Entry entry;

  @override
  Widget build(BuildContext context) {
    final spacing = context.design.spacing;
    final items = _group(entry.sections);
    final lead = items.indexWhere(
      (i) => i.levels != null || roleOf(i.section!) == SectionRole.definitions,
    );
    return Column(
      key: UiKeys.worksView,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var i = 0; i < items.length; i++)
          Padding(
            key: UiKeys.worksSection(i),
            padding: EdgeInsets.only(top: i == 0 ? 0 : spacing.entryBlockGap),
            child: items[i].levels != null
                ? _LevelMatrix(items[i].levels!, entry: entry, lead: i == lead)
                : _SectionView(
                    items[i].section!,
                    index: i,
                    entry: entry,
                    lead: i == lead,
                  ),
          ),
      ],
    );
  }
}

/// A section, or a run of level sections shown as one matrix.
typedef _Item = ({Section? section, List<(DefinitionLevel, Section)>? levels});

List<_Item> _group(List<Section> sections) {
  final items = <_Item>[];
  var i = 0;
  while (i < sections.length) {
    final run = <(DefinitionLevel, Section)>[];
    for (var j = i; j < sections.length; j++) {
      final level = levelOf(sections[j]);
      if (level == null) {
        break;
      }
      run.add((level, sections[j]));
    }
    if (run.length > 1) {
      items.add((section: null, levels: run));
      i += run.length;
    } else {
      items.add((section: sections[i], levels: null));
      i++;
    }
  }
  return items;
}

/// The crimson headword and its separator, put before the lead definition.
List<InlineSpan> _runIn(BuildContext context, Entry entry) => <InlineSpan>[
  TextSpan(text: entry.displayTitle, style: context.styles.entryHeadword),
  TextSpan(
    text: context.design.copy.entryHeadwordSeparator,
    style: context.styles.entryBody,
  ),
];

bool _isEmpty(Section s) => s.blocks.isEmpty && s.subsections.isEmpty;

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(text, style: context.styles.sectionHeading),
    );
  }
}

class _SectionView extends StatelessWidget {
  const _SectionView(
    this.section, {
    required this.index,
    required this.entry,
    required this.lead,
  });

  final Section section;
  final int index;
  final Entry entry;

  /// The file's first definitions section: it opens with the headword.
  final bool lead;

  @override
  Widget build(BuildContext context) {
    final spacing = context.design.spacing;
    final heading = displayHeading(section.heading);
    final role = roleOf(section);
    final body = _isEmpty(section)
        ? EditorialFlag(text: context.design.copy.sectionAwaitingEditorial)
        : _body(context, role);
    if (role == SectionRole.morse || role == SectionRole.translations) {
      return _Accordion(
        key: UiKeys.worksAccordion(index),
        title: heading,
        child: body,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (heading.isNotEmpty) ...<Widget>[
          _Heading(heading),
          SizedBox(height: spacing.sectionHeadingGap),
        ],
        body,
      ],
    );
  }

  Widget _body(BuildContext context, SectionRole role) {
    final spacing = context.design.spacing;
    final blocks = section.blocks;
    final leading = lead ? _runIn(context, entry) : null;
    final Widget main = switch (role) {
      SectionRole.continuumTrail => _TrailRow(continuumTokens(section, entry)),
      SectionRole.morse => switch (morsePairs(section)) {
        final List<(String, String)> pairs => _MorseGrid(pairs),
        null => _blocks(blocks),
      },
      SectionRole.seedContinuum => switch (continuumSteps(section, entry)) {
        final List<ContinuumStep> steps => _SeedLadder(steps),
        null => _blocks(blocks),
      },
      SectionRole.wordList => switch (wordLinks(blocks)) {
        final List<LinkRef> links => _LinkWrap(<Widget>[
          for (final l in links) LinkWord(label: l.label, link: l),
        ]),
        null => _blocks(blocks),
      },
      SectionRole.translations => switch (labelledRows(blocks) ??
          dotRows(section)) {
        final List<LabelledRow> rows => _InlineRows(rows),
        null => MarkdownBody(blocks, leading: leading),
      },
      SectionRole.definitions || SectionRole.usage => switch (labelledRows(
        blocks,
      )) {
        final List<LabelledRow> rows => _LabelledRows(
          rows,
          key: role == SectionRole.definitions
              ? UiKeys.definitionsMatrix
              : null,
          leading: leading,
        ),
        null => MarkdownBody(blocks, leading: leading),
      },
      _ => _blocks(blocks),
    };
    // A ladder already holds its tier subsections.
    if (section.subsections.isEmpty || main is _SeedLadder) {
      return main;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (blocks.isNotEmpty)
          main
        else if (leading != null)
          Text.rich(TextSpan(children: leading)),
        for (final sub in section.subsections) ...<Widget>[
          SizedBox(height: spacing.paragraphGap),
          Semantics(
            header: true,
            child: Text(
              displayHeading(sub.heading),
              style: context.styles.rowLabel,
            ),
          ),
          SizedBox(height: spacing.entryTitleGap),
          _isEmpty(sub)
              ? EditorialFlag(
                  text: context.design.copy.sectionAwaitingEditorial,
                )
              : _blocks(sub.blocks),
        ],
      ],
    );
  }
}

/// Link-only lists become a wrapped row of words; anything else is text.
Widget _blocks(List<MdBlock> blocks) => switch (linkRow(blocks)) {
  final List<LinkRef> links => _LinkWrap(<Widget>[
    for (final l in links) LinkWord(label: l.label, link: l),
  ]),
  null => MarkdownBody(blocks),
};

class _LinkWrap extends StatelessWidget {
  const _LinkWrap(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: context.design.spacing.chipGap,
      children: children,
    );
  }
}

/// `Label` above its text, row after row.
class _LabelledRows extends StatelessWidget {
  const _LabelledRows(this.rows, {super.key, this.leading});

  final List<LabelledRow> rows;
  final List<InlineSpan>? leading;

  @override
  Widget build(BuildContext context) {
    final spacing = context.design.spacing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var i = 0; i < rows.length; i++) ...<Widget>[
          if (i > 0) SizedBox(height: spacing.paragraphGap),
          Text(rows[i].label, style: context.styles.rowLabel),
          SizedBox(height: spacing.entryTitleGap),
          LinkedText(runs: rows[i].runs, leading: i == 0 ? leading : null),
        ],
      ],
    );
  }
}

/// Translations: one line per language, the words lined up after the
/// longest language name.
class _InlineRows extends StatelessWidget {
  const _InlineRows(this.rows);

  final List<LabelledRow> rows;

  @override
  Widget build(BuildContext context) {
    final spacing = context.design.spacing;
    return Table(
      key: UiKeys.translationRows,
      columnWidths: const <int, TableColumnWidth>{
        0: IntrinsicColumnWidth(),
        1: FlexColumnWidth(),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: <TableRow>[
        for (final row in rows)
          TableRow(
            children: <Widget>[
              Padding(
                padding: EdgeInsets.only(
                  right: spacing.chipGap,
                  bottom: spacing.entryTitleGap,
                ),
                child: Text(row.label, style: context.styles.rowLabel),
              ),
              Padding(
                padding: EdgeInsets.only(bottom: spacing.entryTitleGap),
                child: LinkedText(runs: row.runs),
              ),
            ],
          ),
      ],
    );
  }
}

/// Separate `## Elementary Definition` … `## Lexomasticon Definition`
/// sections as one Definitions Matrix, labelled from the copy tokens.
class _LevelMatrix extends StatelessWidget {
  const _LevelMatrix(this.levels, {required this.entry, required this.lead});

  final List<(DefinitionLevel, Section)> levels;
  final Entry entry;
  final bool lead;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final copy = design.copy;
    final spacing = design.spacing;
    final labels = <DefinitionLevel, String>{
      DefinitionLevel.elementary: copy.levelElementary,
      DefinitionLevel.standard: copy.levelStandard,
      DefinitionLevel.advanced: copy.levelAdvanced,
      DefinitionLevel.lexomasticon: copy.levelLexomasticon,
    };
    return Column(
      key: UiKeys.definitionsMatrix,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var i = 0; i < levels.length; i++) ...<Widget>[
          if (i > 0) SizedBox(height: spacing.paragraphGap),
          Text(labels[levels[i].$1]!, style: context.styles.rowLabel),
          SizedBox(height: spacing.entryTitleGap),
          _isEmpty(levels[i].$2)
              ? EditorialFlag(text: copy.sectionAwaitingEditorial)
              : MarkdownBody(
                  levels[i].$2.blocks,
                  leading: lead && i == 0 ? _runIn(context, entry) : null,
                ),
        ],
      ],
    );
  }
}

/// The Continuum Trail: words joined by arrows. Words with a file open
/// them, the rest are dimmed, and the entry's own word is bold crimson.
class _TrailRow extends StatelessWidget {
  const _TrailRow(this.tokens);

  final List<TrailToken> tokens;

  @override
  Widget build(BuildContext context) {
    final styles = context.styles;
    final arrow = context.design.copy.trailArrow;
    return Wrap(
      key: UiKeys.continuumTrail,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: context.design.spacing.chipGap,
      children: <Widget>[
        for (var i = 0; i < tokens.length; i++) ...<Widget>[
          if (i > 0)
            ExcludeSemantics(child: Text(arrow, style: styles.entryMeta)),
          tokens[i].active
              ? Semantics(
                  selected: true,
                  child: Text(tokens[i].label, style: styles.entryHeadword),
                )
              : LinkWord(label: tokens[i].label, link: tokens[i].link),
        ],
      ],
    );
  }
}

/// A Seed Continuum as a ladder: rank, then the word (a link, or bold
/// crimson for the seed). A rung's note shows only while its rank is held.
/// Ranks the author left out stay out.
class _SeedLadder extends StatefulWidget {
  const _SeedLadder(this.steps);

  final List<ContinuumStep> steps;

  @override
  State<_SeedLadder> createState() => _SeedLadderState();
}

class _SeedLadderState extends State<_SeedLadder> {
  ContinuumStep? _held;

  void _hold(ContinuumStep? step) => setState(() => _held = step);

  @override
  Widget build(BuildContext context) {
    final List<ContinuumStep> steps = widget.steps;
    final double tap = context.design.sizes.minTapTarget;
    final spacing = context.design.spacing;
    final styles = context.styles;
    return Table(
      key: UiKeys.seedContinuum,
      columnWidths: const <int, TableColumnWidth>{
        0: IntrinsicColumnWidth(),
        1: FlexColumnWidth(),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: <TableRow>[
        for (final step in steps) ...<TableRow>[
          if (step.tier case final String tier)
            TableRow(
              children: <Widget>[
                const SizedBox.shrink(),
                Padding(
                  padding: EdgeInsets.only(
                    top: step == steps.first ? 0 : spacing.paragraphGap,
                    bottom: spacing.entryTitleGap,
                  ),
                  child: Semantics(
                    header: true,
                    child: Text(displayHeading(tier), style: styles.rowLabel),
                  ),
                ),
              ],
            ),
          TableRow(
            children: <Widget>[
              Listener(
                key: UiKeys.continuumRank(step.rank),
                behavior: HitTestBehavior.opaque,
                onPointerDown: (_) => _hold(step),
                onPointerUp: (_) => _hold(null),
                onPointerCancel: (_) => _hold(null),
                child: Semantics(
                  value: step.note,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: tap, minHeight: tap),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: 1,
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(
                          end: spacing.chipGap,
                        ),
                        child: Text(
                          step.rank.toString(),
                          style: styles.rowLabel,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // The seed sits in the same button shell as the link
                  // words so every rung has the same height and indent.
                  step.seed
                      ? Semantics(
                          selected: true,
                          label: step.word,
                          excludeSemantics: true,
                          child: TextButton(
                            onPressed: null,
                            style: TextButton.styleFrom(
                              minimumSize: Size.square(tap),
                            ),
                            child: Text(step.word, style: styles.entryHeadword),
                          ),
                        )
                      : LinkWord(
                          label: step.word,
                          link: LinkRef(step.word, step.word),
                        ),
                  if (step.note case final String note
                      when identical(step, _held))
                    Text(note, style: styles.entryMeta),
                ],
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Morse code as cells: each code centred under its own letter, wrapping
/// as whole letter/code pairs.
class _MorseGrid extends StatelessWidget {
  const _MorseGrid(this.pairs);

  final List<(String, String)> pairs;

  @override
  Widget build(BuildContext context) {
    final spacing = context.design.spacing;
    final styles = context.styles;
    return Wrap(
      key: UiKeys.morseGrid,
      spacing: spacing.chipGap,
      runSpacing: spacing.paragraphGap,
      children: <Widget>[
        for (final (letter, code) in pairs)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(letter, style: styles.rowLabel),
              Text(code, style: styles.entryBody),
            ],
          ),
      ],
    );
  }
}

/// A folded section (Morse code, translations): a heading row with a
/// chevron; tap to open or close. Stays as left while the page is shown.
class _Accordion extends StatefulWidget {
  const _Accordion({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  State<_Accordion> createState() => _AccordionState();
}

class _AccordionState extends State<_Accordion> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Semantics(
          button: true,
          expanded: _open,
          hint: design.copy.accordionSemanticsHint,
          child: InkWell(
            onTap: () => setState(() => _open = !_open),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: design.sizes.minTapTarget),
              child: Row(
                children: <Widget>[
                  Expanded(child: _Heading(widget.title)),
                  AnimatedSwitcher(
                    duration: design.motion.noticeFade,
                    child: Icon(
                      _open ? design.collapseIcon : design.expandIcon,
                      key: ValueKey<bool>(_open),
                      size: design.sizes.accordionIconSize,
                      color: design.colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: design.motion.noticeFade,
          alignment: Alignment.topCenter,
          child: _open
              ? Padding(
                  padding: EdgeInsets.only(
                    top: design.spacing.sectionHeadingGap,
                  ),
                  child: widget.child,
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
