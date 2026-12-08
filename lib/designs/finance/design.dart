import 'package:flutter/material.dart';

import '../../core/design_info.dart';
import 'finance_screen.dart';

final design = DesignInfo(
  title: 'Ledger',
  subtitle: 'Finance dashboard',
  tags: ['CustomPainter', 'Bézier chart', 'Segmented toggle'],
  icon: Icons.account_balance_wallet_rounded,
  colors: [Color(0xFF111111), Color(0xFFE8692E)],
  order: 60,
  builder: (_) => const FinanceScreen(),
);
