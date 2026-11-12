import 'package:flutter_test/flutter_test.dart';
import 'package:lexomasticon/features/images/image_search.dart';

void main() {
  test('Brave pictures are read in order with title, site and page; bad '
      'items are skipped', () {
    const String body = '''
{"type":"images","results":[
  {"title":" Cover of: Das Epicheirema ","url":"https://openlibrary.org/books/OL1M",
   "source":"openlibrary.org","thumbnail":{"src":"https://imgs.search.brave.com/a.jpg"}},
  {"title":"no thumb"},
  {"thumbnail":{"src":"http://insecure.example/b.jpg"}},
  {"title":"","url":"https://www.academia.edu/1","thumbnail":{"src":"https://imgs.search.brave.com/c.jpg"}},
  {"url":"http://plain.example/p","source":"plain.example","thumbnail":{"src":"https://imgs.search.brave.com/d.jpg"}}
]}''';
    expect(parseBraveImages(body), <FoundImage>[
      (
        thumbnail: Uri.parse('https://imgs.search.brave.com/a.jpg'),
        title: 'Cover of: Das Epicheirema',
        site: 'openlibrary.org',
        page: Uri.parse('https://openlibrary.org/books/OL1M'),
      ),
      // No source: the site falls back to the page's host.
      (
        thumbnail: Uri.parse('https://imgs.search.brave.com/c.jpg'),
        title: '',
        site: 'www.academia.edu',
        page: Uri.parse('https://www.academia.edu/1'),
      ),
      // A non-https page link is dropped; the picture stays.
      (
        thumbnail: Uri.parse('https://imgs.search.brave.com/d.jpg'),
        title: '',
        site: 'plain.example',
        page: null,
      ),
    ]);
  });

  test('a malformed or error body gives no images', () {
    expect(parseBraveImages('not json'), isEmpty);
    expect(parseBraveImages('{"error":"bad key"}'), isEmpty);
  });
}
