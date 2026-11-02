import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/features/images/built_in_image_key.dart';

void main() {
  test('the bundled .env line gives the key', () {
    expect(parseBuiltInKey('BRAVE_KEY=abc\n'), 'abc');
    expect(parseBuiltInKey('X=1\nBRAVE_KEY="abc"\n'), 'abc');
    expect(parseBuiltInKey(''), isEmpty);
  });
}
