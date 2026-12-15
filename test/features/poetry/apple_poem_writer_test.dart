import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/features/poetry/data/apple_poem_writer.dart';
import 'package:lexomasticon/features/poetry/domain/poem_prompt.dart';
import 'package:lexomasticon/features/poetry/poem_writer.dart';

const MethodChannel channel = MethodChannel('lexomasticon/poetry');
const PoemPrompt prompt = PoemPrompt(instructions: 'i', prompt: 'p');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final TestDefaultBinaryMessenger messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const AppleOnDevicePoemWriter writer = AppleOnDevicePoemWriter();

  void answer(Object? Function(MethodCall call) handler) =>
      messenger.setMockMethodCallHandler(
        channel,
        (MethodCall call) async => handler(call),
      );

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('every availability code maps; unknown is unsupported', () async {
    for (final PoemAvailability a in PoemAvailability.values) {
      answer((_) => a.name);
      expect(await writer.availability(), a);
    }
    answer((_) => 'somethingNew');
    expect(await writer.availability(), PoemAvailability.unsupported);
  });

  test('details returns the native line; null when missing', () async {
    answer((MethodCall call) => call.method == 'details' ? 'raw line' : null);
    expect(await writer.details(), 'raw line');
    messenger.setMockMethodCallHandler(channel, null);
    expect(await writer.details(), isNull);
  });

  test('no native side (older build): unsupported, never a crash', () async {
    expect(await writer.availability(), PoemAvailability.unsupported);
    expect(
      writer.respond(prompt),
      throwsA(
        isA<PoemWriterException>().having(
          (PoemWriterException e) => e.error,
          'error',
          PoemWriterError.failed,
        ),
      ),
    );
  });

  test('respond sends instructions and prompt, returns the text', () async {
    MethodCall? seen;
    answer((MethodCall call) {
      seen = call;
      return 'a poem';
    });
    expect(await writer.respond(prompt), 'a poem');
    expect(seen!.method, 'respond');
    expect(seen!.arguments, <String, String>{
      'instructions': 'i',
      'prompt': 'p',
    });
  });

  test('error codes map; unknown codes are "failed"', () async {
    const Map<String, PoemWriterError> codes = <String, PoemWriterError>{
      'guardrail': PoemWriterError.guardrail,
      'tooLong': PoemWriterError.tooLong,
      'failed': PoemWriterError.failed,
      'weird': PoemWriterError.failed,
    };
    for (final MapEntry<String, PoemWriterError> c in codes.entries) {
      answer((_) => throw PlatformException(code: c.key));
      await expectLater(
        writer.respond(prompt),
        throwsA(
          isA<PoemWriterException>().having(
            (PoemWriterException e) => e.error,
            'error',
            c.value,
          ),
        ),
      );
    }
  });
}
