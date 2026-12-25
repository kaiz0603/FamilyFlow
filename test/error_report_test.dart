import 'package:familyflow/utils/result.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';

void main() {
  late List<String> reports;

  setUp(() {
    reports = [];
    final original = reportError;
    reportError = (label, _) => reports.add(label);
    addTearDown(() => reportError = original);
  });

  Future<void> fail(Object e) => guard<void>(() async => throw e);

  test('an unknown error is reported by kind and code, never its message', () {
    const secret = 'mom@example.com';
    final cases = <Object, String>{
      FirebaseAuthException(code: 'internal-error', message: secret):
          'firebase_auth/internal-error',
      FirebaseException(plugin: 'cloud_firestore', code: 'aborted'):
          'cloud_firestore/aborted',
      const GoogleSignInException(
        code: GoogleSignInExceptionCode.clientConfigurationError,
        description: secret,
      ): 'google_sign_in/clientConfigurationError',
      PlatformException(code: 'channel-error', message: secret):
          'platform/channel-error',
      const AppException(AppError.unknown, 'assistant/402'): 'assistant/402',
      StateError(secret): 'StateError',
    };
    return Future.forEach(cases.entries, (c) async {
      reports.clear();
      await fail(c.key);
      expect(reports, [c.value]);
    });
  });

  test('an error the UI explains is not reported', () async {
    await fail(FirebaseAuthException(code: 'network-request-failed'));
    await fail(FirebaseAuthException(code: 'invalid-credential'));
    await fail(const AppException(AppError.challengeActive));
    expect(reports, isEmpty);
  });

  test('a queued write the server rejects is reported', () async {
    queueWrite(
      Future.error(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      ),
    );
    await pumpEventQueue();
    expect(reports, ['queued write: cloud_firestore/permission-denied']);
  });
}
