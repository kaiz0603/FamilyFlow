import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/mood_weather.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/form_widgets.dart';
import '../../../core/motion.dart';
import '../../../core/theme.dart';
import '../../../core/ui_components.dart';
import '../mood_weather_style.dart';
import '../view_models/mood_weather_view_model.dart';
import 'mood_weather_card.dart';

/// Full Daily Mood Weather screen: check-in composer with optional support need
/// and note, today's family sky, empathy prompts, and 7-day household forecast.
class MoodWeatherScreen extends StatefulWidget {
  const MoodWeatherScreen({super.key});

  @override
  State<MoodWeatherScreen> createState() => _MoodWeatherScreenState();
}

class _MoodWeatherScreenState extends State<MoodWeatherScreen> {
  final _noteController = TextEditingController();
  MoodWeather? _selectedMood;
  MoodNeed? _selectedNeed;
  String? _syncedCheckInKey;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  /// Syncs the composer once when the existing check-in loads or changes externally.
  void _syncFrom(MoodCheckIn? existing) {
    final key = existing == null
        ? 'none'
        : '${existing.date}|${existing.mood.stored}|${existing.need?.stored}|${existing.note}';
    if (key == _syncedCheckInKey) return;
    _syncedCheckInKey = key;
    if (existing != null) {
      _selectedMood = existing.mood;
      _selectedNeed = existing.need;
      if (_noteController.text != existing.note) {
        _noteController.text = existing.note;
      }
    } else {
      _selectedMood = null;
      _selectedNeed = null;
      if (_noteController.text.isNotEmpty) {
        _noteController.clear();
      }
    }
  }

