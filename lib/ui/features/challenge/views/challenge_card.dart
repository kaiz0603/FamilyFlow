import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/router.dart';
import '../../../../domain/models/challenge.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/form_widgets.dart';
import '../../../core/motion.dart';
import '../../../core/theme.dart';
import '../../../core/ui_components.dart';
import '../view_models/challenge_view_model.dart';

/// Home: the running Challenge with its check-in grid, the finished week's
/// totals, or a pointer to Advice when there is none (PRD F7.3, F7.4).
class ChallengeCard extends StatelessWidget {
  const ChallengeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<ChallengeViewModel>();
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final c = vm.challenge;
    final over = c == null || c.isOver(vm.today);

    if (!over) {
      final dayNum = (c.days.indexOf(vm.today) + 1).clamp(1, c.days.length);
      final checkedToday = c.checkedIn(vm.me!.uid, vm.today);
      return HeroSurfaceCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SoftPill(
                  icon: Icons.flag_rounded,
                  label: l.challengeTitle,
                  background: Colors.black.withValues(alpha: 0.24),
                  foreground: p.onHero,
                ),
                SoftPill(
                  label: l.challengeDay(dayNum),
                  background: Colors.black.withValues(alpha: 0.24),
                  foreground: p.onHero,
                ),
              ],
            ),
            const SizedBox(height: 11),
            Text(c.title, style: text.titleLarge?.copyWith(color: p.onHero)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
              ),
              child: _Grid(challenge: c, today: vm.today, onHero: true),
            ),
            if (vm.error != null) ...[
              const SizedBox(height: 10),
              ErrorLine(vm.error),
            ],
            const SizedBox(height: 12),
            if (vm.canCheckIn)
              PressableScale(
                child: FilledButton.icon(
                  onPressed: vm.busy
                      ? null
                      : () {
                          HapticFeedback.lightImpact();
                          vm.checkIn();
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: p.onHero,
                    foregroundColor: p.heroEnd,
                    disabledBackgroundColor: p.onHero.withValues(alpha: 0.7),
                  ),
                  icon: vm.busy
                      ? SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: p.heroEnd,
                          ),
                        )
                      : const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 20,
                        ),
                  label: Text(l.checkInToday),
                ),
              )
            else if (checkedToday)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.24),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_rounded, size: 19, color: p.onHero),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        l.checkedInToday,
                        style: text.labelLarge?.copyWith(color: p.onHero),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    }

    return SoftCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconBadge(
                icon: c == null
                    ? Icons.flag_outlined
                    : Icons.emoji_events_rounded,
                size: 38,
                iconSize: 20,
                radius: 12,
                background: c == null ? scheme.primaryContainer : p.amberSoft,
                foreground: c == null
                    ? scheme.onPrimaryContainer
                    : p.onAmberSoft,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c == null ? l.challengeTitle : l.challengeFinishedTitle,
                      style: text.titleMedium,
                    ),
                    if (c == null)
                      Text(l.challengeNone, style: text.bodySmall)
                    else
                      Text(c.title, style: text.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          if (c != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
              decoration: BoxDecoration(
                color: p.subtleSurface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: _Grid(challenge: c, today: vm.today, onHero: false),
            ),
          ],
          if (vm.error != null) ...[
            const SizedBox(height: 10),
            ErrorLine(vm.error),
          ],
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.go(Routes.advice),
            icon: const Icon(Icons.lightbulb_outline_rounded, size: 19),
            label: Text(c == null ? l.browseAdvice : l.startNextChallenge),
          ),
        ],
      ),
    );
  }
}

/// One row per Participant, one cell per day; each row reads as one summary.
class _Grid extends StatelessWidget {
  const _Grid({
    required this.challenge,
    required this.today,
    required this.onHero,
  });

  final Challenge challenge;
  final String today;
  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<ChallengeViewModel>();
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final days = challenge.days;
    final headerColor = onHero ? p.onHeroMuted : scheme.onSurfaceVariant;
    final nameColor = onHero ? p.onHero : scheme.onSurface;

