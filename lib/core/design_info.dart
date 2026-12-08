import 'package:flutter/material.dart';

/// Everything the gallery needs to know about one design.
///
/// Each design folder has a `design.dart` that creates ONE of these:
///
///   lib/designs/<name>/design.dart  →  final design = DesignInfo(...);
///
/// `tool/generate_registry.dart` finds every such file and lists it in
/// `lib/designs/registry.g.dart`. So adding a design = adding a folder.
class DesignInfo {
  const DesignInfo({
    required this.title,
    required this.subtitle,
    required this.tags,
    required this.icon,
    required this.colors,
    required this.builder,
    this.order = 100,
    this.darkStatusBar = false,
  });

  final String title;
  final String subtitle;
  final List<String> tags; // what you'll learn in this file
  final IconData icon;
  final List<Color> colors; // two colours for previews and glows
  final WidgetBuilder builder; // builds the screen
  final int order; // position in the gallery (smaller = earlier)
  final bool darkStatusBar; // true → white clock/icons in the phone frame
}
