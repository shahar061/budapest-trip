import 'dart:async';
import 'dart:math' show Point;

import 'package:material_ui/material_ui.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../data/models.dart';
import '../theme.dart';
import '../widgets/category.dart';
import 'map_focus.dart';

/// OpenFreeMap's free vector tiles, the same style as the web app's map. No key, no quota.
const mapStyleUrl = 'https://tiles.openfreemap.org/styles/liberty';

/// A place on the map. Day stops carry their number in the day's order.
class MapPin {
  const MapPin({required this.place, this.number, this.time});

  final Place place;
  final int? number;
  final String? time;
}

typedef MapCanvasBuilder = Widget Function({
  required ({double lat, double lng})? center,
  required List<MapPin> pins,
  required bool route,
  required int? selected,
  required MapFocus? focus,
  required ValueChanged<int> onPinTap,
});

String _hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

/// The stops to join with lines: runs of two or more neighbors in the day's order. A filtered-out
/// stop breaks the line, so it never suggests going straight from the 1st stop to the 3rd.
List<List<MapPin>> stopRuns(List<MapPin> pins) {
  final runs = <List<MapPin>>[];
  for (final p in pins) {
    if (runs.isNotEmpty && runs.last.last.number! + 1 == p.number) {
      runs.last.add(p);
    } else {
      runs.add([p]);
    }
  }
  return [for (final r in runs) if (r.length > 1) r];
}

/// How a pin is drawn. Selecting one makes it bigger and keeps its color.
CircleOptions pinCircle(MapPin pin, {required bool route, required bool selected}) => CircleOptions(
  geometry: LatLng(pin.place.lat!, pin.place.lng!),
  circleRadius: selected ? (route ? 18 : 16) : (route ? 13 : 9),
  circleColor: _hex(route ? Sunset.coral : categoryLook(pin.place.category).bg),
  circleStrokeColor: '#FFFFFF',
  circleStrokeWidth: selected ? 4 : 3,
);

/// The native MapLibre map with the pins, the day's line and the selected pin raised.
class MapCanvas extends StatefulWidget {
  const MapCanvas({
    super.key,
    required this.center,
    required this.pins,
    required this.route,
    required this.selected,
    required this.focus,
    required this.onPinTap,
  });

  final ({double lat, double lng})? center;
  final List<MapPin> pins;

  /// Number the pins and join neighboring stops with a line (a day's stops).
  final bool route;
  final int? selected;

  /// The place to move in on, once for each new ask.
  final MapFocus? focus;
  final ValueChanged<int> onPinTap;

  @override
  State<MapCanvas> createState() => _MapCanvasState();
}

class _MapCanvasState extends State<MapCanvas> {
  MapLibreMapController? _map;
  bool _styleReady = false;
  List<Circle> _circles = [];

  /// The last ask the camera has moved to.
  MapFocus? _focused;

  /// Serializes redraws, so a fast day switch can't interleave two.
  Future<void> _drawing = Future.value();

  /// Counts redraws asked for, so typing a search skips the ones already out of date.
  int _wanted = 0;

  @override
  void didUpdateWidget(MapCanvas old) {
    super.didUpdateWidget(old);
    if (!_styleReady) return;
    if (!identical(old.pins, widget.pins) && !_samePins(old.pins, widget.pins) || old.route != widget.route) {
      _redraw();
    } else if (old.selected != widget.selected || !identical(old.focus, widget.focus) && widget.focus != null) {
      _queue(_highlight);
    }
  }

  bool _samePins(List<MapPin> a, List<MapPin> b) =>
      a.length == b.length &&
      [for (var i = 0; i < a.length; i++) a[i].place.id == b[i].place.id && a[i].number == b[i].number].every((x) => x);

  void _queue(Future<void> Function() step) {
    _drawing = _drawing.then((_) => mounted ? step() : null).catchError((Object e) => debugPrint('map draw failed: $e'));
  }

  void _redraw() {
    final id = ++_wanted;
    _queue(() async {
      if (id == _wanted) await _draw();
    });
  }

  void _onCreated(MapLibreMapController map) {
    _map = map;
    map.onCircleTapped.add(_onCircle);
    map.onSymbolTapped.add(_onSymbol);
  }

