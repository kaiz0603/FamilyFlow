import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/assistant/chat_message.dart';
import '../../../../domain/assistant/coach_cards.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/app_error_text.dart';
import '../../../core/motion.dart';
import '../../../core/theme.dart';
import '../../../core/ui_components.dart';
import '../view_models/assistant_view_model.dart';
import 'coach_card_widgets.dart';

/// A private chat with the Assistant (ADR 0008).
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _input = TextEditingController();
  final _inputFocus = FocusNode();
  final _scroll = ScrollController();
  int _lastScrollSignature = 0;

  @override
  void dispose() {
    _input.dispose();
    _inputFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(AssistantViewModel vm) {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    _input.clear();
    vm.send(text);
  }

  Future<void> _confirmClear(AssistantViewModel vm) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(l.assistantClearConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok == true) await vm.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<AssistantViewModel>();
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final allowed = vm.access == AssistantAccess.allowed;

    // Keep the newest line in view only when messages or streaming text grow,
    // so we don't fight manual or screen-reader scrolling.
    final scrollSignature =
        vm.messages.length * 100000 +
        vm.streaming.length +
        (vm.sending ? 1 : 0);
    if (scrollSignature != _lastScrollSignature) {
      _lastScrollSignature = scrollSignature;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.jumpTo(_scroll.position.maxScrollExtent);
        }
      });
    }

    return AmbientBackdrop(
      mood: AmbientMood.companion,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l.assistantTitle),
          actions: [
            if (allowed && vm.messages.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                tooltip: l.assistantClear,
                onPressed: vm.sending ? null : () => _confirmClear(vm),
              ),
          ],
        ),
        body: switch (vm.access) {
          AssistantAccess.underAge => _Centered(
            icon: Icons.lock_outline_rounded,
            text: l.assistantUnderAge,
          ),
          AssistantAccess.emulator => _Centered(
            icon: Icons.cloud_off_rounded,
            text: l.assistantEmulator,
          ),
          AssistantAccess.allowed => Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scroll,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: SoftCallout(
                        icon: Icons.shield_outlined,
                        text: l.assistantNotice,
                        background: p.lavenderSoft,
                        foreground: p.onLavenderSoft,
                        iconColor: p.onLavenderSoft,
                      ),
                    ),
                    for (final m in vm.messages) _MessageView(m, vm: vm),
                    if (vm.sending) _StreamingReply(vm: vm),
                    if (vm.error case final e?)
                      Semantics(
                        liveRegion: true,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
                            decoration: BoxDecoration(
                              color: scheme.errorContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              children: [
                                Text(
                                  e.message(l),
                                  style: TextStyle(
                                    color: scheme.onErrorContainer,
                                  ),
                                ),
                                TextButton(
                                  onPressed: vm.retry,
                                  child: Text(l.retry),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              _ComposerPanel(
                vm: vm,
                input: _input,
                focusNode: _inputFocus,
                onSend: () => _send(vm),
              ),
            ],
          ),
        },
      ),
    );
  }
}

class _ComposerPanel extends StatelessWidget {
  const _ComposerPanel({
    required this.vm,
    required this.input,
    required this.focusNode,
    required this.onSend,
  });

  final AssistantViewModel vm;
  final TextEditingController input;
  final FocusNode focusNode;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final rehearsing = vm.sayItBetterMode;

