import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/router.dart';
import '../../../../app/session.dart';
import '../../../../domain/models/assessment.dart';
import '../../../../domain/models/challenge.dart';
import '../../../../domain/models/user_profile.dart';
import '../../../../domain/models/weekly_wrapped.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/advice_card.dart';
import '../../../core/assessment_labels.dart';
import '../../../core/motion.dart';
import '../../../core/theme.dart';
import '../../../core/ui_components.dart';
import '../../compare/views/parent_comparison_card.dart';
import '../../wrapped/views/weekly_wrapped_card.dart';
import '../../wrapped/views/weekly_wrapped_screen.dart';
import '../view_models/sandbox_view_model.dart';

/// Interactive zero-account / no-family Sample Family preview.
class SandboxScreen extends StatefulWidget {
  const SandboxScreen({super.key});

  @override
  State<SandboxScreen> createState() => _SandboxScreenState();
}

class _SandboxScreenState extends State<SandboxScreen> {
  String? _lastLang;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = Localizations.localeOf(context).languageCode;
    if (_lastLang != lang) {
      _lastLang = lang;
      final vm = context.read<SandboxViewModel>();
      Future.microtask(() {
        if (mounted) vm.updateLocale(lang);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<SandboxViewModel>();
    final session = context.watch<Session>();
    final signedIn = session.status == SessionStatus.ready;
    final p = context.palette;

    final (title, mood) = switch (vm.tab) {
      SandboxTab.home => (vm.data.family.name, AmbientMood.sunrise),
      SandboxTab.compare => (l.tabCompare, AmbientMood.aurora),
      SandboxTab.advice => (l.tabAdvice, AmbientMood.warmth),
    };

    return AmbientBackdrop(
      mood: mood,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(title),
          actions: [
            IconButton(
              tooltip: signedIn ? l.sandboxExitDemo : l.sandboxCreateAccount,
              onPressed: () {
                if (signedIn) {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(Routes.home);
                  }
                } else {
                  context.push(Routes.signUp);
                }
              },
              icon: Icon(
                signedIn ? Icons.close_rounded : Icons.person_add_alt_1_rounded,
              ),
            ),
          ],
        ),
        body: switch (vm.tab) {
          SandboxTab.home => const _SandboxHomeTab(),
          SandboxTab.compare => const _SandboxCompareTab(),
          SandboxTab.advice => const _SandboxAdviceTab(),
        },
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: p.cardBorder)),
          ),
          child: NavigationBar(
            selectedIndex: vm.tab.index,
            onDestinationSelected: (i) {
              HapticFeedback.selectionClick();
              vm.setTab(SandboxTab.values[i]);
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: l.tabHome,
              ),
              NavigationDestination(
                icon: const Icon(Icons.insights_outlined),
                selectedIcon: const Icon(Icons.insights_rounded),
                label: l.tabCompare,
              ),
              NavigationDestination(
                icon: const Icon(Icons.lightbulb_outline_rounded),
                selectedIcon: const Icon(Icons.lightbulb_rounded),
                label: l.tabAdvice,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SandboxBanner extends StatelessWidget {
  const _SandboxBanner();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<SandboxViewModel>();
    final signedIn = context.watch<Session>().status == SessionStatus.ready;
    final p = context.palette;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: p.amberSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.amberAccent.withValues(alpha: 0.35)),
      ),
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
                icon: Icons.explore_rounded,
                label: l.sandboxBannerBadge,
                background: p.cardSurface.withValues(alpha: 0.88),
                foreground: p.onAmberSoft,
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: p.onAmberSoft,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: const Size(48, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () {
                  if (signedIn) {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(Routes.home);
                    }
                  } else {
                    context.push(Routes.signUp);
                  }
                },
                child: Text(
                  signedIn ? l.sandboxExitDemo : l.sandboxCreateAccount,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l.sandboxBannerHint,
            style: text.bodySmall?.copyWith(color: p.onAmberSoft),
          ),
          const SizedBox(height: 10),
          SegmentedButton<Role>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment<Role>(
                value: Role.parent,
                label: Text(
                  l.sandboxRoleParent(vm.data.parentPersona.displayName),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ButtonSegment<Role>(
                value: Role.child,
                label: Text(
                  l.sandboxRoleChild(vm.data.childPersona.displayName),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            selected: {vm.activeRole},
            onSelectionChanged: (s) {
              HapticFeedback.selectionClick();
              vm.setRole(s.first);
            },
          ),
        ],
      ),
    );
  }
}

