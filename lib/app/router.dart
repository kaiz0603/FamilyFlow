import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show Localizations, ValueKey;
import 'package:provider/provider.dart';

import '../ui/core/shell_scaffold.dart';
import '../domain/models/assessment.dart';
import '../domain/models/talk_deck.dart';
import '../ui/core/splash_screen.dart';
import '../ui/features/advice/view_models/advice_view_model.dart';
import '../ui/features/advice/views/advice_screen.dart';
import '../ui/features/assistant/view_models/assistant_view_model.dart';
import '../ui/features/assistant/views/assistant_screen.dart';
import '../ui/features/assessment/view_models/assessment_view_model.dart';
import '../ui/features/assessment/views/assessment_screen.dart';
import '../ui/features/challenge/view_models/challenge_view_model.dart';
import '../ui/features/challenge/views/start_challenge_screen.dart';
import '../ui/features/compare/view_models/compare_view_model.dart';
import '../ui/features/compare/views/compare_screen.dart';
import '../ui/features/home/view_models/home_view_model.dart';
import '../ui/features/home/views/home_screen.dart';
import '../ui/features/kudos/view_models/kudos_view_model.dart';
import '../ui/features/kudos/views/kudos_screen.dart';
import '../ui/features/mood_weather/view_models/mood_weather_view_model.dart';
import '../ui/features/mood_weather/views/mood_weather_screen.dart';
import '../ui/features/onboarding/view_models/auth_view_model.dart';
import '../ui/features/onboarding/view_models/profile_setup_view_model.dart';
import '../ui/features/onboarding/views/profile_setup_screen.dart';
import '../ui/features/onboarding/views/sign_in_screen.dart';
import '../ui/features/onboarding/views/sign_up_screen.dart';
import '../ui/features/onboarding/views/welcome_screen.dart';
import '../ui/features/sandbox/view_models/sandbox_view_model.dart';
import '../ui/features/sandbox/views/sandbox_screen.dart';
import '../ui/features/settings/view_models/settings_view_model.dart';
import '../ui/features/settings/views/settings_screen.dart';
import '../ui/features/wrapped/view_models/weekly_wrapped_view_model.dart';
import '../ui/features/wrapped/views/weekly_wrapped_screen.dart';
import '../ui/features/talk_deck/view_models/talk_deck_view_model.dart';
import '../ui/features/talk_deck/views/talk_deck_screen.dart';
import 'session.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const profileSetup = '/profile-setup';
  static const home = '/home';
  static const compare = '/compare';
  static const advice = '/advice';
  static const settings = '/settings';
  static const wrapped = '/wrapped';
  static const sandbox = '/sandbox';
  static String sandboxTab([String? tab]) =>
      tab == null ? sandbox : '$sandbox?tab=$tab';
  static const moodWeather = '/mood-weather';
  static const kudos = '/kudos';
  static String assistant([int? focus]) =>
      focus == null ? '/assistant' : '/assistant?focus=$focus';

  static String talkDeck([TalkTheme? theme]) =>
      theme == null ? '/talk-deck' : '/talk-deck?theme=${theme.name}';

  /// `/assessment/<subjectParentId>?name=<display name>`
  static String assessment(String subjectParentId, String name) =>
      '/assessment/$subjectParentId?name=${Uri.encodeQueryComponent(name)}';

  /// `/challenge/start?adviceId=<id>&title=<challenge text>`
  static String startChallenge(String adviceId, String title) => Uri(
    path: '/challenge/start',
    queryParameters: {'adviceId': adviceId, 'title': title},
  ).toString();

  static const signedOutOnly = {welcome, signIn, signUp};
}

/// Where [status] sends a user who asked for [location]; null lets them stay.
/// The Family gate joins this in M2.
String? gate(SessionStatus status, String location) => switch (status) {
  SessionStatus.loading => location == Routes.splash ? null : Routes.splash,
  SessionStatus.signedOut =>
    Routes.signedOutOnly.contains(location) || location == Routes.sandbox
        ? null
        : Routes.welcome,
  SessionStatus.needsProfile =>
    location == Routes.profileSetup ? null : Routes.profileSetup,
  SessionStatus.ready =>
    Routes.signedOutOnly.contains(location) ||
            location == Routes.profileSetup ||
            location == Routes.splash
        ? Routes.home
        : null,
};

