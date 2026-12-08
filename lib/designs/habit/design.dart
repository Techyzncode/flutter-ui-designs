import 'package:flutter/material.dart';

import '../../core/design_info.dart';
import 'habit_screen.dart';

final design = DesignInfo(
  title: 'Quest',
  subtitle: 'Gamified habit tracker',
  tags: ['State', 'TweenAnimationBuilder', 'XP bar'],
  icon: Icons.local_fire_department_rounded,
  colors: [Color(0xFF7C3AED), Color(0xFFF472B6)],
  order: 50,
  builder: (_) => const HabitScreen(),
);
