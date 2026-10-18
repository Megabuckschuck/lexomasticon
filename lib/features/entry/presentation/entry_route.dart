import 'package:flutter/material.dart';

import 'package:lexomasticon/features/corpus/domain/entry.dart';
import 'package:lexomasticon/features/entry/presentation/entry_page.dart';

/// Opens an entry's Standard page. A platform page route, so the iOS back
/// swipe returns home; the timing comes from the motion tokens.
class EntryRoute extends MaterialPageRoute<void> {
  EntryRoute({required this.entry, required Duration duration})
    : _duration = duration,
      super(builder: (_) => EntryPage(entry: entry));

  final Entry entry;
  final Duration _duration;

  @override
  Duration get transitionDuration => _duration;

  @override
  Duration get reverseTransitionDuration => _duration;
}
