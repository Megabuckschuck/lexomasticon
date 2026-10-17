import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:lexomasticon/features/recent_words/recent_words_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the Recent Words trail on the device so it survives a restart.
/// Never throws: a failure loads or saves nothing, and bad items are skipped.
class RecentWordsStore {
  const RecentWordsStore();

  static const String _key = 'recent_words';

  Future<List<RecentWord>> load() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString(_key);
      if (raw != null) {
        return decode(raw);
      }
    } catch (error) {
      debugPrint('RecentWordsStore: $error; starting with no recent words.');
    }
    return const <RecentWord>[];
  }

  Future<void> save(List<RecentWord> words) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, encode(words));
    } catch (error) {
      debugPrint('RecentWordsStore: $error; recent words not saved.');
    }
  }

  static String encode(List<RecentWord> words) => jsonEncode(<Object?>[
    for (final w in words)
      <String, Object?>{'word': w.word, 'at': w.at.toUtc().toIso8601String()},
  ]);

  static List<RecentWord> decode(String raw) {
    final Object? decoded = jsonDecode(raw);
    if (decoded is! List<Object?>) {
      return const <RecentWord>[];
    }
    return <RecentWord>[
      for (final item in decoded)
        if (item case {'word': final String word, 'at': final String at})
          if (DateTime.tryParse(at) case final DateTime time)
            RecentWord(word, time),
    ];
  }
}
