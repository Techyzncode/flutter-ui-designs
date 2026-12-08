import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// LEDGER: a personal finance dashboard.
///
/// What you'll learn here:
///  • CustomPainter: drawing your own chart with Path, Paint and gradients
///  • Smooth curves with cubicTo (the "Bezier" trick most chart libraries use)
///  • A segmented toggle built from scratch
///  • Formatting money without any package

// ---------- Data ----------

class Txn {
  const Txn(this.title, this.category, this.amount, this.icon, this.color);
  final String title;
  final String category;
  final double amount; // negative = money out
  final IconData icon;
  final Color color;
}

const _txns = [
  Txn('Fiverr payout', 'Income', 420.00, Icons.work_rounded, Color(0xFF10B981)),
  Txn('Figma', 'Subscription', -15.00, Icons.design_services_rounded, Color(0xFF8B5CF6)),
  Txn('Zomato', 'Food', -12.40, Icons.restaurant_rounded, Color(0xFFF43F5E)),
  Txn('AWS', 'Cloud', -38.20, Icons.cloud_rounded, Color(0xFFF59E0B)),
  Txn('Metro card', 'Travel', -6.00, Icons.train_rounded, Color(0xFF0EA5E9)),
];

// Weekly and monthly spending points for the chart (any numbers work).
const _week = [32.0, 48.0, 27.0, 64.0, 51.0, 80.0, 58.0];
const _month = [120.0, 180.0, 150.0, 240.0, 210.0, 190.0, 260.0, 230.0, 300.0, 280.0];

/// 1234.5 → "1,234.50". A tiny formatter so we don't need the intl package.
String money(double value) {
  final fixed = value.abs().toStringAsFixed(2); // "1234.50"
  final parts = fixed.split('.'); // ["1234", "50"]
  // RegExp adds a comma before every group of 3 digits from the right.
  final whole = parts[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return '${value < 0 ? '-' : ''}\$$whole.${parts[1]}';
}

// ---------- Screen ----------

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  bool _monthly = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        title: const Text('Wallet', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: const [Padding(padding: EdgeInsets.only(right: Space.lg), child: Icon(Icons.notifications_none_rounded))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, Space.xxl),
        children: [
          const _BalanceCard(),
          const SizedBox(height: Space.xl),
          const _QuickActions(),
          const SizedBox(height: Space.xl),

          // ---- Spending chart card ----
          Container(
            padding: const EdgeInsets.all(Space.xl),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text('Spending', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    ),
                    _Segmented(
                      monthly: _monthly,
                      onChanged: (value) => setState(() => _monthly = value),
                    ),
                  ],
                ),
                const SizedBox(height: Space.lg),
                // TweenAnimationBuilder replays the "draw-in" animation on toggle
                // because the key changes from 'week' to 'month'.
                TweenAnimationBuilder<double>(
                  key: ValueKey(_monthly),
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, t, _) => SizedBox(
                    height: 160,
                    width: double.infinity,
                    // CustomPaint gives our painter a canvas of this size.
                    child: CustomPaint(painter: _LineChartPainter(_monthly ? _month : _week, t)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.xl),

          const Text('Recent', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: Space.md),
          for (final t in _txns) _TxnTile(txn: t),
        ],
      ),
    );
  }
}

// ---------- Widgets ----------

