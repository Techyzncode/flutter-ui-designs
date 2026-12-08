// Every Flutter app starts here. `main()` is the first function Dart runs.
import 'package:flutter/material.dart';

import 'gallery/gallery_screen.dart';
import 'showcase/showcase_screen.dart';
import 'theme/app_colors.dart';

// runApp() takes a widget and makes it fill the screen.
// The arrow `=>` is short for `{ return ...; }`.
void main() => runApp(const TechyzncodeUiApp());

/// The root widget. "Stateless" because nothing in it ever changes after it's built.
class TechyzncodeUiApp extends StatelessWidget {
  // `super.key` passes an optional Key up to the parent class.
  const TechyzncodeUiApp({super.key});

  // build() describes what this widget looks like. Flutter calls it whenever needed.
  @override
  Widget build(BuildContext context) {
    // MaterialApp sets up navigation, theme, text direction, etc. for the whole app.
    return MaterialApp(
      title: 'Flutter UI Designs · Techyzncode', // browser tab title on web
      debugShowCheckedModeBanner: false, // hide the red "DEBUG" ribbon
      theme: ThemeData(
        useMaterial3: true,
        // fromSeed() generates a full, harmonious palette from ONE colour.
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.accent),
        scaffoldBackgroundColor: AppColors.paper,
      ),
      home: const HomeSwitcher(),
    );
  }
}

/// Picks the right home screen for the window size.
///
/// LayoutBuilder tells us how much space we have. It rebuilds automatically
/// when you resize the browser window, so the layout switches live.
class HomeSwitcher extends StatelessWidget {
  const HomeSwitcher({super.key});

  static const wideBreakpoint = 1000.0; // laptops & big tablets

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= wideBreakpoint
          ? const ShowcaseScreen() // 3D phone showcase
          : const GalleryScreen(), // simple list for phones
    );
  }
}
