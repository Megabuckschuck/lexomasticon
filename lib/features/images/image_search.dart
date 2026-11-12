import 'dart:convert';
import 'dart:io';

/// One picture for a word: Brave's thumbnail and the page it comes from,
/// so the reader sees the tie-in and can visit the source. [title] may be
/// empty; [page] is null when Brave gives no usable link.
typedef FoundImage = ({Uri thumbnail, String title, String site, Uri? page});

/// Finds pictures for a word on the web. Nothing is stored on the device.
abstract interface class ImageSearch {
  /// Pictures, best first. Throws when the search can't be made.
  Future<List<FoundImage>> search(String query, {required int count});
}

/// Brave Search API image search. [apiKey] is the client's own key, saved
/// on the iPad from the Design Panel.
class BraveImageSearch implements ImageSearch {
  BraveImageSearch(this.apiKey, {HttpClient Function()? client})
    : _client = client ?? HttpClient.new;

  static final Uri endpoint = Uri.parse(
    'https://api.search.brave.com/res/v1/images/search',
  );
  static const Duration timeout = Duration(seconds: 10);

  final String apiKey;
  final HttpClient Function() _client;

  @override
  Future<List<FoundImage>> search(String query, {required int count}) async {
    final HttpClient client = _client()..connectionTimeout = timeout;
    try {
      final HttpClientRequest request = await client.getUrl(
        endpoint.replace(
          queryParameters: <String, String>{
            'q': query,
            'count': '$count',
            'safesearch': 'strict',
          },
        ),
      );
      request.headers
        ..set(HttpHeaders.acceptHeader, 'application/json')
        ..set('X-Subscription-Token', apiKey);
      final HttpClientResponse response = await request.close().timeout(
        timeout,
      );
      final String body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(timeout);
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('Brave image search: ${response.statusCode}');
      }
      return parseBraveImages(body).take(count).toList();
    } finally {
      client.close();
    }
  }
}

/// The pictures in a Brave image-search response: the thumbnail (Brave
/// serves it itself, so it loads even when the original site blocks
/// hot-linking), the page title, the site name and the page link.
/// Items without an https thumbnail are skipped; a malformed body gives an
/// empty list.
List<FoundImage> parseBraveImages(String body) {
  final Object? json;
  try {
    json = jsonDecode(body);
  } on FormatException {
    return const <FoundImage>[];
  }
  final Object? results = json is Map<String, Object?> ? json['results'] : null;
  if (results is! List<Object?>) {
    return const <FoundImage>[];
  }
  final List<FoundImage> out = <FoundImage>[];
  for (final Object? r in results) {
    if (r is! Map<String, Object?>) {
      continue;
    }
    final Object? thumb = r['thumbnail'];
    final Object? src = thumb is Map<String, Object?> ? thumb['src'] : null;
    final Uri? uri = src is String ? Uri.tryParse(src) : null;
    if (uri == null || uri.scheme != 'https') {
      continue;
    }
    final Object? url = r['url'];
    final Uri? page = url is String ? Uri.tryParse(url) : null;
    final Uri? link = page != null && page.isScheme('https') ? page : null;
    final Object? source = r['source'];
    final String site = source is String && source.trim().isNotEmpty
        ? source.trim()
        : link?.host ?? '';
    final Object? title = r['title'];
    out.add((
      thumbnail: uri,
      title: title is String ? title.trim() : '',
      site: site,
      page: link,
    ));
  }
  return out;
}
