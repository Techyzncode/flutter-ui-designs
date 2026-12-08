# How this repo is built, tested and hosted

## The big picture

```
 you push code
      │
      ▼
 ┌──────────── job: test ────────────┐
 │ install Flutter (cached)          │
 │ flutter create .  (web folder)    │
 │ flutter analyze   (lint)          │
 │ flutter test      (widget tests)  │
 └───────────────┬───────────────────┘
                 │ passed? and branch == main?
                 ▼
 ┌──────── job: build-web ───────────┐
 │ flutter build web --base-href …   │
 │ upload build/web as an artifact   │
 └───────────────┬───────────────────┘
                 ▼
 ┌────────── job: deploy ────────────┐
 │ actions/deploy-pages              │──► techyzncode.github.io/flutter-ui-designs/
 └───────────────────────────────────┘
```

Three jobs chained with `needs:`. If the tests fail, nothing gets deployed, so the live demo is never broken.

## Line-by-line: the important bits

### Installing Flutter

```yaml
- uses: subosito/flutter-action@v2
  with:
    channel: stable   # latest stable Flutter
    cache: true       # GitHub saves the SDK; next runs skip the 700 MB download
```

### Why `flutter create .` in CI?

A normal Flutter project has `android/`, `ios/`, `web/`, `windows/`… folders full of generated code. We don't commit them: they're noise for learners, and Flutter can regenerate them any time. `flutter create .` adds only what's missing and **never overwrites** existing files such as `lib/` or `test/`.

### `flutter analyze --no-fatal-infos`

The analyzer reports three levels: **error**, **warning**, **info** (style hints like "prefer const"). We fail the build on errors and warnings, but not on style hints, so new Flutter versions adding a hint can't break the pipeline.

### `--base-href`

```yaml
run: flutter build web --release --base-href /${{ github.event.repository.name }}/
```

GitHub Pages serves this project at `…github.io/flutter-ui-designs/`, not at the domain root. Flutter needs to know that sub-path, otherwise it looks for `main.dart.js` at `/main.dart.js` and you get a blank page. `github.event.repository.name` fills in the repo name automatically, so it still works if you fork and rename.

### `if: github.ref == 'refs/heads/main'`

Pull requests and feature branches get tested but **not deployed**. Only `main` is "production".

### Permissions

```yaml
permissions:
  contents: read
  pages: write      # upload to Pages
  id-token: write   # prove the upload came from this repo
```

## Widget tests explained

```dart
tester.view.physicalSize = const Size(1170, 2532);   // iPhone-sized screen
tester.view.devicePixelRatio = 3.0;
```

The default test screen is 800×600. Testing at a real phone size catches the classic *"RenderFlex overflowed"* bug that only appears on narrow screens.

```dart
for (final design in designs) {
  testWidgets('${design.title} screen opens', ...);
}
```

Because the gallery is **data-driven**, the tests loop over the same list. Add a design → it's automatically tested.

## Fork it and host your own

1. Fork → *Settings → Pages → Source:* **GitHub Actions**.
2. Push any change to `main` (or *Actions → Flutter → Run workflow*).
3. Open `https://<you>.github.io/flutter-ui-designs/`.
