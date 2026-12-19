import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../theme.dart';

/// Each category's colors and icon, shared by the pool cards, the map pins and the add sheet.
({Color bg, Color fg, IconData icon}) categoryLook(PlaceCategory c) => switch (c) {
  PlaceCategory.food => (bg: Sunset.coral, fg: Colors.white, icon: Icons.restaurant_rounded),
  PlaceCategory.baths => (bg: Sunset.violet, fg: Colors.white, icon: Icons.hot_tub_rounded),
  PlaceCategory.sight => (bg: Sunset.violet, fg: Colors.white, icon: Icons.account_balance_rounded),
  PlaceCategory.market => (bg: Sunset.sun, fg: Sunset.ink, icon: Icons.storefront_rounded),
  PlaceCategory.shopping => (bg: Sunset.sun, fg: Sunset.ink, icon: Icons.shopping_bag_rounded),
  PlaceCategory.nightlife => (bg: Sunset.ink, fg: Sunset.sun, icon: Icons.local_bar_rounded),
  PlaceCategory.other => (bg: Sunset.coralTint, fg: Sunset.coralInk, icon: Icons.place_rounded),
};

/// A pill that toggles, in the app's chip style.
class PillChip extends StatelessWidget {
  const PillChip({super.key, required this.label, required this.selected, required this.onTap, this.icon});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    avatar: icon == null ? null : Icon(icon, size: 18, color: selected ? Colors.white : Sunset.ink),
    label: Text(label),
    selected: selected,
    onSelected: (_) => onTap(),
    showCheckmark: false,
    selectedColor: Sunset.ink,
    backgroundColor: Colors.white,
    side: BorderSide.none,
    shape: const StadiumBorder(),
    labelStyle: TextStyle(fontWeight: FontWeight.w600, color: selected ? Colors.white : Sunset.ink),
  );
}

/// The app's filled text field look.
InputDecoration fieldDecoration(String hint, {Widget? prefixIcon, Widget? suffixIcon}) => InputDecoration(
  hintText: hint,
  prefixIcon: prefixIcon,
  suffixIcon: suffixIcon,
  filled: true,
  fillColor: Colors.white,
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
);
