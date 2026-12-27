import 'package:material_ui/material_ui.dart';

import '../../../domain/models/mood_weather.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme.dart';

/// Accessible colors, icons, and localized copy for [MoodWeather] and [MoodNeed].
extension MoodWeatherUi on MoodWeather {
  IconData get icon => switch (this) {
    MoodWeather.sunny => Icons.wb_sunny_rounded,
    MoodWeather.partlyCloudy => Icons.wb_cloudy_rounded,
    MoodWeather.rainy => Icons.water_drop_rounded,
    MoodWeather.stormy => Icons.thunderstorm_rounded,
    MoodWeather.tired => Icons.nights_stay_rounded,
  };

  ({Color bg, Color fg, Color accent}) colors(
    AppPalette p,
    ColorScheme scheme,
  ) => switch (this) {
    MoodWeather.sunny => (
      bg: p.amberSoft,
      fg: p.onAmberSoft,
      accent: p.amberAccent,
    ),
    MoodWeather.partlyCloudy => (
      bg: scheme.primaryContainer,
      fg: scheme.onPrimaryContainer,
      accent: scheme.primary,
    ),
    MoodWeather.rainy => (bg: p.skySoft, fg: p.onSkySoft, accent: p.skyAccent),
    MoodWeather.stormy => (
      bg: p.warmAccentSoft,
      fg: p.onWarmAccentSoft,
      accent: p.warmAccent,
    ),
    MoodWeather.tired => (
      bg: p.lavenderSoft,
      fg: p.onLavenderSoft,
      accent: p.lavenderAccent,
    ),
  };

  String label(AppLocalizations l) => switch (this) {
    MoodWeather.sunny => l.moodSunny,
    MoodWeather.partlyCloudy => l.moodPartlyCloudy,
    MoodWeather.rainy => l.moodRainy,
    MoodWeather.stormy => l.moodStormy,
    MoodWeather.tired => l.moodTired,
  };

  /// Gentle empathy nudge shown to other family members on rough days.
  String empathyPrompt(AppLocalizations l, String name, MoodNeed? need) {
    if (need != null) {
      return switch (need) {
        MoodNeed.space => l.moodEmpathySpace(name, label(l)),
        MoodNeed.listen => l.moodEmpathyListen(name, label(l)),
        MoodNeed.hug => l.moodEmpathyHug(name, label(l)),
        MoodNeed.celebrate => l.moodEmpathyDefault(name, label(l)),
      };
    }
    return switch (this) {
      MoodWeather.stormy => l.moodEmpathyStormy(name),
      MoodWeather.rainy => l.moodEmpathyRainy(name),
      MoodWeather.tired => l.moodEmpathyTired(name),
      MoodWeather.sunny ||
      MoodWeather.partlyCloudy => l.moodEmpathyDefault(name, label(l)),
    };
  }
}

extension MoodNeedUi on MoodNeed {
  IconData get icon => switch (this) {
    MoodNeed.space => Icons.self_improvement_rounded,
    MoodNeed.listen => Icons.hearing_rounded,
    MoodNeed.hug => Icons.favorite_rounded,
    MoodNeed.celebrate => Icons.celebration_rounded,
  };

  String label(AppLocalizations l) => switch (this) {
    MoodNeed.space => l.moodNeedSpace,
    MoodNeed.listen => l.moodNeedListen,
    MoodNeed.hug => l.moodNeedHug,
    MoodNeed.celebrate => l.moodNeedCelebrate,
  };
}
