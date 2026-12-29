import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/router.dart';
import '../../../../domain/assessment/scoring.dart';
import '../../../../domain/models/assessment.dart';
import '../../../../domain/models/challenge.dart';
import '../../../../domain/models/mood_weather.dart';
import '../../../../domain/models/weekly_wrapped.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/motion.dart';
import '../../../core/theme.dart';
import '../../../core/ui_components.dart';
import '../../mood_weather/mood_weather_style.dart';
import '../view_models/weekly_wrapped_view_model.dart';

/// Full-screen interactive Weekly Family Wrapped story view.
/// When [previewSummary] is provided (e.g. from Sample Family Sandbox), renders
/// directly without reading [WeeklyWrappedViewModel].
class WeeklyWrappedScreen extends StatelessWidget {
  const WeeklyWrappedScreen({
    super.key,
    this.previewSummary,
    this.onNextStepAction,
    this.isDemo = false,
  });

  final WeeklyWrappedSummary? previewSummary;
  final void Function(WrappedNextStep step)? onNextStepAction;
  final bool isDemo;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (previewSummary case final preview?) {
      return WeeklyWrappedStoryView(
        summary: preview,
        onNextStepAction: onNextStepAction,
        isDemo: isDemo,
      );
    }

    final vm = context.watch<WeeklyWrappedViewModel>();
    final summary = vm.summaryFor(l.formerMember);
    if (vm.loading || summary == null) {
      return AmbientBackdrop(
        mood: AmbientMood.aurora,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(title: Text(l.wrappedScreenTitle)),
          body: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return WeeklyWrappedStoryView(
      summary: summary,
      onNextStepAction: (step) {
        final router = GoRouter.of(context);
        Navigator.of(context).pop();
        switch (step) {
          case WrappedNextStep.checkInChallenge:
            router.go(Routes.home);
          case WrappedNextStep.revealTalkCard:
            router.push(Routes.talkDeck());
          case WrappedNextStep.checkInMood:
            router.push(Routes.moodWeather);
          case WrappedNextStep.startChallenge:
            router.go(Routes.advice);
          case WrappedNextStep.takeAssessment:
            router.go(Routes.home);
          case WrappedNextStep.exploreCompare:
            router.go(Routes.compare);
        }
      },
    );
  }
}

/// Pure presentation widget for the 5-slide Weekly Family Wrapped experience.
class WeeklyWrappedStoryView extends StatefulWidget {
  const WeeklyWrappedStoryView({
    super.key,
    required this.summary,
    this.onNextStepAction,
    this.isDemo = false,
  });

  final WeeklyWrappedSummary summary;
  final void Function(WrappedNextStep step)? onNextStepAction;
  final bool isDemo;

  static const slideCount = 5;

  @override
  State<WeeklyWrappedStoryView> createState() => _WeeklyWrappedStoryViewState();
}

class _WeeklyWrappedStoryViewState extends State<WeeklyWrappedStoryView> {
  final _pageController = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goTo(int next) {
    final clamped = next.clamp(0, WeeklyWrappedStoryView.slideCount - 1);
    if (clamped == _page) return;
    HapticFeedback.selectionClick();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _pageController.jumpToPage(clamped);
    } else {
      _pageController.animateToPage(
        clamped,
        duration: AppMotion.standard,
        curve: AppMotion.easeOut,
      );
    }
  }

