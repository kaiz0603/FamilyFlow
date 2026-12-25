import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../utils/result.dart';
import 'app_error_text.dart';
import 'ui_components.dart';

/// Full-width primary button that shows a spinner while [busy].
class BusyButton extends StatelessWidget {
  const BusyButton({
    super.key,
    required this.label,
    required this.busy,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final bool busy;
  final IconData? icon;

  /// Null disables the button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final child = busy
        ? SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: scheme.onPrimary,
            ),
          )
        : Text(label);

    if (icon != null && !busy) {
      return FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: child,
      );
    }

    return FilledButton(onPressed: busy ? null : onPressed, child: child);
  }
}

/// Inline error callout under a form; renders nothing when [error] is null.
class ErrorLine extends StatelessWidget {
  const ErrorLine(this.error, {super.key});

  final AppError? error;

  @override
  Widget build(BuildContext context) {
    final e = error;
    if (e == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: SoftCallout(
          icon: Icons.error_outline_rounded,
          text: e.message(AppLocalizations.of(context)),
          background: scheme.errorContainer,
          foreground: scheme.onErrorContainer,
          iconColor: scheme.error,
        ),
      ),
    );
  }
}

/// Centered, width-limited scrolling column for forms.
class FormPage extends StatelessWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AmbientBackdrop(
      mood: AmbientMood.sunrise,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(title)),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (subtitle != null) ...[
                      Text(subtitle!, style: text.bodyMedium),
                      const SizedBox(height: 18),
                    ],
                    ...children,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
