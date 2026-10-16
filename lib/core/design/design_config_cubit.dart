import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/core/design/design_config.dart';

/// Persists the Design Panel's edits (see `DesignEditsStore`).
typedef DesignEditsSaver = Future<void> Function(Map<String, Object?> edits);

/// Holds the live [DesignConfig]. Widgets read it via `context.design`.
///
/// The live config is always `DesignConfig.fromJson(edits, fallback: base)`:
/// [base] is the defaults plus the bundled override, and [edits] is a partial
/// JSON override written by the Design Panel. Edits go through the same
/// validating readers as the bundled override, so a bad value can't break
/// the canvas.
class DesignConfigCubit extends Cubit<DesignConfig> {
  DesignConfigCubit(
    DesignConfig base, {
    Map<String, Object?> edits = const <String, Object?>{},
    DesignEditsSaver? save,
  }) : _base = base,
       _edits = edits,
       _save = save,
       super(DesignConfig.fromJson(edits, fallback: base));

  final DesignConfig _base;
  Map<String, Object?> _edits;
  final DesignEditsSaver? _save;

  /// The Design Panel's changes, as a partial JSON override.
  Map<String, Object?> get edits => _edits;

  void replace(DesignConfig next) => emit(next);

  /// Sets the override at [path] (e.g. `['typography', 'titleFontSize']`)
  /// and saves it.
  void edit(List<String> path, Object? value) =>
      _apply(_setIn(_edits, path, value));

  /// Drops every Design Panel change.
  void resetEdits() => _apply(const <String, Object?>{});

  void _apply(Map<String, Object?> next) {
    _edits = next;
    emit(DesignConfig.fromJson(next, fallback: _base));
    final DesignEditsSaver? save = _save;
    if (save != null) {
      unawaited(save(next));
    }
  }
}

Map<String, Object?> _setIn(
  Map<String, Object?> map,
  List<String> path,
  Object? value,
) {
  final Map<String, Object?> copy = Map<String, Object?>.of(map);
  final String head = path.first;
  if (path.length == 1) {
    copy[head] = value;
  } else {
    final Object? child = copy[head];
    copy[head] = _setIn(
      child is Map<String, Object?> ? child : const <String, Object?>{},
      path.sublist(1),
      value,
    );
  }
  return copy;
}
