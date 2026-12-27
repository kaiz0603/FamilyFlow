import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/router.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/form_widgets.dart';
import '../../../core/motion.dart';
import '../../../core/privacy_policy.dart';
import '../../../core/ui_components.dart';
import '../view_models/auth_view_model.dart';
import 'google_button.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return AmbientBackdrop(
      mood: AmbientMood.sunrise,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 440,
                    minHeight: (constraints.maxHeight - 44).clamp(
                      0,
                      double.infinity,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 16),
                      Column(
                        children: [
                          const FadeSlideIn(
                            offsetY: 10,
                            child: BrandMark(size: 98),
                          ),
                          const SizedBox(height: 18),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 55),
                            offsetY: 10,
                            child: Column(
                              children: [
                                Text(
                                  l.appTitle,
                                  style: text.headlineLarge,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 10),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Text(
                                    l.welcomeTagline,
                                    style: text.bodyLarge?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 36),
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 110),
                        offsetY: 14,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ErrorLine(context.watch<AuthViewModel>().error),
                            PressableScale(
                              child: FilledButton(
                                onPressed: () => context.push(Routes.signUp),
                                child: Text(l.signUp),
                              ),
                            ),
                            const SizedBox(height: 12),
                            PressableScale(
                              child: OutlinedButton(
                                onPressed: () => context.push(Routes.signIn),
                                child: Text(l.signIn),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const PressableScale(child: GoogleButton()),
                            const SizedBox(height: 12),
                            PressableScale(
                              child: FilledButton.tonalIcon(
                                onPressed: () => context.push(Routes.sandbox),
                                icon: const Icon(
                                  Icons.explore_outlined,
                                  size: 20,
                                ),
                                label: Text(l.sandboxEntryWelcome),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Center(
                              child: TextButton(
                                onPressed: () => openPrivacyPolicy(context),
                                child: Text(l.privacyPolicy),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
