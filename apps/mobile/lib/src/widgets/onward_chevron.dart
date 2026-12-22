import 'package:material_ui/material_ui.dart';

/// The "opens more" chevron at a row's end: pointing left in Hebrew, right in English.
class OnwardChevron extends StatelessWidget {
  const OnwardChevron({super.key, this.color});

  final Color? color;

  // The icon mirrors itself in Hebrew; picking the left one there would turn it back.
  @override
  Widget build(BuildContext context) => Icon(Icons.chevron_right_rounded, color: color);
}