    return Container(
      decoration: BoxDecoration(
        color: p.cardSurface,
        border: Border(top: BorderSide(color: p.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
              child: Row(
                children: [
                  _QuickActionPill(
                    icon: Icons.auto_fix_high_rounded,
                    label: l.assistantQuickSayItBetter,
                    selected: rehearsing,
                    accentBg: p.warmAccentSoft,
                    accentFg: p.onWarmAccentSoft,
                    accentBorder: p.warmAccent,
                    onPressed: vm.sending
                        ? null
                        : () {
                            HapticFeedback.selectionClick();
                            vm.toggleSayItBetterMode();
                            if (vm.sayItBetterMode) focusNode.requestFocus();
                          },
                  ),
                  const SizedBox(width: 8),
                  _QuickActionPill(
                    icon: Icons.flag_outlined,
                    label: l.assistantQuickChallenge,
                    onPressed: vm.sending
                        ? null
                        : () {
                            HapticFeedback.selectionClick();
                            vm.send(
                              l.assistantQuickChallengePrompt,
                              sayItBetter: false,
                            );
                          },
                  ),
                  const SizedBox(width: 8),
                  _QuickActionPill(
                    icon: Icons.visibility_outlined,
                    label: l.assistantQuickPerspective,
                    onPressed: vm.sending
                        ? null
                        : () {
                            HapticFeedback.selectionClick();
                            vm.send(
                              l.assistantQuickPerspectivePrompt,
                              sayItBetter: false,
                            );
                          },
                  ),
                ],
              ),
            ),
            AnimatedSize(
              duration: AppMotion.micro,
              curve: AppMotion.easeOut,
              child: rehearsing
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 2),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
                        decoration: BoxDecoration(
                          color: p.warmAccentSoft,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: p.warmAccent.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.auto_fix_high_rounded,
                              size: 16,
                              color: p.onWarmAccentSoft,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l.assistantSayItBetterBanner,
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: p.onWarmAccentSoft,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: p.onWarmAccentSoft,
                              ),
                              tooltip: l.assistantSayItBetterExit,
                              onPressed: () => vm.setSayItBetterMode(false),
                            ),
                          ],
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 10, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: input,
                      focusNode: focusNode,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => onSend(),
                      decoration: InputDecoration(
                        hintText: rehearsing
                            ? l.assistantSayItBetterHint
                            : l.assistantHint,
                        fillColor: p.canvas,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide(
                            color: rehearsing ? p.warmAccent : p.cardBorder,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide(
                            color: rehearsing ? p.warmAccent : p.cardBorder,
                            width: rehearsing ? 1.4 : 1.0,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide(
                            color: rehearsing ? p.warmAccent : scheme.primary,
                            width: 1.6,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PressableScale(
                    enabled: !vm.sending,
                    child: IconButton.filled(
                      style: rehearsing
                          ? IconButton.styleFrom(
                              backgroundColor: scheme.secondary,
                              foregroundColor: scheme.onSecondary,
                            )
                          : null,
                      icon: const Icon(Icons.send),
                      tooltip: l.assistantSend,
                      onPressed: vm.sending ? null : onSend,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionPill extends StatelessWidget {
  const _QuickActionPill({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.selected = false,
    this.accentBg,
    this.accentFg,
    this.accentBorder,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool selected;
  final Color? accentBg;
  final Color? accentFg;
  final Color? accentBorder;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final bg = selected ? (accentBg ?? scheme.primaryContainer) : p.canvas;
    final fg = selected
        ? (accentFg ?? scheme.onPrimaryContainer)
        : scheme.onSurface;
    final border = selected ? (accentBorder ?? scheme.primary) : scheme.outline;

    return Semantics(
      selected: selected,
      button: true,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          side: BorderSide(color: border, width: selected ? 1.5 : 1.1),
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: Theme.of(context).textTheme.labelMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: 17),
        label: Text(label),
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: SoftCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconBadge(
                icon: icon,
                size: 54,
                iconSize: 26,
                radius: 16,
                background: p.subtleSurface,
                foreground: scheme.onSurfaceVariant,
              ),
              const SizedBox(height: 16),
              Text(
                text,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StreamingReply extends StatelessWidget {
  const _StreamingReply({required this.vm});

  final AssistantViewModel vm;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (vm.streaming.isEmpty) {
      return _ThinkingPill(label: l.assistantThinking);
    }
    final segments = parseCoachReply(vm.streaming, isStreaming: true);
    final pendingCard = hasPendingCoachBlock(vm.streaming);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final seg in segments) _SegmentWidget(seg, vm: vm),
        if (pendingCard || segments.isEmpty)
          _ThinkingPill(
            label: pendingCard ? l.assistantCraftingCard : l.assistantThinking,
          ),
      ],
    );
  }
}

class _ThinkingPill extends StatelessWidget {
  const _ThinkingPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      liveRegion: true,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: p.warmAccentSoft,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ThinkingDots(color: p.onWarmAccentSoft),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: p.onWarmAccentSoft),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView(this.m, {required this.vm});

  final ChatMessage m;
  final AssistantViewModel vm;

  @override
  Widget build(BuildContext context) {
    if (m.fromUser) {
      return _Bubble(text: m.text, fromUser: true);
    }
    final segments = parseCoachReply(m.text);
    if (segments.isEmpty) {
      return _Bubble(text: m.text, fromUser: false);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final seg in segments) _SegmentWidget(seg, vm: vm)],
    );
  }
}

class _SegmentWidget extends StatelessWidget {
  const _SegmentWidget(this.segment, {required this.vm});

  final CoachSegment segment;
  final AssistantViewModel vm;

  @override
  Widget build(BuildContext context) => switch (segment) {
    CoachProseSegment(:final text) => _Bubble(text: text, fromUser: false),
    final SayItBetterSegment s => Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.92,
        ),
        child: SayItBetterCard(segment: s),
      ),
    ),
    final ChallengeSuggestionSegment c => Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.92,
        ),
        child: InlineChallengeCard(
          segment: c,
          hasFamily: vm.hasFamily,
          matchedAdvice: vm.adviceById(c.adviceId),
        ),
      ),
    ),
  };
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.fromUser});

  final String text;
  final bool fromUser;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    return FadeSlideIn(
      offsetY: 8,
      startScale: 0.96,
      duration: AppMotion.micro,
      child: Align(
        alignment: fromUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.84,
          ),
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
          decoration: BoxDecoration(
            color: fromUser ? scheme.primary : p.cardSurface,
            border: fromUser ? null : Border.all(color: p.cardBorder),
            boxShadow: [
              BoxShadow(
                color: p.cardShadow,
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(fromUser ? 18 : 5),
              bottomRight: Radius.circular(fromUser ? 5 : 18),
            ),
          ),
          child: SelectableText(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: fromUser ? scheme.onPrimary : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
