import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/router.dart';
import '../../../../domain/models/mood_weather.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/form_widgets.dart';
import '../../../core/motion.dart';
import '../../../core/theme.dart';
import '../../../core/ui_components.dart';
import '../mood_weather_style.dart';
import '../view_models/mood_weather_view_model.dart';

/// Home screen strip for Daily Mood Weather: one-tap check-in, today's family
/// sky at a glance, gentle empathy nudge, and entry to the 7-day forecast screen.
class MoodWeatherCard extends StatelessWidget {
  const MoodWeatherCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<MoodWeatherViewModel>();
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final myToday = vm.myToday;
    final badgeStyle = myToday?.mood.colors(p, scheme);

    return SoftCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => context.push(Routes.moodWeather),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  IconBadge(
                    icon: myToday?.mood.icon ?? Icons.wb_sunny_outlined,
                    background: badgeStyle?.bg ?? p.skySoft,
                    foreground: badgeStyle?.fg ?? p.onSkySoft,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.moodWeatherTitle, style: text.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          vm.checkedInTodayCount > 0
                              ? l.moodWeatherCheckedCount(
                                  vm.checkedInTodayCount,
                                  vm.memberCount,
                                )
                              : l.moodWeatherHomePrompt,
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (vm.error != null) ...[
            const SizedBox(height: 10),
            ErrorLine(vm.error),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final mood in MoodWeather.values)
                MoodWeatherChoiceChip(
                  mood: mood,
                  selected: myToday?.mood == mood,
                  enabled: !vm.busy,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    vm.quickCheckIn(mood);
                  },
                ),
            ],
          ),
          if (vm.todayEntries.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Divider(),
            const SizedBox(height: 12),
            Column(
              children: [
                for (final (i, entry) in vm.todayEntries.indexed) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _FamilySkyRow(
                    name: entry.member.uid == vm.me?.uid
                        ? '${entry.member.displayName} ${l.youSuffix}'
                        : entry.member.displayName,
                    seed: entry.member.uid,
                    checkIn: entry.checkIn,
                  ),
                ],
              ],
            ),
          ],
          if (vm.roughTodayOthers.isNotEmpty) ...[
            const SizedBox(height: 12),
            MoodEmpathyBanner(
              memberName: vm.roughTodayOthers.first.member.displayName,
              checkIn: vm.roughTodayOthers.first.checkIn,
            ),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => context.push(Routes.moodWeather),
              icon: const Icon(Icons.calendar_today_rounded, size: 17),
              label: Text(
                myToday == null
                    ? l.moodWeatherOpenAction
                    : l.moodWeatherAddNoteOrHistory,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Accessible, tactile weather option pill (minimum 48dp height) shared between
/// the Home quick strip and the full check-in composer.
class MoodWeatherChoiceChip extends StatelessWidget {
  const MoodWeatherChoiceChip({
    super.key,
    required this.mood,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final MoodWeather mood;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final colors = mood.colors(p, scheme);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final dur = reduce ? Duration.zero : AppMotion.micro;

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: dur,
            curve: AppMotion.easeOut,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? colors.bg : p.subtleSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? colors.accent : p.cardBorder,
                width: selected ? 1.8 : 1.0,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  mood.icon,
                  size: 18,
                  color: selected ? colors.fg : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    mood.label(l),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: selected ? colors.fg : scheme.onSurface,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Warm, non-judgmental empathy hint surfaced when a family member logs a rough
/// weather (`rainy`, `stormy`, or `tired`) today.
class MoodEmpathyBanner extends StatelessWidget {
  const MoodEmpathyBanner({
    super.key,
    required this.memberName,
    required this.checkIn,
  });

  final String memberName;
  final MoodCheckIn checkIn;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final colors = checkIn.mood.colors(p, scheme);

    return SoftCallout(
      icon: Icons.favorite_outline_rounded,
      background: colors.bg,
      foreground: colors.fg,
      iconColor: colors.fg,
      text: checkIn.mood.empathyPrompt(l, memberName, checkIn.need),
    );
  }
}

class _FamilySkyRow extends StatelessWidget {
  const _FamilySkyRow({
    required this.name,
    required this.seed,
    required this.checkIn,
  });

  final String name;
  final String seed;
  final MoodCheckIn checkIn;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final colors = checkIn.mood.colors(p, scheme);
    final text = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MemberAvatar(name: name, seed: seed, radius: 15),
        const SizedBox(width: 10),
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
                    name,
                    style: text.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SoftPill(
                    icon: checkIn.mood.icon,
                    label: checkIn.mood.label(l),
                    background: colors.bg,
                    foreground: colors.fg,
                  ),
                  if (checkIn.need case final need?)
                    SoftPill(
                      icon: need.icon,
                      label: need.label(l),
                      background: p.subtleSurface,
                      foreground: scheme.onSurface,
                    ),
                ],
              ),
              if (checkIn.note.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  checkIn.note,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