  Future<void> _save(BuildContext context, MoodWeatherViewModel vm) async {
    final mood = _selectedMood;
    if (mood == null) return;
    HapticFeedback.lightImpact();
    final ok = await vm.saveToday(
      mood: mood,
      need: _selectedNeed,
      note: _noteController.text,
    );
    if (!context.mounted || !ok) return;
    final l = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l.moodWeatherSaved)));
  }

  Future<void> _clear(BuildContext context, MoodWeatherViewModel vm) async {
    HapticFeedback.selectionClick();
    final ok = await vm.clearToday();
    if (!context.mounted || !ok) return;
    setState(() {
      _selectedMood = null;
      _selectedNeed = null;
      _noteController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<MoodWeatherViewModel>();
    _syncFrom(vm.myToday);

    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final todayLabel = DateFormat.MMMEd(locale)
        .format(DateTime.parse(vm.today));

    return AmbientBackdrop(
      mood: AmbientMood.calm,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l.moodWeatherTitle)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            ErrorLine(vm.error),
            FadeSlideIn(
              child: SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          vm.hasCheckedInToday
                              ? l.moodUpdateHeading
                              : l.moodCheckInHeading,
                          style: text.titleLarge,
                        ),
                        SoftPill(
                          icon: Icons.today_rounded,
                          label: todayLabel,
                          background: p.subtleSurface,
                          foreground: scheme.onSurface,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(l.moodWeatherComposerHint, style: text.bodySmall),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final mood in MoodWeather.values)
                          MoodWeatherChoiceChip(
                            mood: mood,
                            selected: _selectedMood == mood,
                            enabled: !vm.busy,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _selectedMood = mood);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(l.moodNeedHeading, style: text.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final need in MoodNeed.values)
                          _NeedChip(
                            need: need,
                            selected: _selectedNeed == need,
                            enabled: !vm.busy,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(
                                () => _selectedNeed = _selectedNeed == need
                                    ? null
                                    : need,
                              );
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    // No maxLength: it counts an emoji as 1, the rules as 2 or more.
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _noteController,
                      builder: (context, value, _) => TextField(
                        controller: _noteController,
                        enabled: !vm.busy,
                        maxLines: 2,
                        minLines: 1,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          labelText: l.moodNoteLabel,
                          hintText: l.moodNoteHint,
                          counterText:
                              '${value.text.trim().length}/${MoodCheckIn.maxNoteLength}',
                          errorText: MoodCheckIn.isValidNote(value.text)
                              ? null
                              : l.textTooLong,
                          errorMaxLines: 10,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      alignment: WrapAlignment.end,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (vm.hasCheckedInToday)
                          TextButton(
                            onPressed: vm.busy
                                ? null
                                : () => _clear(context, vm),
                            child: Text(l.moodClearToday),
                          ),
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _noteController,
                          builder: (context, value, _) => FilledButton.icon(
                            onPressed:
                                vm.busy ||
                                    _selectedMood == null ||
                                    !MoodCheckIn.isValidNote(value.text)
                                ? null
                                : () => _save(context, vm),
                            icon: const Icon(Icons.check_rounded, size: 19),
                            label: Text(
                              vm.hasCheckedInToday
                                  ? l.moodUpdateAction
                                  : l.moodSaveAction,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (vm.roughTodayOthers.isNotEmpty) ...[
              const SizedBox(height: 16),
              FadeSlideIn(
                delay: const Duration(milliseconds: 45),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionHeader(title: l.moodEmpathySectionTitle),
                    for (final (i, rough) in vm.roughTodayOthers.indexed) ...[
                      if (i > 0) const SizedBox(height: 10),
                      MoodEmpathyBanner(
                        memberName: rough.member.displayName,
                        checkIn: rough.checkIn,
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 22),
            FadeSlideIn(
              delay: const Duration(milliseconds: 90),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(
                    title: l.moodTodayFamilyTitle,
                    trailing: SoftPill(
                      label: '${vm.checkedInTodayCount}/${vm.memberCount}',
                      background: p.subtleSurface,
                      foreground: scheme.onSurface,
                    ),
                  ),
                  SoftCard(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        for (final (i, member) in vm.members.indexed) ...[
                          if (i > 0)
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Divider(),
                            ),
                          _MemberTodayTile(
                            name: member.uid == vm.me?.uid
                                ? '${member.displayName} ${l.youSuffix}'
                                : member.displayName,
                            seed: member.uid,
                            checkIn: vm.checkInFor(member.uid, vm.today),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            FadeSlideIn(
              delay: const Duration(milliseconds: 135),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(title: l.moodHistoryTitle),
                  const SoftCard(
                    padding: EdgeInsets.fromLTRB(14, 14, 14, 12),
                    child: _SevenDayForecastGrid(),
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

class _NeedChip extends StatelessWidget {
  const _NeedChip({
    required this.need,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final MoodNeed need;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? scheme.primaryContainer : p.cardSurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? scheme.primary : scheme.outline,
                width: selected ? 1.6 : 1.0,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  need.icon,
                  size: 16,
                  color: selected
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    need.label(l),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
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
    );
  }
}

class _MemberTodayTile extends StatelessWidget {
  const _MemberTodayTile({
    required this.name,
    required this.seed,
    required this.checkIn,
  });

  final String name;
  final String seed;
  final MoodCheckIn? checkIn;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final c = checkIn;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MemberAvatar(name: name, seed: seed, radius: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: text.titleMedium?.copyWith(fontSize: 15)),
                const SizedBox(height: 4),
                if (c == null)
                  Text(l.moodNotCheckedInYet, style: text.bodySmall)
                else ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      SoftPill(
                        icon: c.mood.icon,
                        label: c.mood.label(l),
                        background: c.mood.colors(p, scheme).bg,
                        foreground: c.mood.colors(p, scheme).fg,
                      ),
                      if (c.need case final need?)
                        SoftPill(
                          icon: need.icon,
                          label: need.label(l),
                          background: p.subtleSurface,
                          foreground: scheme.onSurface,
                        ),
                    ],
                  ),
                  if (c.note.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: p.subtleSurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(c.note, style: text.bodySmall),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Seven-day calendar strip showing each member's daily emotional weather.
class _SevenDayForecastGrid extends StatelessWidget {
  const _SevenDayForecastGrid();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<MoodWeatherViewModel>();
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final days = vm.last7Days;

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
                        color: d == vm.today
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                        fontWeight: d == vm.today
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        for (final member in vm.members)
          Semantics(
            container: true,
            label: l.moodHistoryRowSummary(
              member.displayName,
              vm.daysCheckedInLast7(member.uid),
              vm.checkInFor(member.uid, vm.today)?.mood.label(l) ??
                  l.moodNotCheckedInYet,
            ),
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        member.displayName,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w500),
                      ),
                    ),
                    for (final d in days)
                      Expanded(
                        child: Center(
                          child: _WeatherDot(
                            checkIn: vm.checkInFor(member.uid, d),
                            isToday: d == vm.today,
                            palette: p,
                            scheme: scheme,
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

class _WeatherDot extends StatelessWidget {
  const _WeatherDot({
    required this.checkIn,
    required this.isToday,
    required this.palette,
    required this.scheme,
  });

  final MoodCheckIn? checkIn;
  final bool isToday;
  final AppPalette palette;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final c = checkIn;
    if (c == null) {
      return Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isToday ? scheme.primary : palette.cardBorder,
            width: isToday ? 1.8 : 1.2,
          ),
        ),
      );
    }
    final colors = c.mood.colors(palette, scheme);
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: colors.bg,
        shape: BoxShape.circle,
        border: Border.all(
          color: isToday ? colors.accent : Colors.transparent,
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(c.mood.icon, size: 15, color: colors.fg),
    );
  }
}
