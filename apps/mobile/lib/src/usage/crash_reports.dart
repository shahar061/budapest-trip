import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException, PostgrestException;

import '../config.dart';

/// Sends crashes and unexpected errors to Sentry. Does nothing in debug builds, or while
/// [Config.sentryDsn] is empty.
///
/// A report says what broke and on which kind of phone. It must not hold anything from a trip or
/// say who the person is: [cleanReport] sees to that, and the privacy policy promises it.
Future<void> startCrashReports() async {
  if (Config.sentryDsn.isEmpty || !kReleaseMode || Sentry.isEnabled) return;
  try {
    await SentryFlutter.init(configureCrashReports);
  } catch (_) {
    // The app works without crash reports.
  }
}

Future<void> stopCrashReports() => Sentry.close();

@visibleForTesting
void configureCrashReports(SentryFlutterOptions options) {
  options
    ..dsn = Config.sentryDsn
    ..sendDefaultPii = false
    ..beforeSend = cleanReport
    // Crashes only: no visits, timings or trail of what the person did before.
    ..enableAutoSessionTracking = false
    ..enableAutoPerformanceTracing = false
    ..enableUserInteractionTracing = false
    ..enableUserInteractionBreadcrumbs = false
    ..enableAutoNativeBreadcrumbs = false
    ..enablePrintBreadcrumbs = false
    ..recordHttpBreadcrumbs = false
    ..captureFailedRequests = false;
}

/// What is left of a report before it is sent. Null when it isn't worth sending: no connection is
/// an everyday thing on a trip.
@visibleForTesting
SentryEvent? cleanReport(SentryEvent event, Hint hint) {
  final errors = [event.throwable, for (final e in event.exceptions ?? const <SentryException>[]) e.throwable];
  if (errors.any(_isNoConnection)) return null;

  for (final e in event.exceptions ?? const <SentryException>[]) {
    e.value = _safeMessage(e.throwable);
  }
  // The widgets around a drawing error, with the texts they show.
  event.contexts.remove('flutter_error_details');
  return event
    ..message = null
    ..breadcrumbs = null
    ..user = null;
}

/// By name, because the http and dart:io types differ per platform and are often wrapped.
bool _isNoConnection(Object? error) => const {
  'ClientException',
  '_ClientSocketException',
  'SocketException',
  '_SocketException',
  'HandshakeException',
  'HttpException',
  'TimeoutException',
  'AuthRetryableFetchException',
  'NetworkImageLoadException',
}.contains(error.runtimeType.toString());

/// Error messages often quote the data that broke them (a line of JSON, a database row), so only
/// messages known to be about code go out. For the rest the type and the stack trace have to do.
String? _safeMessage(Object? error) => switch (error) {
  PostgrestException(:final code) => 'code $code',
  AuthException(:final statusCode) => 'status $statusCode',
  // Its message can quote the text being laid out.
  FlutterError() => null,
  TypeError() || StateError() || UnimplementedError() || ConcurrentModificationError() => '$error',
  _ => null,
};

final _reported = <String>{};

/// Reports an error the app caught and got over. Each kind once per run, because screens retry.
void reportError(Object error, StackTrace stack, {String where = ''}) {
  // Only faults in the app or the database; refusals the app words for the person are no fault.
  if (error is! Error && error is! PostgrestException && error is! FormatException) return;
  if (!Sentry.isEnabled || !_reported.add('${error.runtimeType} $where')) return;
  Sentry.captureException(error, stackTrace: stack);
}

/// Errors inside providers end up as an error screen, not as a crash.
final class ProviderErrors extends ProviderObserver {
  const ProviderErrors();

  @override
  void providerDidFail(ProviderObserverContext context, Object error, StackTrace stackTrace) =>
      reportError(error, stackTrace, where: '${context.provider.name ?? context.provider.runtimeType}');
}
