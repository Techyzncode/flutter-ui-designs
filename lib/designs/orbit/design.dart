import 'package:flutter/material.dart';

import '../../core/design_info.dart';
import 'orbit_screen.dart';

final design = DesignInfo(
  title: 'Orbit',
  subtitle: '3D album carousel',
  tags: ['Matrix4 3D', 'Drag + snap', 'Spinning vinyl'],
  icon: Icons.album_rounded,
  colors: [Color(0xFF7C3AED), Color(0xFFEC4899)],
  order: 10,
  darkStatusBar: true,
  builder: (_) => const OrbitScreen(),
);
