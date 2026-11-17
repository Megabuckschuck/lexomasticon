// The word funnel, run by .github/workflows/funnel.yml or by hand:
//
//   dart run tool/funnel.dart run        # approve ticks, process inbox, redraw
//   dart run tool/funnel.dart process    # inbox → review only
//   dart run tool/funnel.dart approve    # ticked → library only
//   dart run tool/funnel.dart reconcile  # redraw list, SUMMARY, next words
//   dart run tool/funnel.dart scan       # → funnel/library-scan.md
//   dart run tool/funnel.dart prompt     # → funnel/COPILOT-PROMPT.md
//
// Options:
//   --dry-run          print what would happen, write nothing
//   --issues <file>    `gh issue list --json number,body,author` output
//   --bot <login>      only issues by this author count (default app/github-actions)
//   --event <file>     the issues event payload ($GITHUB_EVENT_PATH)
//   --owner <login>    the event counts only when sent by this login
//   --out <file>       write the issue plan as JSON (for the workflow)

import 'dart:convert';
import 'dart:io';

import 'package:lexomasticon/core/markdown/entry_parser.dart';
import 'package:lexomasticon/features/corpus/data/corpus_discovery.dart';
import 'package:lexomasticon/features/funnel/data/funnel_runner.dart';
import 'package:lexomasticon/features/funnel/domain/copilot_prompt.dart';
import 'package:lexomasticon/features/funnel/domain/funnel_checks.dart';
import 'package:lexomasticon/features/funnel/domain/library_scan.dart';

void main(List<String> args) {
  final String command = args.isEmpty ? 'run' : args.first;
  String? opt(String name) {
    final int i = args.indexOf(name);
    return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
  }

  final bool dryRun = args.contains('--dry-run');
  final Directory root = Directory.current;
  switch (command) {
    case 'run' || 'process' || 'approve' || 'reconcile':
      final List<IssueSnapshot> issues = _issues(
        opt('--issues'),
        opt('--bot') ?? 'app/github-actions',
      );
      final FunnelReport r = FunnelRunner(root, dryRun: dryRun).run(
        issues: issues,
        event: _event(opt('--event'), opt('--owner')),
        approve: command == 'run' || command == 'approve',
        process: command == 'run' || command == 'process',
      );
      final Map<String, Object?> plan = <String, Object?>{
        'issues': <Object?>[for (final i in r.issues) i.toJson()],
        'close': r.close,
        'approved': r.approved,
        'processed': r.processed,
        'refused': r.refused,
        'ignored': r.ignored,
      };
      if (opt('--out') case final String out) {
        File(out).writeAsStringSync(jsonEncode(plan));
      }
      stdout
        ..writeln('${dryRun ? '[dry run] ' : ''}approved: ${r.approved}')
        ..writeln('processed: ${r.processed}')
        ..writeln('refused: ${r.refused}')
        ..writeln('ignored: ${r.ignored}')
        ..writeln('issues: ${r.issues.length} to write, close ${r.close}');
    case 'scan':
      final List<ScanSubject> words = <ScanSubject>[];
      discoverCorpus(root).included.forEach((String slug, File f) {
        words.add((
          slug: slug,
          entry: parseEntry(
            f.readAsStringSync(),
            fileName: f.uri.pathSegments.last,
          ),
        ));
      });
      final File settings = File('funnel/settings.md');
      final List<String> names = settings.existsSync()
          ? namesFromSettings(settings.readAsStringSync())
          : const <String>[];
      _out(
        'funnel/library-scan.md',
        libraryScanMarkdown(words, names: names),
        dryRun,
      );
    case 'prompt':
      final String example = File(
        opt('--example') ?? 'hungry.md',
      ).readAsStringSync();
      _out('funnel/COPILOT-PROMPT.md', copilotPrompt(example: example), dryRun);
    default:
      stderr.writeln('Unknown command: $command');
      exitCode = 64;
  }
}

/// Open review issues, only those the bot created (anyone can open an issue
/// with the label; only the bot's count).
List<IssueSnapshot> _issues(String? path, String bot) {
  if (path == null) {
    return const <IssueSnapshot>[];
  }
  final List<Object?> list =
      jsonDecode(File(path).readAsStringSync()) as List<Object?>;
  return <IssueSnapshot>[
    for (final Object? o in list)
      if (o case {
        'number': final int n,
        'body': final String b,
        'author': {'login': final String who},
      } when who == bot)
        IssueSnapshot(n, b),
  ];
}

/// The edited issue from the event payload, when [owner] sent it.
IssueSnapshot? _event(String? path, String? owner) {
  if (path == null || owner == null) {
    return null;
  }
  final Object? json = jsonDecode(File(path).readAsStringSync());
  if (json case {
    'sender': {'login': final String who},
    'issue': {'number': final int n, 'body': final String b},
  } when who == owner) {
    return IssueSnapshot(n, b);
  }
  return null;
}

void _out(String path, String text, bool dryRun) {
  if (dryRun) {
    stdout.write(text);
    return;
  }
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(text);
  stdout.writeln('wrote $path');
}
