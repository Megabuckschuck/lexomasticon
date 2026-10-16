import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/core/text/count_format.dart';

void main() {
  String format(int? count) => formatCount(
    count,
    one: '{count} entry',
    many: '{count} entries',
    placeholder: '— entries',
  );

  test('null count shows the placeholder', () {
    expect(format(null), '— entries');
  });

  test('1 uses the singular template', () {
    expect(format(1), '1 entry');
  });

  test('0, 2 and 1000 use the plural template', () {
    expect(format(0), '0 entries');
    expect(format(2), '2 entries');
    expect(format(1000), '1000 entries');
  });
}
