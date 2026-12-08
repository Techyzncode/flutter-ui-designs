<div align="center">

# Flutter UI Designs by Techyzncode

**Premium Flutter screens you can copy into your app, with every widget explained in the code.**

[![Flutter](https://github.com/Techyzncode/flutter-ui-designs/actions/workflows/flutter.yml/badge.svg)](https://github.com/Techyzncode/flutter-ui-designs/actions/workflows/flutter.yml)
![Flutter](https://img.shields.io/badge/Flutter-stable-111111?logo=flutter&logoColor=white)
![Packages](https://img.shields.io/badge/dependencies-0-e8692e)

[**▶ Open the live demo**](https://techyzncode.github.io/flutter-ui-designs/) &nbsp;·&nbsp; [How this repo is built & hosted](docs/HOW-IT-WORKS.md) &nbsp;·&nbsp; [techyzncode.com](https://techyzncode.com)

</div>

---

## The designs

Open the [live demo](https://techyzncode.github.io/flutter-ui-designs/) **on a laptop**: every design runs inside a 3D phone that tilts with your mouse and flips when you switch. On a phone, you get the full-screen gallery.

| # | Design | Screen | What you'll learn |
|---|---|---|---|
| 01 | **Orbit** 🆕 | 3D album carousel | Real 3D with `Matrix4` + perspective, sin/cos ring layout, drag-to-spin with snap, spinning vinyl |
| 02 | **Holo** 🆕 | Tilt-to-shine 3D card | 3D tilt from drag, spring-back physics, holographic sheen, card flip |
| 03 | **Cube** 🆕 | 3D cube onboarding | `PageController.page` → cube rotation, float animation, animated dots |
| 04 | **Wander** | Travel booking home | `PageView` with peeking cards, animated chips, `Stack` + `Positioned` |
| 05 | **Quest** | Gamified habit tracker | Derived state (XP → level), `TweenAnimationBuilder`, `AnimatedSwitcher` |
| 06 | **Ledger** | Finance dashboard | `CustomPainter` Bézier chart with gradient fill, segmented toggle |
| 07 | **Glass** | Glassmorphism login | `BackdropFilter`, `Form` validation, loading button |
| ⭐ | **Showcase** | The 3D phone itself | `MouseRegion` tilt, 3D flip `AnimatedSwitcher`, nested `Navigator` + `MediaQuery` |

**Zero packages.** Everything is plain Flutter, so you can copy any folder into your project and it just works.

## How the code teaches

Every file follows the same pattern:

```dart
/// QUEST: a gamified habit tracker.          ← what this screen is
///
/// What you'll learn here:                   ← the concepts, up front
///  • TweenAnimationBuilder: animate a value whenever it changes
...
  // Expanded = "take all remaining horizontal space".
  // Without it, long text in a Row overflows with yellow stripes.   ← the WHY
  Expanded(child: ...)
```

Start with [`lib/main.dart`](lib/main.dart) → [`lib/gallery/gallery_screen.dart`](lib/gallery/gallery_screen.dart) → any design in [`lib/designs/`](lib/designs).

## Run it locally

```bash
git clone https://github.com/Techyzncode/flutter-ui-designs.git
cd flutter-ui-designs

flutter create .        # one time: generates android/, ios/, web/… folders
flutter run             # pick a phone, Chrome, or desktop
flutter test            # run the widget tests
```

> **Why `flutter create .`?** This repo only stores the code we wrote. The platform folders are generated boilerplate (thousands of lines), so we let Flutter create them. Your `lib/` and `test/` are never overwritten.

## Project layout

```
lib/
├── main.dart                     ← app entry; picks showcase (wide) or gallery (phone)
├── core/design_info.dart         ← what a design "card" contains
├── theme/app_colors.dart         ← brand colours + spacing scale
├── showcase/                     ← laptop view: sidebar + 3D phone frame
├── gallery/                      ← phone view: list of designs
└── designs/
    ├── registry.g.dart           ← GENERATED list of every design folder
    ├── orbit/  holo/  cube/      ← 3D designs
    └── travel/ habit/ finance/ login/
tool/generate_registry.dart       ← scans lib/designs/ and writes registry.g.dart
test/widget_test.dart             ← every design + showcase + interactions
.github/workflows/flutter.yml     ← analyze → test → build web → deploy to Pages
```

## Automation

```
push ──► generate registry ──► analyze ──► test ──► (main only) flutter build web ──► GitHub Pages
```

Every push is checked automatically. Every push to `main` re-deploys the [live demo](https://techyzncode.github.io/flutter-ui-designs/). The workflow is commented line by line, with a full walkthrough in [docs/HOW-IT-WORKS.md](docs/HOW-IT-WORKS.md).

## Add your own design (drop-in)

Every design is a **folder**. The gallery finds folders automatically:

```
lib/designs/
└── my_design/
    ├── my_design_screen.dart   ← your screen (any widget)
    └── design.dart             ← its card: title, colours, tags, order
```

```dart
// lib/designs/my_design/design.dart
final design = DesignInfo(
  title: 'Nova',
  subtitle: 'My crazy new screen',
  tags: ['Hero', 'Shaders'],
  icon: Icons.bolt_rounded,
  colors: [Color(0xFF22D3EE), Color(0xFF6366F1)],
  order: 80,                 // position in the gallery
  darkStatusBar: true,       // white clock in the phone frame
  builder: (_) => const MyDesignScreen(),
);
```

Then push. CI runs `dart run tool/generate_registry.dart`, which writes `lib/designs/registry.g.dart` with every folder. Your design appears in the gallery, inside the 3D phone, and gets its own widget test. Run that command locally too, to see it before pushing.

---

<div align="center">

Built by **[Techyzncode](https://techyzncode.com)**: full-stack, AI & system design, taught simply.<br/>
Need an app that looks like this? We build them → [techyzncode.com](https://techyzncode.com)

</div>
