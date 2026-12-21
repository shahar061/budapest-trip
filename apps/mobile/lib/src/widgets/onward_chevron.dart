import 'package:material_ui/material_ui.dart';

/// The "opens more" chevron at a row's end: pointing left in Hebrew, right in English.
class OnwardChevron extends StatelessWidget {
  const OnwardChevron({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) =>
      Icon(Directionality.of(context) == TextDirection.rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, color: color);
}
