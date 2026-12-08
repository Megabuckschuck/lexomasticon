import 'package:flutter/material.dart';

/// A side page (Poetry Corner, Extras) above Home, with the same platform
/// transition and timing as the entry page.
class SideRoute extends MaterialPageRoute<void> {
  SideRoute({required super.builder, required Duration duration})
    : _duration = duration;

  final Duration _duration;

  @override
  Duration get transitionDuration => _duration;

  @override
  Duration get reverseTransitionDuration => _duration;
}
