import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/core/design/design_edits_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const store = DesignEditsStore();

  test('nothing saved loads as no edits', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    expect(await store.load(), isEmpty);
  });

  test('saved edits load back', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const edits = <String, Object?>{
      'accent': 'purple',
      'typography': <String, Object?>{'titleFontSize': 60},
    };
    await store.save(edits);
    expect(await store.load(), edits);
  });

  test('corrupt saved data loads as no edits', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'design_panel_edits': '{not json',
    });
    expect(await store.load(), isEmpty);
  });
}
