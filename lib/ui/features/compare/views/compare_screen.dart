import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/router.dart';
import '../../../../domain/models/user_profile.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/motion.dart';
import '../../../core/theme.dart';
import '../../../core/ui_components.dart';
import '../view_models/compare_view_model.dart';
import 'parent_comparison_card.dart';

class CompareScreen extends StatelessWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<CompareViewModel>();
    final scheme = Theme.of(context).colorScheme;

    return AmbientBackdrop(
      mood: AmbientMood.aurora,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l.tabCompare)),
        body: vm.loading
            ? const Center(child: CircularProgressIndicator())
            : !vm.hasFamily
            ? ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  FadeSlideIn(
                    child: SoftCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          IconBadge(
                            icon: Icons.insights_rounded,
                            size: 56,
                            iconSize: 28,
                            radius: 16,
                            background: context.palette.lavenderSoft,
                            foreground: context.palette.onLavenderSoft,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l.compareNoFamily,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: 18),
                          FilledButton.tonalIcon(
                            onPressed: () =>
                                context.push(Routes.sandboxTab('compare')),
                            icon: const Icon(Icons.explore_outlined, size: 19),
                            label: Text(l.sandboxEntryButton),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: [
                  for (final (i, c) in vm.cards.indexed) ...[
                    FadeSlideIn(
                      delay: Duration(milliseconds: (i * 55).clamp(0, 165)),
                      child: ParentComparisonCard(
                        comparison: c,
                        isParent: vm.isParent,
                        children: vm.children,
                        viewerUid: vm.me!.uid,
                        viewerName: vm.me!.displayName,
                        cardIndex: i,
                        showAssistantButtons: assistantAllowed(
                          vm.me!.birthYear,
                        ),
                        onAskAssistant: (focus) =>
                            context.push(Routes.assistant(focus)),
                        onTryTalkCard: (theme) =>
                            context.push(Routes.talkDeck(theme)),
                        onTakeSelfCheck: () => context.push(
                          Routes.assessment(vm.me!.uid, vm.me!.displayName),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (!vm.isParent && vm.cards.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SoftCallout(
                        icon: Icons.insights_outlined,
                        text: l.compareChildNone,
                      ),
                    ),
                  for (final p in vm.unratedParents)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: FilledButton.tonalIcon(
                        onPressed: () => context.push(
                          Routes.assessment(p.uid, p.displayName),
                        ),
                        icon: const Icon(Icons.quiz_outlined, size: 19),
                        label: Text(l.compareRateParent(p.displayName)),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
