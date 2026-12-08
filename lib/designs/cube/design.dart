import 'package:flutter/material.dart';

import '../../core/design_info.dart';
import 'cube_screen.dart';

final design = DesignInfo(
  title: 'Cube',
  subtitle: '3D cube onboarding',
  tags: ['PageController', 'Cube transform', 'Float animation'],
  icon: Icons.view_in_ar_rounded,
  colors: [Color(0xFFE8692E), Color(0xFFF59E0B)],
  order: 30,
  darkStatusBar: true,
  builder: (_) => const CubeScreen(),
);
