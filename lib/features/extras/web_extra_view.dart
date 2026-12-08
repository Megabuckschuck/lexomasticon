import 'package:flutter/widgets.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/extras/extra_pages.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// The app's [ExtraViewer]: the page from the app bundle in the iPad's own
/// web view, kept offline by [offlineHtml] (no network loads) and by
/// refusing every navigation away from it.
Widget webExtraViewer(String asset) => WebExtraView(asset: asset);

class WebExtraView extends StatefulWidget {
  const WebExtraView({super.key, required this.asset});

  final String asset;

  @override
  State<WebExtraView> createState() => _WebExtraViewState();
}

class _WebExtraViewState extends State<WebExtraView> {
  // His pages may use scripts for their taps; the policy keeps them local.
  final WebViewController _controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setNavigationDelegate(
      NavigationDelegate(
        // The page itself is about:blank; in-page anchors stay on it.
        onNavigationRequest: (NavigationRequest r) => r.url.startsWith('about:')
            ? NavigationDecision.navigate
            : NavigationDecision.prevent,
      ),
    );
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.setBackgroundColor(context.design.colors.background);
    if (!_loaded) {
      _loaded = true;
      DefaultAssetBundle.of(context)
          .loadString(widget.asset)
          .then((String html) => _controller.loadHtmlString(offlineHtml(html)));
    }
  }

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _controller);
}
