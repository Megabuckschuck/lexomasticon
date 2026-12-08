import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Where `tool/sync_corpus.dart` puts his root `.html` pages.
const String extrasAssetDir = 'assets/extras/';

/// Shows one bundled page; the app uses the iPad's web view, tests a fake.
typedef ExtraViewer = Widget Function(String asset);

/// One of his offline pages (e.g. the tennis ready reckoner).
class ExtraPage {
  const ExtraPage({required this.asset, required this.title});

  final String asset;
  final String title;
}

final RegExp _titleTag = RegExp(
  r'<title[^>]*>([^<]*)</title>',
  caseSensitive: false,
);

/// The page's own `<title>`, else its file name without `.html` or dashes.
String extraTitle(String html, String asset) {
  final String? own = _titleTag
      .firstMatch(html)
      ?.group(1)
      ?.replaceAll('&amp;', '&')
      .trim();
  if (own != null && own.isNotEmpty) {
    return own;
  }
  final String file = asset.split('/').last;
  return file
      .replaceFirst(RegExp(r'\.html$', caseSensitive: false), '')
      .replaceAll('-', ' ');
}

/// Nothing from the network: inline styles and scripts, data: images and
/// fonts only; no fetch, frames, forms or external links.
const String extraContentPolicy =
    "default-src 'none'; style-src 'unsafe-inline'; "
    "script-src 'unsafe-inline'; img-src data:; font-src data:; "
    "media-src data:; form-action 'none'; base-uri 'none'";

final RegExp _headTag = RegExp(r'<head\b[^>]*>', caseSensitive: false);

/// [html] with [extraContentPolicy] as the first thing in its head, so the
/// page stays offline whatever it links to. A page with no `<head>` gets
/// the policy in front.
String offlineHtml(String html) {
  const String meta =
      '<meta http-equiv="Content-Security-Policy" '
      'content="$extraContentPolicy">';
  final Match? head = _headTag.firstMatch(html);
  return head == null
      ? '$meta$html'
      : html.replaceRange(head.end, head.end, meta);
}

/// Every bundled page, sorted by title.
Future<List<ExtraPage>> loadExtraPages(AssetBundle bundle) async {
  final AssetManifest manifest = await AssetManifest.loadFromAssetBundle(
    bundle,
  );
  final List<ExtraPage> pages = <ExtraPage>[
    for (final String asset in manifest.listAssets())
      if (asset.startsWith(extrasAssetDir) &&
          asset.toLowerCase().endsWith('.html'))
        ExtraPage(
          asset: asset,
          title: extraTitle(await bundle.loadString(asset), asset),
        ),
  ];
  pages.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
  return pages;
}
