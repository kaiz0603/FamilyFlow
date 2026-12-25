import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/assessment.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/advice_card.dart';
import '../../../core/assessment_labels.dart';
import '../../../core/motion.dart';
import '../../../core/theme.dart';
import '../../../core/ui_components.dart';
import '../view_models/advice_view_model.dart';

class AdviceScreen extends StatelessWidget {
  const AdviceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<AdviceViewModel>();
    final cards = vm.visible;
    final scheme = Theme.of(context).colorScheme;

    return AmbientBackdrop(
      mood: AmbientMood.warmth,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l.tabAdvice)),
        body: !vm.loaded
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.only(top: 4, bottom: 28),
                children: [
                  _Chips<ParentingStyle>(
                    allLabel: l.allStyles,
                    values: ParentingStyle.values,
                    selected: vm.style,
                    label: (s) => s.label(l),
                    onSelected: vm.filterStyle,
                  ),
                  _Chips<String>(
                    allLabel: l.allTopics,
                    values: AdviceLibrary.tags,
                    selected: vm.tag,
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
                              child: AdviceCard(key: ValueKey(a.id), advice: a),
                            )
                          : AdviceCard(key: ValueKey(a.id), advice: a),
                    ),
                ],
              ),
      ),
    );
  }
}

/// One horizontally scrolling row of single-choice chips with an "All" chip.
class _Chips<T> extends StatelessWidget {
  const _Chips({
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
