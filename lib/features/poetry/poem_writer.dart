import 'package:lexomasticon/features/poetry/domain/poem_prompt.dart';

/// Whether the iPad's own model can write poems right now.
enum PoemAvailability {
  available,
  deviceNotEligible,
  appleIntelligenceNotEnabled,
  modelNotReady,

  /// iPadOS older than 26, or a build without the framework.
  unsupported,
}

enum PoemWriterError { guardrail, tooLong, failed }

class PoemWriterException implements Exception {
  const PoemWriterException(this.error);

  final PoemWriterError error;

  @override
  String toString() => 'PoemWriterException(${error.name})';
}

/// The on-device model, behind an interface so tests use a fake.
abstract interface class PoemWriter {
  Future<PoemAvailability> availability();

  /// Apple's own status, iPadOS version and language, shown under a "not
  /// available" note so a screenshot tells us what the iPad reports.
  Future<String?> details();

  /// One answer from a fresh session. Throws [PoemWriterException].
  Future<String> respond(PoemPrompt prompt);
}

/// For builds and tests without a model: always "not supported".
class NoPoemWriter implements PoemWriter {
  const NoPoemWriter();

  @override
  Future<PoemAvailability> availability() async => PoemAvailability.unsupported;

  @override
  Future<String?> details() async => null;

  @override
  Future<String> respond(PoemPrompt prompt) =>
      Future<String>.error(const PoemWriterException(PoemWriterError.failed));
}
