import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/router.dart';
import '../../app/session.dart';
import '../../domain/models/assessment.dart';
import '../../l10n/app_localizations.dart';
import 'assessment_labels.dart';
import 'theme.dart';

/// Scenario as the title; guidance and the weekly challenge when expanded.
class AdviceCard extends StatelessWidget {
  const AdviceCard({
    super.key,
    required this.advice,
    this.initiallyExpanded = false,
    this.allowStartChallenge = true,
  });

  final Advice advice;
  final bool initiallyExpanded;
  final bool allowStartChallenge;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = context.palette;
    final leadTag = advice.tags.isNotEmpty
        ? p.tagStyle(advice.tags.first, scheme)
        : p.tagStyle('', scheme);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: p.cardSurface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: p.cardBorder),
        boxShadow: [
          BoxShadow(
            color: p.cardShadow,
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: leadTag.accent, width: 4)),
          ),
          child: Theme(
            data: theme.copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              initiallyExpanded: initiallyExpanded,
              tilePadding: const EdgeInsets.fromLTRB(16, 6, 14, 6),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
              shape: const Border(),
              collapsedShape: const Border(),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              title: Text(advice.scenario, style: theme.textTheme.titleMedium),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final t in advice.tags)
                      Builder(
                        builder: (context) {
                          final ts = p.tagStyle(t, scheme);
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: ts.bg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(ts.icon, size: 13, color: ts.fg),
                                const SizedBox(width: 5),
                                Text(
                                  tagLabel(l, t),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: ts.fg,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
              children: [
                const Divider(),
                const SizedBox(height: 12),
                Text(advice.guidance, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [p.warmAccentSoft, p.warmAccentSoftEnd],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.flag_rounded,
                          size: 18,
                          color: p.onWarmAccentSoft,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '${l.weeklyChallenge}  ',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TextSpan(text: advice.challenge),
                            ],
                          ),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: p.onWarmAccentSoft,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Advice-only mode (no Family) or Sandbox has nobody to share a Challenge with.
                if (allowStartChallenge &&
                    context.watch<Session>().profile?.familyId != null) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        backgroundColor: scheme.primaryContainer,
                        foregroundColor: scheme.onPrimaryContainer,
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                      onPressed: () => context.push(
                        Routes.startChallenge(advice.id, advice.challenge),
                      ),
                      icon: const Icon(Icons.flag_outlined, size: 18),
                      label: Text(l.startChallenge),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