class _SandboxHomeTab extends StatelessWidget {
  const _SandboxHomeTab();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<SandboxViewModel>();
    final p = context.palette;
    final scheme = Theme.of(context).colorScheme;
    final wrapped = vm.wrappedSummary(l.formerMember);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        const _SandboxBanner(),
        const SizedBox(height: 14),
        const FadeSlideIn(child: _SandboxChallengeCard()),
        const SizedBox(height: 14),
        FadeSlideIn(
          delay: const Duration(milliseconds: 45),
          child: WeeklyWrappedCard(
            summary: wrapped,
            onTap: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => WeeklyWrappedScreen(
                    previewSummary: wrapped,
                    isDemo: true,
                    onNextStepAction: (step) {
                      Navigator.of(context).pop();
                      switch (step) {
                        case WrappedNextStep.checkInChallenge:
                        case WrappedNextStep.revealTalkCard:
                        case WrappedNextStep.checkInMood:
                        case WrappedNextStep.takeAssessment:
                          vm.setTab(SandboxTab.home);
                        case WrappedNextStep.startChallenge:
                          vm.setTab(SandboxTab.advice);
                        case WrappedNextStep.exploreCompare:
                          vm.setTab(SandboxTab.compare);
                      }
                    },
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        const FadeSlideIn(
          delay: Duration(milliseconds: 90),
          child: _SandboxAssessmentCard(),
        ),
        const SizedBox(height: 22),
        SectionHeader(
          title: l.membersTitle,
          trailing: SoftPill(
            label: '${vm.data.members.length}',
            background: p.subtleSurface,
            foreground: scheme.onSurfaceVariant,
          ),
        ),
        SoftCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              for (final (i, m) in vm.data.members.indexed) ...[
                if (i > 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Divider(),
                  ),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 2,
                  ),
                  leading: MemberAvatar(name: m.displayName, seed: m.uid),
                  title: Text(
                    m.uid == vm.activePersona.uid
                        ? '${m.displayName} ${l.youSuffix}'
                        : m.displayName,
                  ),
                  subtitle: Text(
                    m.role == Role.parent ? l.roleParent : l.roleChild,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),
        const _SandboxActivityList(),
      ],
    );
  }
}

class _SandboxChallengeCard extends StatelessWidget {
  const _SandboxChallengeCard();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<SandboxViewModel>();
    final c = vm.challenge;
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dayNum = (c.days.indexOf(vm.today) + 1).clamp(1, c.days.length);

