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

| # | Design | Screen | What you'll learn |
|---|---|---|---|
| 01 | **Wander** | Travel booking home | `PageView` with peeking cards, animated chips, `Stack` + `Positioned`, page dots |
| 02 | **Quest** | Gamified habit tracker | State in a list, derived values (XP → level), `TweenAnimationBuilder`, `AnimatedSwitcher`, `SnackBar` |
| 03 | **Ledger** | Finance dashboard | **`CustomPainter`** line chart with Bézier curves + gradient fill, a custom segmented toggle |
| 04 | **Glass** | Glassmorphism login | `BackdropFilter` blur, `Form` validation, show/hide password, loading button |

**Zero packages.** Everything is plain Flutter, so you can copy any single file into your project and it just works.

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
├── main.dart                     ← app entry: theme + first screen
├── theme/app_colors.dart         ← brand colours + spacing scale (one source of truth)
├── gallery/gallery_screen.dart   ← home: list of designs (data-driven)
└── designs/
    ├── travel/travel_screen.dart
    ├── habit/habit_screen.dart
    ├── finance/finance_screen.dart
    └── login/login_screen.dart
test/widget_test.dart             ← opens every screen + tests interactions
.github/workflows/flutter.yml     ← analyze → test → build web → deploy to Pages
```

## Automation

```
push ──► analyze ──► test ──► (main only) flutter build web ──► GitHub Pages
```

Every push is checked automatically. Every push to `main` re-deploys the [live demo](https://techyzncode.github.io/flutter-ui-designs/). The workflow is commented line by line, with a full walkthrough in [docs/HOW-IT-WORKS.md](docs/HOW-IT-WORKS.md).

## Add your own design (3 steps)

1. Create `lib/designs/<name>/<name>_screen.dart` with a widget.
2. Add one `DesignEntry(...)` to the `designs` list in `gallery_screen.dart`.
3. Push. Tests run, and the live demo updates.

---

<div align="center">

Built by **[Techyzncode](https://techyzncode.com)**: full-stack, AI & system design, taught simply.<br/>
Need an app that looks like this? We build them → [techyzncode.com](https://techyzncode.com)

</div>