class _BalanceCard extends StatelessWidget {
  const _BalanceCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Space.xl),
      clipBehavior: Clip.antiAlias, // cut off the glow where the card ends
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(28),
      ),
      // Stack: a glowing orange circle sits behind the text, clipped by the card.
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -60,
            top: -70,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // RadialGradient: colour in the centre fading to transparent.
                gradient: RadialGradient(
                  colors: [AppColors.accent.withValues(alpha: 0.55), AppColors.accent.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total balance', style: TextStyle(color: Colors.white60)),
              const SizedBox(height: Space.xs),
              Text(
                money(12480.75),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: Space.lg),
              Row(
                // spaceBetween pushes the card number to the right edge.
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Flexible lets the pill shrink if the screen is narrow,
                  // instead of pushing the card number off the edge.
                  Flexible(
                    child: _Pill(
                      icon: Icons.arrow_upward_rounded,
                      text: '+12.4% this month',
                      color: const Color(0xFF34D399),
                    ),
                  ),
                  const SizedBox(width: Space.md),
                  const Text('•••• 4417', style: TextStyle(color: Colors.white60, letterSpacing: 1.5)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text, required this.color});
  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min, // shrink-wrap instead of filling the row
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          // Flexible + ellipsis: the label cuts to "+12.4% th…" instead of overflowing.
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    // A list of (icon, label) records. Records = lightweight tuples in Dart 3.
    const actions = [
      (Icons.north_east_rounded, 'Send'),
      (Icons.south_west_rounded, 'Receive'),
      (Icons.add_rounded, 'Top up'),
      (Icons.grid_view_rounded, 'More'),
    ];
    return Row(
      children: [
        for (final (icon, label) in actions)
          Expanded(
            child: Column(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Icon(icon, color: AppColors.ink),
                ),
                const SizedBox(height: Space.sm),
                Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              ],
            ),
          ),
      ],
    );
  }
}

/// A two-option toggle ("Week" / "Month") built from plain containers.
class _Segmented extends StatelessWidget {
  const _Segmented({required this.monthly, required this.onChanged});
  final bool monthly;
  final ValueChanged<bool> onChanged; // a function that receives a bool

  @override
  Widget build(BuildContext context) {
    Widget option(String label, bool value) {
      final selected = monthly == value;
      return GestureDetector(
        onTap: () => onChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? AppColors.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.muted,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: AppColors.paper, borderRadius: BorderRadius.circular(99)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [option('Week', false), option('Month', true)]),
    );
  }
}

class _TxnTile extends StatelessWidget {
  const _TxnTile({required this.txn});
  final Txn txn;

  @override
  Widget build(BuildContext context) {
    final income = txn.amount > 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: txn.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(txn.icon, color: txn.color),
          ),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(txn.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                Text(txn.category, style: const TextStyle(color: AppColors.muted)),
              ],
            ),
          ),
          Text(
            '${income ? '+' : ''}${money(txn.amount)}',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: income ? const Color(0xFF059669) : AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- The chart ----------

/// A CustomPainter draws directly on a canvas, like an HTML <canvas>.
/// Flutter calls paint() with the available size; we turn data into pixels.
class _LineChartPainter extends CustomPainter {
  _LineChartPainter(this.values, this.progress);
  final List<double> values;
  final double progress; // 0 → 1, used to animate the line "drawing in"

  @override
  void paint(Canvas canvas, Size size) {
    final maxV = values.reduce((a, b) => a > b ? a : b) * 1.15; // 15% headroom
    final stepX = size.width / (values.length - 1);

    // Convert each value into an (x, y) point. y = 0 is the TOP in Flutter,
    // so we flip it: big values → small y → higher on screen.
    final points = [
      for (var i = 0; i < values.length; i++)
        Offset(i * stepX, size.height - (values[i] / maxV) * size.height * progress),
    ];

    // ---- 1. Dashed-looking horizontal grid lines ----
    final grid = Paint()
      ..color = AppColors.line
      ..strokeWidth = 1;
    for (var i = 1; i <= 3; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    // ---- 2. Smooth line through the points ----
    // For each pair of points we draw a cubic Bezier curve whose two control
    // points sit halfway between them horizontally. Result: a soft wave.
    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      line.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    // ---- 3. Gradient fill under the line ----
    // Copy the line, then close it along the bottom edge to make an area.
    final area = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    final fill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.accent.withValues(alpha: 0.30), AppColors.accent.withValues(alpha: 0)],
      ).createShader(Offset.zero & size); // `&` builds a Rect from offset + size
    canvas.drawPath(area, fill);

    // ---- 4. The line itself ----
    canvas.drawPath(
      line,
      Paint()
        ..color = AppColors.accent
        ..style = PaintingStyle.stroke // outline only, no fill
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    // ---- 5. Highlight the last point with a ringed dot ----
    final last = points.last;
    canvas.drawCircle(last, 7, Paint()..color = Colors.white);
    canvas.drawCircle(last, 4.5, Paint()..color = AppColors.accent);
  }

  // Repaint only when the data or the animation value actually changed.
  @override
  bool shouldRepaint(_LineChartPainter old) => old.values != values || old.progress != progress;
}
