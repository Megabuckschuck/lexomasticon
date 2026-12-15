import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/features/poetry/domain/poem_prompt.dart';
import 'package:lexomasticon/features/poetry/domain/poem_request.dart';
import 'package:lexomasticon/features/poetry/poem_writer.dart';
import 'package:lexomasticon/features/poetry/poetry_cubit.dart';

const String haiku =
    'The tide returns home\nsalt and silver on the stones\nthe moon keeps its word';
const String note = 'It holds the tide well. The calm tone lands.';

/// Plays back scripted replies; a [Completer] reply waits until completed.
class ScriptedWriter implements PoemWriter {
  ScriptedWriter(
    this.replies, {
    this.available = PoemAvailability.available,
    this.detailText,
  });

  final List<Object> replies;
  PoemAvailability available;
  String? detailText;
  final List<PoemPrompt> prompts = <PoemPrompt>[];
  int inFlight = 0;
  int maxInFlight = 0;

  @override
  Future<PoemAvailability> availability() async => available;

  @override
  Future<String?> details() async => detailText;

  @override
  Future<String> respond(PoemPrompt prompt) async {
    prompts.add(prompt);
    inFlight++;
    maxInFlight = inFlight > maxInFlight ? inFlight : maxInFlight;
    try {
      final Object next = replies.removeAt(0);
      if (next is Completer<String>) {
        return await next.future;
      }
      if (next is PoemWriterException) {
        throw next;
      }
      return next as String;
    } finally {
      inFlight--;
    }
  }
}

Future<PoetryCubit> ready(
  ScriptedWriter w, {
  PoemStyle style = PoemStyle.haiku,
}) async {
  final PoetryCubit c = PoetryCubit(writer: w);
  await c.checkAvailability();
  c
    ..setTheme('the tide')
    ..setStyle(style);
  return c;
}

