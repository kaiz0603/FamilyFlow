import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/router.dart';
import '../../../../domain/assessment/scoring.dart';
import '../../../../domain/models/assessment.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/advice_card.dart';
import '../../../core/assessment_labels.dart';
import '../../../core/form_widgets.dart';
import '../../../core/motion.dart';
import '../../../core/theme.dart';
import '../../../core/ui_components.dart';
import '../view_models/assessment_view_model.dart';

class AssessmentScreen extends StatelessWidget {
  const AssessmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<AssessmentViewModel>();
    final title = vm.perspective == Perspective.self
        ? l.assessmentTitleSelf
        : l.assessmentTitleChild(vm.subjectName);
    return AmbientBackdrop(
      mood: AmbientMood.aurora,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(title)),
        body: SafeArea(
          child: switch (vm.step) {
            AssessmentStep.loading || AssessmentStep.saving => const Center(
              child: CircularProgressIndicator(),
            ),
            AssessmentStep.intro => const _Intro(),
            AssessmentStep.answering => const _Question(),
            AssessmentStep.result => const _Result(),
          },
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<AssessmentViewModel>();
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        SoftCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconBadge(
                  icon: Icons.quiz_outlined,
                  size: 54,
                  iconSize: 27,
                  radius: 16,
                  background: scheme.primaryContainer,
                  foreground: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 18),
              Text(l.assessmentIntro, style: text.titleLarge),
              if (vm.perspective == Perspective.childView) ...[
                const SizedBox(height: 16),
                SoftCallout(
                  icon: Icons.verified_user_outlined,
                  text: l.assessmentChildPrivacy(vm.subjectName),
                  background: scheme.primaryContainer,
                  foreground: scheme.onPrimaryContainer,
                  iconColor: scheme.onPrimaryContainer,
                ),
              ],
              const SizedBox(height: 16),
              Text(l.assessmentDisclaimer, style: text.bodySmall),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: vm.start,
                child: Text(
                  vm.hasDraft ? l.resumeAssessment : l.startAssessment,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Question extends StatelessWidget {
  const _Question();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<AssessmentViewModel>();
    final item = vm.current;
    final chosen = vm.answerFor(item);
    final text = Theme.of(context).textTheme;
    final p = context.palette;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: ExcludeSemantics(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: (vm.index + 1) / vm.items.length),
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : AppMotion.standard,
                      curve: AppMotion.easeOut,
                      builder: (context, value, _) =>
                          LinearProgressIndicator(value: value, minHeight: 8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SoftPill(
                label: l.questionProgress(vm.index + 1, vm.items.length),
                background: p.lavenderSoft,
                foreground: p.onLavenderSoft,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SoftCard(
                    padding: const EdgeInsets.all(22),
                    child: AnimatedSwitcher(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : AppMotion.standard,
                      switchInCurve: AppMotion.easeOut,
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.04, 0),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      ),
                      child: Align(
                        key: ValueKey(vm.index),
                        alignment: Alignment.centerLeft,
                        child: Text(
                          vm.itemText(item),
                          style: text.headlineSmall,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (var value = 5; value >= 1; value--)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _Option(
                        label: vm.scale[value - 1],
                        selected: chosen == value,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          vm.answer(value);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
          ErrorLine(vm.error),
          const SizedBox(height: 8),
          // Wraps instead of overflowing at large text sizes.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 8,
            children: [
              TextButton.icon(
                onPressed: vm.index == 0 ? null : vm.back,
                icon: const Icon(Icons.arrow_back_rounded, size: 19),
                label: Text(l.previousQuestion),
              ),
              if (vm.isLast)
                FilledButton(
                  onPressed: vm.allAnswered
                      ? () {
                          HapticFeedback.mediumImpact();
                          vm.submit();
                        }
                      : null,
                  child: Text(l.seeResult),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final reduce = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      child: PressableScale(
        child: Material(
          color: selected ? scheme.primaryContainer : p.cardSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outline,
              width: selected ? 1.8 : 1.2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 54),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: reduce ? Duration.zero : AppMotion.micro,
                      curve: AppMotion.easeOut,
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected ? scheme.primary : Colors.transparent,
                        border: Border.all(
                          color: selected ? scheme.primary : scheme.outline,
                          width: 1.6,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: selected
                          ? Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: scheme.onPrimary,
                            )
                          : null,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        label,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: selected
                              ? scheme.onPrimaryContainer
                              : scheme.onSurface,
                        ),
                      ),
                    ),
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

class _Result extends StatelessWidget {
  const _Result();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<AssessmentViewModel>();
    final s = vm.scores!;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        HeroSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SoftPill(
                icon: Icons.auto_awesome_rounded,
                label: vm.perspective == Perspective.self
                    ? l.resultLeadSelf
                    : l.resultLeadChild(vm.subjectName),
                background: Colors.black.withValues(alpha: 0.24),
                foreground: p.onHero,
              ),
              const SizedBox(height: 14),
              Text(
                s.style.label(l),
                style: text.headlineMedium?.copyWith(color: p.onHero),
              ),
              const SizedBox(height: 8),
              Text(
                s.style.description(l),
                style: text.bodyMedium?.copyWith(color: p.onHeroMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SoftCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _ScoreBar(
                label: l.dimWarmth,
                value: s.warmth,
                color: p.warmAccent,
              ),
              const SizedBox(height: 16),
              _ScoreBar(
                label: l.dimDemandingness,
                value: s.demandingness,
                color: scheme.primary,
              ),
            ],
          ),
        ),
        if (vm.previous case final previous?) ...[
          const SizedBox(height: 16),
          _SinceLastTime(previous: previous, latest: s),
        ],
        const SizedBox(height: 22),
        SectionHeader(title: l.tryThis),
        for (final (i, a) in vm.advice.indexed)
          AdviceCard(advice: a, initiallyExpanded: i == 0),
        Center(
          child: TextButton(
            onPressed: () =>
                context.go('${Routes.advice}?style=${s.style.name}'),
            child: Text(l.seeAllAdvice),
          ),
        ),
        const SizedBox(height: 12),
        SoftCallout(
          icon: Icons.info_outline_rounded,
          text: l.assessmentDisclaimer,
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => context.go(Routes.home),
          child: Text(l.done),
        ),
      ],
    );
  }
}

/// What changed since [previous], without calling it better or worse.
class _SinceLastTime extends StatelessWidget {
  const _SinceLastTime({required this.previous, required this.latest});

  final Assessment previous;
  final Scores latest;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();

    String change(String dimension, int from, int to) =>
        gapBand(to - from) == GapBand.same
        ? l.sinceLastSame(dimension)
        : l.sinceLastDiff(dimension, to > from ? 'higher' : 'lower', from, to);

    return SoftCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.sinceLastTitle(
              DateFormat.yMMMd(locale).format(previous.createdAt),
            ),
            style: text.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            change(l.dimWarmth, previous.warmth, latest.warmth),
            style: text.bodyMedium,
          ),
          const SizedBox(height: 4),
          Text(
            change(
              l.dimDemandingness,
              previous.demandingness,
              latest.demandingness,
            ),
            style: text.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _ScoreBar extends StatelessWidget {
  const _ScoreBar({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.palette;
    return Semantics(
      label: '$label $value / 100',
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.toDouble()),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppMotion.gauge,
        curve: AppMotion.easeOut,
        builder: (context, animated, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(label, style: text.titleMedium)),
                Text(
                  '${animated.round()}',
                  style: text.titleMedium?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: (animated / 100).clamp(0.0, 1.0),
                minHeight: 10,
                color: color,
                backgroundColor: p.subtleSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
