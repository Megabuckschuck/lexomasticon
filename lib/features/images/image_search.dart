import 'dart:convert';
import 'dart:io';

/// Finds pictures for a word on the web. Nothing is stored on the device.
abstract interface class ImageSearch {
  /// Image URLs, best first. Throws when the search can't be made.
  Future<List<Uri>> search(String query, {required int count});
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
  Future<List<Uri>> search(String query, {required int count}) async {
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

/// The thumbnail URLs in a Brave image-search response (Brave serves them
/// itself, so they load even when the original site blocks hot-linking).
/// Bad or missing items are skipped; a malformed body gives an empty list.
List<Uri> parseBraveImages(String body) {
  final Object? json;
  try {
    json = jsonDecode(body);
  } on FormatException {
    return const <Uri>[];
  }
  final Object? results = json is Map<String, Object?> ? json['results'] : null;
  if (results is! List<Object?>) {
    return const <Uri>[];
  }
  final List<Uri> out = <Uri>[];
  for (final Object? r in results) {
    final Object? thumb = r is Map<String, Object?> ? r['thumbnail'] : null;
    final Object? src = thumb is Map<String, Object?> ? thumb['src'] : null;
    final Uri? uri = src is String ? Uri.tryParse(src) : null;
    if (uri != null && uri.scheme == 'https') {
      out.add(uri);
    }
  }
  return out;
}
