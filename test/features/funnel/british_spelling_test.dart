import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/features/funnel/domain/british_spelling.dart';

void main() {
  String hits(String text) =>
      americanSpellings(text).map((h) => '${h.us}→${h.uk}').join(', ');

  test('listed American words get their British form', () {
    expect(
      hits('The color of the center theater; a favorite humor.'),
      'color→colour, center→centre, theater→theatre, favorite→favourite, '
      'humor→humour',
    );
  });

  test('-ize, -ization and -yze become -ise, -isation and -yse', () {
    expect(
      hits('Organize the organization; analyze, realized, paralyzing.'),
      'organize→organise, organization→organisation, analyze→analyse, '
      'realized→realised, paralyzing→paralysing',
    );
  });

  test('words that keep -ize in British are not flagged', () {
    expect(hits('size prize seize capsize downsize baize maize citizen'), '');
  });

  test('British spellings and case: nothing flagged, each word once', () {
    expect(hits('Colour, organise, analyse, centre.'), '');
    expect(hits('Color and COLOR and color.'), 'color→colour');
  });
}
