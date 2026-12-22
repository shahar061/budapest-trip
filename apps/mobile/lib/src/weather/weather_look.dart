import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../data/weather.dart';
import '../theme.dart';

/// "‎−2°‎", kept left to right so the minus stays in front inside Hebrew.
String degrees(int n) => '\u200E${n < 0 ? '−' : ''}${n.abs()}°\u200E';

/// "18:00"; the end of the day reads as midnight.
String hourLabel(int hour) => '${(hour % 24).toString().padLeft(2, '0')}:00';

String skyWords(AppLocalizations l10n, Sky sky) => switch (sky) {
  Sky.clear => l10n.wxClear,
  Sky.partly => l10n.wxPartly,
  Sky.cloudy => l10n.wxCloudy,
  Sky.fog => l10n.wxFog,
  Sky.rain => l10n.wxRain,
  Sky.snow => l10n.wxSnow,
  Sky.storm => l10n.wxStorm,
};

/// "שלג מ־18:00", "שלג עד 22:00" when it is already falling at [hour], else null.
String? spellWords(AppLocalizations l10n, DayWeather day, {int hour = 0}) {
  final spell = day.spell(hour);
  if (spell == null) return null;
  final sky = skyWords(l10n, spell.sky);
  if (spell.start > hour) return l10n.wxFrom(sky, hourLabel(spell.start));
  return spell.end >= 24 ? sky : l10n.wxUntil(sky, hourLabel(spell.end));
}

/// A drawn sky: yellow sun, cloud, blue drops or flakes.
class SkyIcon extends StatelessWidget {
  const SkyIcon(this.sky, {super.key, this.night = false, this.size = 24, this.cloud = const Color(0xFFA99FC4), this.label = true});

  final Sky sky;
  final bool night;
  final double size;
  final Color cloud;

  /// Read aloud by screen readers. Off where the words are next to it.
  final bool label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label ? skyWords(AppLocalizations.of(context), sky) : null,
    image: label,
    child: CustomPaint(size: Size.square(size), painter: _SkyPainter(sky, night, cloud)),
  );
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter(this.sky, this.night, this.cloud);

  final Sky sky;
  final bool night;
  final Color cloud;

  static const _drop = Color(0xFF3E8FDB);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final fill = Paint()..color = Sunset.sun;
    final line = Paint()
      ..color = _drop
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    void moon(Offset c, double r) => canvas.drawPath(
      Path.combine(PathOperation.difference, Path()..addOval(Rect.fromCircle(center: c, radius: r)), Path()..addOval(Rect.fromCircle(center: c + Offset(r * .55, -r * .35), radius: r * .85))),
      fill,
    );
    void clouds([double dy = 0]) {
      final p = Paint()..color = cloud;
      canvas
        ..drawRRect(RRect.fromLTRBR(3.2, 10.6 + dy, 21.5, 17.6 + dy, const Radius.circular(3.5)), p)
        ..drawCircle(Offset(12, 10.4 + dy), 5.4, p);
    }

    switch (sky) {
      case Sky.clear when night:
        moon(const Offset(12, 12), 8);
      case Sky.clear:
        canvas.drawCircle(const Offset(12, 12), 5, fill);
        final ray = Paint()
          ..color = Sunset.sun
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 8; i++) {
          final way = Offset.fromDirection(i * 3.14159265 / 4);
          canvas.drawLine(const Offset(12, 12) + way * 7.8, const Offset(12, 12) + way * 10, ray);
        }
      case Sky.partly:
        night ? moon(const Offset(16.5, 7), 5) : canvas.drawCircle(const Offset(16.5, 7.5), 5, fill);
        clouds(1);
      case Sky.cloudy:
        clouds();
      case Sky.fog:
        clouds(-3);
        for (final y in const [18.0, 21.5]) {
          canvas.drawLine(Offset(5, y), Offset(19, y), line..color = cloud);
        }
      case Sky.rain:
        clouds(-3);
        for (final x in const [8.0, 12.5, 17.0]) {
          canvas.drawLine(Offset(x, 18), Offset(x - 1, 21), line);
        }
      case Sky.snow:
        clouds(-3);
        for (final at in const [Offset(8, 18.5), Offset(12.5, 20.8), Offset(17, 18.5)]) {
          canvas.drawCircle(at, 1.4, Paint()..color = _drop);
        }
      case Sky.storm:
        clouds(-3);
        canvas.drawPath(Path()..addPolygon(const [Offset(13, 13), Offset(8.5, 19), Offset(11.5, 19), Offset(10.5, 23), Offset(15.5, 17), Offset(12.3, 17)], true), fill);
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.sky != sky || old.night != night || old.cloud != cloud;
}

