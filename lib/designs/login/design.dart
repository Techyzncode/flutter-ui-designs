import 'package:flutter/material.dart';

import '../../core/design_info.dart';
import 'login_screen.dart';

final design = DesignInfo(
  title: 'Glass',
  subtitle: 'Glassmorphism login',
  tags: ['BackdropFilter', 'Form validation', 'Loading button'],
  icon: Icons.lock_rounded,
  colors: [Color(0xFFE8692E), Color(0xFF8B5CF6)],
  order: 70,
  darkStatusBar: true,
  builder: (_) => const LoginScreen(),
);
