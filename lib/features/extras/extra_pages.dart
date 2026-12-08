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
