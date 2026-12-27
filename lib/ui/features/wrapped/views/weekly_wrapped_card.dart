import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/weekly_wrapped.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme.dart';
import '../../../core/ui_components.dart';

/// Compact Home teaser card that launches the Weekly Family Wrapped story deck.
/// Reused by both live [HomeScreen] and the Sample Family Sandbox.
class WeeklyWrappedCard extends StatelessWidget {
  const WeeklyWrappedCard({
    super.key,
    required this.summary,
    required this.onTap,
  });

  final WeeklyWrappedSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final range = _formatDateRange(summary.weekStart, summary.weekEnd, locale);
    final subtitle = summary.hasWeeklyActivity
        ? l.wrappedCardSubtitleActive(
            summary.checkInsInWeek,
            summary.activitiesInWeek,
          )
        : l.wrappedCardSubtitleFresh;

    return Semantics(
      button: true,
      child: MergeSemantics(
        child: SoftCard(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [p.lavenderSoft, p.cardSurface],
          ),
          borderColor: p.lavenderAccent.withValues(alpha: 0.35),
          padding: const EdgeInsets.all(16),
          onTap: onTap,
          child: Row(
            children: [
              IconBadge(
                icon: Icons.auto_awesome_rounded,
                background: p.cardSurface.withValues(alpha: 0.9),
                foreground: p.onLavenderSoft,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          l.wrappedCardTitle,
                          style: text.titleMedium?.copyWith(
                            color: p.onLavenderSoft,
                          ),
                        ),
                        SoftPill(
                          label: range,
                          background: p.cardSurface.withValues(alpha: 0.85),
                          foreground: p.onLavenderSoft,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: text.bodySmall?.copyWith(color: p.onLavenderSoft),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, color: p.onLavenderSoft),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatDateRange(DateTime start, DateTime end, String locale) {
  final fmt = DateFormat.MMMd(locale);
  return '${fmt.format(start)} – ${fmt.format(end)}';
}
