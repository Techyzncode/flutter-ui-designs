import 'package:flutter/material.dart';

import '../../core/design_info.dart';
import 'travel_screen.dart';

final design = DesignInfo(
  title: 'Wander',
  subtitle: 'Travel booking home',
  tags: ['PageView', 'Chips', 'Stack + Positioned'],
  icon: Icons.flight_takeoff_rounded,
  colors: [Color(0xFF0F766E), Color(0xFF5EEAD4)],
  order: 40,
  builder: (_) => const TravelScreen(),
);
