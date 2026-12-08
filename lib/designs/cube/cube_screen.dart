import 'dart:math' as math;

import 'package:flutter/material.dart';

/// CUBE: onboarding where pages turn like the faces of a 3D cube.
///
/// What you'll learn here:
///  • Reading PageController.page (a double like 1.37) while the user swipes
///  • Turning that value into a 3D rotation → the cube effect
///  • A looping "float" animation with AnimationController.repeat(reverse: true)
///  • Animated page dots and a button whose label changes on the last page

class _Page {
  const _Page(this.title, this.body, this.icon, this.colors);
  final String title;
  final String body;
  final IconData icon;
  final List<Color> colors;
}

const _pages = [
  _Page('Learn by building', 'Real projects, not just theory. Ship something on day one.',
      Icons.rocket_launch_rounded, [Color(0xFFE8692E), Color(0xFFF59E0B)]),
  _Page('Code with AI', 'Pair with AI the right way: prompts, reviews and fewer bugs.',
      Icons.auto_awesome_rounded, [Color(0xFF7C3AED), Color(0xFFEC4899)]),
  _Page('Get hired', 'Build a portfolio that companies actually click on.',
      Icons.workspace_premium_rounded, [Color(0xFF0EA5E9), Color(0xFF10B981)]),
];

class CubeScreen extends StatefulWidget {
  const CubeScreen({super.key});

  @override
  State<CubeScreen> createState() => _CubeScreenState();
}

class _CubeScreenState extends State<CubeScreen> with SingleTickerProviderStateMixin {
  final _controller = PageController();
  int _index = 0;

  // Gently moves the big icon up and down forever.
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    _float.dispose();
    super.dispose();
  }

  /// The current scroll position as a double (0.0, 0.5, 1.0 …).
  /// Before the PageView is laid out, .page isn't available yet, so fall back.
  double get _page =>
      _controller.hasClients && _controller.position.haveDimensions ? _controller.page ?? 0 : _index.toDouble();

  void _next() {
    if (_index == _pages.length - 1) {
      _controller.animateToPage(0, duration: const Duration(milliseconds: 900), curve: Curves.easeInOutCubic);
    } else {
      _controller.nextPage(duration: const Duration(milliseconds: 600), curve: Curves.easeInOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final last = _index == _pages.length - 1;
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0B),
      body: SafeArea(
        child: Column(
          children: [
            // ---- Top bar ----
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Row(
                children: [
                  const Text('TECHYZNCODE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, letterSpacing: 2)),
                  const Spacer(),
                  TextButton(
                    onPressed: () => _controller.animateToPage(_pages.length - 1,
                        duration: const Duration(milliseconds: 700), curve: Curves.easeInOutCubic),
                    child: const Text('Skip', style: TextStyle(color: Colors.white60)),
                  ),
                ],
              ),
            ),

            // ---- The cube ----
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => AnimatedBuilder(
                  // Rebuild every time the scroll position changes.
                  animation: _controller,
                  builder: (context, child) {
                    // delta: 0 = this page is centred, 1 = one page to the left, -1 = right.
                    final delta = (_page - i).clamp(-1.0, 1.0);
                    return Transform(
                      // Hinge on the edge that touches the neighbouring face.
                      alignment: delta > 0 ? Alignment.centerRight : Alignment.centerLeft,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(-delta * math.pi / 2),
                      child: child,
                    );
                  },
                  child: _Face(page: _pages[i], float: _float),
                ),
              ),
            ),

            // ---- Dots + button ----
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: Row(
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(right: 6),
                      width: i == _index ? 28 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _index ? _pages[_index].colors.first : Colors.white24,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  const Spacer(),
                  GestureDetector(
                    onTap: _next,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: EdgeInsets.symmetric(horizontal: last ? 26 : 20, vertical: 16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: _pages[_index].colors),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: _pages[_index].colors.first.withValues(alpha: 0.5), blurRadius: 20)],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(last ? 'Get started' : 'Next',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One face of the cube.
class _Face extends StatelessWidget {
  const _Face({required this.page, required this.float});
  final _Page page;
  final Animation<double> float;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          colors: [page.colors.first.withValues(alpha: 0.28), const Color(0xFF151517)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Center(
              // The float value goes 0 → 1 → 0; turn it into -10px … +10px.
              child: AnimatedBuilder(
                animation: float,
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, (float.value - 0.5) * 20),
                  child: child,
                ),
                child: _Orb(page: page),
              ),
            ),
          ),
          Text(page.title,
              style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.8)),
          const SizedBox(height: 8),
          Text(page.body, style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.45)),
        ],
      ),
    );
  }
}

/// Glowing gradient orb with the page icon, tilted for a 3D feel.
class _Orb extends StatelessWidget {
  const _Orb({required this.page});
  final _Page page;

  @override
  Widget build(BuildContext context) {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.002)
        ..rotateX(0.35)
        ..rotateZ(-0.2),
      child: Container(
        width: 170,
        height: 170,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(46),
          gradient: LinearGradient(colors: page.colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
          boxShadow: [
            BoxShadow(color: page.colors.first.withValues(alpha: 0.6), blurRadius: 50, offset: const Offset(0, 24)),
          ],
        ),
        child: Icon(page.icon, size: 84, color: Colors.white),
      ),
    );
  }
}
