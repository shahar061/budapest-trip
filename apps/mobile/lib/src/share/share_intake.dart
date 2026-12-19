import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

/// Text shared into the app from another app (TikTok, Instagram, a browser), waiting for the
/// share screen. Null when there is none.
final shareInbox = ValueNotifier<String?>(null);

/// The trip whose tabs were open last, so a share goes there by default.
String? lastTripId;

/// The first web link in shared text. TikTok and Instagram share "caption https://…".
String? sharedLink(String text) {
  final m = RegExp(r'https?://[^\s<>"]+', caseSensitive: false).firstMatch(text);
  return m?[0]?.replaceFirst(RegExp(r'[.,;:!?)\]]+$'), '');
}

/// Receives Android's share sheet (MainActivity's `trips/share` channel): the share that opened
/// the app, and later ones while it runs. Each one opens the share screen.
class ShareIntake {
  ShareIntake(this._router);

  final GoRouter _router;
  static const _channel = MethodChannel('trips/share');

  Future<void> start() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'shared') _receive(call.arguments as String?);
    });
    try {
      _receive(await _channel.invokeMethod<String>('initial'));
    } on MissingPluginException {
      // An older build without the channel.
    }
  }

  void _receive(String? text) {
    if (text == null || text.trim().isEmpty) return;
    shareInbox.value = text.trim();
    _router.go('/share');
  }
}
