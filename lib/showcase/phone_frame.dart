import 'package:flutter/material.dart';

/// A realistic phone mock-up that runs a real screen inside it.
///
/// The trick: we give the child its own MediaQuery (size 390×844, plus the
/// notch and home-bar insets) and its own Navigator + ScaffoldMessenger, so
/// the design behaves exactly as it would on a phone, even on a laptop.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({
    super.key,
    required this.builder,
    this.darkStatusBar = false,
  });

  static const screen = Size(390, 844); // iPhone 14 logical size
  static const bezel = 12.0;
  static const size = Size(414, 868); // screen + bezel on every side

  final WidgetBuilder builder;
  final bool darkStatusBar; // true → white status-bar text

  @override
  Widget build(BuildContext context) {
    final statusColor = darkStatusBar ? Colors.white : Colors.black;
    return Container(
      width: size.width,
      height: size.height,
      padding: const EdgeInsets.all(bezel),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0B0C),
        borderRadius: BorderRadius.circular(66),
        border: Border.all(color: const Color(0xFF3B3B40), width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0x66000000), blurRadius: 60, offset: Offset(0, 40)),
          BoxShadow(color: Color(0x33E8692E), blurRadius: 120, spreadRadius: -20),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(54),
        child: Stack(
          children: [
            // ---- The real app screen ----
            Positioned.fill(
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  size: screen,
                  padding: const EdgeInsets.only(top: 54, bottom: 30),
                  viewPadding: const EdgeInsets.only(top: 54, bottom: 30),
                ),
                child: ScaffoldMessenger(
                  // A private Navigator: pushes and back buttons stay inside the phone.
                  child: Navigator(
                    onGenerateRoute: (_) => MaterialPageRoute(builder: builder),
                  ),
                ),
              ),
            ),
            // ---- Status bar: time + icons ----
            Positioned(
              top: 17,
              left: 38,
              right: 30,
              child: IgnorePointer(
                child: Row(
                  children: [
                    Text('9:41', style: TextStyle(color: statusColor, fontWeight: FontWeight.w700, fontSize: 15)),
                    const Spacer(),
                    Icon(Icons.signal_cellular_alt_rounded, size: 16, color: statusColor),
                    const SizedBox(width: 4),
                    Icon(Icons.wifi_rounded, size: 16, color: statusColor),
                    const SizedBox(width: 4),
                    Icon(Icons.battery_full_rounded, size: 18, color: statusColor),
                  ],
                ),
              ),
            ),
            // ---- Dynamic Island ----
            Positioned(
              top: 11,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Center(
                  child: Container(
                    width: 122,
                    height: 35,
                    decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ),
            ),
            // ---- Home indicator ----
            Positioned(
              bottom: 8,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Center(
                  child: Container(
                    width: 134,
                    height: 5,
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
