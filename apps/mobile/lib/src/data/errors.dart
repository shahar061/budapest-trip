import 'dart:ui';

import '../../l10n/app_localizations.dart';

/// A failure with its own words for the user, in whatever language the app is showing.
abstract class AppException implements Exception {
  const AppException();

  String text(AppLocalizations l10n);

  /// For logs.
  @override
  String toString() => '$runtimeType: ${text(lookupAppLocalizations(const Locale('en')))}';
}

/// What to tell the user about [error].
String errorText(Object error, AppLocalizations l10n) => error is AppException ? error.text(l10n) : '$error';
