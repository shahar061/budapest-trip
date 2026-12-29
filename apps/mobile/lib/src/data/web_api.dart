import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../l10n/app_localizations.dart';
import '../config.dart';
import '../imports/import_allowance.dart';
import 'errors.dart';
import 'maps_link.dart';
import 'models.dart';

/// The import route's refusal while the person hasn't agreed that outside AI reads their imports.
const aiPermissionCode = 'ai_permission';

/// The place search's refusals: this person has no searches left for now, or the app has none left
/// this month.
const searchLimitPersonCode = 'search_limit_person';
const searchLimitAppCode = 'search_limit_app';

/// A failed call.
class WebApiException extends AppException {
  const WebApiException(this._text) : message = null, code = null;

  /// The web app refused, with the [message] it sent, if any. Its messages are in Hebrew, so in
  /// other languages the status decides what to say.
  /// A [code] the app knows is worded here, in any language.
  WebApiException.server(int status, this.message, {this.code})
    : _text = ((l10n) => switch (status) {
        _ when code == 'import_limit_trip' => l10n.importLimitTrip,
        _ when code == 'import_limit_person' => l10n.importLimitPerson,
        _ when code == 'import_limit_app' => l10n.importLimitApp,
        _ when code == searchLimitPersonCode => l10n.searchLimitPerson,
        _ when code == searchLimitAppCode => l10n.searchLimitApp,
        _ when code == aiPermissionCode => l10n.aiPermissionNeeded,
        _ when code == 'choices_outdated' => l10n.deleteAccountOutdated,
        _ when message != null && l10n.localeName == 'he' => message,
        401 => l10n.errSignIn,
        422 => l10n.errMapsLink,
        429 => l10n.errBusy,
        _ => l10n.errServer(status),
      });

  final String? message;

  /// What went wrong, as the server names it, if it does.
  final String? code;
  final String Function(AppLocalizations l10n) _text;

  /// Searching again won't help for now.
  bool get isSearchLimit => code == searchLimitPersonCode || code == searchLimitAppCode;

  @override
  String text(AppLocalizations l10n) => _text(l10n);
}

/// The web app's API routes (place search, map links, imports). They hold the server-side keys
/// (HERE, the model, the downloaders), so the app calls them with the user's Supabase access
/// token instead of holding those keys itself.
class WebApi {
  WebApi(this._token, {http.Client? client, String? baseUrl, this._language})
      : _http = client ?? http.Client(),
        _base = Uri.parse(baseUrl ?? Config.webAppUrl);

  /// The signed-in user's access token, fresh from the auth client (see [supabaseToken]).
  final Future<String?> Function() _token;

  /// The language the app is showing. The server writes an import's summary and tips in it when the
  /// account has no language of its own ("like my device").
  final String Function()? _language;
  final http.Client _http;
  final Uri _base;

  Future<Map<String, String>> _headers() async {
    final token = await _token();
    if (token == null) throw WebApiException((l10n) => l10n.errSignIn);
    return {'Authorization': 'Bearer $token', 'Content-Type': 'application/json', 'Accept-Language': ?_language?.call()};
  }

