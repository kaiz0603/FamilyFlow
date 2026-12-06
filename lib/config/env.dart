/// Build-time environment, chosen with `--dart-define=ENV=dev|prod`.
enum Env {
  dev,
  prod;

  static final Env current = Env.values.byName(
    const String.fromEnvironment('ENV', defaultValue: 'dev'),
  );

  /// Dev talks to the local emulators by default; `--dart-define=USE_EMULATOR=false` uses the real dev project.
  static const bool useEmulator = bool.fromEnvironment(
    'USE_EMULATOR',
    defaultValue: true,
  );

  /// The owner's workers.dev subdomain (Cloudflare dashboard → Workers).
  /// Not a secret: the Worker checks the user's ID token.
  static const _workersSubdomain = 'kaiz0603';

  /// The Assistant Worker (`worker/`, ADR 0009) for this environment.
  String get assistantUrl =>
      'https://familyflow-assistant-$name.$_workersSubdomain.workers.dev';

  /// Overrides the emulator host, e.g. `localhost` on a USB phone with `adb reverse`.
  static const String emulatorHost = String.fromEnvironment('EMULATOR_HOST');
}
