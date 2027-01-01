import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/router.dart';
import '../../../../domain/models/assessment.dart';
import '../../../../domain/models/family.dart';
import '../../../../domain/models/user_profile.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/assessment_labels.dart';
import '../../../core/form_widgets.dart';
import '../../../core/motion.dart';
import '../../../core/theme.dart';
import '../../../core/ui_components.dart';
import '../../../core/validators.dart';
import '../../challenge/views/challenge_card.dart';
import '../../kudos/views/kudos_card.dart';
import '../../wrapped/view_models/weekly_wrapped_view_model.dart';
import '../../wrapped/views/weekly_wrapped_card.dart';
import '../../mood_weather/views/mood_weather_card.dart';
import '../../talk_deck/view_models/talk_deck_view_model.dart';
import '../view_models/home_view_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<HomeViewModel>();
    final title = vm.mode == HomeMode.inFamily ? vm.family!.name : l.tabHome;
    return AmbientBackdrop(
      mood: AmbientMood.sunrise,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(title)),
        body: switch (vm.mode) {
          HomeMode.loading => const Center(child: CircularProgressIndicator()),
          HomeMode.noFamily => const _FamilySetup(),
          HomeMode.pending => _StatusCard(
            icon: Icons.hourglass_top_rounded,
            title: l.requestPendingTitle,
            body: l.requestPendingBody,
            action: l.cancelRequest,
          ),
          HomeMode.rejected => _StatusCard(
            icon: Icons.block_rounded,
            title: l.requestRejectedTitle,
            body: l.requestRejectedBody,
            action: l.ok,
          ),
          HomeMode.inFamily => const _FamilyView(),
        },
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
    children: [ErrorLine(context.watch<HomeViewModel>().error), ...children],
  );
}

