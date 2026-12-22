import 'dart:async';

// firebase_auth re-exports FirebaseException from firebase_core.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Outcome of a repository command. Views never see raw exceptions.
sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.error);
  final AppError error;
}

/// The small set of failures the UI knows how to explain (ARB key per value).
enum AppError {
  network,
  invalidCredentials,
  emailInUse,
  weakPassword,
  invalidEmail,
  tooManyRequests,
  requiresRecentLogin,
  permissionDenied,
  invalidInviteCode,
  challengeActive,
  assistantBusy,
  assistantBlocked,
  assistantRegion,
  unknown;

  static AppError from(Object e) => switch (e) {
    AppException(:final error) => error,
    FirebaseAuthException(:final code) => switch (code) {
      'network-request-failed' => network,
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' ||
      'user-disabled' => invalidCredentials,
      'email-already-in-use' => emailInUse,
      'weak-password' => weakPassword,
      'invalid-email' => invalidEmail,
      'too-many-requests' => tooManyRequests,
      'requires-recent-login' => requiresRecentLogin,
      _ => unknown,
    },
    FirebaseException(:final code) => switch (code) {
      'unavailable' => network,
      'permission-denied' => permissionDenied,
      _ => unknown,
    },
    _ => unknown,
  };
}

/// Thrown inside a repository operation to fail it with a known [AppError].
class AppException implements Exception {
  const AppException(this.error, [this.detail]);
  final AppError error;

  /// The cause, for error reports only. Never personal data.
  final String? detail;
}

/// Receives failures the app did not expect. main() sends them to Crashlytics
/// in release builds.
void Function(String label, StackTrace stack) reportError = (_, _) {};

/// All a report may say about [e]. Never its message, which can hold personal
/// data. Other types are obfuscated in release builds: read the stack trace.
String _label(Object e) => switch (e) {
  AppException(:final error, :final detail) => detail ?? error.name,
  FirebaseException(:final plugin, :final code) => '$plugin/$code',
  GoogleSignInException(:final code) => 'google_sign_in/${code.name}',
  PlatformException(:final code) => 'platform/$code',
  _ => '${e.runtimeType}',
};

/// [AppError.from] for a caught error; reports it when the UI can only say
/// "something went wrong".
AppError caughtError(Object e, StackTrace stack) {
  final error = AppError.from(e);
  if (error == AppError.unknown) {
    if (kDebugMode) debugPrint('AppError.unknown: $e');
    reportError(_label(e), stack);
  }
  return error;
}

/// Runs [op] and turns any thrown error into an [Err].
Future<Result<T>> guard<T>(Future<T> Function() op) async {
  try {
    return Ok(await op());
  } catch (e, stack) {
    return Err(caughtError(e, stack));
  }
}

/// Starts a Firestore write without waiting for the server. Offline, a write's
/// Future completes only once the server acknowledges it, but the local cache
/// already shows it, so the UI treats it as done (PRD principle 5).
/// shortcut: a later rejection by the rules is only reported; surface it if
/// Crashlytics ever shows "queued write" reports.
void queueWrite(Future<void> write) => unawaited(
  write.catchError((Object e, StackTrace stack) {
    if (kDebugMode) debugPrint('Queued write failed: $e');
    reportError('queued write: ${_label(e)}', stack);
  }),
);
