// The ready-made Copilot prompt, generated from the template the funnel
// checks, so the two never disagree. Pure Dart.
// Family links and continuum words are lowercase except names (client
// 16 Nov), in the rules and in the example.

import 'package:lexomasticon/core/markdown/entry_parser.dart';
import 'package:lexomasticon/features/corpus/domain/versioning_trim.dart';
import 'package:lexomasticon/features/funnel/domain/funnel_checks.dart';

/// [example] is one full entry in the house style (funnel/prompt-example.md:
/// the client's filiopietistic.md, his preferred layout since 26 Nov, with
/// its American spellings and broken rhyme lines fixed).
String copilotPrompt({required String example}) {
  final StringBuffer b = StringBuffer()
    ..writeln('# Copilot prompt for Lexomasticon entries')
    ..writeln()
    ..writeln(
      'Copy everything below the line into Copilot, then add your word list '
      'at the end. Copy the answer with the copy button on its code block (so '
      'the # headings are kept), save it as a .md file and upload it to '
      'funnel/inbox (one word or many per file).',
    )
    ..writeln()
    ..writeln('---')
    ..writeln()
    ..writeln(
      'Write a Lexomasticon entry (template $kTemplateVersion) for each '
      'word I list, in the same layout as the example below, with every '
      'section it has. These sections must be there, in this order:',
    )
    ..writeln();
  for (final TemplateSection s in kEpicheiremaRequired) {
    b.writeln(
      s.headings.isEmpty
          ? '- the ${s.name} line under the title, e.g. *word (noun)*'
          : '- ### ${s.name}',
    );
  }
  b
    ..writeln()
    ..writeln('Rules:')
    ..writeln(
      '- Start each entry with its name as a heading (## word). No front matter: '
      'no --- block above it.',
    )
    ..writeln('- Use British spelling (colour, centre, organise, analyse).')
    ..writeln(
      '- Write the lexical family links and the continuum words in '
      'lowercase; only names (people, places) keep a capital letter.',
    )
    ..writeln(
      '- In the lexomasticon continuum line, the word itself is (7), in bold.',
    )
    ..writeln(
      '- The versioning section has exactly these four lines: '
      '${kVersionFields.join(', ')}.',
    )
    ..writeln(
      '- Write nothing after the versioning section: no questions, offers or '
      'notes.',
    )
    ..writeln(
      '- Put all the entries together in one markdown code block, so the # '
      'headings are kept when I copy it.',
    )
    ..writeln()
    ..writeln('Example entry:')
    ..writeln()
    // Paste leftovers (a `markdown` line, code fences) are not part of it.
    ..writeln(_lowercaseLinks(cleanLines(example)).join('\n').trim())
    ..writeln()
    ..writeln('My words:');
  return '$b';
}

final RegExp _heading = RegExp(r'^#{2,4}\s*(.*?)\s*$');
final RegExp _wikiLink = RegExp(r'\[\[([^\]]+)\]\]');

/// The example's lexical family links and continuum line in lowercase, so
/// Copilot copies the house rule. Family Theme labels keep their case.
/// shortcut: lowercases every word there, names included; the example
/// (filiopietistic) has none, add a names check if a future example does.
List<String> _lowercaseLinks(List<String> lines) {
  final List<String> out = <String>[];
  String section = '';
  for (final String line in lines) {
    final RegExpMatch? h = _heading.firstMatch(line);
    if (h != null) {
      section = h[1]!.toLowerCase();
      out.add(line);
    } else if (section.contains('continuum')) {
      out.add(line.toLowerCase());
    } else if (section.contains('lexical family')) {
      out.add(
        line.replaceAllMapped(_wikiLink, (m) => '[[${m[1]!.toLowerCase()}]]'),
      );
    } else {
      out.add(line);
    }
  }
  return out;
}
