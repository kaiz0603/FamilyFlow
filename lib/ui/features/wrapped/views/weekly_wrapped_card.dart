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
    this.compact = false,
  });

  final WeeklyWrappedSummary summary;
  final VoidCallback onTap;

  /// Vertical tile layout used inside Home's 2-column Bento row.
  final bool compact;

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
            summary.moodCheckInsInWeek,
            summary.talkRevealedInWeek,
          )
        : l.wrappedCardSubtitleFresh;

    return Semantics(
      button: true,
      child: MergeSemantics(
        child: SoftCard(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: compact
                ? [p.skySoft, p.cardSurface]
                : [p.lavenderSoft, p.cardSurface],
          ),
          borderColor: (compact ? p.skyAccent : p.lavenderAccent).withValues(
            alpha: 0.35,
          ),
          padding: EdgeInsets.all(compact ? 14 : 15),
          onTap: onTap,
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconBadge(
                          icon: Icons.auto_awesome_rounded,
                          size: 36,
                          iconSize: 19,
                          radius: 11,
                          background: p.cardSurface.withValues(alpha: 0.9),
                          foreground: p.onSkySoft,
                        ),
                        const Spacer(),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: p.onSkySoft,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l.wrappedCardTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(color: p.onSkySoft),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: p.onSkySoft),
                    ),
                  ],
                )
              : Row(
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
                                background: p.cardSurface.withValues(
                                  alpha: 0.85,
                                ),
                                foreground: p.onLavenderSoft,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            style: text.bodySmall?.copyWith(
                              color: p.onLavenderSoft,
                            ),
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
