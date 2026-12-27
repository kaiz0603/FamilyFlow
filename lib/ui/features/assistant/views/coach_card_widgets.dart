import 'dart:async';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../domain/assistant/coach_cards.dart';
import '../../../../domain/models/assessment.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/assessment_labels.dart';
import '../../../core/motion.dart';
import '../../../core/theme.dart';
import '../../../core/ui_components.dart';

/// Before-vs-after phrasing comparison card ("Say It Better" / 开口前预演).
class SayItBetterCard extends StatefulWidget {
  const SayItBetterCard({super.key, required this.segment});

  final SayItBetterSegment segment;

  @override
  State<SayItBetterCard> createState() => _SayItBetterCardState();
}

class _SayItBetterCardState extends State<SayItBetterCard> {
  bool _copied = false;
  Timer? _resetTimer;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  Future<void> _copyWarmer() async {
    await Clipboard.setData(ClipboardData(text: widget.segment.warmer));
    HapticFeedback.lightImpact();
    _resetTimer?.cancel();
    if (!mounted) return;
    setState(() => _copied = true);
    _resetTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = context.palette;
    final seg = widget.segment;

    final beforePane = _PhrasePane(
      label: l.assistantCardBefore,
      text: seg.original,
      icon: Icons.chat_bubble_outline_rounded,
      background: p.roseSoft,
      foreground: p.onRoseSoft,
      accent: p.roseAccent,
    );

    final afterPane = _PhrasePane(
      label: l.assistantCardAfter,
      text: seg.warmer,
      icon: Icons.favorite_rounded,
      background: scheme.primaryContainer,
      foreground: scheme.onPrimaryContainer,
      accent: scheme.primary,
      emphasizeText: true,
      trailing: Semantics(
        liveRegion: true,
        child: TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: scheme.onPrimaryContainer,
            backgroundColor: p.cardSurface.withValues(alpha: 0.78),
            minimumSize: const Size(48, 34),
            tapTargetSize: MaterialTapTargetSize.padded,
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            textStyle: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          onPressed: _copyWarmer,
          icon: AnimatedSwitcher(
            duration: AppMotion.micro,
            child: Icon(
              _copied ? Icons.check_rounded : Icons.copy_rounded,
              key: ValueKey(_copied),
              size: 15,
            ),
          ),
          label: Text(_copied ? l.assistantCardCopied : l.assistantCardCopy),
        ),
      ),
    );

    return FadeSlideIn(
      offsetY: 8,
      startScale: 0.97,
      duration: AppMotion.standard,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(14),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SoftPill(
              icon: Icons.auto_fix_high_rounded,
              label: l.assistantCardSayItBetterTitle,
              background: p.warmAccentSoft,
              foreground: p.onWarmAccentSoft,
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final sideBySide =
                    constraints.maxWidth >= 460 &&
                    MediaQuery.textScalerOf(context).scale(1) < 1.3;
                if (sideBySide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: beforePane),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 24,
                        ),
                        child: _TransitionBadge(
                          icon: Icons.arrow_forward_rounded,
                        ),
                      ),
                      Expanded(child: afterPane),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    beforePane,
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Center(
                        child: _TransitionBadge(
                          icon: Icons.arrow_downward_rounded,
                        ),
                      ),
                    ),
                    afterPane,
                  ],
                );
              },
            ),
            if (seg.perspective.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: p.lavenderSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.visibility_outlined,
                        size: 16,
                        color: p.onLavenderSoft,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.assistantCardPerspective,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: p.onLavenderSoft,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            seg.perspective,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: p.onLavenderSoft,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PhrasePane extends StatelessWidget {
  const _PhrasePane({
    required this.label,
    required this.text,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.accent,
    this.emphasizeText = false,
    this.trailing,
  });

  final String label;
  final String text;
  final IconData icon;
  final Color background;
  final Color foreground;
  final Color accent;
  final bool emphasizeText;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: background,
          border: Border(left: BorderSide(color: accent, width: 3.5)),
        ),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 15, color: foreground),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          label,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: foreground,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  ?trailing,
                ],
              ),
            ),
            const SizedBox(height: 6),
            SelectableText(
              text,
              style:
                  (emphasizeText
                          ? theme.textTheme.bodyLarge
                          : theme.textTheme.bodyMedium)
                      ?.copyWith(
                        color: foreground,
                        fontWeight: emphasizeText
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransitionBadge extends StatelessWidget {
  const _TransitionBadge({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 16, color: scheme.onPrimaryContainer),
      ),
    );
  }
}

/// Inline actionable 7-day Family Challenge card embedded in an Assistant reply.
class InlineChallengeCard extends StatelessWidget {
  const InlineChallengeCard({
    super.key,
    required this.segment,
    required this.hasFamily,
    this.matchedAdvice,
  });

  final ChallengeSuggestionSegment segment;
  final bool hasFamily;
  final Advice? matchedAdvice;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = context.palette;

    final adviceId = matchedAdvice?.id ?? segment.effectiveAdviceId;
    final title = segment.title.isNotEmpty
        ? segment.title
        : (matchedAdvice?.challenge ?? '');
    final subtitle = segment.reason.isNotEmpty
        ? segment.reason
        : (matchedAdvice?.scenario ?? '');
    final leadTag = matchedAdvice?.tags.firstOrNull;

    return FadeSlideIn(
      offsetY: 8,
      startScale: 0.97,
      duration: AppMotion.standard,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [p.warmAccentSoft, p.warmAccentSoftEnd],
          ),
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: p.warmAccent.withValues(alpha: 0.28)),
          boxShadow: [
            BoxShadow(
              color: p.cardShadow,
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                SoftPill(
                  icon: Icons.flag_rounded,
                  label: l.assistantCardChallengePill,
                  background: p.cardSurface,
                  foreground: p.onWarmAccentSoft,
                ),
                if (leadTag != null)
                  Builder(
                    builder: (context) {
                      final ts = p.tagStyle(leadTag, scheme);
                      return SoftPill(
                        icon: ts.icon,
                        label: tagLabel(l, leadTag),
                        background: ts.bg,
                        foreground: ts.fg,
                      );
                    },
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: p.onWarmAccentSoft,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: p.onWarmAccentSoft,
                ),
              ),
            ],
            const SizedBox(height: 12),
            if (hasFamily)
              Align(
                alignment: Alignment.centerRight,
                child: PressableScale(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.primary,
                      foregroundColor: scheme.onPrimary,
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      context.push(Routes.startChallenge(adviceId, title));
                    },
                    icon: const Icon(Icons.flag_outlined, size: 18),
                    label: Text(l.startChallenge),
                  ),
                ),
              )
            else
              Text(
                l.assistantCardChallengeSoloHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: p.onWarmAccentSoft,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
