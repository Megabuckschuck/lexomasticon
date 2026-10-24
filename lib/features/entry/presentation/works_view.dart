import 'package:flutter/material.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/core/markdown/markdown_text.dart';
import 'package:lexomasticon/core/markdown/section_aliases.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/entry/presentation/markdown_body.dart';

/// With The Works: every section of the entry's file, in file order, as
/// clean text with live links. Morse code and translations start folded.
class WorksView extends StatelessWidget {
  const WorksView({super.key, required this.entry});

  final Entry entry;

  @override
  Widget build(BuildContext context) {
    final spacing = context.design.spacing;
    final sections = entry.sections
        .where((s) => s.rawBody.isNotEmpty || s.subsections.isNotEmpty)
        .toList(growable: false);
    return Column(
      key: UiKeys.worksView,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var i = 0; i < sections.length; i++)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : spacing.sectionGap),
            child: _SectionView(sections[i], index: i),
          ),
      ],
    );
  }
}

class _SectionView extends StatelessWidget {
  const _SectionView(this.section, {required this.index});

  final Section section;
  final int index;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final styles = context.styles;
    final spacing = design.spacing;
    final heading = MarkdownText.toPlain(section.heading);
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (section.rawBody.isNotEmpty) MarkdownBody(section.rawBody),
        for (final sub in section.subsections) ...<Widget>[
          SizedBox(height: spacing.paragraphGap),
          Text(
            MarkdownText.toPlain(sub.heading),
            style: styles.entryMeta.copyWith(
              fontWeight: design.typography.entryStrongFontWeight,
            ),
          ),
          if (sub.rawBody.isNotEmpty) ...<Widget>[
            SizedBox(height: spacing.sectionHeadingGap),
            MarkdownBody(sub.rawBody),
          ],
        ],
      ],
    );
    final title = Semantics(
      header: true,
      child: Text(heading, style: styles.sectionHeading),
    );
    if (accordionAliases.contains(normalizeHeading(section.heading))) {
      return Theme(
        // No divider lines above and below the open accordion.
        data: Theme.of(
          context,
        ).copyWith(dividerColor: design.colors.background),
        child: ExpansionTile(
          key: UiKeys.worksAccordion(index),
          title: title,
          tilePadding: EdgeInsets.zero,
          childrenPadding: EdgeInsets.only(bottom: spacing.sectionHeadingGap),
          iconColor: design.colors.textSecondary,
          collapsedIconColor: design.colors.textSecondary,
          children: <Widget>[body],
        ),
      );
    }
    return Column(
      key: UiKeys.worksSection(index),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (heading.isNotEmpty) ...<Widget>[
          title,
          SizedBox(height: spacing.sectionHeadingGap),
        ],
        body,
      ],
    );
  }
}
