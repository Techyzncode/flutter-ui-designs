import 'package:flutter/material.dart';

import '../../core/design_info.dart';
import 'holo_screen.dart';

final design = DesignInfo(
  title: 'Holo',
  subtitle: 'Tilt-to-shine 3D card',
  tags: ['3D tilt', 'Spring physics', 'Card flip'],
  icon: Icons.credit_card_rounded,
  colors: [Color(0xFF6366F1), Color(0xFF22D3EE)],
  order: 20,
  darkStatusBar: true,
  builder: (_) => const HoloScreen(),
);
