import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/features/poetry/domain/poem_prompt.dart';
import 'package:lexomasticon/features/poetry/domain/poem_request.dart';
import 'package:lexomasticon/features/poetry/domain/poem_text.dart';
import 'package:lexomasticon/features/poetry/domain/verse_shape.dart';
import 'package:lexomasticon/features/poetry/poem_writer.dart';

enum PoetryStatus { idle, writing, done, error }

/// Why the last Write failed: any failure, or no attempt fitted the style.
enum PoetryError { writeFailed, styleFailed }

/// A finished poem with the exact request it came from. The page draws
/// only from this, so later form edits never re-colour or re-judge it.
@immutable
class PoemResult {
  const PoemResult({
    this.id = 0,
    required this.request,
    required this.poem,
    required this.seedRanges,
    required this.shape,
    this.note,
    this.noteFailed = false,
  });

  /// Which successful Write this is; the note keeps it, so the page can
  /// tell a new poem (even with the same text) from a note arriving.
  final int id;
  final PoemRequest request;
  final String poem;
  final List<(int, int)> seedRanges;
  final ShapeReport shape;
  final String? note;
  final bool noteFailed;

  PoemResult withNote(String? note) => PoemResult(
    id: id,
    request: request,
    poem: poem,
    seedRanges: seedRanges,
    shape: shape,
    note: note,
    noteFailed: note == null,
  );
}

@immutable
class PoetryState {
  const PoetryState({
    this.request = const PoemRequest(theme: ''),
    this.availability,
    this.availabilityDetails,
    this.status = PoetryStatus.idle,
    this.error,
    this.result,
    this.busy = false,
  });

  /// What the form holds now.
  final PoemRequest request;

  /// Null while the first check is running.
  final PoemAvailability? availability;

  /// Apple's raw status while the model can't run, else null.
  final String? availabilityDetails;
  final PoetryStatus status;
  final PoetryError? error;
  final PoemResult? result;

  /// A native request is running; Write and the note retry wait for it.
  final bool busy;

  bool get canWrite =>
      availability == PoemAvailability.available && request.isReady && !busy;

  bool get canRetryNote =>
      availability == PoemAvailability.available &&
      !busy &&
      (result?.noteFailed ?? false);

  PoetryState copyWith({
    PoemRequest? request,
    PoemAvailability? availability,
    String? Function()? availabilityDetails,
    PoetryStatus? status,
    PoetryError? Function()? error,
    PoemResult? Function()? result,
    bool? busy,
  }) => PoetryState(
    request: request ?? this.request,
    availability: availability ?? this.availability,
    availabilityDetails: availabilityDetails == null
        ? this.availabilityDetails
        : availabilityDetails(),
    status: status ?? this.status,
    error: error == null ? this.error : error(),
    result: result == null ? this.result : result(),
    busy: busy ?? this.busy,
  );
}

/// Poetry Corner's form and the poem it asks the iPad's model for.
///
/// Two counters keep late answers out: [_writeToken] for poem and note work
/// (bumped by Write, note retry, any edit and close) and
/// [_availabilityToken] for availability checks, so an app-resume check
/// never drops a poem. [_busyOwner] makes sure at most one native request
/// runs at a time, and the request that set it always clears it.
class PoetryCubit extends Cubit<PoetryState> {
  PoetryCubit({required PoemWriter writer})
    : _writer = writer,
      super(const PoetryState());

  final PoemWriter _writer;
  int _writeToken = 0;

  // The note belongs to a finished poem's snapshot, so form edits don't
  // cancel it; only a new note (Write or retry) or close do.
  int _noteToken = 0;
  int _resultSeq = 0;
  int _availabilityToken = 0;
  int _ownerSeq = 0;
  int? _busyOwner;

  /// Repair attempts after the first poem (shape or clear prosody misses).
  static const int maxRepairs = 2;

  Future<void> checkAvailability() async {
    final int token = ++_availabilityToken;
    PoemAvailability a;
    try {
      a = await _writer.availability();
    } on Object {
      a = PoemAvailability.unsupported;
    }
    String? details;
    if (a != PoemAvailability.available) {
      try {
        details = await _writer.details();
      } on Object {
        details = null;
      }
    }
    _applyAvailability(token, a, details);
  }

  void _applyAvailability(int token, PoemAvailability a, String? details) {
    if (isClosed || token != _availabilityToken) {
      return;
    }
    emit(state.copyWith(availability: a, availabilityDetails: () => details));
  }

  void _edit(PoemRequest request) {
    _writeToken++;
    emit(
      state.copyWith(
        request: request,
        status: state.status == PoetryStatus.writing ? PoetryStatus.idle : null,
      ),
    );
  }

  PoemRequest _with({
    String? theme,
    PoemStyle? style,
    PoemSeed? Function()? seed,
    String? scene,
    String? meaning,
    String? customStyle,
    Set<PoemTone>? tones,
  }) {
    final PoemRequest r = state.request;
    return PoemRequest(
      theme: theme ?? r.theme,
      style: style ?? r.style,
      seed: seed == null ? r.seed : seed(),
      scene: scene ?? r.scene,
      meaning: meaning ?? r.meaning,
      customStyle: customStyle ?? r.customStyle,
      tones: tones ?? r.tones,
    );
  }

