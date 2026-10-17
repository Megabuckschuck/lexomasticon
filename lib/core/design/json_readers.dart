import 'package:flutter/painting.dart';

import 'package:lexomasticon/core/design/tokens_copy.dart';

// Typed readers used by every `fromJson(json, fallback:)` factory.
//
// Each reader returns `fallback` when the key is missing, the value has the
// wrong type or (for numbers) it is outside [min, max], so a partial or partly
// invalid override never crashes the app and never blanks a value. Numbers
// default to non-negative: sizes, gaps and durations can't be below zero.

final RegExp _hexColorPattern = RegExp(r'^#[0-9a-fA-F]{6}$');

/// Returns the nested object stored under [key], or an empty map.
Map<String, Object?> readGroup(Map<String, Object?> json, String key) {
  final Object? value = json[key];
  if (value is Map<String, Object?>) {
    return value;
  }
  return const <String, Object?>{};
}

double readDouble(
  Map<String, Object?> json,
  String key,
  double fallback, {
  double min = 0,
  double max = double.infinity,
}) {
  final Object? value = json[key];
  if (value is num && value.isFinite && value >= min && value <= max) {
    return value.toDouble();
  }
  return fallback;
}

int readInt(
  Map<String, Object?> json,
  String key,
  int fallback, {
  int min = 0,
}) {
  final Object? value = json[key];
  final int? parsed = switch (value) {
    final int whole => whole,
    final double real when real.isFinite && real == real.roundToDouble() =>
      real.toInt(),
    _ => null,
  };
  return parsed != null && parsed >= min ? parsed : fallback;
}

bool readBool(Map<String, Object?> json, String key, bool fallback) {
  final Object? value = json[key];
  if (value is bool) {
    return value;
  }
  return fallback;
}

String readString(Map<String, Object?> json, String key, String fallback) {
  final Object? value = json[key];
  if (value is String) {
    return value;
  }
  return fallback;
}

/// Like [readString], but an explicit JSON `null` is accepted as a value.
String? readNullableString(
  Map<String, Object?> json,
  String key,
  String? fallback,
) {
  if (!json.containsKey(key)) {
    return fallback;
  }
  final Object? value = json[key];
  if (value == null) {
    return null;
  }
  if (value is String) {
    return value;
  }
  return fallback;
}

/// Accepts the ints 100, 200, ... 900.
FontWeight readFontWeight(
  Map<String, Object?> json,
  String key,
  FontWeight fallback,
) {
  final Object? value = json[key];
  if (value is int && value >= 100 && value <= 900 && value % 100 == 0) {
    return FontWeight.values[value ~/ 100 - 1];
  }
  return fallback;
}

/// Parses an enum by its `name`.
T readEnum<T extends Enum>(
  Map<String, Object?> json,
  String key,
  List<T> values,
  T fallback,
) {
  final Object? value = json[key];
  if (value is String) {
    for (final T candidate in values) {
      if (candidate.name == value) {
        return candidate;
      }
    }
  }
  return fallback;
}

/// Parses `#RRGGBB` (case-insensitive). Anything else, including
/// `#AARRGGBB`, returns null. Alpha has its own opacity tokens.
Color? colorFromHex(String hex) {
  if (!_hexColorPattern.hasMatch(hex)) {
    return null;
  }
  final int rgb = int.parse(hex.substring(1), radix: 16);
  return Color(0xFF000000 | rgb);
}

Color readColor(Map<String, Object?> json, String key, Color fallback) {
  final Object? value = json[key];
  if (value is String) {
    return colorFromHex(value) ?? fallback;
  }
  return fallback;
}

/// Reads `[{"id": "...", "label": "..."}, ...]`. Any malformed item makes
/// the whole list fall back, so the canopy never shows half a list.
List<CanopyLinkSpec> readCanopyLinks(
  Map<String, Object?> json,
  String key,
  List<CanopyLinkSpec> fallback,
) {
  final Object? value = json[key];
  if (value is! List<Object?>) {
    return fallback;
  }
  final List<CanopyLinkSpec> links = <CanopyLinkSpec>[];
  for (final Object? item in value) {
    if (item is! Map<String, Object?>) {
      return fallback;
    }
    final Object? id = item['id'];
    final Object? label = item['label'];
    if (id is! String || label is! String) {
      return fallback;
    }
    links.add(CanopyLinkSpec(id: id, label: label));
  }
  return List<CanopyLinkSpec>.unmodifiable(links);
}
