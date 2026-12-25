import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/theme.dart';
import '../view_models/auth_view_model.dart';

/// "Continue with Google" for Welcome and Sign in. Needs an [AuthViewModel] above.
class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    return OutlinedButton(
      onPressed: vm.busy ? null : vm.signInWithGoogle,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        backgroundColor: p.cardSurface,
        foregroundColor: scheme.onSurface,
        side: BorderSide(color: scheme.outline, width: 1.3),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: p.subtleSurface,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                'G',
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              AppLocalizations.of(context).continueWithGoogle,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
