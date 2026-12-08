import 'dart:math' as math;

import 'package:flutter/material.dart';

/// ORBIT: a 3D album carousel with a spinning vinyl.
///
/// What you'll learn here:
///  • Real 3D in Flutter: Matrix4 with perspective (setEntry(3, 2, …)) + rotateY
///  • Placing cards on a circle with sin/cos, and sorting them by depth
///  • Drag to rotate, then "snap" to the nearest card with an AnimationController
///  • RotationTransition for a looping spin, AnimatedContainer for colour changes

// ---------- Data ----------

class Album {
  const Album(this.title, this.artist, this.colors, this.icon);
  final String title;
  final String artist;
  final List<Color> colors;
  final IconData icon;
}

const _albums = [
  Album('Night Drive', 'Neon Coast', [Color(0xFF7C3AED), Color(0xFFEC4899)], Icons.nightlight_round),
  Album('Low Orbit', 'Satellite', [Color(0xFF0EA5E9), Color(0xFF22D3EE)], Icons.public_rounded),
  Album('Sunburn', 'Golden Hour', [Color(0xFFF97316), Color(0xFFFACC15)], Icons.wb_sunny_rounded),
  Album('Deep Focus', 'Lo-Fi Lab', [Color(0xFF10B981), Color(0xFF84CC16)], Icons.headphones_rounded),
  Album('Static', 'Analog Kids', [Color(0xFFE11D48), Color(0xFFFB7185)], Icons.graphic_eq_rounded),
  Album('Afterglow', 'Midnight FM', [Color(0xFF6366F1), Color(0xFF38BDF8)], Icons.auto_awesome_rounded),
];

// ---------- Screen ----------

class OrbitScreen extends StatefulWidget {
  const OrbitScreen({super.key});

  @override
  State<OrbitScreen> createState() => _OrbitScreenState();
}

// TickerProviderStateMixin lets this State create AnimationControllers
// (it gives them a "ticker" that fires once per frame).
class _OrbitScreenState extends State<OrbitScreen> with TickerProviderStateMixin {
  static const _step = 2 * math.pi / 6; // angle between two neighbour cards

  double _angle = 0; // current rotation of the whole carousel, in radians
  bool _playing = false;