void main() {
  test('write → done with poem, shape report and note', () async {
    final ScriptedWriter w = ScriptedWriter(<Object>[haiku, note]);
    final PoetryCubit c = await ready(w);
    c.setSeed(const PoemSeed(word: 'tide'));
    await c.write();
    expect(c.state.status, PoetryStatus.done);
    expect(c.state.result!.poem, haiku);
    expect(c.state.result!.shape.lines, 3);
    expect(c.state.result!.note, note);
    expect(c.state.result!.seedRanges, isNotEmpty);
    expect(c.state.busy, isFalse);
  });

  test('blank or spaces-only theme cannot write', () async {
    final ScriptedWriter w = ScriptedWriter(<Object>[]);
    final PoetryCubit c = PoetryCubit(writer: w);
    await c.checkAvailability();
    c.setTheme('   ');
    expect(c.state.canWrite, isFalse);
    await c.write();
    expect(w.prompts, isEmpty);
  });

  test(
    'unavailable codes block writing; resume/check again re-enables',
    () async {
      final ScriptedWriter w = ScriptedWriter(
        <Object>[],
        available: PoemAvailability.appleIntelligenceNotEnabled,
      );
      final PoetryCubit c = await ready(w);
      expect(
        c.state.availability,
        PoemAvailability.appleIntelligenceNotEnabled,
      );
      expect(c.state.canWrite, isFalse);
      w.available = PoemAvailability.available;
      await c.checkAvailability();
      expect(c.state.canWrite, isTrue);
    },
  );

  test('guardrail error → error note, form kept', () async {
    final ScriptedWriter w = ScriptedWriter(<Object>[
      const PoemWriterException(PoemWriterError.guardrail),
    ]);
    final PoetryCubit c = await ready(w);
    await c.write();
    expect(c.state.status, PoetryStatus.error);
    expect(c.state.error, PoetryError.writeFailed);
    expect(c.state.request.theme, 'the tide');
  });

  test('titled and markdown replies are cleaned', () async {
    final ScriptedWriter w = ScriptedWriter(<Object>[
      'Title: The Tide\n**$haiku**',
      note,
    ]);
    final PoetryCubit c = await ready(w);
    await c.write();
    expect(c.state.result!.poem, haiku);
  });

  test(
    'a 4-line haiku is repaired; still wrong after 2 repairs → style error',
    () async {
      final ScriptedWriter fixed = ScriptedWriter(<Object>[
        '$haiku\nextra line',
        haiku,
        note,
      ]);
      final PoetryCubit a = await ready(fixed);
      await a.write();
      expect(a.state.status, PoetryStatus.done);
      expect(fixed.prompts[1].prompt, contains('4 lines'));

      const String bad = '$haiku\nextra line';
      final ScriptedWriter never = ScriptedWriter(<Object>[bad, bad, bad]);
      final PoetryCubit b = await ready(never);
      await b.write();
      expect(b.state.status, PoetryStatus.error);
      expect(b.state.error, PoetryError.styleFailed);
      expect(never.prompts, hasLength(3));
    },
  );

  test('13-line sonnet and Regular + Sestina keep the base counts', () async {
    final String thirteen = List<String>.filled(
      13,
      'I walk along the river in the light',
    ).join('\n');
    final ScriptedWriter w = ScriptedWriter(<Object>[
      thirteen,
      thirteen,
      thirteen,
    ]);
    final PoetryCubit c = await ready(w, style: PoemStyle.sonnet);
    await c.write();
    expect(c.state.error, PoetryError.styleFailed);

    final ScriptedWriter r = ScriptedWriter(<Object>[
      'a\nb\nc',
      'a\nb\nc',
      'a\nb\nc',
    ]);
    final PoetryCubit d = await ready(r, style: PoemStyle.regular);
    d.setCustomStyle('Sestina');
    await d.write();
    expect(d.state.error, PoetryError.styleFailed);
    expect(r.prompts.first.prompt, contains('Sestina'));
  });

  test('prosody miss after repairs: the right-length poem is accepted', () async {
    const String long =
        'the evening tide keeps returning to the shore\nthe silver water whispers softly in the dark\nthe gentle moon is watching over all of us';
    final ScriptedWriter w = ScriptedWriter(<Object>[long, long, long, note]);
    final PoetryCubit c = await ready(w);
    await c.write();
    expect(c.state.status, PoetryStatus.done);
    expect(c.state.result!.poem, long);
  });

  test('tooLong → malformed minimal poem → valid minimal repair', () async {
    final ScriptedWriter w = ScriptedWriter(<Object>[
      const PoemWriterException(PoemWriterError.tooLong),
      '$haiku\nextra line',
      haiku,
      note,
    ]);
    final PoetryCubit c = await ready(w);
    c.setScene('x' * 300);
    await c.write();
    expect(c.state.status, PoetryStatus.done);
    expect(w.prompts[1].prompt, isNot(contains('xxx')));
    expect(w.prompts[2].prompt, isNot(contains('xxx')));
    expect(w.prompts[2].prompt, contains('4 lines'));
  });

  test(
    'one-sentence then empty note → note error with retry; retry fixes it',
    () async {
      final ScriptedWriter w = ScriptedWriter(<Object>[
        haiku,
        'Nice.',
        '',
        note,
      ]);
      final PoetryCubit c = await ready(w);
      await c.write();
      expect(c.state.status, PoetryStatus.done);
      expect(c.state.result!.noteFailed, isTrue);
      expect(c.state.canRetryNote, isTrue);
      await c.retryNote();
      expect(c.state.result!.note, note);
    },
  );

  test(
    'done → edit seed and theme → result and note retry use the original request',
    () async {
      final ScriptedWriter w = ScriptedWriter(<Object>[
        haiku,
        'Nice.',
        'Nice.',
        note,
      ]);
      final PoetryCubit c = await ready(w);
      c.setSeed(const PoemSeed(word: 'tide'));
      await c.write();
      final List<(int, int)> ranges = c.state.result!.seedRanges;
      c
        ..setSeed(const PoemSeed(word: 'moon'))
        ..setTheme('something else');
      expect(c.state.result!.seedRanges, ranges);
      await c.retryNote();
      expect(w.prompts.last.prompt, contains('the tide'));
      expect(w.prompts.last.prompt, isNot(contains('something else')));
    },
  );

  test('exit while writing: no emit after close', () async {
    final Completer<String> pending = Completer<String>();
    final ScriptedWriter w = ScriptedWriter(<Object>[pending]);
    final PoetryCubit c = await ready(w);
    final Future<void> writing = c.write();
    await c.close();
    pending.complete(haiku);
    await writing; // would throw "emit after close" if not guarded
  });

  test(
    'edit during write: stale poem dropped, Write re-enables by itself',
    () async {
      final Completer<String> pending = Completer<String>();
      final ScriptedWriter w = ScriptedWriter(<Object>[pending, haiku, note]);
      final PoetryCubit c = await ready(w);
      final Future<void> writing = c.write();
      await Future<void>.delayed(Duration.zero);
      c.setTheme('the sea');
      expect(c.state.status, PoetryStatus.idle);
      expect(c.state.canWrite, isFalse); // still busy: the old call runs
      await c.write(); // write → edit → immediate write waits
      expect(w.prompts, hasLength(1));
      pending.complete(haiku);
      await writing;
      expect(c.state.result, isNull);
      expect(c.state.busy, isFalse);
      expect(c.state.canWrite, isTrue);
      expect(w.maxInFlight, 1);
    },
  );

  test('double tap sends one request', () async {
    final Completer<String> pending = Completer<String>();
    final ScriptedWriter w = ScriptedWriter(<Object>[pending, note]);
    final PoetryCubit c = await ready(w);
    final Future<void> first = c.write();
    await c.write();
    pending.complete(haiku);
    await first;
    expect(w.prompts, hasLength(2)); // poem + note, no second poem
  });

  test('availability check during a write never drops the poem', () async {
    final Completer<String> pending = Completer<String>();
    final ScriptedWriter w = ScriptedWriter(<Object>[pending, note]);
    final PoetryCubit c = await ready(w);
    final Future<void> writing = c.write();
    await c.checkAvailability(); // app resumed
    pending.complete(haiku);
    await writing;
    expect(c.state.status, PoetryStatus.done);
    expect(c.state.result!.poem, haiku);
  });

  test('new Write blocks the old note retry: never two requests', () async {
    final Completer<String> pending = Completer<String>();
    final ScriptedWriter w = ScriptedWriter(<Object>[
      haiku,
      'x',
      'x',
      pending,
      note,
    ]);
    final PoetryCubit c = await ready(w);
    await c.write();
    expect(c.state.canRetryNote, isTrue);
    final Future<void> second = c.write();
    expect(c.state.canRetryNote, isFalse);
    await c.retryNote();
    pending.complete(haiku);
    await second;
    expect(w.maxInFlight, 1);
  });

  test(
    'edit while the note is pending: the note still lands (terminal state)',
    () async {
      final Completer<String> notePending = Completer<String>();
      final ScriptedWriter w = ScriptedWriter(<Object>[haiku, notePending]);
      final PoetryCubit c = await ready(w);
      final Future<void> writing = c.write();
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(c.state.status, PoetryStatus.done);
      c.setTheme('the sea');
      notePending.complete(note);
      await writing;
      expect(c.state.result!.note, note);
      expect(c.state.busy, isFalse);
    },
  );
}
