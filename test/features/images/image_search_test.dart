import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/features/images/image_search.dart';

void main() {
  test('Brave thumbnails are read in order; bad items are skipped', () {
    const String body = '''
{"type":"images","results":[
  {"title":"a","thumbnail":{"src":"https://imgs.search.brave.com/a.jpg"}},
  {"title":"no thumb"},
  {"thumbnail":{"src":"http://insecure.example/b.jpg"}},
  {"thumbnail":{"src":"https://imgs.search.brave.com/c.jpg"}}
]}''';
    expect(parseBraveImages(body), <Uri>[
      Uri.parse('https://imgs.search.brave.com/a.jpg'),
      Uri.parse('https://imgs.search.brave.com/c.jpg'),
    ]);
  });

  test('a malformed or error body gives no images', () {
    expect(parseBraveImages('not json'), isEmpty);
    expect(parseBraveImages('{"error":"bad key"}'), isEmpty);
  });
}
