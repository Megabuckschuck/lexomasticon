import 'package:flutter/material.dart';

import 'package:lexomasticon/features/entry/presentation/entry_page.dart';

/// The one entry page above home; it shows the trail's current word. A
/// platform page route, so the iOS back swipe returns home; the timing comes
/// from the motion tokens.
class EntryRoute extends MaterialPageRoute<void> {
  EntryRoute({required Duration duration})
    : _duration = duration,
      super(builder: (_) => const EntryPage());

  final Duration _duration;

  @override
  Duration get transitionDuration => _duration;

  @override
  Duration get reverseTransitionDuration => _duration;
}