/// The icon and temperature at the end of a stop's row.
class StopTemp extends StatelessWidget {
  const StopTemp(this.weather, {super.key});

  final StopWeather weather;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const SizedBox(width: 8),
      SkyIcon(weather.wet ?? weather.sky, night: weather.night, size: 22),
      const SizedBox(width: 5),
      ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 28),
        child: Text(degrees(weather.temp), textAlign: TextAlign.end, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
      ),
    ],
  );
}

/// "שלג בזמן הביקור, סיכוי 70%". Nothing when it is likely to stay dry.
class WetLine extends StatelessWidget {
  const WetLine(this.weather, {super.key, this.onCard = false});

  final StopWeather? weather;

  /// White on a colored card instead of a blue bar.
  final bool onCard;

  @override
  Widget build(BuildContext context) {
    final (sky, chance) = (weather?.wet, weather?.chance ?? 0);
    if (sky == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final row = Row(
      children: [
        SkyIcon(sky, size: 20, label: false, cloud: onCard ? const Color(0xFFE4DDF5) : Sunset.skyCloud),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            l10n.wxAtStop(skyWords(l10n, sky), chance),
            style: TextStyle(fontSize: 13, height: 1.35, fontWeight: FontWeight.w600, color: onCard ? Colors.white : Sunset.skyInk),
          ),
        ),
      ],
    );
    if (onCard) return Padding(padding: const EdgeInsets.only(top: 8), child: row);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: Sunset.skyTint, borderRadius: BorderRadius.circular(12)),
      child: row,
    );
  }
}

/// The weather right now, on the header photo.
class WeatherChip extends StatelessWidget {
  const WeatherChip({super.key, required this.day, required this.now, required this.onTap});

  final DayWeather day;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hour = day.at(now.hour);
    if (hour == null) return const SizedBox.shrink();
    final sky = hour.wet ? hour.wetSky : hour.sky;
    return Material(
      color: const Color(0x801B1036),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0x66FFFFFF))),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, maxWidth: 160),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SkyIcon(sky, night: hour.night, size: 26, cloud: const Color(0xFFE4DDF5)),
                const SizedBox(width: 8),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(degrees(hour.temp), style: const TextStyle(color: Colors.white, fontSize: 18, height: 1.15, fontWeight: FontWeight.w800)),
                      Text(
                        spellWords(l10n, day, hour: now.hour) ?? skyWords(l10n, sky),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.2, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A day in one blue bar: high, low and when it gets wet. Opens the hours.
class DayWeatherBar extends StatelessWidget {
  const DayWeatherBar({super.key, required this.day, required this.onTap, this.hour = 0});

  final DayWeather day;
  final VoidCallback onTap;

  /// Rain before this hour is behind us.
  final int hour;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: Sunset.skyTint,
      borderRadius: BorderRadius.circular(Sunset.radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: Sunset.skyInk, fontSize: 14, height: 1.35, fontWeight: FontWeight.w600),
              child: Row(
                children: [
                  SkyIcon(day.sky, size: 32, label: false, cloud: Sunset.skyCloud),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.wxDayNight(degrees(day.max), degrees(day.min)), style: const TextStyle(fontWeight: FontWeight.w800)),
                        Text(spellWords(l10n, day, hour: hour) ?? skyWords(l10n, day.sky)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(l10n.wxHours, style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The credit Open-Meteo's licence (CC BY 4.0) asks for.
class WeatherCredit extends StatelessWidget {
  const WeatherCredit({super.key});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => launchUrl(Uri.parse('https://open-meteo.com/'), mode: LaunchMode.externalApplication),
    child: const Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Text(
        'Weather data by Open-Meteo.com',
        textDirection: TextDirection.ltr,
        style: TextStyle(fontSize: 12, color: Sunset.muted, decoration: TextDecoration.underline, decorationColor: Sunset.muted),
      ),
    ),
  );
}
