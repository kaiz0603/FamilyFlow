// The full Parent + Child loop on one device, against the Auth and Firestore
// emulators (the dev flavor starts in emulator mode). Users switch by
// signing out and in. Run it with the command in docs/RELEASE.md.
import 'package:familyflow/main.dart' as app;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

const _password = 'password-1234';

/// Pumps until [finder] matches; pumpAndSettle never settles while a spinner
/// runs (a request in flight).
Future<void> _waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final end = DateTime.now().add(timeout);
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) {
      final shown = find
          .byType(Text)
          .evaluate()
          .map((e) => (e.widget as Text).data)
          .join(' | ');
      throw TestFailure('Timed out waiting for: $finder. On screen: $shown');
    }
    await tester.pump(const Duration(milliseconds: 200));
  }
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _waitFor(tester, finder);
  await tester.ensureVisible(finder.first);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(finder.first);
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _tapText(WidgetTester tester, String text) =>
    _tap(tester, find.text(text));

Future<void> _enter(WidgetTester tester, String label, String text) async {
  await _waitFor(tester, find.widgetWithText(TextFormField, label));
  await tester.enterText(find.widgetWithText(TextFormField, label), text);
}

Future<void> _signUp(WidgetTester tester, String email) async {
  await _tapText(tester, 'Create account'); // Welcome
  await _enter(tester, 'Email', email);
  await _enter(tester, 'Password', _password);
  await _tap(tester, find.widgetWithText(FilledButton, 'Create account'));
}

Future<void> _signIn(WidgetTester tester, String email) async {
  await _tapText(tester, 'Sign in'); // Welcome
  await _enter(tester, 'Email', email);
  await _enter(tester, 'Password', _password);
  await _tap(tester, find.widgetWithText(FilledButton, 'Sign in'));
}

Future<void> _signOut(WidgetTester tester) async {
  await _tap(tester, find.widgetWithText(NavigationDestination, 'Settings'));
  await _tapText(tester, 'Sign out');
  await _waitFor(tester, find.text('Create account'));
}

Future<void> _setUpProfile(
  WidgetTester tester, {
  required String role,
  required String name,
  required int birthYear,
}) async {
  await _tapText(tester, role);
  await _enter(tester, 'Name shown to your family', name);
  await _tap(tester, find.byType(DropdownButtonFormField<int>));
  final year = find.text('$birthYear');
  await tester.scrollUntilVisible(
    year,
    100,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.tap(year.last);
  await tester.pump(const Duration(milliseconds: 500));
  await _tap(tester, find.widgetWithText(FilledButton, 'Continue'));
}

/// From the Assessment intro: 24 answers of "Agree", then the result.
Future<void> _takeAssessment(WidgetTester tester) async {
  await _tap(tester, find.widgetWithText(FilledButton, 'Start'));
  for (var i = 1; i <= 24; i++) {
    await _waitFor(tester, find.text('$i of 24'));
    await _tap(tester, find.widgetWithText(OutlinedButton, 'Agree'));
  }
  await _tapText(tester, 'See my result');
  // The button sits below the advice list, which builds lazily.
  await _waitFor(tester, find.text('Try this'));
  await tester.scrollUntilVisible(
    find.text('Done'),
    300,
    scrollable: find.byType(Scrollable).last,
  );
  await _tapText(tester, 'Done');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // Unique per run, so a second run against the same emulator does not clash.
  final stamp = DateTime.now().millisecondsSinceEpoch;
  final parentEmail = 'parent$stamp@example.com';
  final childEmail = 'child$stamp@example.com';
  final thisYear = DateTime.now().year;

  testWidgets('Parent and Child: family, assessment, compare, challenge', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await app.main();
    // The device keeps the last session of earlier runs; start signed out.
    await FirebaseAuth.instance.signOut();
    await _waitFor(tester, find.text('Create account'));

    // Parent signs up, sets up a profile, creates the Family and an invite.
    await _signUp(tester, parentEmail);
    await _waitFor(tester, find.text('Name shown to your family'));
    await _setUpProfile(
      tester,
      role: 'Parent',
      name: 'Pat',
      birthYear: thisYear - 40,
    );
    await _tapText(tester, 'Create family');
    await _enter(tester, 'Family name', 'The Tests');
    await _tap(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(FilledButton),
      ),
    );
    await _tapText(tester, 'Get an invite code');
    await _waitFor(tester, find.byType(SelectableText));
    final code = tester
        .widget<SelectableText>(find.byType(SelectableText))
        .data!;
    expect(code, hasLength(6));
    await _signOut(tester);

    // Child (14) signs up and asks to join.
    await _signUp(tester, childEmail);
    await _waitFor(tester, find.text('Name shown to your family'));
    await _setUpProfile(
      tester,
      role: 'Child',
      name: 'Kim',
      birthYear: thisYear - 14,
    );
    await _tapText(tester, 'Join with a code');
    await _enter(tester, 'Invite code', code);
    await _tap(tester, find.widgetWithText(FilledButton, 'Send request'));
    await _waitFor(tester, find.text('Waiting for approval'));
    await _signOut(tester);

    // Parent approves, then takes the self-check.
    await _signIn(tester, parentEmail);
    await _tap(tester, find.byTooltip('Approve'));
    await _waitFor(tester, find.text('Kim'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Start'));
    await _takeAssessment(tester);
    await _signOut(tester);

    // Child (now a member) rates the Parent.
    await _signIn(tester, childEmail);
    await _tap(tester, find.widgetWithText(FilledButton, 'Rate'));
    await _takeAssessment(tester);
    await _signOut(tester);

    // Parent sees both views in Compare and starts a Challenge with Kim.
    await _signIn(tester, parentEmail);
    await _tap(tester, find.widgetWithText(NavigationDestination, 'Compare'));
    await _waitFor(
      tester,
      find.bySemanticsLabel(RegExp(r'Pat \(self\): warmth')),
    );
    expect(find.bySemanticsLabel(RegExp('Kim: warmth')), findsOneWidget);
    await _tap(tester, find.widgetWithText(NavigationDestination, 'Advice'));
    await _tap(tester, find.byType(ExpansionTile));
    await _tapText(tester, 'Start as a Family Challenge');
    await _tap(tester, find.widgetWithText(CheckboxListTile, 'Kim'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Start'));
    await _waitFor(tester, find.text('Check in today'));
    await _signOut(tester);

    // Child checks in.
    await _signIn(tester, childEmail);
    await _tapText(tester, 'Check in today');
    await _waitFor(tester, find.text('You checked in today.'));

    semantics.dispose();
  });
}
