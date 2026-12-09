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
//   --issues <file>    review issues: number, body, state, author, edits
//   --bot <login>      only issues by this author count (default app/github-actions)
//   --event <file>     the issues event payload ($GITHUB_EVENT_PATH)
//   --owner <login>    ticks count only when this login alone edited
//   --out <file>       write the issue plan as JSON (for the workflow)

import 'dart:convert';
import 'dart:io';

import 'package:lexomasticon/core/markdown/entry_parser.dart';
import 'package:lexomasticon/features/corpus/data/corpus_discovery.dart';
import 'package:lexomasticon/features/funnel/data/funnel_runner.dart';
import 'package:lexomasticon/features/funnel/domain/copilot_prompt.dart';
import 'package:lexomasticon/features/funnel/domain/funnel_checks.dart';
import 'package:lexomasticon/features/funnel/domain/library_scan.dart';
import 'package:lexomasticon/features/funnel/domain/review_list.dart';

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
      final String? issuesPath = opt('--issues');
      final List<IssueSnapshot> issues = issuesPath == null
          ? const <IssueSnapshot>[]
          : issuesFromJson(
              jsonDecode(File(issuesPath).readAsStringSync()),
              bot: opt('--bot') ?? 'app/github-actions',
              owner: opt('--owner'),
            );
      final FunnelReport r = FunnelRunner(root, dryRun: dryRun).run(
        issues: issues,
        event: switch (opt('--event')) {
          final String path => eventFromJson(
            jsonDecode(File(path).readAsStringSync()),
            issues,
            owner: opt('--owner'),
          ),
          null => null,
        },
        approve: command == 'run' || command == 'approve',
        process: command == 'run' || command == 'process',
      );
      final Map<String, Object?> plan = <String, Object?>{
        'issues': <Object?>[for (final i in r.issues) i.toJson()],
        'close': r.close,
        'approved': r.approved,
        'processed': r.processed,
        'refused': r.refused,
        'discarded': r.discarded,
        'dropped': r.dropped,
        'ignored': r.ignored,
        'comment': switch (opt('--owner')) {
          final String owner when !dryRun => runReport(
            mention: '@$owner',
            added: r.approved,
            discarded: r.discarded,
            dropped: r.dropped,
            waiting: r.waiting,
          ),
          _ => null,
        },
      };
      if (opt('--out') case final String out) {
        File(out).writeAsStringSync(jsonEncode(plan));
      }
      stdout
        ..writeln('${dryRun ? '[dry run] ' : ''}approved: ${r.approved}')
        ..writeln('processed: ${r.processed}')
        ..writeln('refused: ${r.refused}')
        ..writeln('discarded: ${r.discarded}')
        ..writeln('dropped: ${r.dropped}')
        ..writeln('ignored: ${r.ignored}')
        ..writeln('issues: ${r.issues.length} to write, close ${r.close}');
    case 'scan':
      final List<ScanSubject> words = <ScanSubject>[];
      discoverCorpus(root).included.forEach((String slug, File f) {
        final String source = f.readAsStringSync();
        words.add((
          slug: slug,
          file: f.uri.pathSegments.last,
          source: source,
          entry: parseEntry(source, fileName: f.uri.pathSegments.last),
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
        opt('--example') ?? 'funnel/prompt-example.md',
      ).readAsStringSync();
      _out('funnel/COPILOT-PROMPT.md', copilotPrompt(example: example), dryRun);
    default:
      stderr.writeln('Unknown command: $command');
      exitCode = 64;
  }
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