  void _share(AppLocalizations l, String range) {
    final s = widget.summary;
    SharePlus.instance.share(
      ShareParams(
        text: l.wrappedShareText(
          s.familyName,
          range,
          s.checkInsInWeek,
          s.moodCheckInsInWeek,
          s.talkRevealedInWeek,
          s.assessmentsInWeek,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final fmt = DateFormat.MMMd(locale);
    final range =
        '${fmt.format(widget.summary.weekStart)} – ${fmt.format(widget.summary.weekEnd)}';
    final reduce = MediaQuery.disableAnimationsOf(context);

    final mood = switch (_page) {
      0 => AmbientMood.sunrise,
      1 => AmbientMood.warmth,
      2 => AmbientMood.companion,
      3 => AmbientMood.aurora,
      _ => AmbientMood.calm,
    };

    return AmbientBackdrop(
      mood: mood,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l.wrappedScreenTitle),
          actions: [
            IconButton(
              tooltip: l.wrappedShare,
              onPressed: () => _share(l, range),
              icon: const Icon(Icons.share_rounded),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        for (
                          var i = 0;
                          i < WeeklyWrappedStoryView.slideCount;
                          i++
                        ) ...[
                          if (i > 0) const SizedBox(width: 6),
                          Expanded(
                            child: AnimatedContainer(
                              duration: reduce
                                  ? Duration.zero
                                  : AppMotion.micro,
                              height: 5,
                              decoration: BoxDecoration(
                                color: i <= _page
                                    ? scheme.primary
                                    : p.cardBorder,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (widget.isDemo)
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: SoftPill(
                                icon: Icons.explore_rounded,
                                label: l.sandboxBannerBadge,
                                background: p.amberSoft,
                                foreground: p.onAmberSoft,
                              ),
                            ),
                          )
                        else
                          const Spacer(),
                        const SizedBox(width: 8),
                        Text(
                          l.wrappedSlideCounter(
                            _page + 1,
                            WeeklyWrappedStoryView.slideCount,
                          ),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    _CoverSlide(summary: widget.summary, range: range),
                    _ChallengeSlide(summary: widget.summary),
                    _ConnectionSlide(summary: widget.summary),
                    _UnderstandingSlide(summary: widget.summary),
                    _NextWeekSlide(
                      summary: widget.summary,
                      onShare: () => _share(l, range),
                      onNextStepAction: widget.onNextStepAction,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  children: [
                    if (_page > 0) ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _goTo(_page - 1),
                          icon: const Icon(Icons.arrow_back_rounded, size: 18),
                          label: Text(l.wrappedPrevious),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: FilledButton.icon(
                        iconAlignment:
                            _page < WeeklyWrappedStoryView.slideCount - 1
                            ? IconAlignment.end
                            : IconAlignment.start,
                        onPressed: _page < WeeklyWrappedStoryView.slideCount - 1
                            ? () => _goTo(_page + 1)
                            : () => Navigator.of(context).pop(),
                        icon: Icon(
                          _page < WeeklyWrappedStoryView.slideCount - 1
                              ? Icons.arrow_forward_rounded
                              : Icons.check_rounded,
                          size: 18,
                        ),
                        label: Text(
                          _page < WeeklyWrappedStoryView.slideCount - 1
                              ? l.wrappedNext
                              : l.wrappedDone,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoverSlide extends StatelessWidget {
  const _CoverSlide({required this.summary, required this.range});

  final WeeklyWrappedSummary summary;
  final String range;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    final (headline, body) = switch (summary.tone) {
      WrappedTone.thriving => (
        l.wrappedToneThriving,
        l.wrappedCoverSubThriving,
      ),
      WrappedTone.steady => (l.wrappedToneSteady, l.wrappedCoverSubSteady),
      WrappedTone.freshStart => (l.wrappedToneFresh, l.wrappedCoverSubFresh),
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FadeSlideIn(
            child: HeroSurfaceCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      SoftPill(
                        icon: Icons.auto_awesome_rounded,
                        label: summary.familyName,
                        background: Colors.black.withValues(alpha: 0.24),
                        foreground: p.onHero,
                      ),
                      SoftPill(
                        label: range,
                        background: Colors.black.withValues(alpha: 0.24),
                        foreground: p.onHero,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    headline,
                    style: text.headlineMedium?.copyWith(color: p.onHero),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    body,
                    style: text.bodyLarge?.copyWith(color: p.onHeroMuted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 55),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 300;
                final tiles = [
                  _MetricTile(
                    icon: Icons.check_circle_outline_rounded,
                    value: '${summary.checkInsInWeek}',
                    label: l.wrappedMetricCheckIns,
                    background: scheme.primaryContainer,
                    foreground: scheme.onPrimaryContainer,
                  ),
                  _MetricTile(
                    icon: summary.dominantMood?.icon ?? Icons.wb_sunny_outlined,
                    value: '${summary.moodCheckInsInWeek}',
                    label: l.wrappedMetricMoods,
                    background: p.amberSoft,
                    foreground: p.onAmberSoft,
                  ),
                  _MetricTile(
                    icon: Icons.style_outlined,
                    value: '${summary.talkRevealedInWeek}',
                    label: l.wrappedMetricTalks,
                    background: p.lavenderSoft,
                    foreground: p.onLavenderSoft,
                  ),
                  _MetricTile(
                    icon: Icons.quiz_outlined,
                    value: '${summary.assessmentsInWeek}',
                    label: l.wrappedMetricAssessments,
                    background: p.skySoft,
                    foreground: p.onSkySoft,
                  ),
                ];
                if (narrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, t) in tiles.indexed) ...[
                        if (i > 0) const SizedBox(height: 10),
                        t,
                      ],
                    ],
                  );
                }
                return Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: tiles[0]),
                        const SizedBox(width: 10),
                        Expanded(child: tiles[1]),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: tiles[2]),
                        const SizedBox(width: 10),
                        Expanded(child: tiles[3]),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(
            icon: icon,
            background: background,
            foreground: foreground,
            size: 36,
            iconSize: 19,
            radius: 11,
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: text.headlineMedium?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: text.bodySmall),
        ],
      ),
    );
  }
}

class _ChallengeSlide extends StatelessWidget {
  const _ChallengeSlide({required this.summary});

  final WeeklyWrappedSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final challenge = summary.challenge;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SoftCard(
            padding: const EdgeInsets.all(22),
            child: challenge == null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconBadge(
                        icon: Icons.flag_outlined,
                        size: 50,
                        iconSize: 26,
                        radius: 15,
                        background: p.warmAccentSoft,
                        foreground: p.onWarmAccentSoft,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l.wrappedChallengeEmptyTitle,
                        style: text.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l.wrappedChallengeEmptyBody,
                        style: text.bodyLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  )
                : Column(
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
                            label: l.wrappedChallengeSlideTitle,
                            background: p.warmAccentSoft,
                            foreground: p.onWarmAccentSoft,
                          ),
                          SoftPill(
                            label: summary.challengeIsOver
                                ? l.wrappedChallengeCompletedBadge
                                : l.wrappedChallengeInProgressBadge,
                            background: summary.challengeIsOver
                                ? p.amberSoft
                                : scheme.primaryContainer,
                            foreground: summary.challengeIsOver
                                ? p.onAmberSoft
                                : scheme.onPrimaryContainer,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(challenge.title, style: text.titleLarge),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: p.subtleSurface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l.wrappedChallengeCompletion(
                                      summary.challengeCompletionPercent,
                                    ),
                                    style: text.titleSmall?.copyWith(
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${summary.challengeTotalCheckIns}/${summary.challengePossibleCheckIns}',
                                  style: text.labelLarge?.copyWith(
                                    color: scheme.primary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: summary.challengeCompletionRate,
                                minHeight: 10,
                                backgroundColor: p.cardBorder,
                                color: scheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      for (final (i, stat) in summary.participantStats.indexed)
                        Padding(
                          padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
                          child: Row(
                            children: [
                              MemberAvatar(
                                name: stat.displayName,
                                seed: stat.uid,
                                radius: 18,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          stat.displayName,
                                          style: text.titleSmall?.copyWith(
                                            color: scheme.onSurface,
                                          ),
                                        ),
                                        if (stat.isTopContributor)
                                          SoftPill(
                                            icon: Icons.star_rounded,
                                            label: l.wrappedChallengeTopBadge,
                                            background: p.amberSoft,
                                            foreground: p.onAmberSoft,
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: LinearProgressIndicator(
                                        value:
                                            (stat.checkIns / Challenge.length)
                                                .clamp(0.0, 1.0),
                                        minHeight: 7,
                                        backgroundColor: p.subtleSurface,
                                        color: stat.isTopContributor
                                            ? p.amberAccent
                                            : scheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '${stat.checkIns}/${Challenge.length}',
                                style: text.labelLarge?.copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _ConnectionSlide extends StatelessWidget {
  const _ConnectionSlide({required this.summary});

  final WeeklyWrappedSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final dominant = summary.dominantMood;
    final dominantColors = dominant?.colors(p, scheme);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SoftCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SoftPill(
                  icon: dominant?.icon ?? Icons.wb_sunny_outlined,
                  label: l.wrappedConnectionMoodTitle,
                  background: dominantColors?.bg ?? p.skySoft,
                  foreground: dominantColors?.fg ?? p.onSkySoft,
                ),
                const SizedBox(height: 14),
                if (summary.moodCheckInsInWeek == 0 || dominant == null) ...[
                  Text(l.wrappedMoodEmptyTitle, style: text.titleLarge),
                  const SizedBox(height: 6),
                  Text(
                    l.wrappedMoodEmptyBody,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ] else ...[
                  Text(
                    l.wrappedMoodDominant(dominant.label(l)),
                    style: text.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l.wrappedMoodSummary(
                      summary.moodCheckInsInWeek,
                      summary.moodParticipantsCount,
                    ),
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final mood in MoodWeather.values)
                        if ((summary.moodWeatherCounts[mood] ?? 0) > 0)
                          SoftPill(
                            icon: mood.icon,
                            label:
                                '${mood.label(l)} ×${summary.moodWeatherCounts[mood]}',
                            background: mood.colors(p, scheme).bg,
                            foreground: mood.colors(p, scheme).fg,
                          ),
                    ],
                  ),
                  if (summary.roughMoodCount > 0) ...[
                    const SizedBox(height: 14),
                    SoftCallout(
                      icon: Icons.favorite_outline_rounded,
                      background: p.warmAccentSoft,
                      foreground: p.onWarmAccentSoft,
                      iconColor: p.onWarmAccentSoft,
                      text: l.wrappedMoodRoughCareNote,
                    ),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SoftPill(
                  icon: Icons.style_outlined,
                  label: l.wrappedConnectionTalkTitle,
                  background: p.lavenderSoft,
                  foreground: p.onLavenderSoft,
                ),
                const SizedBox(height: 14),
                if (summary.talkReflectionsInWeek == 0) ...[
                  Text(l.wrappedTalkEmptyTitle, style: text.titleLarge),
                  const SizedBox(height: 6),
                  Text(
                    l.wrappedTalkEmptyBody,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ] else if (summary.talkRevealedInWeek > 0) ...[
                  Text(
                    l.wrappedTalkSummaryRevealed(summary.talkRevealedInWeek),
                    style: text.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l.wrappedTalkReflectionsCount(
                      summary.talkReflectionsInWeek,
                    ),
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ] else ...[
                  Text(
                    l.wrappedTalkSealedOnlyTitle(summary.talkReflectionsInWeek),
                    style: text.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l.wrappedTalkSealedOnlyBody,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (summary.talkPendingForViewer) ...[
                  const SizedBox(height: 14),
                  SoftCallout(
                    icon: Icons.mark_chat_unread_outlined,
                    background: p.lavenderSoft,
                    foreground: p.onLavenderSoft,
                    iconColor: p.onLavenderSoft,
                    text: l.wrappedTalkPendingCallout,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UnderstandingSlide extends StatelessWidget {
  const _UnderstandingSlide({required this.summary});

  final WeeklyWrappedSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final gap = summary.gapHighlight;
    final trend = summary.trendHighlight;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SoftCard(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SoftPill(
                  icon: Icons.insights_rounded,
                  label: l.wrappedUnderstandingTitle,
                  background: p.lavenderSoft,
                  foreground: p.onLavenderSoft,
                ),
                const SizedBox(height: 16),
                if (gap == null) ...[
                  Text(
                    l.wrappedUnderstandingEmptyTitle,
                    style: text.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.wrappedUnderstandingEmptyBody,
                    style: text.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ] else ...[
                  SoftPill(
                    icon: gap.isAligned
                        ? Icons.check_circle_outline_rounded
                        : Icons.forum_outlined,
                    label: gap.isAligned
                        ? l.wrappedGapAlignedBadge
                        : l.wrappedGapTalkBadge,
                    background: gap.isAligned
                        ? scheme.primaryContainer
                        : p.warmAccentSoft,
                    foreground: gap.isAligned
                        ? scheme.onPrimaryContainer
                        : p.onWarmAccentSoft,
                  ),
                  const SizedBox(height: 14),
                  Text(_gapText(l, gap), style: text.titleLarge),
                ],
                if (trend != null) ...[
                  const SizedBox(height: 16),
                  SoftCallout(
                    icon: trend.delta > 0
                        ? Icons.trending_up_rounded
                        : Icons.swap_vert_rounded,
                    background: trend.delta > 0
                        ? scheme.primaryContainer.withValues(alpha: 0.65)
                        : p.subtleSurface,
                    foreground: trend.delta > 0
                        ? scheme.onPrimaryContainer
                        : scheme.onSurface,
                    iconColor: trend.delta > 0
                        ? scheme.onPrimaryContainer
                        : scheme.primary,
                    text: trend.delta > 0
                        ? l.wrappedTrendUp(
                            trend.raterName,
                            trend.dimension == Dimension.warmth
                                ? 'warmth'
                                : 'demandingness',
                            trend.delta,
                          )
                        : l.wrappedTrendDown(
                            trend.raterName,
                            trend.dimension == Dimension.warmth
                                ? 'warmth'
                                : 'demandingness',
                            trend.delta.abs(),
                          ),
                  ),
                ],
                if (summary.assessmentsInWeek > 0) ...[
                  const SizedBox(height: 16),
                  SoftCallout(
                    icon: Icons.quiz_outlined,
                    text: l.wrappedAssessmentsThisWeek(
                      summary.assessmentsInWeek,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _gapText(AppLocalizations l, WrappedGapHighlight gap) {
    final dim = gap.dimension == Dimension.warmth ? 'warmth' : 'demandingness';
    if (gap.band == GapBand.same) {
      return l.gapSame(gap.childName, gap.parentName, dim);
    }
    return l.gapDiff(
      gap.childName,
      gap.parentName,
      dim,
      gap.band == GapBand.large ? 'large' : 'some',
      gap.delta > 0 ? 'more' : 'less',
    );
  }
}

class _NextWeekSlide extends StatelessWidget {
  const _NextWeekSlide({
    required this.summary,
    required this.onShare,
    this.onNextStepAction,
  });

  final WeeklyWrappedSummary summary;
  final VoidCallback onShare;
  final void Function(WrappedNextStep step)? onNextStepAction;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    final text = Theme.of(context).textTheme;

    final (ctaLabel, ctaIcon) = switch (summary.nextStep) {
      WrappedNextStep.checkInChallenge => (
        l.wrappedCtaCheckIn,
        Icons.check_circle_outline_rounded,
      ),
      WrappedNextStep.revealTalkCard => (
        l.wrappedCtaRevealTalk,
        Icons.style_outlined,
      ),
      WrappedNextStep.checkInMood => (
        l.wrappedCtaCheckInMood,
        Icons.wb_sunny_outlined,
      ),
      WrappedNextStep.startChallenge => (
        l.wrappedCtaStartChallenge,
        Icons.lightbulb_outline_rounded,
      ),
      WrappedNextStep.takeAssessment => (
        l.wrappedCtaTakeAssessment,
        Icons.quiz_outlined,
      ),
      WrappedNextStep.exploreCompare => (
        l.wrappedCtaCompare,
        Icons.insights_rounded,
      ),
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroSurfaceCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconBadge(
                  icon: Icons.favorite_outline_rounded,
                  background: Colors.black.withValues(alpha: 0.24),
                  foreground: p.onHero,
                  size: 48,
                  iconSize: 24,
                  radius: 15,
                ),
                const SizedBox(height: 18),
                Text(
                  l.wrappedNextWeekTitle,
                  style: text.headlineMedium?.copyWith(color: p.onHero),
                ),
                const SizedBox(height: 10),
                Text(
                  l.wrappedNextWeekBody,
                  style: text.bodyLarge?.copyWith(color: p.onHeroMuted),
                ),
                const SizedBox(height: 22),
                if (onNextStepAction != null)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.onHero,
                        foregroundColor: p.heroEnd,
                      ),
                      onPressed: () => onNextStepAction!(summary.nextStep),
                      icon: Icon(ctaIcon, size: 19),
                      label: Text(ctaLabel),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: onShare,
            icon: const Icon(Icons.share_rounded, size: 19),
            label: Text(l.wrappedShare),
          ),
        ],
      ),
    );
  }
}