GoRouter createRouter(Session session) => GoRouter(
  initialLocation: Routes.home,
  refreshListenable: session,
  redirect: (context, state) => gate(session.status, state.matchedLocation),
  routes: [
    GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
    GoRoute(
      path: Routes.welcome,
      builder: (context, _) => ChangeNotifierProvider(
        create: (c) => AuthViewModel(auth: c.read()),
        child: const WelcomeScreen(),
      ),
    ),
    GoRoute(
      path: Routes.sandbox,
      builder: (context, state) {
        final tab = switch (state.uri.queryParameters['tab']) {
          'compare' => SandboxTab.compare,
          'advice' => SandboxTab.advice,
          _ => SandboxTab.home,
        };
        final lang =
            context.read<Session>().locale?.languageCode ??
            Localizations.localeOf(context).languageCode;
        return ChangeNotifierProvider(
          create: (c) => SandboxViewModel(
            content: c.read(),
            languageCode: lang,
            initialTab: tab,
          ),
          child: const SandboxScreen(),
        );
      },
    ),
    GoRoute(
      path: Routes.wrapped,
      builder: (context, _) => ChangeNotifierProvider(
        create: (c) => WeeklyWrappedViewModel(
          session: c.read(),
          families: c.read(),
          challenges: c.read(),
          assessments: c.read(),
          moods: c.read(),
          talks: c.read(),
        ),
        child: const WeeklyWrappedScreen(),
      ),
    ),
    GoRoute(
      path: Routes.signIn,
      builder: (context, _) => ChangeNotifierProvider(
        create: (c) => AuthViewModel(auth: c.read()),
        child: const SignInScreen(),
      ),
    ),
    GoRoute(
      path: Routes.signUp,
      builder: (context, _) => ChangeNotifierProvider(
        create: (c) => AuthViewModel(auth: c.read()),
        child: const SignUpScreen(),
      ),
    ),
    GoRoute(
      path: Routes.profileSetup,
      builder: (context, _) => ChangeNotifierProvider(
        create: (c) => ProfileSetupViewModel(
          uid: c.read<Session>().uid!,
          auth: c.read(),
          profiles: c.read(),
        ),
        child: const ProfileSetupScreen(),
      ),
    ),
    GoRoute(
      path: '/assessment/:subject',
      builder: (context, state) => ChangeNotifierProvider(
        create: (c) => AssessmentViewModel(
          session: c.read(),
          content: c.read(),
          assessments: c.read(),
          subjectParentId: state.pathParameters['subject']!,
          subjectName: state.uri.queryParameters['name'] ?? '',
        ),
        child: const AssessmentScreen(),
      ),
    ),
    GoRoute(
      path: '/assistant',
      builder: (context, state) => MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (c) => CompareViewModel(
              session: c.read(),
              families: c.read(),
              assessmentRepo: c.read(),
            ),
          ),
          ChangeNotifierProvider(
            create: (c) => AssistantViewModel(
              session: c.read(),
              repo: c.read(),
              compare: c.read(),
              challenges: c.read(),
              content: c.read(),
              focusIndex: int.tryParse(
                state.uri.queryParameters['focus'] ?? '',
              ),
            ),
          ),
        ],
        child: const AssistantScreen(),
      ),
    ),
    GoRoute(
      path: Routes.moodWeather,
      builder: (context, _) => ChangeNotifierProvider(
        create: (c) => MoodWeatherViewModel(
          session: c.read(),
          families: c.read(),
          moods: c.read(),
        ),
        child: const MoodWeatherScreen(),
      ),
    ),
    GoRoute(
      path: Routes.kudos,
      builder: (context, _) => ChangeNotifierProvider(
        create: (c) => KudosViewModel(
          session: c.read(),
          families: c.read(),
          kudos: c.read(),
        ),
        child: const KudosScreen(),
      ),
    ),
    GoRoute(
      path: '/talk-deck',
      builder: (context, state) => ChangeNotifierProvider(
        create: (c) => TalkDeckViewModel(
          session: c.read(),
          families: c.read(),
          content: c.read(),
          talks: c.read(),
          initialTheme: TalkTheme.fromName(state.uri.queryParameters['theme']),
        ),
        child: const TalkDeckScreen(),
      ),
    ),
    GoRoute(
      path: '/challenge/start',
      builder: (context, state) => ChangeNotifierProvider(
        create: (c) => ChallengeViewModel(
          session: c.read(),
          families: c.read(),
          challenges: c.read(),
        ),
        child: StartChallengeScreen(
          adviceId: state.uri.queryParameters['adviceId'] ?? '',
          title: state.uri.queryParameters['title'] ?? '',
        ),
      ),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => ShellScaffold(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.home,
              builder: (context, _) => MultiProvider(
                providers: [
                  ChangeNotifierProvider(
                    create: (c) => HomeViewModel(
                      session: c.read(),
                      families: c.read(),
                      assessmentRepo: c.read(),
                    ),
                  ),
                  ChangeNotifierProvider(
                    create: (c) => ChallengeViewModel(
                      session: c.read(),
                      families: c.read(),
                      challenges: c.read(),
                    ),
                  ),
                  ChangeNotifierProvider(
                    create: (c) => MoodWeatherViewModel(
                      session: c.read(),
                      families: c.read(),
                      moods: c.read(),
                    ),
                  ),
                  ChangeNotifierProvider(
                    create: (c) => TalkDeckViewModel(
                      session: c.read(),
                      families: c.read(),
                      content: c.read(),
                      talks: c.read(),
                    ),
                  ),
                  ChangeNotifierProvider(
                    create: (c) => WeeklyWrappedViewModel(
                      session: c.read(),
                      families: c.read(),
                      challenges: c.read(),
                      assessments: c.read(),
                      moods: c.read(),
                      talks: c.read(),
                    ),
                  ),
                  ChangeNotifierProvider(
                    create: (c) => KudosViewModel(
                      session: c.read(),
                      families: c.read(),
                      kudos: c.read(),
                      limit: 1,
                    ),
                  ),
                ],
                child: const HomeScreen(),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.compare,
              builder: (context, _) => ChangeNotifierProvider(
                create: (c) => CompareViewModel(
                  session: c.read(),
                  families: c.read(),
                  assessmentRepo: c.read(),
                ),
                child: const CompareScreen(),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.advice,
              builder: (context, state) {
                final style = ParentingStyle.values
                    .asNameMap()[state.uri.queryParameters['style']];
                return ChangeNotifierProvider(
                  key: ValueKey(style),
                  create: (c) => AdviceViewModel(
                    session: c.read(),
                    content: c.read(),
                    style: style,
                  ),
                  child: const AdviceScreen(),
                );
              },
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.settings,
              builder: (context, _) => ChangeNotifierProvider(
                create: (c) => SettingsViewModel(
                  session: c.read(),
                  auth: c.read(),
                  profiles: c.read(),
                  families: c.read(),
                  reminders: c.read(),
                  reminderSync: c.read(),
                  assessments: c.read(),
                ),
                child: const SettingsScreen(),
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);
