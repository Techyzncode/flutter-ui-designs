import 'dart:math' as math;

import 'package:flutter/material.dart';

/// HOLO: a 3D holographic membership card you can tilt and flip.
///
/// What you'll learn here:
///  • Tilting a widget in 3D from a drag (rotateX / rotateY + perspective)
///  • A "spring back" animation when you let go
///  • A moving holographic sheen: a gradient whose direction follows the tilt
///  • Flipping a card: show the front until 90°, then the (mirrored) back

class HoloScreen extends StatefulWidget {
  const HoloScreen({super.key});

  @override
  State<HoloScreen> createState() => _HoloScreenState();
}

class _HoloScreenState extends State<HoloScreen> with TickerProviderStateMixin {
  Offset _tilt = Offset.zero; // x → rotateY, y → rotateX (radians)

  // Springs the tilt back to flat when the finger lifts.
  late final AnimationController _release = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  Animation<Offset>? _releaseAnim;

  // 0 = front, 1 = back.
  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void initState() {
    super.initState();
    _release.addListener(() {
      if (_releaseAnim != null) setState(() => _tilt = _releaseAnim!.value);
    });
  }

  @override
  void dispose() {
    _release.dispose();
    _flip.dispose();
    super.dispose();
  }

  void _onDrag(DragUpdateDetails d) {
    _release.stop();
    setState(() {
      // clamp keeps the card from tilting too far (0.45 rad ≈ 26°).
      _tilt = Offset(
        (_tilt.dx + d.delta.dx * 0.01).clamp(-0.45, 0.45),
        (_tilt.dy - d.delta.dy * 0.01).clamp(-0.45, 0.45),
      );
    });
  }

  void _onRelease(DragEndDetails _) {
    // elasticOut overshoots a little, like a real spring.
    _releaseAnim = Tween(begin: _tilt, end: Offset.zero)
        .animate(CurvedAnimation(parent: _release, curve: Curves.elasticOut));
    _release.forward(from: 0);
  }

  void _toggleFlip() => _flip.isCompleted || _flip.velocity > 0 ? _flip.reverse() : _flip.forward();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07070A),
      body: Stack(
        children: [
          // Two soft colour glows behind everything.
          const Positioned(top: -80, left: -60, child: _Glow(color: Color(0xFF8B5CF6), size: 300)),
          const Positioned(bottom: -60, right: -80, child: _Glow(color: Color(0xFF22D3EE), size: 280)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  const Text('MEMBERSHIP', style: TextStyle(color: Colors.white54, letterSpacing: 3, fontSize: 12)),
                  const SizedBox(height: 6),
                  const Text('Your Pro card',
                      style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.8)),
                  const SizedBox(height: 4),
                  const Text('Drag to tilt · tap to flip', style: TextStyle(color: Colors.white60)),
                  Expanded(
                    child: Center(
                      child: GestureDetector(
                        onPanUpdate: _onDrag,
                        onPanEnd: _onRelease,
                        onTap: _toggleFlip,
                        child: AnimatedBuilder(
                          animation: _flip,
                          builder: (context, _) => _buildCard(),
                        ),
                      ),
                    ),
                  ),
                  const _Perks(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard() {
    final flipAngle = _flip.value * math.pi; // 0 → 180°
    final showBack = flipAngle > math.pi / 2;
    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.0015) // perspective
      ..rotateX(_tilt.dy)
      ..rotateY(_tilt.dx + flipAngle);
    return Transform(
      alignment: Alignment.center,
      transform: matrix,
      // The back is drawn mirrored, so un-mirror it with another rotateY(π).
      child: showBack
          ? Transform(alignment: Alignment.center, transform: Matrix4.rotationY(math.pi), child: const _CardBack())
          : _CardFront(tilt: _tilt),
    );
  }
}

// ---------- Card faces ----------

class _CardFront extends StatelessWidget {
  const _CardFront({required this.tilt});
  final Offset tilt;

  @override
  Widget build(BuildContext context) {
    // The sheen's direction follows the tilt, so the rainbow "moves".
    final shine = Alignment(tilt.dx * 2.2, tilt.dy * -2.2);
    return _CardShell(
      gradient: const LinearGradient(
        colors: [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF0F172A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      overlay: LinearGradient(
        begin: Alignment(-1 - shine.x, -1 - shine.y),
        end: Alignment(1 - shine.x, 1 - shine.y),
        colors: [
          Colors.transparent,
          const Color(0xFFF0ABFC).withValues(alpha: 0.35),
          const Color(0xFF67E8F9).withValues(alpha: 0.35),
          const Color(0xFFFDE68A).withValues(alpha: 0.30),
          Colors.transparent,
        ],
        stops: const [0.2, 0.4, 0.5, 0.6, 0.8],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('TECHYZNCODE',
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, letterSpacing: 2)),
              ),
              Icon(Icons.contactless_rounded, color: Colors.white70),
            ],
          ),
          Spacer(),
          _Chip(),
          SizedBox(height: 10),
          // FittedBox.scaleDown: shrink the number if it's too wide, never wrap it.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text('5412  ••••  ••••  4417',
                style: TextStyle(color: Colors.white, fontSize: 19, letterSpacing: 2, fontWeight: FontWeight.w600)),
          ),
          SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text('ABHISHEK TYAGI',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white70, letterSpacing: 1.5)),
              ),
              Text('PRO', style: TextStyle(color: Color(0xFFFDE68A), fontWeight: FontWeight.w900, fontSize: 18)),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardBack extends StatelessWidget {
  const _CardBack();

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      gradient: const LinearGradient(colors: [Color(0xFF0F172A), Color(0xFF312E81)]),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 26),
          Container(height: 42, color: Colors.black), // magnetic stripe
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(child: Container(height: 34, color: Colors.white.withValues(alpha: 0.85))),
                Container(
                  width: 60,
                  height: 34,
                  color: Colors.white,
                  alignment: Alignment.center,
                  child: const Text('***', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text('Member since 2026 · techyzncode.com', style: TextStyle(color: Colors.white60, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

/// Shared card shape: size, rounded corners, shadow, optional sheen overlay.
class _CardShell extends StatelessWidget {
  const _CardShell({required this.gradient, required this.child, this.overlay, this.padding = const EdgeInsets.all(22)});
  final Gradient gradient;
  final Gradient? overlay;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      height: 200,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: gradient,
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        boxShadow: [BoxShadow(color: const Color(0xFF8B5CF6).withValues(alpha: 0.45), blurRadius: 40, offset: const Offset(0, 20))],
      ),
      // foregroundDecoration paints ON TOP of the child: perfect for the sheen.
      foregroundDecoration: overlay == null ? null : BoxDecoration(gradient: overlay),
      padding: padding,
      child: child,
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 32,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: const LinearGradient(colors: [Color(0xFFFDE68A), Color(0xFFD97706)]),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color.withValues(alpha: 0.45), color.withValues(alpha: 0)]),
      ),
    );
  }
}

class _Perks extends StatelessWidget {
  const _Perks();

  @override
  Widget build(BuildContext context) {
    const perks = [
      (Icons.bolt_rounded, 'Priority builds', 'Your projects jump the queue'),
      (Icons.school_rounded, 'All courses', 'Every roadmap and live class'),
      (Icons.workspace_premium_rounded, 'Certificates', 'Verified on your profile'),
    ];
    return Column(
      children: [
        for (final (icon, title, sub) in perks)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Row(
              children: [
                Icon(icon, color: const Color(0xFFC4B5FD)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                      Text(sub, style: const TextStyle(color: Colors.white54, fontSize: 12.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