    return Column(
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              const Spacer(flex: 2),
              for (final d in days)
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      DateFormat.E(locale).format(DateTime.parse(d)),
                      maxLines: 1,
                      softWrap: false,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: d == today
                            ? (onHero ? p.onHero : scheme.primary)
                            : headerColor,
                        fontWeight: d == today
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: 38),
            ],
          ),
        ),
        const SizedBox(height: 4),
        for (final uid in challenge.participants)
          Semantics(
            container: true,
            label: l.challengeRowSummary(
              vm.nameOf(uid) ?? l.formerMember,
              challenge.countFor(uid),
            ),
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        vm.nameOf(uid) ?? l.formerMember,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: nameColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    for (final d in days)
                      Expanded(
                        child: Center(
                          child: _CheckDot(
                            checked: challenge.checkedIn(uid, d),
                            isToday: d == today,
                            onHero: onHero,
                          ),
                        ),
                      ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 38),
                      child: Text(
                        '${challenge.countFor(uid)}/${Challenge.length}',
                        textAlign: TextAlign.end,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: headerColor,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CheckDot extends StatelessWidget {
  const _CheckDot({
    required this.checked,
    required this.isToday,
    required this.onHero,
  });

  final bool checked;
  final bool isToday;
  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final dur = reduce ? Duration.zero : AppMotion.micro;

    final fill = checked
        ? (onHero ? p.onHero : scheme.primary)
        : Colors.transparent;
    final border = checked
        ? fill
        : isToday
        ? (onHero ? p.heroGlow : scheme.primary)
        : (onHero ? Colors.white.withValues(alpha: 0.55) : scheme.outline);

    return AnimatedScale(
      scale: reduce ? 1.0 : (checked ? 1.0 : (isToday ? 1.04 : 0.96)),
      duration: dur,
      curve: AppMotion.pop,
      child: AnimatedContainer(
        duration: dur,
        curve: AppMotion.easeOut,
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
          border: Border.all(
            color: border,
            width: isToday && !checked ? 2.2 : 1.5,
          ),
          boxShadow: isToday && !checked
              ? [
                  BoxShadow(
                    color: (onHero ? p.heroGlow : scheme.primary).withValues(
                      alpha: 0.35,
                    ),
                    blurRadius: 8,
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: AnimatedSwitcher(
          duration: dur,
          transitionBuilder: (child, anim) => ScaleTransition(
            scale: Tween(
              begin: 0.88,
              end: 1.0,
            ).animate(CurvedAnimation(parent: anim, curve: AppMotion.easeOut)),
            child: FadeTransition(opacity: anim, child: child),
          ),
          child: checked
              ? Icon(
                  Icons.check_rounded,
                  key: const ValueKey('checked'),
                  size: 14,
                  color: onHero ? p.heroEnd : scheme.onPrimary,
                )
              : const SizedBox.shrink(key: ValueKey('empty')),
        ),
      ),
    );
  }
}

/// Home: newest Activity first, live while the app is open (PRD F8.1, F8.2).
/// Collapses to the latest 4 items by default so Home stays compact.
class ActivityList extends StatefulWidget {
  const ActivityList({super.key});

  static const _collapsedLimit = 4;

  @override
  State<ActivityList> createState() => _ActivityListState();
}

class _ActivityListState extends State<ActivityList> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<ChallengeViewModel>();
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final when = DateFormat.MMMd(locale).add_Hm();
    final total = vm.activity.length;
    final hasOverflow = total > ActivityList._collapsedLimit;
    final visible = _expanded || !hasOverflow
        ? vm.activity
        : vm.activity.sublist(0, ActivityList._collapsedLimit);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: l.activityTitle,
          trailing: hasOverflow
              ? TextButton(
                  onPressed: () => setState(() => _expanded = !_expanded),
                  child: Text(
                    _expanded ? l.activityShowLess : l.activityShowAll(total),
                  ),
                )
              : null,
        ),
        SoftCard(
          padding: vm.activity.isEmpty
              ? const EdgeInsets.all(16)
              : const EdgeInsets.symmetric(vertical: 4),
          child: vm.activity.isEmpty
              ? Row(
                  children: [
                    IconBadge(
                      icon: Icons.history_rounded,
                      background: p.subtleSurface,
                      foreground: scheme.onSurfaceVariant,
                      size: 36,
                      iconSize: 18,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l.activityEmpty,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    for (final (i, a) in visible.indexed) ...[
                      if (i > 0)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14),
                          child: Divider(),
                        ),
                      ListTile(
                        dense: true,
                        visualDensity: VisualDensity.compact,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 0,
                        ),
                        leading: _activityBadge(a.type, scheme, p),
                        title: Text(
                          _text(l, a, vm.nameOf(a.actorId) ?? l.formerMember),
                        ),
                        subtitle: Text(when.format(a.createdAt)),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  static Widget _activityBadge(
    ActivityType t,
    ColorScheme scheme,
    AppPalette p,
  ) => switch (t) {
    ActivityType.memberJoined => IconBadge(
      icon: Icons.person_add_alt_1_rounded,
      background: scheme.primaryContainer,
      foreground: scheme.onPrimaryContainer,
      size: 36,
      iconSize: 18,
    ),
    ActivityType.memberLeft => IconBadge(
      icon: Icons.person_remove_outlined,
      background: p.subtleSurface,
      foreground: scheme.onSurfaceVariant,
      size: 36,
      iconSize: 18,
    ),
    ActivityType.assessmentDone => IconBadge(
      icon: Icons.quiz_outlined,
      background: p.warmAccentSoft,
      foreground: p.onWarmAccentSoft,
      size: 36,
      iconSize: 18,
    ),
    ActivityType.challengeStarted => IconBadge(
      icon: Icons.flag_rounded,
      background: scheme.primaryContainer,
      foreground: scheme.onPrimaryContainer,
      size: 36,
      iconSize: 18,
    ),
    ActivityType.challengeFinished => IconBadge(
      icon: Icons.emoji_events_rounded,
      background: p.amberSoft,
      foreground: p.onAmberSoft,
      size: 36,
      iconSize: 18,
    ),
  };

  static String _text(AppLocalizations l, ActivityEntry a, String name) =>
      switch (a.type) {
        ActivityType.memberJoined => l.activityMemberJoined(name),
        ActivityType.memberLeft => l.activityMemberLeft(name),
        ActivityType.assessmentDone => l.activityAssessmentDone(name),
        ActivityType.challengeStarted => l.activityChallengeStarted(name),
        ActivityType.challengeFinished => l.activityChallengeFinished,
      };
}