  void _onCircle(Circle c) => _tap(c.data);
  void _onSymbol(Symbol s) => _tap(s.data);

  void _tap(Map<dynamic, dynamic>? data) {
    final i = data?['i'];
    if (i is int) widget.onPinTap(i);
  }

  void _onStyleLoaded() {
    _styleReady = true;
    _redraw();
  }

  @override
  void dispose() {
    _map?.onCircleTapped.remove(_onCircle);
    _map?.onSymbolTapped.remove(_onSymbol);
    super.dispose();
  }

  CircleOptions _circle(MapPin pin, bool selected) => pinCircle(pin, route: widget.route, selected: selected);

  Future<void> _draw() async {
    final map = _map;
    if (map == null) return;
    await map.clearLines();
    await map.clearSymbols();
    await map.clearCircles();
    final pins = widget.pins;
    if (widget.route) {
      for (final run in stopRuns(pins)) {
        await map.addLine(
          LineOptions(
            geometry: [for (final p in run) LatLng(p.place.lat!, p.place.lng!)],
            lineColor: _hex(Sunset.violet),
            lineWidth: 4,
            lineOpacity: 0.8,
          ),
        );
      }
    }
    _circles = [
      for (final (i, p) in pins.indexed) await map.addCircle(_circle(p, i == widget.selected), {'i': i}),
    ];
    if (widget.route) {
      for (final (i, p) in pins.indexed) {
        await map.addSymbol(
          SymbolOptions(
            geometry: LatLng(p.place.lat!, p.place.lng!),
            textField: '${p.number}',
            textSize: 13,
            textColor: '#FFFFFF',
            fontNames: const ['Noto Sans Bold'],
          ),
          {'i': i},
        );
      }
    }
    if (!await _moveToFocus()) await _fit();
  }

  Future<void> _highlight() async {
    final map = _map;
    if (map == null) return;
    for (final (i, c) in _circles.indexed) {
      if (i >= widget.pins.length) break;
      await map.updateCircle(c, _circle(widget.pins[i], i == widget.selected));
    }
    if (await _moveToFocus()) return;
    final s = widget.selected;
    if (s != null && s < widget.pins.length) {
      final p = widget.pins[s].place;
      await map.animateCamera(CameraUpdate.newLatLng(LatLng(p.lat!, p.lng!)), duration: const Duration(milliseconds: 400));
    }
  }

  /// Moves in on the place asked for, unless the camera already went there.
  Future<bool> _moveToFocus() async {
    final focus = widget.focus;
    if (focus == null || identical(focus, _focused)) return false;
    final p = widget.pins.where((pin) => pin.place.id == focus.placeId).firstOrNull?.place;
    if (p == null) return false;
    _focused = focus;
    await _map!.animateCamera(CameraUpdate.newLatLngZoom(LatLng(p.lat!, p.lng!), 15.5), duration: const Duration(milliseconds: 400));
    return true;
  }

  Future<void> _fit() async {
    final map = _map!;
    final pts = [for (final p in widget.pins) LatLng(p.place.lat!, p.place.lng!)];
    if (pts.isEmpty) return;
    if (pts.length == 1) {
      await map.animateCamera(CameraUpdate.newLatLngZoom(pts.first, 15));
      return;
    }
    double minLat = 90, maxLat = -90, minLng = 180, maxLng = -180;
    for (final p in pts) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }
    final top = MediaQuery.paddingOf(context).top;
    await map.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(southwest: LatLng(minLat, minLng), northeast: LatLng(maxLat, maxLng)),
        left: 48,
        right: 48,
        top: top + 132,
        bottom: 280,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.center;
    return MapLibreMap(
      styleString: mapStyleUrl,
      initialCameraPosition: CameraPosition(target: c == null ? const LatLng(47.4979, 19.0402) : LatLng(c.lat, c.lng), zoom: 12),
      onMapCreated: _onCreated,
      onStyleLoadedCallback: _onStyleLoaded,
      compassEnabled: false,
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
      attributionButtonPosition: AttributionButtonPosition.topLeft,
      attributionButtonMargins: Point(12, MediaQuery.paddingOf(context).top + 122),
    );
  }
}
