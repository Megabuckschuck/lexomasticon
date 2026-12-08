import 'package:flutter/widgets.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// The app's [ExtraViewer]: the page from the app bundle in the iPad's own
/// web view. Links that would leave the bundle are blocked, so it stays
/// offline.
Widget webExtraViewer(String asset) => WebExtraView(asset: asset);

class WebExtraView extends StatefulWidget {
  const WebExtraView({super.key, required this.asset});

  final String asset;

  @override
  State<WebExtraView> createState() => _WebExtraViewState();
}

class _WebExtraViewState extends State<WebExtraView> {
  // His pages may use scripts for their taps; they only run from the bundle.
  late final WebViewController _controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: (NavigationRequest r) =>
            r.url.startsWith('file:') || r.url.startsWith('about:')
            ? NavigationDecision.navigate
            : NavigationDecision.prevent,
      ),
    )
    ..loadFlutterAsset(widget.asset);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.setBackgroundColor(context.design.colors.background);
  }

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _controller);
}
