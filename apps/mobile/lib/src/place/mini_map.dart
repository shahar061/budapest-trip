import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../map/map_canvas.dart' show mapStyleUrl;
import '../theme.dart';

/// The small map in a place's sheet. Tests swap the native map out.
final miniMapProvider = Provider<Widget Function(double lat, double lng)>(
  (ref) =>
      (lat, lng) => _MiniMap(lat: lat, lng: lng),
);

/// One pin, no gestures: a picture of where the place is. Tapping it is handled by the sheet.
class _MiniMap extends StatelessWidget {
  const _MiniMap({required this.lat, required this.lng});

  final double lat;
  final double lng;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: MapLibreMap(
      styleString: mapStyleUrl,
      initialCameraPosition: CameraPosition(target: LatLng(lat, lng), zoom: 15),
      onMapCreated: (_) {},
      onStyleLoadedCallback: () {},
      compassEnabled: false,
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
      scrollGesturesEnabled: false,
      zoomGesturesEnabled: false,
      attributionButtonPosition: AttributionButtonPosition.bottomRight,
    ),
  );
}

/// The pin drawn over the map's centre, so it shows even before the style loads.
class CenterPin extends StatelessWidget {
  const CenterPin({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 30,
    height: 30,
    decoration: BoxDecoration(
      color: Sunset.coral,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 4),
      boxShadow: const [BoxShadow(color: Color(0x551B1036), blurRadius: 10, offset: Offset(0, 3))],
    ),
  );
}

/// Full-screen map with a fixed pin in the middle: drag the map until the pin sits on the place.
/// Resolves to the point, or null when closed.
Future<LatLng?> pickPointOnMap(BuildContext context, {required double lat, required double lng}) =>
    Navigator.of(context).push<LatLng>(
      MaterialPageRoute(
        builder: (_) => _PinPicker(lat: lat, lng: lng),
      ),
    );

class _PinPicker extends StatefulWidget {
  const _PinPicker({required this.lat, required this.lng});

  final double lat;
  final double lng;

  @override
  State<_PinPicker> createState() => _PinPickerState();
}

class _PinPickerState extends State<_PinPicker> {
  MapLibreMapController? _map;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      body: Stack(
        children: [
          MapLibreMap(
            styleString: mapStyleUrl,
            initialCameraPosition: CameraPosition(target: LatLng(widget.lat, widget.lng), zoom: 16),
            trackCameraPosition: true,
            onMapCreated: (m) => _map = m,
            compassEnabled: false,
            rotateGesturesEnabled: false,
            tiltGesturesEnabled: false,
            attributionButtonPosition: AttributionButtonPosition.bottomLeft,
          ),
          // The pin's point is its centre, which is the map's centre.
          const IgnorePointer(child: Center(child: CenterPin())),
          PositionedDirectional(
            top: pad.top + 12,
            start: 16,
            end: 16,
            child: Row(
              children: [
                IconButton.filled(
                  tooltip: context.l10n.close,
                  style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Sunset.ink),
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: Text(
                      context.l10n.locateDrag,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
          PositionedDirectional(
            start: 20,
            end: 20,
            bottom: pad.bottom + 20,
            child: FilledButton(
              onPressed: () {
                final target = _map?.cameraPosition?.target;
                Navigator.pop(context, target ?? LatLng(widget.lat, widget.lng));
              },
              style: FilledButton.styleFrom(backgroundColor: Sunset.ink, minimumSize: const Size.fromHeight(52)),
              child: Text(context.l10n.locateHere),
            ),
          ),
        ],
      ),
    );
  }
}
