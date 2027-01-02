import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:lexomasticon/core/design/json_readers.dart';

/// Where `tool/sync_corpus.dart` puts his root `.html` pages.
const String extrasAssetDir = 'assets/extras/';

/// The address his pages are shown under. Without one a page has no origin,
/// so `localStorage` throws and e.g. Sudoku's Start does nothing. `.invalid`
/// never resolves, and [offlineHtml] blocks the network anyway.
const String extrasOrigin = 'https://extras.lexomasticon.invalid/';

/// [asset]'s own address under [extrasOrigin].
String extraPageUrl(String asset) => '$extrasOrigin${asset.split('/').last}';

/// Only the page itself (and its in-page anchors) may load in the viewer.
bool staysOnPage(String url, String pageUrl) =>
    url.startsWith('about:') || url == pageUrl || url.startsWith('$pageUrl#');

/// Shows one bundled page; the app uses the iPad's web view, tests a fake.
typedef ExtraViewer = Widget Function(String asset);

/// His own menu page (`index.html` at the repo root, IMG_2249). Not shown as
/// a page: its cards give the other pages their title, line and colour.
const String extrasPortalAsset = '${extrasAssetDir}index.html';

/// One of his offline pages (e.g. the tennis ready reckoner).
class ExtraPage {
  const ExtraPage({
    required this.asset,
    required this.title,
    this.description,
    this.accent,
  });

  final String asset;
  final String title;

  /// The one-line description and edge colour from his menu page, if any.
  final String? description;
  final Color? accent;
}

/// One card on his menu page.
class PortalCard {
  const PortalCard({required this.title, this.description, this.accent});

  final String title;
  final String? description;
  final Color? accent;
}

final RegExp _cardTag = RegExp(
  r'<a\b([^>]*)>(.*?)</a>',
  caseSensitive: false,
  dotAll: true,
);
final RegExp _hrefAttr = RegExp(
  r'''href\s*=\s*["']([^"'#?]+)''',
  caseSensitive: false,
);
final RegExp _edgeColour = RegExp(
  r'border-left(?:-color)?\s*:[^;"}]*?(#[0-9a-fA-F]{6})\b',
  caseSensitive: false,
);
final RegExp _cardRule = RegExp(
  r'\.portal-card\s*\{([^}]*)\}',
  caseSensitive: false,
);
final RegExp _anyTag = RegExp(r'<[^>]*>');
final RegExp _spaces = RegExp(r'\s+');
final RegExp _pageStart = RegExp(
  r'<!doctype html|<html\b',
  caseSensitive: false,
);

RegExp _classDiv(String name) => RegExp(
  '<div[^>]*class\\s*=\\s*["\'][^"\']*\\b$name\\b[^>]*>(.*?)</div>',
  caseSensitive: false,
  dotAll: true,
);

final RegExp _cardTitle = _classDiv('card-title');
final RegExp _cardDesc = _classDiv('card-desc');

String _plain(String html) => html
    .replaceAll(_anyTag, ' ')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&amp;', '&')
    .replaceAll(_spaces, ' ')
    .trim();

/// The file name a link points at, as `tool/sync_corpus.dart` names it.
String _fileName(String path) =>
    path.split('/').last.replaceAll('%20', '-').replaceAll(' ', '-');

/// His menu page's cards by linked file name, in his order. A card with no
/// title is skipped; colour comes from the card, else the `.portal-card` rule.
Map<String, PortalCard> portalCards(String html) {
  final String? rule = _cardRule.firstMatch(html)?.group(1);
  final String? ruleHex = rule == null
      ? null
      : _edgeColour.firstMatch(rule)?.group(1);
  final Color? ruleEdge = ruleHex == null ? null : colorFromHex(ruleHex);
  final Map<String, PortalCard> cards = <String, PortalCard>{};
  for (final Match a in _cardTag.allMatches(html)) {
    final String attrs = a.group(1) ?? '';
    final String body = a.group(2) ?? '';
    final String? href = _hrefAttr.firstMatch(attrs)?.group(1);
    if (href == null) {
      continue;
    }
    final String title = _plain(_cardTitle.firstMatch(body)?.group(1) ?? '');
    if (title.isEmpty) {
      continue;
    }
    final String desc = _plain(_cardDesc.firstMatch(body)?.group(1) ?? '');
    final String? hex = _edgeColour.firstMatch(attrs)?.group(1);
    cards.putIfAbsent(
      _fileName(href),
      () => PortalCard(
        title: title,
        description: desc.isEmpty ? null : desc,
        accent: (hex == null ? null : colorFromHex(hex)) ?? ruleEdge,
      ),
    );
  }
  return cards;
}