  Uri _url(String tripId, String path, [Map<String, String>? query]) =>
      _base.replace(path: '/api/trips/$tripId/$path', queryParameters: query);

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function(Map<String, String> headers) call, {
    Duration timeout = const Duration(seconds: 30),
  }) async {
    http.Response res;
    try {
      res = await call(await _headers()).timeout(timeout);
    } on WebApiException {
      rethrow;
    } catch (_) {
      throw WebApiException((l10n) => l10n.errOffline);
    }
    Map<String, dynamic> body;
    try {
      body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      body = const {};
    }
    if (res.statusCode >= 400) {
      throw WebApiException.server(res.statusCode, body['error'] as String?, code: body['code'] as String?);
    }
    return body;
  }

  /// Deletes the signed-in account for good. [trips] maps each shared trip the user organizes to
  /// its new organizer, or to null to delete it for everyone. False when the app is still listed in
  /// the person's Apple account.
  Future<bool> deleteAccount(Map<String, String?> trips, {String? appleCode}) async {
    final body = await _send(
      (h) => _http.post(_base.replace(path: '/api/account/delete'), headers: h, body: jsonEncode({'trips': trips, 'appleCode': ?appleCode})),
      // Removing many files takes a while.
      timeout: const Duration(minutes: 4),
    );
    return body['appleRevoked'] as bool? ?? true;
  }

  /// Tells the team right away that a report was saved. If this fails, a daily job tells them.
  Future<void> alertReports() => _send((h) => _http.post(_base.replace(path: '/api/reports/alert'), headers: h));

  /// The trip's header photo: picks one if the trip has none yet, or, with [another], a different
  /// one. Null when the server found none.
  Future<Map<String, dynamic>?> pickCover(String tripId, {bool another = false}) async {
    final body = await _send((h) => _http.post(_url(tripId, 'cover'), headers: h, body: jsonEncode({'another': another})));
    return body['cover'] as Map<String, dynamic>?;
  }

  /// The route between two points ("lat,lng"), as raw JSON. Null when there is none.
  Future<Map<String, dynamic>?> route(String tripId, {required String from, required String to, required String mode, String? arrive}) async {
    final body = await _send((h) => _http.get(_url(tripId, 'route', {'from': from, 'to': to, 'mode': mode, 'arrive': ?arrive}), headers: h));
    return body['leg'] as Map<String, dynamic>?;
  }

  /// Places matching a name near the trip's cities.
  Future<List<PlaceMatch>> searchPlaces(String tripId, String query) async {
    final body = await _send((h) => _http.get(_url(tripId, 'places/search', {'q': query, 'by': 'name'}), headers: h));
    return [for (final r in (body['results'] as List? ?? const [])) PlaceMatch.fromJson(r as Map<String, dynamic>)];
  }

  /// Asks the server to write about some of the pool's places that have no description in
  /// [language] yet. Answers how many it handled and how many are left.
  Future<({int handled, int left})> describePlaces(String tripId, String language) async {
    final body = await _send(
      (h) => _http.post(_url(tripId, 'places/about'), headers: h, body: jsonEncode({'locale': language})),
      timeout: const Duration(seconds: 75),
    );
    return (handled: body['handled'] as int? ?? 0, left: body['left'] as int? ?? 0);
  }

  /// The point in a Google Maps link: read here, or expanded by the server for short share links.
  Future<MapsPoint> resolveMapsLink(String tripId, String link) async {
    final direct = parseMapsLink(link);
    if (direct != null) return direct;
    if (!isShortMapsLink(link)) throw WebApiException((l10n) => l10n.errMapsLink);
    final body = await _send((h) => _http.get(_url(tripId, 'places/resolve', {'url': link.trim()}), headers: h));
    final p = body['point'] as Map<String, dynamic>?;
    if (p == null) throw WebApiException((l10n) => l10n.errMapsLink);
    return MapsPoint((p['lat'] as num).toDouble(), (p['lng'] as num).toDouble(), p['name'] as String?);
  }

  /// The free imports left on this trip. Null when there is no limit to show.
  Future<ImportAllowance?> importAllowance(String tripId) async {
    final body = await _send((h) => _http.get(_url(tripId, 'videos'), headers: h));
    return ImportAllowance.fromJson(body['allowance'] as Map<String, dynamic>?);
  }

  /// Starts reading a TikTok/Reels link or an article for places. Returns the import's id.
  Future<String> importLink(String tripId, String url) => _startImport(tripId, {'url': url.trim()});

  /// Starts reading pasted text (an article behind a paywall, a friend's message).
  Future<String> importText(String tripId, String text) => _startImport(tripId, {'text': text.trim()});

  /// Runs a failed import again.
  Future<String> retryImport(String tripId, String importId) => _startImport(tripId, {'retryId': importId});

  Future<String> _startImport(String tripId, Map<String, String> payload) async {
    final body = await _send((h) => _http.post(_url(tripId, 'videos'), headers: h, body: jsonEncode(payload)));
    return body['id'] as String;
  }
}

/// The current access token, refreshed first if it has expired.
Future<String?> Function() supabaseToken(GoTrueClient auth) => () async {
      var session = auth.currentSession;
      if (session == null) return null;
      if (session.isExpired) session = (await auth.refreshSession()).session ?? session;
      return session.accessToken;
    };