    return HeroSurfaceCard(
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
          const SizedBox(height: 14),
          Text(c.title, style: text.titleLarge?.copyWith(color: p.onHero)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
            child: Column(
              children: [
                ExcludeSemantics(
                  child: Row(
                    children: [
                      const Spacer(flex: 2),
                      for (final d in c.days)
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              DateFormat.E(locale).format(DateTime.parse(d)),
                              maxLines: 1,
                              softWrap: false,
                              textAlign: TextAlign.center,
                              style: text.labelSmall?.copyWith(
                                color: d == vm.today ? p.onHero : p.onHeroMuted,
                                fontWeight: d == vm.today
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
                for (final uid in c.participants)
                  Semantics(
                    container: true,
                    label: l.challengeRowSummary(
                      vm.nameOf(uid) ?? l.formerMember,
                      c.countFor(uid),
                    ),
                    child: ExcludeSemantics(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Text(
                                vm.nameOf(uid) ?? l.formerMember,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodyMedium?.copyWith(
                                  color: p.onHero,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            for (final d in c.days)
                              Expanded(
                                child: Center(
                                  child: _SandboxDot(
                                    checked: c.checkedIn(uid, d),
                                    isToday: d == vm.today,
                                  ),
                                ),
                              ),
                            ConstrainedBox(
                              constraints: const BoxConstraints(minWidth: 38),
                              child: Text(
                                '${c.countFor(uid)}/${Challenge.length}',
                                textAlign: TextAlign.end,
                                style: text.labelMedium?.copyWith(
                                  color: p.onHeroMuted,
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
            ),
          ),
          const SizedBox(height: 16),
          if (vm.canCheckInToday)
            PressableScale(
              child: FilledButton.icon(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  if (vm.checkInToday()) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(content: Text(l.sandboxCheckedInSnack)),
                      );
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: p.onHero,
                  foregroundColor: p.heroEnd,
                ),
                icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
                label: Text(l.checkInToday),
              ),
            )
          else if (vm.checkedInToday)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
}

class _SandboxDot extends StatelessWidget {
  const _SandboxDot({required this.checked, required this.isToday});

  final bool checked;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final dur = reduce ? Duration.zero : AppMotion.micro;
    final fill = checked ? p.onHero : Colors.transparent;
    final border = checked
        ? fill
        : isToday
        ? p.heroGlow
        : Colors.white.withValues(alpha: 0.55);
    return AnimatedContainer(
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
      ),
      alignment: Alignment.center,
      child: checked
          ? Icon(Icons.check_rounded, size: 14, color: p.heroEnd)
          : const SizedBox.shrink(),
    );
  }
}

class _SandboxAssessmentCard extends StatelessWidget {
  const _SandboxAssessmentCard();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<SandboxViewModel>();
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();

    String status(Assessment? a) => a == null
        ? l.notDoneYet
        : l.lastResult(
            a.style.label(l),
            DateFormat.yMMMd(locale).format(a.createdAt),
          );

    final rows = vm.isParent
        ? [(title: l.selfCheckTitle, latest: vm.latestSelf)]
        : [
            for (final parent in vm.parents)
              (title: parent.displayName, latest: vm.latestByMeFor(parent.uid)),
          ];

    return SoftCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!vm.isParent) ...[
            Text(l.rateParentsTitle, style: text.titleMedium),
            const SizedBox(height: 10),
          ],
          for (final (i, r) in rows.indexed) ...[
            if (i > 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(),
              ),
            Row(
              children: [
                IconBadge(
                  icon: Icons.quiz_outlined,
                  background: context.palette.lavenderSoft,
                  foreground: context.palette.onLavenderSoft,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.title, style: text.titleMedium),
                      const SizedBox(height: 2),
                      Text(status(r.latest), style: text.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.primaryContainer,
                    foregroundColor: scheme.onPrimaryContainer,
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(content: Text(l.sandboxDemoOnlySnack)),
                      );
                  },
                  child: Text(l.retake),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SandboxActivityList extends StatelessWidget {
  const _SandboxActivityList();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<SandboxViewModel>();
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final when = DateFormat.MMMd(locale).add_Hm();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l.activityTitle),
        SoftCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              for (final (i, a) in vm.data.activity.indexed) ...[
                if (i > 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Divider(),
                  ),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 2,
                  ),
                  leading: IconBadge(
                    icon: switch (a.type) {
                      ActivityType.memberJoined =>
                        Icons.person_add_alt_1_rounded,
                      ActivityType.memberLeft => Icons.person_remove_outlined,
                      ActivityType.assessmentDone => Icons.quiz_outlined,
                      ActivityType.challengeStarted => Icons.flag_rounded,
                      ActivityType.challengeFinished =>
                        Icons.emoji_events_rounded,
                    },
                    background: switch (a.type) {
                      ActivityType.assessmentDone => p.warmAccentSoft,
                      ActivityType.challengeFinished => p.amberSoft,
                      _ => scheme.primaryContainer,
                    },
                    foreground: switch (a.type) {
                      ActivityType.assessmentDone => p.onWarmAccentSoft,
                      ActivityType.challengeFinished => p.onAmberSoft,
                      _ => scheme.onPrimaryContainer,
                    },
                    size: 36,
                    iconSize: 18,
                  ),
                  title: Text(switch (a.type) {
                    ActivityType.memberJoined => l.activityMemberJoined(
                      vm.nameOf(a.actorId) ?? l.formerMember,
                    ),
                    ActivityType.memberLeft => l.activityMemberLeft(
                      vm.nameOf(a.actorId) ?? l.formerMember,
                    ),
                    ActivityType.assessmentDone => l.activityAssessmentDone(
                      vm.nameOf(a.actorId) ?? l.formerMember,
                    ),
                    ActivityType.challengeStarted => l.activityChallengeStarted(
                      vm.nameOf(a.actorId) ?? l.formerMember,
                    ),
                    ActivityType.challengeFinished =>
                      l.activityChallengeFinished,
                  }),
                  subtitle: Text(when.format(a.createdAt)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SandboxCompareTab extends StatelessWidget {
  const _SandboxCompareTab();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SandboxViewModel>();
    final cards = vm.comparisons;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        const _SandboxBanner(),
        const SizedBox(height: 14),
        for (final (i, c) in cards.indexed) ...[
          FadeSlideIn(
            delay: Duration(milliseconds: (i * 55).clamp(0, 165)),
            child: ParentComparisonCard(
              comparison: c,
              isParent: vm.isParent,
              children: vm.children,
              viewerUid: vm.activePersona.uid,
              viewerName: vm.activePersona.displayName,
              cardIndex: i,
              showAssistantButtons: false,
            ),
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}

class _SandboxAdviceTab extends StatelessWidget {
  const _SandboxAdviceTab();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<SandboxViewModel>();
    final cards = vm.visibleAdvice;
    final scheme = Theme.of(context).colorScheme;

    if (!vm.adviceLoaded) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 28),
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: _SandboxBanner(),
        ),
        _SandboxChips<ParentingStyle>(
          allLabel: l.allStyles,
          values: ParentingStyle.values,
          selected: vm.styleFilter,
          label: (s) => s.label(l),
          onSelected: vm.filterStyle,
        ),
        _SandboxChips<String>(
          allLabel: l.allTopics,
          values: AdviceLibrary.tags,
          selected: vm.tagFilter,
          label: (t) => tagLabel(l, t),
          onSelected: vm.filterTag,
        ),
        const SizedBox(height: 12),
        if (cards.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SoftCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  IconBadge(
                    icon: Icons.search_off_rounded,
                    background: context.palette.amberSoft,
                    foreground: context.palette.onAmberSoft,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.adviceEmpty,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        for (final (i, a) in cards.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: i < 5
                ? FadeSlideIn(
                    delay: Duration(milliseconds: i * 35),
                    child: AdviceCard(
                      key: ValueKey('sandbox-${vm.activeRole.name}-${a.id}'),
                      advice: a,
                      allowStartChallenge: false,
                    ),
                  )
                : AdviceCard(
                    key: ValueKey('sandbox-${vm.activeRole.name}-${a.id}'),
                    advice: a,
                    allowStartChallenge: false,
                  ),
          ),
      ],
    );
  }
}

class _SandboxChips<T> extends StatelessWidget {
  const _SandboxChips({
    required this.allLabel,
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
  });

  final String allLabel;
  final List<T> values;
  final T? selected;
  final String Function(T) label;
  final void Function(T?) onSelected;

  @override
  Widget build(BuildContext context) => ShaderMask(
    shaderCallback: (bounds) => const LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Colors.white, Colors.white, Colors.transparent],
      stops: [0.0, 0.90, 1.0],
    ).createShader(bounds),
    blendMode: BlendMode.dstIn,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 28, 4),
      child: Row(
        children: [
          ChoiceChip(
            label: Text(allLabel),
            selected: selected == null,
            onSelected: (_) {
              HapticFeedback.selectionClick();
              onSelected(null);
            },
          ),
          for (final v in values)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: ChoiceChip(
                label: Text(label(v)),
                selected: selected == v,
                onSelected: (_) {
                  HapticFeedback.selectionClick();
                  onSelected(v);
                },
              ),
            ),
        ],
      ),
    ),
  );
}