/// A whole page, not a pasted piece of code (e.g. `flags-matrix-part-2`).
bool isExtraPage(String html) => _pageStart.hasMatch(html);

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

/// On the iPad a tapped cell keeps its pop-up (:hover/:focus) until another
/// clickable thing is tapped, and plain text isn't clickable. This makes
/// every element clickable (a no-op listener) so a tap on a year, a header
/// or the background takes the hover, and blurs whatever had focus.
const String extraTapOutside =
    '<style>html{-webkit-tap-highlight-color:transparent}</style>'
    '<script>(function(){'
    'function none(){}'
    "document.addEventListener('touchstart',function(e){"
    'var a=document.activeElement;'
    'if(a&&a!==document.body&&!a.contains(e.target)){a.blur();}'
    '},{capture:true,passive:true});'
    "document.addEventListener('DOMContentLoaded',function(){"
    "document.querySelectorAll('html, html *').forEach(function(el){"
    "el.addEventListener('click',none);});});"
    '})();</script>';

// At the start of a line: pasted text can mention a tag in a sentence.
final RegExp _documentStart = RegExp(
  r'^[ \t]*<(!doctype|html|head)\b',
  caseSensitive: false,
  multiLine: true,
);
final RegExp _doctype = RegExp(r'^\s*<!doctype[^>]*>', caseSensitive: false);

/// [source] with [extraContentPolicy] before everything but its doctype, so
/// the page stays offline whatever it holds, then [extraTapOutside]. Browsers
/// ignore a policy that comes after any page text, and put one that comes
/// first in the head. Text pasted above the page (an AI reply, a stray
/// "html") is dropped.
String offlineHtml(String source) {
  const String meta =
      '<meta http-equiv="Content-Security-Policy" '
      'content="$extraContentPolicy">$extraTapOutside';
  final int start = source.indexOf(_documentStart);
  final String html = start > 0 ? source.substring(start) : source;
  final int end = _doctype.firstMatch(html)?.end ?? 0;
  return html.replaceRange(end, end, meta);
}

/// Every bundled page: the ones on his menu page first, in his order, then
/// the rest by title. The menu page itself and code pieces are left out.
Future<List<ExtraPage>> loadExtraPages(AssetBundle bundle) async {
  final AssetManifest manifest = await AssetManifest.loadFromAssetBundle(
    bundle,
  );
  final List<String> assets = <String>[
    for (final String asset in manifest.listAssets())
      if (asset.startsWith(extrasAssetDir) &&
          asset.toLowerCase().endsWith('.html'))
        asset,
  ];
  final Map<String, PortalCard> cards = assets.contains(extrasPortalAsset)
      ? portalCards(await bundle.loadString(extrasPortalAsset))
      : const <String, PortalCard>{};
  final List<String> order = cards.keys.toList();
  final List<ExtraPage> pages = <ExtraPage>[];
  for (final String asset in assets) {
    if (asset == extrasPortalAsset) {
      continue;
    }
    final String html = await bundle.loadString(asset);
    if (!isExtraPage(html)) {
      continue;
    }
    final PortalCard? card = cards[asset.substring(extrasAssetDir.length)];
    pages.add(
      ExtraPage(
        asset: asset,
        title: card?.title ?? extraTitle(html, asset),
        description: card?.description,
        accent: card?.accent,
      ),
    );
  }
  int rank(ExtraPage p) {
    final int i = order.indexOf(p.asset.substring(extrasAssetDir.length));
    return i < 0 ? order.length : i;
  }

  pages.sort((a, b) {
    final int byMenu = rank(a).compareTo(rank(b));
    return byMenu != 0
        ? byMenu
        : a.title.toLowerCase().compareTo(b.title.toLowerCase());
  });
  return pages;
}