  void setTheme(String v) => _edit(_with(theme: v));
  void setStyle(PoemStyle v) => _edit(_with(style: v));
  void setSeed(PoemSeed? v) => _edit(_with(seed: () => v));
  void setScene(String v) => _edit(_with(scene: v));
  void setMeaning(String v) => _edit(_with(meaning: v));
  void setCustomStyle(String v) => _edit(_with(customStyle: v));

  void toggleTone(PoemTone tone) {
    final Set<PoemTone> tones = Set<PoemTone>.of(state.request.tones);
    if (!tones.remove(tone)) {
      tones.add(tone);
    }
    _edit(_with(tones: tones));
  }

  /// Runs [work] as the only native request; clears [busy] afterwards even
  /// when the work's result went stale, keeping the newest form and result.
  Future<void> _exclusive(Future<void> Function(int token) work) async {
    final int owner = ++_ownerSeq;
    _busyOwner = owner;
    final int token = ++_writeToken;
    try {
      await work(token);
    } finally {
      if (_busyOwner == owner) {
        _busyOwner = null;
        if (!isClosed) {
          emit(state.copyWith(busy: false));
        }
      }
    }
  }

  bool _stale(int token) => isClosed || token != _writeToken;

  Future<void> write() async {
    if (!state.canWrite) {
      return;
    }
    final PoemRequest request = state.request;
    emit(
      state.copyWith(
        status: PoetryStatus.writing,
        error: () => null,
        busy: true,
      ),
    );
    await _exclusive((int token) async {
      final (String? poem, PoetryError? error) = await _writePoem(
        request,
        token,
      );
      if (_stale(token)) {
        return;
      }
      if (poem == null) {
        emit(state.copyWith(status: PoetryStatus.error, error: () => error));
        return;
      }
      final PoemResult result = PoemResult(
        id: ++_resultSeq,
        request: request,
        poem: poem,
        seedRanges: seedWordRanges(
          poem,
          request.seed?.keywords ?? const <String>[],
        ),
        shape: appraiseShape(poem, request.style),
      );
      emit(state.copyWith(status: PoetryStatus.done, result: () => result));
      final int noteToken = ++_noteToken;
      final String? note = await _writeNote(request, poem, noteToken);
      if (isClosed || noteToken != _noteToken) {
        return;
      }
      emit(state.copyWith(result: () => result.withNote(note)));
    });
  }

  /// Reruns only the theme-and-mood note, from the result's own request.
  Future<void> retryNote() async {
    final PoemResult? result = state.result;
    if (!state.canRetryNote || result == null) {
      return;
    }
    emit(state.copyWith(busy: true));
    await _exclusive((int _) async {
      final int noteToken = ++_noteToken;
      final String? note = await _writeNote(
        result.request,
        result.poem,
        noteToken,
      );
      if (isClosed || noteToken != _noteToken) {
        return;
      }
      emit(state.copyWith(result: () => result.withNote(note)));
    });
  }

  /// A poem that passes the shape check, or the reason none did.
  Future<(String?, PoetryError?)> _writePoem(
    PoemRequest request,
    int token,
  ) async {
    bool minimal = false;
    PoemPrompt prompt = buildPoemPrompt(request);
    String? fallback; // right line count, prosody estimate still off
    int repairs = 0;
    while (true) {
      final String raw;
      try {
        raw = await _writer.respond(prompt);
      } on PoemWriterException catch (e) {
        if (e.error == PoemWriterError.tooLong && !minimal) {
          minimal = true;
          prompt = buildPoemPrompt(request, minimal: true);
          continue;
        }
        return (fallback, fallback == null ? PoetryError.writeFailed : null);
      } on Object {
        return (fallback, fallback == null ? PoetryError.writeFailed : null);
      }
      if (_stale(token)) {
        return (null, null);
      }
      final String poem = normalizePoem(raw, request.style);
      final String? shape = poem.isEmpty
          ? 'The reply was empty.'
          : shapeProblem(poem, request.style);
      final String? problem = shape ?? prosodyProblem(poem, request.style);
      if (problem == null) {
        return (poem, null);
      }
      if (shape == null) {
        fallback = poem;
      }
      if (repairs == maxRepairs) {
        return (
          fallback,
          fallback == null
              ? (poem.isEmpty
                    ? PoetryError.writeFailed
                    : PoetryError.styleFailed)
              : null,
        );
      }
      repairs++;
      prompt = buildRepairPrompt(request, problem, minimal: minimal);
    }
  }

  /// Two to three sentences, one retry; null when it still doesn't fit.
  Future<String?> _writeNote(
    PoemRequest request,
    String poem,
    int noteToken,
  ) async {
    bool stale() => isClosed || noteToken != _noteToken;
    final PoemPrompt prompt = buildNotePrompt(request, poem);
    for (int attempt = 0; attempt < 2; attempt++) {
      try {
        final String raw = await _writer.respond(prompt);
        if (stale()) {
          return null;
        }
        final String? note = normalizeNote(raw);
        if (note != null) {
          return note;
        }
      } on Object {
        if (stale()) {
          return null;
        }
      }
    }
    return null;
  }

  @override
  Future<void> close() {
    _writeToken++;
    _noteToken++;
    _availabilityToken++;
    return super.close();
  }
}
