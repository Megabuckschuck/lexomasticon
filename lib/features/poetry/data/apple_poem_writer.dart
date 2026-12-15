import 'package:flutter/services.dart';

import 'package:lexomasticon/features/poetry/domain/poem_prompt.dart';
import 'package:lexomasticon/features/poetry/poem_writer.dart';

/// The iPad's own Apple model, through `ios/Runner/PoetryChannel.swift`.
class AppleOnDevicePoemWriter implements PoemWriter {
  const AppleOnDevicePoemWriter({
    MethodChannel channel = const MethodChannel('lexomasticon/poetry'),
  }) : _channel = channel;

  final MethodChannel _channel;

  @override
  Future<PoemAvailability> availability() async {
    try {
      final String? code = await _channel.invokeMethod<String>('availability');
      return PoemAvailability.values.firstWhere(
        (PoemAvailability a) => a.name == code,
        orElse: () => PoemAvailability.unsupported,
      );
    } on PlatformException {
      return PoemAvailability.unsupported;
    } on MissingPluginException {
      return PoemAvailability.unsupported;
    }
  }

  @override
  Future<String?> details() async {
    try {
      return await _channel.invokeMethod<String>('details');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<String> respond(PoemPrompt prompt) async {
    try {
      final String? text = await _channel.invokeMethod<String>(
        'respond',
        <String, String>{
          'instructions': prompt.instructions,
          'prompt': prompt.prompt,
        },
      );
      if (text == null) {
        throw const PoemWriterException(PoemWriterError.failed);
      }
      return text;
    } on PlatformException catch (e) {
      throw PoemWriterException(switch (e.code) {
        'guardrail' => PoemWriterError.guardrail,
        'tooLong' => PoemWriterError.tooLong,
        _ => PoemWriterError.failed,
      });
    } on MissingPluginException {
      throw const PoemWriterException(PoemWriterError.failed);
    }
  }
}
