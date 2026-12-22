import 'package:material_ui/material_ui.dart';

import '../shell/trip_shell.dart' show navBarHeight;
import '../theme.dart';

/// Lays a floating button that says what it adds over a tab's [child], above the bottom bar.
/// It steps aside while the keyboard is up.
class WithAddButton extends StatefulWidget {
  const WithAddButton({super.key, required this.label, required this.onPressed, required this.child});

  /// How much a list under the button adds at its end, so its last row can scroll clear of it.
  static const clearance = 180.0;

  final String label;
  final VoidCallback onPressed;
  final Widget child;

  @override
  State<WithAddButton> createState() => _WithAddButtonState();
}

class _WithAddButtonState extends State<WithAddButton> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The keyboard came or went.
  @override
  void didChangeMetrics() => setState(() {});

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      widget.child,
      // The shell's scaffold has already used up the keyboard's inset, so ask the view itself.
      if (View.of(context).viewInsets.bottom == 0)
        PositionedDirectional(
          end: 20,
          // The shell's bar floats over its tabs, which don't see its height in their padding.
          bottom: MediaQuery.paddingOf(context).bottom + navBarHeight + 16,
          child: FloatingActionButton.extended(
            // Two tabs can be alive at once; a shared hero tag would clash.
            heroTag: null,
            backgroundColor: Sunset.coralInk,
            foregroundColor: Colors.white,
            shape: const StadiumBorder(),
            onPressed: widget.onPressed,
            icon: const Icon(Icons.add_rounded),
            label: Text(widget.label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ),
    ],
  );
}
