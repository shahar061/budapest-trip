import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// The white sheet that invitations, reports and blocks open in.
Future<T?> showSafetySheet<T>(BuildContext context, Widget child) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  backgroundColor: Colors.white,
  builder: (c) => SafeArea(
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(c).bottom),
      child: child,
    ),
  ),
);

const sheetTitle = TextStyle(fontSize: 24, height: 1.25, fontWeight: FontWeight.w800);

/// An icon and what it says, one of a few under a sheet's title.
class SheetLine extends StatelessWidget {
  const SheetLine(this.icon, this.text, {super.key, this.color = Sunset.violet});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: color),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 15, height: 1.45))),
      ],
    ),
  );
}

/// The main button, with a spinner while [busy].
class MainButton extends StatelessWidget {
  const MainButton({super.key, required this.label, required this.onTap, this.busy = false});

  final String label;
  final VoidCallback? onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: busy ? null : onTap,
    style: FilledButton.styleFrom(backgroundColor: Sunset.coralInk),
    child: busy ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5)) : Text(label, textAlign: TextAlign.center),
  );
}

/// The quieter one next to it.
class PlainButton extends StatelessWidget {
  const PlainButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onTap,
    style: OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(52),
      backgroundColor: Colors.white,
      foregroundColor: Sunset.ink,
      side: const BorderSide(color: Sunset.line, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: const TextStyle(fontFamily: 'Rubik', fontSize: 16, fontWeight: FontWeight.w700),
    ),
    child: Text(label, textAlign: TextAlign.center),
  );
}

class SheetError extends StatelessWidget {
  const SheetError(this.text, {super.key});

  final String? text;

  @override
  Widget build(BuildContext context) => text == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(text!, style: const TextStyle(color: Sunset.coralInk, fontWeight: FontWeight.w600)),
        );
}
