import 'package:flutter/foundation.dart';

/// Stable keys for widget tests. Literal-exempt by design.
abstract final class UiKeys {
  static const Key canopy = ValueKey<String>('canopy');
  static const Key flavourText = ValueKey<String>('flavourText');
  static const Key title = ValueKey<String>('title');
  static const Key tagline = ValueKey<String>('tagline');
  static const Key centerStage = ValueKey<String>('centerStage');
  static const Key searchBubble = ValueKey<String>('searchBubble');
  static const Key searchField = ValueKey<String>('searchField');
  static const Key searchNotice = ValueKey<String>('searchNotice');
  static const Key groundLayer = ValueKey<String>('groundLayer');
  static const Key homeAnchor = ValueKey<String>('homeAnchor');
  static const Key entryCounter = ValueKey<String>('entryCounter');

  static Key canopyLink(String id) => ValueKey<String>('canopyLink:$id');
}
