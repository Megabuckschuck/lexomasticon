import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the Design Panel's edits on the device (NSUserDefaults on iPad), so
/// they survive a restart. Never throws: a failure loads or saves nothing.
class DesignEditsStore {
  const DesignEditsStore();

  static const String _key = 'design_panel_edits';

  Future<Map<String, Object?>> load() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString(_key);
      if (raw != null) {
        final Object? decoded = jsonDecode(raw);
        if (decoded is Map<String, Object?>) {
          return decoded;
        }
      }
    } catch (error) {
      debugPrint('DesignEditsStore: $error; starting without edits.');
    }
    return const <String, Object?>{};
  }

  Future<void> save(Map<String, Object?> edits) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(edits));
    } catch (error) {
      debugPrint('DesignEditsStore: $error; edits not saved.');
    }
  }
}
