import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/talk_deck.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/form_widgets.dart';
import '../../../core/motion.dart';
import '../../../core/theme.dart';
import '../../../core/ui_components.dart';
import '../view_models/talk_deck_view_model.dart';

/// Interactive 3D-flip Mutual-Reveal conversation deck for parents & teens.
class TalkDeckScreen extends StatefulWidget {
  const TalkDeckScreen({super.key});

  @override
  State<TalkDeckScreen> createState() => _TalkDeckScreenState();
}

class _TalkDeckScreenState extends State<TalkDeckScreen> {
  final _answer = TextEditingController();
  bool _flipped = false;
  String? _lastCardId;

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  void _applyStarter(String starter) {
    HapticFeedback.selectionClick();
    _answer.text = starter;
    _answer.selection = TextSelection.collapsed(offset: starter.length);
    setState(() => _flipped = false);
  }

  Future<void> _seal(TalkDeckViewModel vm) async {
    if (!TalkRound.isValidAnswer(_answer.text)) return;
    HapticFeedback.mediumImpact();
    final ok = await vm.seal(_answer.text);
    if (ok && mounted) {
      _answer.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<TalkDeckViewModel>();
    final card = vm.activeCard;
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;

    if (card != null && card.id != _lastCardId) {
      _lastCardId = card.id;
      _flipped = false;
    }

    return AmbientBackdrop(
      mood: AmbientMood.companion,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l.talkDeckTitle)),
        body: !vm.loaded
            ? const Center(child: CircularProgressIndicator())
            : !vm.hasFamily
            ? ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  SoftCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        IconBadge(
                          icon: Icons.style_outlined,
                          size: 56,
                          iconSize: 28,
                          radius: 16,
                          background: p.lavenderSoft,
                          foreground: p.onLavenderSoft,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l.talkNoFamily,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(
                  16,
                  4,
                  16,
                  28 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  _ThemeChips(
                    selected: vm.filterTheme,
                    onSelected: vm.setFilter,
                  ),
                  const SizedBox(height: 14),
                  if (card != null) ...[
                    AnimatedSwitcher(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : AppMotion.standard,
                      switchInCurve: AppMotion.easeOut,
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: ScaleTransition(
                          scale: Tween(begin: 0.96, end: 1.0).animate(anim),
                          child: child,
                        ),
                      ),
                      child: _FlippableTalkCard(
                        key: ValueKey(card.id),
                        card: card,
                        flipped: _flipped,
                        onToggleFlip: () {
                          HapticFeedback.lightImpact();
                          setState(() => _flipped = !_flipped);
                        },
                        onUseStarter: () => _applyStarter(card.childStarter),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ErrorLine(vm.error),
                    if (vm.isRevealed)
                      _RevealedSection(vm: vm)
                    else if (vm.hasAnswered)
                      _SealedWaitingCard(myAnswer: vm.myAnswer!)
                    else
                      _AnswerComposer(
                        controller: _answer,
                        card: card,
                        othersCount: vm.othersCount,
                        busy: vm.busy,
                        onUseStarter: () => _applyStarter(card.childStarter),
                        onSubmit: () => _seal(vm),
                      ),
                    const SizedBox(height: 16),
                    PressableScale(
                      enabled: !vm.busy,
                      child: OutlinedButton.icon(
                        onPressed: vm.busy
                            ? null
                            : () {
                                HapticFeedback.selectionClick();
                                _answer.clear();
                                vm.drawAnother();
                              },
                        icon: const Icon(Icons.shuffle_rounded, size: 19),
                        label: Text(l.talkDrawAnother),
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _ThemeChips extends StatelessWidget {
  const _ThemeChips({required this.selected, required this.onSelected});

  final TalkTheme? selected;
  final ValueChanged<TalkTheme?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ShaderMask(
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
        padding: const EdgeInsets.only(right: 24, top: 4, bottom: 4),
        child: Row(
          children: [
            ChoiceChip(
              label: Text(l.talkThemeAll),
              selected: selected == null,
              onSelected: (_) {
                HapticFeedback.selectionClick();
                onSelected(null);
              },
            ),
            for (final t in TalkTheme.values)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: ChoiceChip(
                  label: Text(_themeLabel(l, t)),
                  selected: selected == t,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    onSelected(t);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Interactive 3D Y-axis flip card: question on front, NVC tips on back.
class _FlippableTalkCard extends StatefulWidget {
  const _FlippableTalkCard({
    super.key,
    required this.card,
    required this.flipped,
    required this.onToggleFlip,
    required this.onUseStarter,
  });

  final TalkCard card;
  final bool flipped;
  final VoidCallback onToggleFlip;
  final VoidCallback onUseStarter;

  @override
  State<_FlippableTalkCard> createState() => _FlippableTalkCardState();
}

class _FlippableTalkCardState extends State<_FlippableTalkCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    value: widget.flipped ? 1.0 : 0.0,
  );

  @override
  void didUpdateWidget(covariant _FlippableTalkCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.flipped != widget.flipped) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = widget.flipped ? 1.0 : 0.0;
      } else if (widget.flipped) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.easeInOut,
    );
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: curved,
        builder: (context, _) {
          final angle = curved.value * math.pi;
          final showBack = angle > math.pi / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(angle),
            child: showBack
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(math.pi),
                    child: _CardBack(
                      card: widget.card,
                      onFlip: widget.onToggleFlip,
                      onUseStarter: widget.onUseStarter,
                    ),
                  )
                : _CardFront(card: widget.card, onFlip: widget.onToggleFlip),
          );
        },
      ),
    );
  }
}

class _CardFront extends StatelessWidget {
  const _CardFront({required this.card, required this.onFlip});

  final TalkCard card;
  final VoidCallback onFlip;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final p = context.palette;
    final (start, end, icon) = _frontPalette(card.theme, p);

    return PressableScale(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.xl),
          boxShadow: [
            BoxShadow(
              color: end.withValues(alpha: 0.24),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.xl),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [start, end],
              ),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onFlip,
                child: Stack(
                  children: [
                    Positioned(
                      right: -40,
                      top: -40,
                      child: IgnorePointer(
                        child: Container(
                          width: 170,
                          height: 170,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                p.heroGlow.withValues(alpha: 0.22),
                                p.heroGlow.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24),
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
                                icon: icon,
                                label: _themeLabel(l, card.theme),
                                background: Colors.black.withValues(
                                  alpha: 0.26,
                                ),
                                foreground: p.onHero,
                              ),
                              SoftPill(
                                icon: Icons.flip_rounded,
                                label: l.talkFlipToTips,
                                background: Colors.black.withValues(
                                  alpha: 0.26,
                                ),
                                foreground: p.onHero,
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            card.prompt,
                            style: text.headlineSmall?.copyWith(
                              color: p.onHero,
                              height: 1.38,
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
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

class _CardBack extends StatelessWidget {
  const _CardBack({
    required this.card,
    required this.onFlip,
    required this.onUseStarter,
  });

  final TalkCard card;
  final VoidCallback onFlip;
  final VoidCallback onUseStarter;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;

    return SoftCard(
      padding: const EdgeInsets.all(22),
      borderColor: scheme.primary.withValues(alpha: 0.45),
      radius: AppRadii.xl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: SoftPill(
                  icon: Icons.hearing_rounded,
                  label: l.talkParentTipLabel,
                  background: p.lavenderSoft,
                  foreground: p.onLavenderSoft,
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: onFlip,
                icon: const Icon(Icons.flip_rounded, size: 18),
                label: Text(l.talkFlipToPrompt),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(card.parentTip, style: text.bodyLarge),
          const SizedBox(height: 18),
          const Divider(),
          const SizedBox(height: 14),
          Text(
            l.talkChildStarterLabel,
            style: text.labelLarge?.copyWith(color: scheme.primary),
          ),
          const SizedBox(height: 8),
          Material(
            color: p.warmAccentSoft,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onUseStarter,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(
                      Icons.edit_note_rounded,
                      color: p.onWarmAccentSoft,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '“${card.childStarter}”',
                        style: text.bodyMedium?.copyWith(
                          color: p.onWarmAccentSoft,
                          fontWeight: FontWeight.w500,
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
    );
  }
}

class _AnswerComposer extends StatelessWidget {
  const _AnswerComposer({
    required this.controller,
    required this.card,
    required this.othersCount,
    required this.busy,
    required this.onUseStarter,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final TalkCard card;
  final int othersCount;
  final bool busy;
  final VoidCallback onUseStarter;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (othersCount > 0) ...[
          SoftCallout(
            icon: Icons.mark_email_unread_outlined,
            text: l.talkOthersWaiting(othersCount),
            background: p.amberSoft,
            foreground: p.onAmberSoft,
            iconColor: p.onAmberSoft,
          ),
          const SizedBox(height: 12),
        ],
        SoftCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // No maxLength: it counts an emoji as 1, the rules as 2 or more.
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) {
                  final length = value.text.trim().length;
                  return TextField(
                    controller: controller,
                    minLines: 2,
                    maxLines: 4,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => onSubmit(),
                    decoration: InputDecoration(
                      hintText: l.talkAnswerHint,
                      fillColor: p.canvas,
                      counterText: '$length/${TalkRound.maxAnswerLength}',
                      errorText: length > TalkRound.maxAnswerLength
                          ? l.textTooLong
                          : null,
                      errorMaxLines: 10,
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) => BusyButton(
                  label: l.talkSealAnswer,
                  icon: Icons.lock_outline_rounded,
                  busy: busy,
                  onPressed: TalkRound.isValidAnswer(value.text)
                      ? onSubmit
                      : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SealedWaitingCard extends StatelessWidget {
  const _SealedWaitingCard({required this.myAnswer});

  final String myAnswer;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final p = context.palette;

    return FadeSlideIn(
      child: SoftCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconBadge(
                  icon: Icons.lock_clock_rounded,
                  background: p.amberSoft,
                  foreground: p.onAmberSoft,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.talkSealedTitle, style: text.titleMedium),
                      const SizedBox(height: 2),
                      Text(l.talkSealedWaiting, style: text.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.subtleSurface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(myAnswer, style: text.bodyMedium),
            ),
          ],
        ),
      ),
    );
  }
}

class _RevealedSection extends StatelessWidget {
  const _RevealedSection({required this.vm});

  final TalkDeckViewModel vm;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final entries = vm.revealedResponses;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: l.talkRevealedTitle,
          trailing: SoftPill(
            icon: Icons.auto_awesome_rounded,
            label: '${entries.length}',
            background: scheme.primaryContainer,
            foreground: scheme.onPrimaryContainer,
          ),
        ),
        for (final (i, e) in entries.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          FadeSlideIn(
            delay: Duration(milliseconds: i * 50),
            child: SoftCard(
              padding: const EdgeInsets.all(16),
              color: e.isMe
                  ? scheme.primaryContainer.withValues(alpha: 0.45)
                  : null,
              borderColor: e.isMe
                  ? scheme.primary.withValues(alpha: 0.35)
                  : p.cardBorder,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MemberAvatar(
                    name: e.name ?? l.formerMember,
                    seed: e.uid,
                    radius: 19,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.isMe
                              ? '${e.name ?? l.formerMember} ${l.youSuffix}'
                              : (e.name ?? l.formerMember),
                          style: text.titleSmall?.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(e.answer, style: text.bodyMedium),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

String _themeLabel(AppLocalizations l, TalkTheme t) => switch (t) {
  TalkTheme.warmth => l.talkThemeWarmth,
  TalkTheme.boundaries => l.talkThemeBoundaries,
  TalkTheme.appreciation => l.talkThemeAppreciation,
  TalkTheme.dreams => l.talkThemeDreams,
};

/// High-contrast (> 5:1 with white text) rich gradients per Talk Card theme.
(Color, Color, IconData) _frontPalette(TalkTheme theme, AppPalette p) =>
    switch (theme) {
      TalkTheme.warmth => (
        const Color(0xFFB34625),
        const Color(0xFF7D2B14),
        Icons.favorite_border_rounded,
      ),
      TalkTheme.boundaries => (p.heroStart, p.heroEnd, Icons.balance_rounded),
      TalkTheme.appreciation => (
        const Color(0xFF8A570C),
        const Color(0xFF5D3904),
        Icons.auto_awesome_rounded,
      ),
      TalkTheme.dreams => (
        const Color(0xFF594499),
        const Color(0xFF39286B),
        Icons.explore_outlined,
      ),
    };
