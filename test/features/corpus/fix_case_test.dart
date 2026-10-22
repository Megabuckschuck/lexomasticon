import 'package:flutter_test/flutter_test.dart';

import 'package:lexomasticon/core/markdown/markdown_text.dart';
import 'package:lexomasticon/features/corpus/domain/entry.dart';

void main() {
  test('fixCase capitalises Lexomasticon only as a whole word', () {
    expect(fixCase('lexomasticon'), 'Lexomasticon');
    expect(fixCase('the LEXOMASTICON engine'), 'the Lexomasticon engine');
    expect(fixCase('lexomasticon-core'), 'Lexomasticon-core');
    expect(fixCase('lexomasticons'), 'lexomasticons');
    expect(fixCase('epicheirema'), 'epicheirema');
    expect(fixCase("lexomasticon's"), "Lexomasticon's");
    expect(fixCase('lexomasticon2'), 'lexomasticon2');
    expect(fixCase('_lexomasticon'), '_lexomasticon');
    expect(fixCase('élexomasticon'), 'élexomasticon');
  });

  test('parsed text and link labels get the fixed casing', () {
    expect(
      MarkdownText.toPlain('the **lexomasticon** engine'),
      'the Lexomasticon engine',
    );
    expect(MarkdownText.toPlain('see [[lexomasticon]]'), 'see Lexomasticon');
    expect(MarkdownText.links('[[LEXOMASTICON]]').single.label, 'Lexomasticon');
    expect(
      MarkdownText.links('[[lexomasticon]]').single.target,
      'lexomasticon',
    );
  });
}
