import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/router.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../utils/result.dart';
import '../../../core/app_error_text.dart';
import '../../../core/form_widgets.dart';
import '../../../core/theme.dart';
import '../../../core/ui_components.dart';
import '../view_models/challenge_view_model.dart';

/// Pick Participants for a Challenge from one Advice card (PRD F7.1).
class StartChallengeScreen extends StatefulWidget {
  const StartChallengeScreen({
    super.key,
    required this.adviceId,
    required this.title,
  });

  final String adviceId;
  final String title;

  @override
  State<StartChallengeScreen> createState() => _StartChallengeScreenState();
}

class _StartChallengeScreenState extends State<StartChallengeScreen> {
  Set<String>? _picked;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<ChallengeViewModel>();
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final picked = _picked ??= {vm.me!.uid};

    return AmbientBackdrop(
      mood: AmbientMood.sunrise,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l.newChallengeTitle)),
        body: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            8,
            16,
            28 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            HeroSurfaceCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SoftPill(
                    icon: Icons.flag_rounded,
                    label: l.weeklyChallenge,
                    background: Colors.black.withValues(alpha: 0.24),
                    foreground: p.onHero,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.title,
                    style: text.titleLarge?.copyWith(color: p.onHero),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l.challengeWeekInfo,
                    style: text.bodySmall?.copyWith(color: p.onHeroMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            SectionHeader(title: l.challengeParticipants),
            SoftCard(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  for (final (i, m) in vm.members.indexed) ...[
                    if (i > 0)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Divider(),
                      ),
                    CheckboxListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 2,
                      ),
                      secondary: MemberAvatar(name: m.displayName, seed: m.uid),
                      value: picked.contains(m.uid),
                      title: Text(m.displayName),
                      onChanged: (on) => setState(
                        () => on! ? picked.add(m.uid) : picked.remove(m.uid),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (picked.isEmpty) ...[
              const SizedBox(height: 12),
              SoftCallout(
                icon: Icons.info_outline_rounded,
                text: l.challengeNeedParticipant,
                background: scheme.errorContainer,
                foreground: scheme.onErrorContainer,
                iconColor: scheme.error,
              ),
            ],
            if (vm.hasActive) ...[
              const SizedBox(height: 12),
              SoftCallout(
                icon: Icons.flag_outlined,
                text: AppError.challengeActive.message(l),
                background: p.amberSoft,
                foreground: p.onAmberSoft,
                iconColor: p.onAmberSoft,
              ),
            ],
            if (vm.error != null) ...[
              const SizedBox(height: 12),
              ErrorLine(vm.error),
            ],
            const SizedBox(height: 20),
            BusyButton(
              label: l.startAction,
              icon: Icons.play_arrow_rounded,
              busy: vm.busy,
              onPressed: picked.isEmpty || vm.hasActive
                  ? null
                  : () async {
                      HapticFeedback.mediumImpact();
                      // Keep the Family's member order, not the tap order.
                      final ok = await vm.start(
                        adviceId: widget.adviceId,
                        title: widget.title,
                        participants: [
                          for (final m in vm.members)
                            if (picked.contains(m.uid)) m.uid,
                        ],
                      );
                      if (ok && context.mounted) context.go(Routes.home);
                    },
            ),
          ],
        ),
      ),
    );
  }
}
