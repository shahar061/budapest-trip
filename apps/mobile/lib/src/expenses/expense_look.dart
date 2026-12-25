import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n.dart';
import '../theme.dart';

/// Each expense category's color and icon.
({Color bg, Color fg, IconData icon}) expenseLook(ExpenseCategory c) => switch (c) {
  ExpenseCategory.food => (bg: Sunset.coral, fg: Colors.white, icon: Icons.restaurant_rounded),
  ExpenseCategory.attractions => (bg: Sunset.violet, fg: Colors.white, icon: Icons.account_balance_rounded),
  ExpenseCategory.transport => (bg: const Color(0xFF2B5BD7), fg: Colors.white, icon: Icons.directions_transit_rounded),
  ExpenseCategory.shopping => (bg: Sunset.sun, fg: Sunset.ink, icon: Icons.shopping_bag_rounded),
  ExpenseCategory.lodging => (bg: Sunset.mint, fg: Colors.white, icon: Icons.hotel_rounded),
  ExpenseCategory.other => (bg: Sunset.ink, fg: Colors.white, icon: Icons.receipt_rounded),
};

class ExpenseBadge extends StatelessWidget {
  const ExpenseBadge({super.key, required this.category, this.size = 40});

  final ExpenseCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (:bg, :fg, :icon) = expenseLook(category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(size * 0.36)),
      child: Icon(icon, color: fg, size: size * 0.55),
    );
  }
}

/// Payer chip colors by the member's position on the trip.
const payerTints = [(bg: Sunset.coralTint, fg: Sunset.coralInk), (bg: Sunset.violetTint, fg: Sunset.violet)];

class PayerDot extends StatelessWidget {
  const PayerDot({super.key, required this.name, required this.index, this.size = 30});

  final String name;
  final int index;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tint = payerTints[index % payerTints.length];
    return Tooltip(
      message: context.l10n.expPaidBy(name),
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: tint.bg,
        child: Text(
          name.characters.firstOrNull ?? '?',
          style: TextStyle(color: tint.fg, fontWeight: FontWeight.w800, fontSize: size * 0.42),
        ),
      ),
    );
  }
}
