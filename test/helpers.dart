import 'dart:async';

import 'package:familyflow/app/app.dart';
import 'package:familyflow/data/repositories/assessment_repository.dart';
import 'package:familyflow/data/repositories/assistant_repository.dart';
import 'package:familyflow/data/services/assistant_service.dart';
import 'package:familyflow/domain/assistant/chat_message.dart';
import 'package:familyflow/data/repositories/auth_repository.dart';
import 'package:familyflow/data/repositories/challenge_repository.dart';
import 'package:familyflow/data/repositories/content_repository.dart';
import 'package:familyflow/data/repositories/family_repository.dart';
import 'package:familyflow/data/repositories/kudos_repository.dart';
import 'package:familyflow/data/repositories/mood_weather_repository.dart';
import 'package:familyflow/data/repositories/profile_repository.dart';
import 'package:familyflow/data/repositories/reminder_repository.dart';
import 'package:familyflow/data/repositories/talk_repository.dart';
import 'package:familyflow/data/services/google_auth_service.dart';
import 'package:familyflow/data/services/notification_service.dart';
import 'package:familyflow/domain/models/reminder.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A stored profile for `users/{uid}` in tests.
Map<String, Object?> profileDoc({
  String name = 'Alice',
  String role = 'parent',
  int? birthYear,
  String locale = 'en',
}) => {
  'displayName': name,
  'role': role,
  'birthYear': birthYear ?? DateTime.now().year - 40,
  'locale': locale,
  'familyId': null,
  'createdAt': DateTime(2026),
};

/// Records what would be scheduled; no plugin involved.
class FakeNotificationService implements NotificationService {
  bool permissionGranted = true;
  int permissionRequests = 0;
  final scheduled =
      <({int id, DateTime at, String body, ReminderRepeat repeat})>[];
  int cancelAllCalls = 0;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return permissionGranted;
  }

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    required ReminderRepeat repeat,
  }) async => scheduled.add((id: id, at: at, body: body, repeat: repeat));

  @override
  Future<void> cancelAll() async {
    cancelAllCalls++;
    scheduled.clear();
  }
}

/// Replies with [chunks], or fails with [error]; records each call.
class FakeAssistantService implements AssistantService {
  @override
  bool available = true;
  List<String> chunks = ['OK'];
  Object? error;

  /// When set, the reply waits for it.
  Completer<void>? gate;
  final calls =
      <
        ({String systemInstruction, List<ChatMessage> history, String message})
      >[];

  @override
  Stream<String> reply({
    required String systemInstruction,
    required List<ChatMessage> history,
    required String message,
  }) async* {
    calls.add((
      systemInstruction: systemInstruction,
      history: history,
      message: message,
    ));
    if (error case final e?) throw e;
    if (gate case final g?) await g.future;
    yield* Stream.fromIterable(chunks);
  }
}

/// The Google picker:returns [token] (null = the user closed it) or throws [error].
class FakeGoogleAuthService implements GoogleAuthService {
  String? token = 'google-id-token';
  Object? error;
  int picks = 0;
  int signOuts = 0;

  @override
  Future<String?> idToken() async {
    picks++;
    if (error case final e?) throw e;
    return token;
  }

  @override
  Future<void> signOut() async => signOuts++;
}

/// The app wired to in-memory Firebase fakes.
class TestApp {
  TestApp({
    String? signedInUid,
    Map<String, Object?>? profile,
    FakeFirebaseFirestore? db,
    MockFirebaseAuth? auth,
  }) : auth =
           auth ??
           MockFirebaseAuth(
             signedIn: signedInUid != null,
             mockUser: MockUser(
               uid: signedInUid ?? 'u1',
               email: 'a@example.com',
             ),
           ),
       db = db ?? FakeFirebaseFirestore() {
    SharedPreferences.setMockInitialValues({});
    if (signedInUid != null && profile != null) {
      this.db.collection('users').doc(signedInUid).set(profile);
    }
  }

  final MockFirebaseAuth auth;
  final FakeFirebaseFirestore db;
  final notifications = FakeNotificationService();
  final google = FakeGoogleAuthService();
  final assistant = FakeAssistantService();

  /// Replaces the repository on [db], e.g. with one that fails.
  KudosRepository? kudos;

  Widget widget({Locale? locale}) => FamilyFlowApp(
    auth: AuthRepository(auth, google),
    profiles: ProfileRepository(db),
    families: FamilyRepository(db),
    assessments: AssessmentRepository(db),
    challenges: ChallengeRepository(db),
    moods: MoodWeatherRepository(db),
    content: ContentRepository(),
    reminders: ReminderRepository(notifications),
    assistant: AssistantRepository(assistant),
    talks: TalkRepository(db),
    kudos: kudos ?? KudosRepository(db),
    locale: locale,
  );
}

/// A phone-sized screen at 200% text (M7 accessibility pass). Overflows fail the test.
void phoneAt200(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  tester.platformDispatcher.textScaleFactorTestValue = 2.0;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}
