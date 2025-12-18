import 'package:sentry_flutter/sentry_flutter.dart';

class SentryService {
  static Future<void> recordError(
    dynamic exception,
    StackTrace? stackTrace, {
    String? hint,
  }) async {
    await Sentry.captureException(
      exception,
      stackTrace: stackTrace,
      hint: hint != null ? Hint.withMap({'hint': hint}) : null,
    );
  }

  static Future<void> createFatalError(String message) async {
    await Sentry.captureException(
      Exception(message),
      stackTrace: StackTrace.current,
      withScope: (scope) {
        scope.level = SentryLevel.fatal;
      },
    );
    throw Exception(message);
  }
}
