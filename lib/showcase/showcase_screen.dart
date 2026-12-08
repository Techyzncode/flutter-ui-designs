import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/design_info.dart';
import '../designs/registry.g.dart';
import '../theme/app_colors.dart';
import 'phone_frame.dart';

/// The big-screen showcase (laptops, tablets in landscape, the live demo site).
///
///  left  → the list of designs (pick one)
///  right → a 3D phone running the selected design, tilting with your mouse
///
/// What you'll learn here:
///  • MouseRegion + Matrix4 for a 3D tilt that follows the cursor
///  • AnimatedSwitcher with a custom 3D flip transition
///  • A slow, looping animated background with CustomPainter
///  • FittedBox to scale a fixed-size widget (the phone) to any window height
class ShowcaseScreen extends StatefulWidget {
  const ShowcaseScreen({super.key});

  @override
  State<ShowcaseScreen> createState() => _ShowcaseScreenState();
}

class _ShowcaseScreenState extends State<ShowcaseScreen> with TickerProviderStateMixin {
  int _selected = 0;
  Offset _tilt = Offset.zero; // where the mouse is, from -0.5 to 0.5

  // Drives the background blobs and the phone's gentle floating.
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat();

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  DesignInfo get _design => designs[_selected];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF09090B),
      body: Stack(
        children: [
          // ---- Layer 1: animated glow background ----
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _loop,
              builder: (context, _) => CustomPaint(
                painter: _BackgroundPainter(t: _loop.value, colors: _design.colors),
              ),
            ),
          ),
          // ---- Layer 2: content ----
          SafeArea(
            child: Row(
              children: [
                SizedBox(width: 440, child: _buildSidebar()),
                Expanded(child: _buildStage()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- sidebar
  Widget _buildSidebar() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(48, 48, 24, 40),
      children: [
        Row(
          children: [
            Container(width: 9, height: 9, decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle)),
            const SizedBox(width: 10),
            const Flexible(
              child: Text('TECHYZNCODE · FLUTTER UI LAB',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 2.4)),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const Text(
          'Flutter UI\nDesigns',
          style: TextStyle(color: Colors.white, fontSize: 64, height: 0.95, fontWeight: FontWeight.w900, letterSpacing: -2.5),
        ),
        const SizedBox(height: 14),
        Text(
          '${designs.length} screens · 0 packages · every widget explained in the code.',
          style: const TextStyle(color: Colors.white60, fontSize: 15, height: 1.5),
        ),
        const SizedBox(height: 28),
        for (final (i, d) in designs.indexed) ...[
          _DesignTile(
            design: d,
            number: i + 1,
            selected: i == _selected,
            onTap: () => setState(() => _selected = i),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 18),
        const Text('github.com/Techyzncode/flutter-ui-designs',
            style: TextStyle(color: Colors.white38, fontSize: 13, letterSpacing: 0.3)),
      ],
    );
  }

  // ---------------------------------------------------------------- stage
  Widget _buildStage() {
    return MouseRegion(
      // Convert the mouse position into -0.5 … 0.5 on each axis.
      onHover: (e) {
        final box = context.size;
        if (box == null) return;
        setState(() => _tilt = Offset(
              (e.localPosition.dx / (box.width - 440)).clamp(0.0, 1.0) - 0.5,
              (e.localPosition.dy / box.height).clamp(0.0, 1.0) - 0.5,
            ));
      },
      onExit: (_) => setState(() => _tilt = Offset.zero),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 8),
              // FittedBox shrinks the 414×868 phone to fit any window height.
              child: FittedBox(
                child: AnimatedBuilder(
                  animation: _loop,
                  builder: (context, child) {
                    final float = math.sin(_loop.value * 2 * math.pi * 3) * 8; // bob up/down
                    return TweenAnimationBuilder<Offset>(
                      tween: Tween(end: _tilt), // smooths the mouse movement
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                      builder: (context, tilt, child) => Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.0008)
                          ..multiply(Matrix4.translationValues(0, float, 0))
                          ..rotateX(-tilt.dy * 0.35)
                          ..rotateY(tilt.dx * 0.45),
                        child: child,
                      ),
                      child: child,
                    );
                  },
                  // Switching designs flips the phone in 3D.
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 650),
                    switchInCurve: Curves.easeOutBack,
                    transitionBuilder: (child, animation) => AnimatedBuilder(
                      animation: animation,
                      child: child,
                      builder: (context, child) => Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateY((1 - animation.value) * math.pi / 2),
                        child: Opacity(opacity: animation.value.clamp(0.0, 1.0), child: child),
                      ),
                    ),
                    child: PhoneFrame(
                      key: ValueKey(_design.title),
                      builder: _design.builder,
                      darkStatusBar: _design.darkStatusBar,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Caption under the phone: name + what you'll learn.
          Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: Column(
              children: [
                Text('${_design.title} · ${_design.subtitle}',
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final t in _design.tags)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Text(t, style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- widgets

class _DesignTile extends StatelessWidget {
  const _DesignTile({required this.design, required this.number, required this.selected, required this.onTap});
  final DesignInfo design;
  final int number;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(12),
          // The selected tile slides right a little and glows.
          transform: Matrix4.translationValues(selected ? 8 : 0, 0, 0),
          decoration: BoxDecoration(
            color: selected ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.02),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: selected ? design.colors.first : Colors.white12, width: selected ? 1.5 : 1),
            boxShadow: selected
                ? [BoxShadow(color: design.colors.first.withValues(alpha: 0.35), blurRadius: 24)]
                : const [],
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(colors: design.colors),
                ),
                child: Icon(design.icon, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(design.title,
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
                    Text(design.subtitle, style: const TextStyle(color: Colors.white54, fontSize: 13)),
                  ],
                ),
              ),
              Text(number.toString().padLeft(2, '0'),
                  style: TextStyle(color: selected ? Colors.white : Colors.white30, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Two big blurred blobs that drift slowly, in the selected design's colours.
class _BackgroundPainter extends CustomPainter {
  _BackgroundPainter({required this.t, required this.colors});
  final double t; // 0 → 1, loops
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final a = t * 2 * math.pi;
    void blob(Offset c, double r, Color color) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(colors: [color.withValues(alpha: 0.35), color.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }

    blob(Offset(size.width * (0.62 + 0.08 * math.cos(a)), size.height * (0.3 + 0.08 * math.sin(a))), size.height * 0.55, colors.first);
    blob(Offset(size.width * (0.85 + 0.06 * math.sin(a)), size.height * (0.8 + 0.06 * math.cos(a))), size.height * 0.45, colors.last);

    // A faint grid for that "lab" feel.
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 48) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += 48) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
  }

  @override
  bool shouldRepaint(_BackgroundPainter old) => old.t != t || old.colors != colors;
}
