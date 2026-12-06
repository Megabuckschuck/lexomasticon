import 'package:flutter/material.dart';

import 'package:lexomasticon/features/poetry/presentation/poetry_page.dart';

/// Poetry Corner above Home, with the same platform transition and timing
/// as the entry page.
class PoetryRoute extends MaterialPageRoute<void> {
  PoetryRoute({required Duration duration})
    : _duration = duration,
      super(builder: (_) => const PoetryPage());

  final Duration _duration;

  @override
  Duration get transitionDuration => _duration;

  @override
  Duration get reverseTransitionDuration => _duration;
}