class _FamilySetup extends StatelessWidget {
  const _FamilySetup();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<HomeViewModel>();
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return _Page(
      children: [
        SoftCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconBadge(
                  icon: Icons.home_rounded,
                  size: 54,
                  iconSize: 28,
                  radius: 16,
                  background: scheme.primaryContainer,
                  foreground: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 16),
              Text(l.familySetupTitle, style: text.titleLarge),
              const SizedBox(height: 8),
              Text(
                vm.isParent ? l.familySetupParentBody : l.familySetupChildBody,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 22),
              if (vm.isParent) ...[
                FilledButton.icon(
                  onPressed: vm.busy ? null : () => _create(context),
                  icon: const Icon(Icons.add_home_rounded, size: 20),
                  label: Text(l.createFamily),
                ),
                const SizedBox(height: 10),
              ],
              OutlinedButton.icon(
                onPressed: vm.busy ? null : () => _join(context),
                icon: const Icon(Icons.vpn_key_outlined, size: 20),
                label: Text(l.joinFamily),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SoftCard(
          color: context.palette.amberSoft.withValues(alpha: 0.55),
          borderColor: context.palette.amberAccent.withValues(alpha: 0.35),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconBadge(
                    icon: Icons.explore_outlined,
                    background: context.palette.cardSurface.withValues(
                      alpha: 0.9,
                    ),
                    foreground: context.palette.onAmberSoft,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.sandboxEntryCardTitle,
                          style: text.titleMedium?.copyWith(
                            color: context.palette.onAmberSoft,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l.sandboxEntryCardBody,
                          style: text.bodySmall?.copyWith(
                            color: context.palette.onAmberSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  backgroundColor: context.palette.cardSurface,
                  foregroundColor: context.palette.onAmberSoft,
                ),
                onPressed: () => context.push(Routes.sandbox),
                icon: const Icon(Icons.explore_rounded, size: 19),
                label: Text(l.sandboxEntryButton),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _create(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final vm = context.read<HomeViewModel>();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _TextDialog(
        title: l.createFamily,
        label: l.familyName,
        hint: l.familyNameHint,
        maxLength: Family.maxNameLength,
        action: l.createFamily,
        validator: (v) => Validators.required(l, v),
      ),
    );
    if (name != null) await vm.createFamily(name);
  }

  Future<void> _join(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final vm = context.read<HomeViewModel>();
    final code = await showDialog<String>(
      context: context,
      builder: (_) => _TextDialog(
        title: l.joinFamily,
        label: l.inviteCode,
        hint: 'ABC234',
        maxLength: Invite.length,
        action: l.sendRequest,
        capitalize: true,
        validator: (v) => Invite.isWellFormed(Invite.normalize(v ?? ''))
            ? null
            : l.errInvalidInviteCode,
      ),
    );
    if (code != null) await vm.joinWithCode(code);
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final String action;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    return _Page(
      children: [
        SoftCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              IconBadge(
                icon: icon,
                size: 58,
                iconSize: 28,
                radius: 18,
                background: p.amberSoft,
                foreground: p.onAmberSoft,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                body,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: vm.busy ? null : vm.cancelRequest,
                child: Text(action),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FamilyView extends StatelessWidget {
  const _FamilyView();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<HomeViewModel>();
    final wrappedSummary = context.watch<WeeklyWrappedViewModel>().summaryFor(
      l.formerMember,
    );
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;

    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;

    return _Page(
      children: [
        const FadeSlideIn(child: ChallengeCard()),
        const SizedBox(height: 12),
        const FadeSlideIn(
          delay: Duration(milliseconds: 35),
          child: MoodWeatherCard(),
        ),
        const SizedBox(height: 12),
        FadeSlideIn(
          delay: const Duration(milliseconds: 70),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final twoUp =
                  wrappedSummary != null &&
                  constraints.maxWidth >= 340 &&
                  scale <= 1.35;
              if (twoUp) {
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Expanded(child: _TalkDeckCard(compact: true)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: WeeklyWrappedCard(
                          summary: wrappedSummary,
                          compact: true,
                          onTap: () => context.push(Routes.wrapped),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _TalkDeckCard(),
                  if (wrappedSummary != null) ...[
                    const SizedBox(height: 12),
                    WeeklyWrappedCard(
                      summary: wrappedSummary,
                      onTap: () => context.push(Routes.wrapped),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
        const FadeSlideIn(
          delay: Duration(milliseconds: 105),
          child: KudosCard(),
        ),
        const SizedBox(height: 12),
        const FadeSlideIn(
          delay: Duration(milliseconds: 105),
          child: _AssessmentCard(),
        ),
        const SizedBox(height: 12),
        const FadeSlideIn(
          delay: Duration(milliseconds: 140),
          child: _AssistantCard(),
        ),
        if (vm.isParent) ...[
          const SizedBox(height: 12),
          const FadeSlideIn(
            delay: Duration(milliseconds: 175),
            child: _InviteCard(),
          ),
        ],
        if (vm.isParent && vm.pendingRequests.isNotEmpty) ...[
          const SizedBox(height: 18),
          SectionHeader(
            title: l.pendingRequestsTitle,
            trailing: SoftPill(
              label: '${vm.pendingRequests.length}',
              background: p.amberSoft,
              foreground: p.onAmberSoft,
            ),
          ),
          SoftCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final (i, r) in vm.pendingRequests.indexed) ...[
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
                    leading: MemberAvatar(
                      name: r.displayName,
                      seed: r.uid,
                      radius: 18,
                    ),
                    title: Text(r.displayName),
                    subtitle: Text(_roleLabel(l, r.role)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: l.reject,
                          onPressed: vm.busy ? null : () => vm.reject(r),
                          icon: const Icon(Icons.close_rounded),
                        ),
                        const SizedBox(width: 4),
                        IconButton.filled(
                          color: scheme.onPrimary,
                          tooltip: l.approve,
                          onPressed: vm.busy ? null : () => vm.approve(r),
                          icon: const Icon(Icons.check_rounded),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        SectionHeader(
          title: l.membersTitle,
          trailing: SoftPill(
            label: '${vm.members.length}',
            background: p.subtleSurface,
            foreground: scheme.onSurfaceVariant,
          ),
        ),
        SoftCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (final (i, m) in vm.members.indexed) ...[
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
                  leading: MemberAvatar(
                    name: m.displayName,
                    seed: m.uid,
                    radius: 18,
                  ),
                  title: Text(
                    m.uid == vm.me?.uid
                        ? '${m.displayName} ${l.youSuffix}'
                        : m.displayName,
                  ),
                  subtitle: Text(_roleLabel(l, m.role)),
                  trailing: vm.isParent && m.uid != vm.me?.uid
                      ? IconButton(
                          tooltip: l.removeMember,
                          onPressed: vm.busy ? null : () => _remove(context, m),
                          icon: const Icon(Icons.person_remove_outlined),
                        )
                      : null,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        const ActivityList(),
      ],
    );
  }

  Future<void> _remove(BuildContext context, Member m) async {
    final l = AppLocalizations.of(context);
    final vm = context.read<HomeViewModel>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.removeMemberTitle(m.displayName)),
        content: Text(l.removeMemberBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.removeMember),
          ),
        ],
      ),
    );
    if (ok == true) await vm.removeMember(m);
  }
}

class _InviteCard extends StatelessWidget {
  const _InviteCard();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<HomeViewModel>();
    final invite = vm.invite;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final locale = Localizations.localeOf(context).toLanguageTag();

    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconBadge(
                icon: Icons.vpn_key_outlined,
                size: 38,
                iconSize: 20,
                radius: 12,
                background: p.amberSoft,
                foreground: p.onAmberSoft,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.inviteTitle, style: text.titleMedium),
                    Text(l.inviteBody, style: text.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (invite == null)
            FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.primaryContainer,
                foregroundColor: scheme.onPrimaryContainer,
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onPressed: vm.busy ? null : vm.createInvite,
              icon: const Icon(Icons.vpn_key_rounded, size: 18),
              label: Text(l.generateCode),
            )
          else ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: p.subtleSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.cardBorder),
              ),
              child: Wrap(
                spacing: 12,
                runSpacing: 4,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SelectableText(
                    invite.code,
                    semanticsLabel: invite.code.split('').join(' '),
                    style: text.titleLarge?.copyWith(
                      letterSpacing: 5,
                      color: scheme.primary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    l.inviteExpires(
                      DateFormat.yMMMd(locale).format(invite.expiresAt),
                    ),
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    onPressed: vm.busy ? null : vm.createInvite,
                    child: Text(l.newCode),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    onPressed: () => SharePlus.instance.share(
                      ShareParams(text: l.inviteShareText(invite.code)),
                    ),
                    icon: const Icon(Icons.share_rounded, size: 18),
                    label: Text(l.share),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Twilight lavender spotlight card for Tonight's Mutual-Reveal Talk Deck.
class _TalkDeckCard extends StatelessWidget {
  const _TalkDeckCard({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<TalkDeckViewModel>();
    final p = context.palette;
    final text = Theme.of(context).textTheme;

    final subtitle = vm.isRevealed
        ? l.talkDeckEntryRevealed
        : vm.othersCount > 0 && !vm.hasAnswered
        ? l.talkDeckEntryWaiting(vm.othersCount)
        : vm.hasAnswered
        ? l.talkSealedWaiting
        : (vm.showingLiveRound && vm.activeCard != null
              ? vm.activeCard!.prompt
              : l.talkDeckEntryBody);

    return Semantics(
      button: true,
      child: MergeSemantics(
        child: SoftCard(
          color: p.lavenderSoft,
          borderColor: p.lavenderAccent.withValues(alpha: 0.30),
          padding: EdgeInsets.all(compact ? 14 : 15),
          onTap: () => context.push(Routes.talkDeck()),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconBadge(
                          icon: Icons.style_outlined,
                          size: 36,
                          iconSize: 19,
                          radius: 11,
                          background: p.cardSurface.withValues(alpha: 0.90),
                          foreground: p.onLavenderSoft,
                        ),
                        const Spacer(),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: p.onLavenderSoft,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l.talkDeckTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(color: p.onLavenderSoft),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: p.onLavenderSoft),
                    ),
                  ],
                )
              : Row(
                  children: [
                    IconBadge(
                      icon: Icons.style_outlined,
                      background: p.cardSurface.withValues(alpha: 0.90),
                      foreground: p.onLavenderSoft,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.talkDeckTitle,
                            style: text.titleMedium?.copyWith(
                              color: p.onLavenderSoft,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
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

/// Distinct warm peach spotlight card for the private AI Assistant.
class _AssistantCard extends StatelessWidget {
  const _AssistantCard();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final allowed = assistantAllowed(
      context.watch<HomeViewModel>().me!.birthYear,
    );
    final p = context.palette;
    final text = Theme.of(context).textTheme;

    return Semantics(
      button: allowed,
      enabled: allowed,
      child: MergeSemantics(
        child: SoftCard(
          color: allowed ? null : p.subtleSurface,
          gradient: allowed
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [p.warmAccentSoft, p.warmAccentSoftEnd],
                )
              : null,
          borderColor: allowed
              ? p.warmAccent.withValues(alpha: 0.35)
              : p.cardBorder,
          padding: const EdgeInsets.all(14),
          onTap: allowed ? () => context.push(Routes.assistant()) : null,
          child: Row(
            children: [
              IconBadge(
                icon: Icons.forum_outlined,
                background: allowed
                    ? p.cardSurface.withValues(alpha: 0.88)
                    : p.cardSurface,
                foreground: allowed
                    ? p.onWarmAccentSoft
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.assistantEntryTitle,
                      style: text.titleMedium?.copyWith(
                        color: allowed ? p.onWarmAccentSoft : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      allowed ? l.assistantEntryBody : l.assistantUnderAge,
                      style: text.bodySmall?.copyWith(
                        color: allowed ? p.onWarmAccentSoft : null,
                      ),
                    ),
                  ],
                ),
              ),
              if (allowed) ...[
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded, color: p.onWarmAccentSoft),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Parent: their self-check. Child: one row per Parent to rate.
class _AssessmentCard extends StatelessWidget {
  const _AssessmentCard();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<HomeViewModel>();
    final me = vm.me!;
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
        ? [
            (
              uid: me.uid,
              name: me.displayName,
              title: l.selfCheckTitle,
              latest: vm.latestSelf,
              pulseDays: vm.pulseDaysFor(vm.latestSelf),
            ),
          ]
        : [
            for (final p in vm.parents)
              (
                uid: p.uid,
                name: p.displayName,
                title: p.displayName,
                latest: vm.latestByMeFor(p.uid),
                pulseDays: vm.pulseDaysFor(vm.latestByMeFor(p.uid)),
              ),
          ];

    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!vm.isParent) ...[
            Text(l.rateParentsTitle, style: text.titleMedium),
            const SizedBox(height: 8),
          ],
          for (final (i, r) in rows.indexed) ...[
            if (i > 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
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
                      Text(
                        r.pulseDays != null
                            ? l.pulseDue(r.pulseDays!)
                            : r.latest == null && !vm.isParent
                            ? l.notRatedYet
                            : status(r.latest),
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  style: FilledButton.styleFrom(
                    // Filled in the primary colour when a Pulse Check is due.
                    backgroundColor: r.pulseDays == null
                        ? scheme.primaryContainer
                        : null,
                    foregroundColor: r.pulseDays == null
                        ? scheme.onPrimaryContainer
                        : null,
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                  onPressed: () =>
                      context.push(Routes.assessment(r.uid, r.name)),
                  child: Text(
                    r.latest != null
                        ? l.retake
                        : (vm.isParent ? l.takeIt : l.rateAction),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

String _roleLabel(AppLocalizations l, Role r) =>
    r == Role.parent ? l.roleParent : l.roleChild;

/// One-field dialog; returns the trimmed value or null on cancel.
class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.label,
    required this.hint,
    required this.maxLength,
    required this.action,
    required this.validator,
    this.capitalize = false,
  });

  final String title;
  final String label;
  final String hint;
  final int maxLength;
  final String action;
  final String? Function(String?) validator;
  final bool capitalize;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  final _form = GlobalKey<FormState>();
  final _value = TextEditingController();

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState!.validate()) {
      Navigator.pop(context, _value.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _form,
        child: TextFormField(
          controller: _value,
          autofocus: true,
          maxLength: widget.maxLength,
          textCapitalization: widget.capitalize
              ? TextCapitalization.characters
              : TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hint,
          ),
          validator: widget.validator,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.action)),
      ],
    );
  }
}
