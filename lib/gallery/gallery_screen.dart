import 'package:flutter/material.dart';

import '../designs/finance/finance_screen.dart';
import '../designs/habit/habit_screen.dart';
import '../designs/login/login_screen.dart';
import '../designs/travel/travel_screen.dart';
import '../theme/app_colors.dart';

/// A small data class describing one design in the gallery.
///
/// Keeping data (title, colours...) separate from UI (the card widget) means
/// adding a new design = adding ONE entry to the list below. No UI code changes.
class DesignEntry {
  const DesignEntry({
    required this.title,
    required this.subtitle,
    required this.tags,
    required this.icon,
    required this.colors,
    required this.builder,
  });

  final String title;
  final String subtitle;
  final List<String> tags;
  final IconData icon;
  final List<Color> colors; // two colours for the preview gradient
  final WidgetBuilder builder; // a function that builds the screen when tapped
}

/// The list of all designs. `final` (not const) because builders are closures.
final designs = <DesignEntry>[
  DesignEntry(
    title: 'Wander',
    subtitle: 'Travel booking home',
    tags: ['PageView', 'Chips', 'Hero cards'],
    icon: Icons.flight_takeoff_rounded,
    colors: [Color(0xFF0F766E), Color(0xFF5EEAD4)],
    builder: (_) => const TravelScreen(),
  ),
  DesignEntry(
    title: 'Quest',
    subtitle: 'Gamified habit tracker',
    tags: ['State', 'Animations', 'XP bar'],
    icon: Icons.local_fire_department_rounded,
    colors: [Color(0xFF7C3AED), Color(0xFFF472B6)],
    builder: (_) => const HabitScreen(),
  ),
  DesignEntry(
    title: 'Ledger',
    subtitle: 'Finance dashboard',
    tags: ['CustomPainter', 'Charts', 'Dark card'],
    icon: Icons.account_balance_wallet_rounded,
    colors: [Color(0xFF111111), Color(0xFF52525B)],
    builder: (_) => const FinanceScreen(),
  ),
  DesignEntry(
    title: 'Glass',
    subtitle: 'Glassmorphism login',
    tags: ['BackdropFilter', 'Form', 'Validation'],
    icon: Icons.lock_rounded,
    colors: [Color(0xFFE8692E), Color(0xFFFBBF24)],
    builder: (_) => const LoginScreen(),
  ),
];

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Scaffold = the basic page skeleton (background, app bar slot, body...).
    return Scaffold(
      // SafeArea pads the content away from the notch and the home bar.
      body: SafeArea(
        // Center + ConstrainedBox: on a wide laptop screen the content stays
        // a readable width (560px) instead of stretching edge to edge.
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            // ListView = a scrollable column. Use it whenever content might
            // be taller than the screen, otherwise you get overflow errors.
            child: ListView(
              padding: const EdgeInsets.fromLTRB(Space.xl, Space.xxl, Space.xl, Space.xxl),
              children: [
                const _Eyebrow(text: 'TECHYZNCODE'),
                const SizedBox(height: Space.lg), // SizedBox = empty space
                const Text(
                  'Flutter UI\nDesigns',
                  style: TextStyle(
                    fontSize: 48,
                    height: 1.0, // line height = 1 × font size → tight headline
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.5, // negative tracking looks premium on big text
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: Space.md),
                const Text(
                  'Tap a design to open it. Every widget is explained in the source code.',
                  style: TextStyle(fontSize: 15, color: AppColors.muted, height: 1.5),
                ),
                const SizedBox(height: Space.xxl),
                // The spread operator `...` inserts every card into this list.
                // `for` inside a list literal is called a "collection for".
                for (final (index, design) in designs.indexed) ...[
                  _DesignCard(design: design, number: index + 1),
                  const SizedBox(height: Space.lg),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small uppercase label with an orange dot, the brand's signature element.
/// The underscore `_` makes the class private to this file.
class _Eyebrow extends StatelessWidget {
  const _Eyebrow({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
        ),
        const SizedBox(width: Space.sm),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.4, // wide tracking for small caps labels
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}

class _DesignCard extends StatelessWidget {
  const _DesignCard({required this.design, required this.number});
  final DesignEntry design;
  final int number;

  @override
  Widget build(BuildContext context) {
    // Material + InkWell = a tappable surface with the ripple effect.
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias, // clip the ripple to the rounded corners
      child: InkWell(
        // Navigator.push puts a new screen on top of the current one.
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: design.builder)),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.all(Space.md),
          child: Row(
            children: [
              // ---- Gradient preview tile ----
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    colors: design.colors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Icon(design.icon, color: Colors.white, size: 36),
              ),
              const SizedBox(width: Space.lg),
              // Expanded = "take all remaining horizontal space".
              // Without it, long text in a Row overflows with yellow stripes.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, // left-align text
                  children: [
                    Text(
                      // padLeft(2, '0') turns 1 into "01".
                      number.toString().padLeft(2, '0'),
                      style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      design.title,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.ink),
                    ),
                    Text(design.subtitle, style: const TextStyle(color: AppColors.muted)),
                    const SizedBox(height: Space.sm),
                    // Wrap = like Row, but moves children to the next line if needed.
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [for (final tag in design.tags) _Tag(tag)],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_outward_rounded, color: AppColors.ink),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(99), // huge radius = pill shape
      ),
      child: Text(label, style: const TextStyle(fontSize: 11, color: AppColors.ink)),
    );
  }
}
