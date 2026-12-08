import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// WANDER: a travel booking home screen.
///
/// What you'll learn here:
///  • StatefulWidget + setState() for selectable category chips
///  • PageView with viewportFraction to show "peeking" cards
///  • Stack + Positioned to layer text on top of a card
///  • Building a fake "photo" with gradients and icons (no image files needed)

// ---------- Data ----------

class Destination {
  const Destination(this.name, this.country, this.price, this.rating, this.colors, this.icon);
  final String name;
  final String country;
  final int price; // per person, in USD
  final double rating;
  final List<Color> colors;
  final IconData icon;
}

const _destinations = [
  Destination('Kyoto', 'Japan', 1290, 4.9, [Color(0xFFBE123C), Color(0xFFFDA4AF)], Icons.temple_buddhist_rounded),
  Destination('Santorini', 'Greece', 1540, 4.8, [Color(0xFF1D4ED8), Color(0xFF93C5FD)], Icons.sailing_rounded),
  Destination('Ladakh', 'India', 690, 4.9, [Color(0xFF92400E), Color(0xFFFCD34D)], Icons.landscape_rounded),
  Destination('Bali', 'Indonesia', 880, 4.7, [Color(0xFF047857), Color(0xFF6EE7B7)], Icons.beach_access_rounded),
];

const _categories = ['All', 'Beaches', 'Mountains', 'Cities', 'Culture'];

// ---------- Screen ----------

/// Stateful because the selected chip and the current card page can change.
class TravelScreen extends StatefulWidget {
  const TravelScreen({super.key});

  // A StatefulWidget only creates its State object; the State holds the data.
  @override
  State<TravelScreen> createState() => _TravelScreenState();
}

class _TravelScreenState extends State<TravelScreen> {
  int _selectedCategory = 0; // which chip is active
  int _page = 0; // which destination card is centred

  // viewportFraction 0.82 → each page takes 82% of the width, so the
  // next card "peeks" in from the right, hinting that you can swipe.
  final _pageController = PageController(viewportFraction: 0.82);

  // Controllers hold resources; always dispose them when the screen closes.
  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: AppColors.paper, surfaceTintColor: Colors.transparent),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Space.xxl),
        children: [
          // ---- Greeting ----
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: Space.xl),
            child: Text(
              'Where to\nnext?',
              style: TextStyle(fontSize: 40, height: 1.05, fontWeight: FontWeight.w800, letterSpacing: -1.2),
            ),
          ),
          const SizedBox(height: Space.xl),

          // ---- Search bar ----
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.xl),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search destinations',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: Container(
                  margin: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.tune_rounded, color: Colors.white, size: 20),
                ),
                filled: true,
                fillColor: Colors.white,
                // Same border for every state = a clean, flat input.
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: AppColors.line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: AppColors.line),
                ),
              ),
            ),
          ),
          const SizedBox(height: Space.xl),

          // ---- Category chips (horizontal scroll) ----
          SizedBox(
            height: 40, // a horizontal ListView needs a fixed height
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: Space.xl),
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: Space.sm),
              // itemBuilder is called lazily, only for chips that are visible.
              itemBuilder: (context, i) {
                final selected = i == _selectedCategory;
                return GestureDetector(
                  // setState() tells Flutter "data changed, call build() again".
                  onTap: () => setState(() => _selectedCategory = i),
                  // AnimatedContainer animates between old and new colours for free.
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? AppColors.ink : Colors.white,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: selected ? AppColors.ink : AppColors.line),
                    ),
                    child: Text(
                      _categories[i],
                      style: TextStyle(
                        color: selected ? Colors.white : AppColors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: Space.xl),

          // ---- Featured destinations (swipeable cards) ----
          SizedBox(
            height: 340,
            child: PageView.builder(
              controller: _pageController,
              itemCount: _destinations.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) => _DestinationCard(
                destination: _destinations[i],
                active: i == _page, // the centred card is full size
              ),
            ),
          ),
          const SizedBox(height: Space.md),

          // ---- Page indicator dots ----
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _destinations.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _page ? 22 : 7, // active dot stretches into a pill
                  height: 7,
                  decoration: BoxDecoration(
                    color: i == _page ? AppColors.ink : AppColors.line,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Space.xxl),

          // ---- Popular trips list ----
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: Space.xl),
            child: Text('Popular trips', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: Space.md),
          for (final d in _destinations.reversed) _TripTile(destination: d),
        ],
      ),
    );
  }
}

// ---------- Widgets ----------

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({required this.destination, required this.active});
  final Destination destination;
  final bool active;

  @override
  Widget build(BuildContext context) {
    // AnimatedPadding shrinks inactive cards a little: a subtle depth effect.
    return AnimatedPadding(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: EdgeInsets.symmetric(horizontal: Space.sm, vertical: active ? 0 : 18),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
            colors: destination.colors,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        // Stack lets children overlap. Positioned pins a child to an edge.
        child: Stack(
          children: [
            // Huge faded icon = our stand-in for a photo.
            Positioned(
              right: -30,
              top: 20,
              child: Icon(destination.icon, size: 220, color: Colors.white.withValues(alpha: 0.25)),
            ),
            // Rating badge, top-left.
            Positioned(
              left: Space.lg,
              top: Space.lg,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 16, color: AppColors.accent),
                    const SizedBox(width: 4),
                    Text('${destination.rating}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
            // Name, country and price, bottom.
            Positioned(
              left: Space.xl,
              right: Space.xl,
              bottom: Space.xl,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(destination.country, style: const TextStyle(color: Colors.white70)),
                        Text(
                          destination.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(16)),
                    child: Text(
                      '\$${destination.price}', // \$ prints a literal dollar sign
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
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

class _TripTile extends StatelessWidget {
  const _TripTile({required this.destination});
  final Destination destination;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.md),
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(colors: destination.colors),
            ),
            child: Icon(destination.icon, color: Colors.white),
          ),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${destination.name} · 6 days',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                Text(
                  'Flights + hotel · ${destination.country}',
                  style: const TextStyle(color: AppColors.muted),
                ),
              ],
            ),
          ),
          Text('\$${destination.price}', style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
