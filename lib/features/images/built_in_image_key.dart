import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The key built into the app: the Xcode build copies the `BRAVE_KEY=…` line
/// of the git-ignored `.env` at the repo root into this asset.
const String kBuiltInKeyAsset = 'assets/env/brave_key';

final RegExp _keyLine = RegExp(r'^\s*BRAVE_KEY\s*=\s*(.*)$', multiLine: true);
final RegExp _quotes = RegExp('^["\']|["\']\$');

/// The value of a `BRAVE_KEY=…` line (quotes stripped); '' when absent.
String parseBuiltInKey(String text) =>
    (_keyLine.firstMatch(text)?.group(1) ?? '').trim().replaceAll(_quotes, '');

/// The built-in key, or '' when the build had no `.env`. Never throws.
Future<String> loadBuiltInImageKey(AssetBundle bundle) async {
  try {
    return parseBuiltInKey(await bundle.loadString(kBuiltInKeyAsset));
  } catch (error) {
    debugPrint('No built-in image key: $error');
    return '';
  }
}
