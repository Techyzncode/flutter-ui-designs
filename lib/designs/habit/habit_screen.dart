import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// QUEST: a gamified habit tracker (habits = quests, completing them gives XP).
///
/// What you'll learn here:
///  • Keeping state in a list of objects and deriving values from it (total XP, level)
///  • TweenAnimationBuilder: animate a value whenever it changes, with no controller
///  • AnimatedSwitcher: cross-fade between two widgets (the check icon)
///  • A SnackBar for instant feedback

// ---------- Data ----------

/// A mutable class: `done` changes when the user taps the habit.
class Habit {
  Habit(this.title, this.subtitle, this.icon, this.xp, this.color, {this.done = false});
  final String title;
  final String subtitle;
  final IconData icon;
  final int xp; // reward for completing it
  final Color color;
  bool done;
}

// ---------- Screen ----------

class HabitScreen extends StatefulWidget {
  const HabitScreen({super.key});

  @override
  State<HabitScreen> createState() => _HabitScreenState();
}

class _HabitScreenState extends State<HabitScreen> {
  static const _xpPerLevel = 500;
  static const _baseXp = 1180; // XP earned on previous days

  // The state of the screen: today's quests.
  final _habits = [
    Habit('Drink 2L water', 'Health · daily', Icons.water_drop_rounded, 20, const Color(0xFF0EA5E9), done: true),
    Habit('Read 20 pages', 'Mind · daily', Icons.menu_book_rounded, 40, const Color(0xFF7C3AED)),
    Habit('Code for 1 hour', 'Skill · daily', Icons.code_rounded, 60, const Color(0xFFE8692E)),
    Habit('10 min meditation', 'Calm · daily', Icons.self_improvement_rounded, 30, const Color(0xFF10B981)),
    Habit('Walk 6,000 steps', 'Body · daily', Icons.directions_walk_rounded, 30, const Color(0xFFF43F5E)),
  ];

  // ---- Derived values: computed from the state, never stored separately ----
  // A getter (`get`) looks like a field but runs code each time you read it.
  // Storing totalXp separately would risk it getting out of sync with _habits.
  int get _todayXp => _habits.where((h) => h.done).fold(0, (sum, h) => sum + h.xp);
  int get _totalXp => _baseXp + _todayXp;
  int get _level => _totalXp ~/ _xpPerLevel + 1; // ~/ = integer division
  double get _levelProgress => (_totalXp % _xpPerLevel) / _xpPerLevel; // 0.0 – 1.0
  int get _doneCount => _habits.where((h) => h.done).length;

  void _toggle(Habit habit) {
    setState(() => habit.done = !habit.done);
    if (habit.done) {
      // Hide any SnackBar that's still showing, then show the new one.
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar() // `..` (cascade) calls several methods on the same object
        ..showSnackBar(SnackBar(
          content: Text('+${habit.xp} XP · ${habit.title}'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.ink,
          duration: const Duration(milliseconds: 1200),
        ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        title: const Text('Today', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, Space.xxl),
        children: [
          _LevelCard(level: _level, progress: _levelProgress, totalXp: _totalXp, xpPerLevel: _xpPerLevel),
          const SizedBox(height: Space.xl),
          const _WeekStreak(),
          const SizedBox(height: Space.xl),
          Row(
            children: [
              // Expanded takes the free space (pushing the counter to the right)
              // and lets the title shrink with "…" on very narrow screens.
              const Expanded(
                child: Text(
                  'Daily quests',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ),
              Text('$_doneCount/${_habits.length} done', style: const TextStyle(color: AppColors.muted)),
            ],
          ),
          const SizedBox(height: Space.md),
          for (final habit in _habits) _HabitTile(habit: habit, onTap: () => _toggle(habit)),
        ],
      ),
    );
  }
}

// ---------- Widgets ----------

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.level,
    required this.progress,
    required this.totalXp,
    required this.xpPerLevel,
  });
  final int level;
  final double progress;
  final int totalXp;
  final int xpPerLevel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Space.xl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFFDB2777)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        // A coloured shadow (instead of grey) makes the card glow.
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withValues(alpha: 0.35),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '$level',
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: Space.md),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('LEVEL', style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 2)),
                    Text(
                      'Focused Explorer',
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.local_fire_department_rounded, color: Color(0xFFFDE68A), size: 30),
            ],
          ),
          const SizedBox(height: Space.xl),
          // TweenAnimationBuilder animates from the old `end` to the new `end`
          // every time `progress` changes. No AnimationController needed.
          TweenAnimationBuilder<double>(
            tween: Tween(end: progress),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 10,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                valueColor: const AlwaysStoppedAnimation(Colors.white),
              ),
            ),
          ),
          const SizedBox(height: Space.sm),
          Text(
            '${totalXp % xpPerLevel} / $xpPerLevel XP to level ${level + 1}',
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _WeekStreak extends StatelessWidget {
  const _WeekStreak();

  @override
  Widget build(BuildContext context) {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const doneUpTo = 4; // Mon–Thu done, Fri = today
    return Container(
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        // spaceBetween spreads the 7 days evenly across the width.
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < days.length; i++)
            Column(
              children: [
                Text(days[i], style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                const SizedBox(height: 6),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < doneUpTo ? AppColors.accent : (i == doneUpTo ? AppColors.ink : AppColors.paper),
                  ),
                  child: Icon(
                    i < doneUpTo ? Icons.check_rounded : Icons.circle,
                    size: i < doneUpTo ? 18 : 6,
                    color: i <= doneUpTo ? Colors.white : AppColors.line,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({required this.habit, required this.onTap});
  final Habit habit;
  final VoidCallback onTap; // VoidCallback = a function with no arguments

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.all(Space.md),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              // Done habits get a coloured border.
              border: Border.all(color: habit.done ? habit.color : AppColors.line, width: habit.done ? 2 : 1),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: habit.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(habit.icon, color: habit.color),
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          // Strike through finished quests.
                          decoration: habit.done ? TextDecoration.lineThrough : null,
                          color: habit.done ? AppColors.muted : AppColors.ink,
                        ),
                      ),
                      Text('${habit.subtitle} · +${habit.xp} XP', style: const TextStyle(color: AppColors.muted)),
                    ],
                  ),
                ),
                // AnimatedSwitcher fades between the empty circle and the check.
                // The `key` tells it the child is "different", which triggers the animation.
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                  child: habit.done
                      ? Icon(Icons.check_circle_rounded, key: const ValueKey('done'), color: habit.color, size: 30)
                      : const Icon(Icons.radio_button_unchecked_rounded,
                          key: ValueKey('todo'), color: AppColors.line, size: 30),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
