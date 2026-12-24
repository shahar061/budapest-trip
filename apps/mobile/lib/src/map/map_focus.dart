import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A place someone asked to see on the map. Each ask is its own object, so asking for the same place
/// again moves the map back to it.
class MapFocus {
  MapFocus(this.placeId);

  final String placeId;
}

/// The place the map tab should open on next. The tab clears it once it has moved there.
final mapFocusProvider = NotifierProvider<MapFocusNotifier, MapFocus?>(MapFocusNotifier.new);

class MapFocusNotifier extends Notifier<MapFocus?> {
  @override
  MapFocus? build() => null;

  void show(String placeId) => state = MapFocus(placeId);

  void done(MapFocus focus) {
    if (identical(state, focus)) state = null;
  }
}

/// Closes any open sheets and shows the place on the trip's מפה tab.
void showOnAppMap(BuildContext context, WidgetRef ref, {required String tripId, required String placeId}) {
  final router = GoRouter.of(context);
  ref.read(mapFocusProvider.notifier).show(placeId);
  // The place's sheet can sit over another one (a stop's). The screens themselves are pages.
  Navigator.of(context, rootNavigator: true).popUntil((route) => route.settings is Page);
  router.go('/t/$tripId/map');
}