  late final AnimationController _snap = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  late final AnimationController _vinyl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3), // one full turn every 3 seconds
  );
  Animation<double>? _snapAnim;

  @override
  void initState() {
    super.initState();
    // Every frame of the snap animation, copy its value into _angle.
    _snap.addListener(() {
      if (_snapAnim != null) setState(() => _angle = _snapAnim!.value);
    });
  }

  @override
  void dispose() {
    _snap.dispose();
    _vinyl.dispose();
    super.dispose();
  }

  /// Index of the card closest to the front.
  int get _selected {
    final i = (-_angle / _step).round() % _albums.length;
    return i < 0 ? i + _albums.length : i;
  }

  void _snapToNearest() {
    final target = (_angle / _step).round() * _step; // nearest multiple of _step
    _snapAnim = Tween(begin: _angle, end: target)
        .animate(CurvedAnimation(parent: _snap, curve: Curves.easeOutBack));
    _snap.forward(from: 0);
  }

  void _togglePlay() {
    setState(() => _playing = !_playing);
    _playing ? _vinyl.repeat() : _vinyl.stop();
  }

  @override
  Widget build(BuildContext context) {
    final album = _albums[_selected];
    return Scaffold(
      // AnimatedContainer smoothly blends the background to the new album colour.
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [album.colors.first.withValues(alpha: 0.55), const Color(0xFF07070A)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 12),
              const Text('NOW PLAYING', style: TextStyle(color: Colors.white60, letterSpacing: 3, fontSize: 12)),
              const SizedBox(height: 8),

              // ---- The 3D carousel ----
              Expanded(
                flex: 5,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  // Dragging left/right spins the ring. 0.008 = sensitivity.
                  onHorizontalDragUpdate: (d) => setState(() => _angle += d.delta.dx * 0.008),
                  onHorizontalDragEnd: (_) => _snapToNearest(),
                  child: LayoutBuilder(builder: (context, box) => _buildRing(box.maxWidth)),
                ),
              ),

              // ---- Title (cross-fades when the album changes) ----
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Column(
                  key: ValueKey(album.title),
                  children: [
                    Text(album.title,
                        style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
                    Text(album.artist, style: const TextStyle(color: Colors.white70, fontSize: 15)),
                  ],
                ),
              ),

              // ---- Spinning vinyl peeking from the bottom ----
              Expanded(
                flex: 4,
                child: Stack(
                  alignment: Alignment.topCenter,
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: 24,
                      child: RotationTransition(turns: _vinyl, child: _Vinyl(colors: album.colors)),
                    ),
                    Positioned(
                      bottom: 18,
                      left: 24,
                      right: 24,
                      child: _Controls(playing: _playing, onPlay: _togglePlay, accent: album.colors.last),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Places every card on a circle and draws the far ones first.
  Widget _buildRing(double width) {
    final radius = width * 0.36;
    final cards = <({double z, Widget w})>[];
    for (var i = 0; i < _albums.length; i++) {
      final theta = _angle + i * _step; // this card's angle on the circle
      final x = math.sin(theta) * radius; // left/right position
      final z = math.cos(theta); // 1 = front, -1 = back
      final scale = 0.62 + 0.38 * ((z + 1) / 2);
      cards.add((
        z: z,
        w: Transform(
          alignment: Alignment.center,
          // setEntry(3, 2, 0.0012) adds perspective: far things look smaller.
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..multiply(Matrix4.translationValues(x, 0, 0)) // move left/right
            ..rotateY(theta) // face outwards from the centre
            ..multiply(Matrix4.diagonal3Values(scale, scale, 1)), // far = smaller
          child: Opacity(opacity: (0.35 + 0.65 * ((z + 1) / 2)).clamp(0.0, 1.0), child: _AlbumCard(album: _albums[i])),
        ),
      ));
    }
    // Painter's algorithm: draw back cards first, front card last (on top).
    cards.sort((a, b) => a.z.compareTo(b.z));
    return Stack(alignment: Alignment.center, children: [for (final c in cards) c.w]);
  }
}

// ---------- Widgets ----------

class _AlbumCard extends StatelessWidget {
  const _AlbumCard({required this.album});
  final Album album;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 190,
      height: 190,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(colors: album.colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
        boxShadow: [BoxShadow(color: album.colors.first.withValues(alpha: 0.5), blurRadius: 30, offset: const Offset(0, 16))],
      ),
      child: Stack(
        children: [
          Positioned(right: -18, bottom: -18, child: Icon(album.icon, size: 140, color: Colors.white.withValues(alpha: 0.25))),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(album.icon, color: Colors.white, size: 30),
                const Spacer(),
                Text(album.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                Text(album.artist, style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Vinyl extends StatelessWidget {
  const _Vinyl({required this.colors});
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 230,
      height: 230,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        // Repeating rings = the grooves of a record.
        gradient: RadialGradient(
          colors: [Color(0xFF1A1A1A), Color(0xFF0A0A0A), Color(0xFF1C1C1C), Color(0xFF0A0A0A)],
          stops: [0.0, 0.4, 0.7, 1.0],
        ),
        boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 30, offset: Offset(0, 10))],
      ),
      alignment: Alignment.center,
      child: Container(
        width: 78,
        height: 78,
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: colors)),
        alignment: Alignment.center,
        child: Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle)),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.playing, required this.onPlay, required this.accent});
  final bool playing;
  final VoidCallback onPlay;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Icon(Icons.shuffle_rounded, color: Colors.white70),
          const Icon(Icons.skip_previous_rounded, color: Colors.white, size: 30),
          GestureDetector(
            onTap: onPlay,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: accent.withValues(alpha: playing ? 0.8 : 0.3), blurRadius: playing ? 26 : 10)],
              ),
              child: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 34, color: Colors.black),
            ),
          ),
          const Icon(Icons.skip_next_rounded, color: Colors.white, size: 30),
          const Icon(Icons.favorite_border_rounded, color: Colors.white70),
        ],
      ),
    );
  }
}
