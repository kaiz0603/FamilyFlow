import 'dart:ui' show lerpDouble;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import '../../domain/models/assessment.dart';

/// Semantic design tokens derived from FamilyFlow's frosted-bubble icon:
/// calm botanical teal paired with sunlit peach-coral, soft honey amber,
/// and twilight lavender accents over a luminous warm porcelain canvas.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.canvas,
    required this.cardSurface,
    required this.cardBorder,
    required this.cardShadow,
    required this.subtleSurface,
    required this.heroStart,
    required this.heroEnd,
    required this.heroGlow,
    required this.onHero,
    required this.onHeroMuted,
    required this.warmAccent,
    required this.warmAccentSoft,
    required this.warmAccentSoftEnd,
    required this.onWarmAccentSoft,
    required this.amberAccent,
    required this.amberSoft,
    required this.onAmberSoft,
    required this.lavenderAccent,
    required this.lavenderSoft,
    required this.onLavenderSoft,
    required this.skyAccent,
    required this.skySoft,
    required this.onSkySoft,
    required this.roseAccent,
    required this.roseSoft,
    required this.onRoseSoft,
    required this.ambientTeal,
    required this.ambientPeach,
    required this.ambientLavender,
    required this.ambientAmber,
    required this.quadrantAuthoritative,
    required this.quadrantAuthoritarian,
    required this.quadrantPermissive,
    required this.quadrantNeglectful,
    required this.seriesColors,
    required this.avatarBackgrounds,
    required this.avatarForegrounds,
  });

  final Color canvas;
  final Color cardSurface;
  final Color cardBorder;
  final Color cardShadow;
  final Color subtleSurface;

  /// Luminous teal gradient echoing the app icon's backdrop.
  final Color heroStart;
  final Color heroEnd;

  /// Warm coral-apricot ambient light echoing the overlapping bubbles.
  final Color heroGlow;
  final Color onHero;
  final Color onHeroMuted;

  /// Warm terracotta-coral accent for warmth/highlight moments.
  final Color warmAccent;
  final Color warmAccentSoft;
  final Color warmAccentSoftEnd;
  final Color onWarmAccentSoft;

  /// Soft honey amber for milestones, tips, and gentle attention states.
  final Color amberAccent;
  final Color amberSoft;
  final Color onAmberSoft;

  /// Calm twilight lavender for reflective / bedtime / insight accents.
  final Color lavenderAccent;
  final Color lavenderSoft;
  final Color onLavenderSoft;

  /// Misty sky blue for digital/screen topics and calm info accents.
  final Color skyAccent;
  final Color skySoft;
  final Color onSkySoft;

  /// Soft dusty rose for empathy / respect / relational topics.
  final Color roseAccent;
  final Color roseSoft;
  final Color onRoseSoft;

  /// Soft atmospheric radial wash colors for page backdrops.
  final Color ambientTeal;
  final Color ambientPeach;
  final Color ambientLavender;
  final Color ambientAmber;

  /// Legible soft pastel quadrant fills for the Compare scatter plot.
  final Color quadrantAuthoritative;
  final Color quadrantAuthoritarian;
  final Color quadrantPermissive;
  final Color quadrantNeglectful;

  /// Harmonized, high-contrast chart colors for children's perspectives.
  final List<Color> seriesColors;

  /// Soft member avatar tints paired with AA-contrast foreground inks.
  final List<Color> avatarBackgrounds;
  final List<Color> avatarForegrounds;

  static const light = AppPalette(
    canvas: Color(0xFFFBF9F5),
    cardSurface: Color(0xFFFFFFFF),
    cardBorder: Color(0xFFEAE3D8),
    cardShadow: Color(0x0E1B2E2A),
    subtleSurface: Color(0xFFF3EFE7),
    heroStart: Color(0xFF0E6F64),
    heroEnd: Color(0xFF084F47),
    heroGlow: Color(0xFFFF9B6A),
    onHero: Color(0xFFFFFFFF),
    onHeroMuted: Color(0xFFF0FAF8),
    warmAccent: Color(0xFFD9643D),
    warmAccentSoft: Color(0xFFFFEFE6),
    warmAccentSoftEnd: Color(0xFFFCE0D1),
    onWarmAccentSoft: Color(0xFF6B2813),
    amberAccent: Color(0xFFC47F17),
    amberSoft: Color(0xFFFCF1D8),
    onAmberSoft: Color(0xFF5A3905),
    lavenderAccent: Color(0xFF6D58B0),
    lavenderSoft: Color(0xFFEEEAFA),
    onLavenderSoft: Color(0xFF3E2B7A),
    skyAccent: Color(0xFF2874A6),
    skySoft: Color(0xFFE3F2FA),
    onSkySoft: Color(0xFF144769),
    roseAccent: Color(0xFFB84C72),
    roseSoft: Color(0xFFFAE6EE),
    onRoseSoft: Color(0xFF6E203E),
    ambientTeal: Color(0x4086DDD0),
    ambientPeach: Color(0x3EFFB996),
    ambientLavender: Color(0x36C7B9F5),
    ambientAmber: Color(0x3BFFE09E),
    quadrantAuthoritative: Color(0xFFDDF4EE),
    quadrantAuthoritarian: Color(0xFFFCE8DF),
    quadrantPermissive: Color(0xFFFDF3D9),
    quadrantNeglectful: Color(0xFFEDF0EE),
    seriesColors: [
      Color(0xFFD05A34), // warm coral
      Color(0xFF6D58B0), // twilight lavender
      Color(0xFFB57614), // ochre amber
      Color(0xFFB84C72), // dusty rose
      Color(0xFF2874A6), // calm sky
    ],
    avatarBackgrounds: [
      Color(0xFFD7F0EB),
      Color(0xFFFCE6DC),
      Color(0xFFFAF0D7),
      Color(0xFFECE6FA),
      Color(0xFFE0F0FA),
    ],
    avatarForegrounds: [
      Color(0xFF0C524A),
      Color(0xFF7A2D15),
      Color(0xFF634007),
      Color(0xFF422C70),
      Color(0xFF19496B),
    ],
  );

  static const dark = AppPalette(
    canvas: Color(0xFF0E1514),
    cardSurface: Color(0xFF17211F),
    cardBorder: Color(0xFF273734),
    cardShadow: Color(0x30000000),
    subtleSurface: Color(0xFF1E2B28),
    heroStart: Color(0xFF145951),
    heroEnd: Color(0xFF0C3A34),
    heroGlow: Color(0xFFFF9B6A),
    onHero: Color(0xFFF7FCFB),
    onHeroMuted: Color(0xFFD9F0EC),
    warmAccent: Color(0xFFF29A7A),
    warmAccentSoft: Color(0xFF40251C),
    warmAccentSoftEnd: Color(0xFF331C16),
    onWarmAccentSoft: Color(0xFFFFDFD2),
    amberAccent: Color(0xFFF0C273),
    amberSoft: Color(0xFF3A2D15),
    onAmberSoft: Color(0xFFFDEAC4),
    lavenderAccent: Color(0xFFBBA8F2),
    lavenderSoft: Color(0xFF2C2445),
    onLavenderSoft: Color(0xFFE5DCFF),
    skyAccent: Color(0xFF7FC0E8),
    skySoft: Color(0xFF193345),
    onSkySoft: Color(0xFFCDE9FA),
    roseAccent: Color(0xFFE88AA8),
    roseSoft: Color(0xFF401E2E),
    onRoseSoft: Color(0xFFFFD6E5),
    ambientTeal: Color(0x2B28A899),
    ambientPeach: Color(0x26E07A55),
    ambientLavender: Color(0x247C63C9),
    ambientAmber: Color(0x24D49635),
    quadrantAuthoritative: Color(0xFF15342F),
    quadrantAuthoritarian: Color(0xFF32211C),
    quadrantPermissive: Color(0xFF302917),
    quadrantNeglectful: Color(0xFF1E2625),
    seriesColors: [
      Color(0xFFF29674),
      Color(0xFFBBA8F2),
      Color(0xFFF0BE6B),
      Color(0xFFE88AA8),
      Color(0xFF7FC0E8),
    ],
    avatarBackgrounds: [
      Color(0xFF17453F),
      Color(0xFF4A271C),
      Color(0xFF443314),
      Color(0xFF33294D),
      Color(0xFF1D384C),
    ],
    avatarForegrounds: [
      Color(0xFFC5F2EA),
      Color(0xFFFFD8C9),
      Color(0xFFFDE7BC),
      Color(0xFFE2D6FA),
      Color(0xFFCDE5FA),
    ],
  );

  /// Accent & soft background pair for each parenting style.
  ({Color accent, Color soft, Color onSoft}) styleColors(
    ParentingStyle style,
    ColorScheme scheme,
  ) => switch (style) {
    ParentingStyle.authoritative => (
      accent: scheme.primary,
      soft: scheme.primaryContainer,
      onSoft: scheme.onPrimaryContainer,
    ),
    ParentingStyle.authoritarian => (
      accent: warmAccent,
      soft: warmAccentSoft,
      onSoft: onWarmAccentSoft,
    ),
    ParentingStyle.permissive => (
      accent: amberAccent,
      soft: amberSoft,
      onSoft: onAmberSoft,
    ),
    ParentingStyle.neglectful => (
      accent: lavenderAccent,
      soft: lavenderSoft,
      onSoft: onLavenderSoft,
    ),
  };

  /// Color & icon personality for each Advice topic tag.
  ({Color bg, Color fg, Color accent, IconData icon}) tagStyle(
    String tag,
    ColorScheme scheme,
  ) => switch (tag) {
    'bedtime' => (
      bg: lavenderSoft,
      fg: onLavenderSoft,
      accent: lavenderAccent,
      icon: Icons.bedtime_outlined,
    ),
    'screens' => (
      bg: skySoft,
      fg: onSkySoft,
      accent: skyAccent,
      icon: Icons.devices_rounded,
    ),
    'study' => (
      bg: amberSoft,
      fg: onAmberSoft,
      accent: amberAccent,
      icon: Icons.menu_book_rounded,
    ),
    'friends' => (
      bg: scheme.primaryContainer,
      fg: scheme.onPrimaryContainer,
      accent: scheme.primary,
      icon: Icons.group_outlined,
    ),
    'chores' => (
      bg: scheme.primaryContainer,
      fg: scheme.onPrimaryContainer,
      accent: scheme.primary,
      icon: Icons.home_repair_service_outlined,
    ),
    'emotions' => (
      bg: warmAccentSoft,
      fg: onWarmAccentSoft,
      accent: warmAccent,
      icon: Icons.favorite_border_rounded,
    ),
    'money' => (
      bg: amberSoft,
      fg: onAmberSoft,
      accent: amberAccent,
      icon: Icons.savings_outlined,
    ),
    'respect' => (
      bg: roseSoft,
      fg: onRoseSoft,
      accent: roseAccent,
      icon: Icons.handshake_outlined,
    ),
    _ => (
      bg: subtleSurface,
      fg: scheme.onSurfaceVariant,
      accent: scheme.primary,
      icon: Icons.lightbulb_outline_rounded,
    ),
  };

  /// Deterministic warm avatar colors from a member's display name or id.
  ({Color bg, Color fg}) avatarColors(String seed) {
    var hash = 0;
    for (final unit in seed.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    final i = hash % avatarBackgrounds.length;
    return (bg: avatarBackgrounds[i], fg: avatarForegrounds[i]);
  }

  @override
  AppPalette copyWith({
    Color? canvas,
    Color? cardSurface,
    Color? cardBorder,
    Color? cardShadow,
    Color? subtleSurface,
    Color? heroStart,
    Color? heroEnd,
    Color? heroGlow,
    Color? onHero,
    Color? onHeroMuted,
    Color? warmAccent,
    Color? warmAccentSoft,
    Color? warmAccentSoftEnd,
    Color? onWarmAccentSoft,
    Color? amberAccent,
    Color? amberSoft,
    Color? onAmberSoft,
    Color? lavenderAccent,
    Color? lavenderSoft,
    Color? onLavenderSoft,
    Color? skyAccent,
    Color? skySoft,
    Color? onSkySoft,
    Color? roseAccent,
    Color? roseSoft,
    Color? onRoseSoft,
    Color? ambientTeal,
    Color? ambientPeach,
    Color? ambientLavender,
    Color? ambientAmber,
    Color? quadrantAuthoritative,
    Color? quadrantAuthoritarian,
    Color? quadrantPermissive,
    Color? quadrantNeglectful,
    List<Color>? seriesColors,
    List<Color>? avatarBackgrounds,
    List<Color>? avatarForegrounds,
  }) => AppPalette(
    canvas: canvas ?? this.canvas,
    cardSurface: cardSurface ?? this.cardSurface,
    cardBorder: cardBorder ?? this.cardBorder,
    cardShadow: cardShadow ?? this.cardShadow,
    subtleSurface: subtleSurface ?? this.subtleSurface,
    heroStart: heroStart ?? this.heroStart,
    heroEnd: heroEnd ?? this.heroEnd,
    heroGlow: heroGlow ?? this.heroGlow,
    onHero: onHero ?? this.onHero,
    onHeroMuted: onHeroMuted ?? this.onHeroMuted,
    warmAccent: warmAccent ?? this.warmAccent,
    warmAccentSoft: warmAccentSoft ?? this.warmAccentSoft,
    warmAccentSoftEnd: warmAccentSoftEnd ?? this.warmAccentSoftEnd,
    onWarmAccentSoft: onWarmAccentSoft ?? this.onWarmAccentSoft,
    amberAccent: amberAccent ?? this.amberAccent,
    amberSoft: amberSoft ?? this.amberSoft,
    onAmberSoft: onAmberSoft ?? this.onAmberSoft,
    lavenderAccent: lavenderAccent ?? this.lavenderAccent,
    lavenderSoft: lavenderSoft ?? this.lavenderSoft,
    onLavenderSoft: onLavenderSoft ?? this.onLavenderSoft,
    skyAccent: skyAccent ?? this.skyAccent,
    skySoft: skySoft ?? this.skySoft,
    onSkySoft: onSkySoft ?? this.onSkySoft,
    roseAccent: roseAccent ?? this.roseAccent,
    roseSoft: roseSoft ?? this.roseSoft,
    onRoseSoft: onRoseSoft ?? this.onRoseSoft,
    ambientTeal: ambientTeal ?? this.ambientTeal,
    ambientPeach: ambientPeach ?? this.ambientPeach,
    ambientLavender: ambientLavender ?? this.ambientLavender,
    ambientAmber: ambientAmber ?? this.ambientAmber,
    quadrantAuthoritative: quadrantAuthoritative ?? this.quadrantAuthoritative,
    quadrantAuthoritarian: quadrantAuthoritarian ?? this.quadrantAuthoritarian,
    quadrantPermissive: quadrantPermissive ?? this.quadrantPermissive,
    quadrantNeglectful: quadrantNeglectful ?? this.quadrantNeglectful,
    seriesColors: seriesColors ?? this.seriesColors,
    avatarBackgrounds: avatarBackgrounds ?? this.avatarBackgrounds,
    avatarForegrounds: avatarForegrounds ?? this.avatarForegrounds,
  );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    List<Color> lList(List<Color> a, List<Color> b) => [
      for (var i = 0; i < a.length && i < b.length; i++) l(a[i], b[i]),
    ];
    return AppPalette(
      canvas: l(canvas, other.canvas),
      cardSurface: l(cardSurface, other.cardSurface),
      cardBorder: l(cardBorder, other.cardBorder),
      cardShadow: l(cardShadow, other.cardShadow),
      subtleSurface: l(subtleSurface, other.subtleSurface),
      heroStart: l(heroStart, other.heroStart),
      heroEnd: l(heroEnd, other.heroEnd),
      heroGlow: l(heroGlow, other.heroGlow),
      onHero: l(onHero, other.onHero),
      onHeroMuted: l(onHeroMuted, other.onHeroMuted),
      warmAccent: l(warmAccent, other.warmAccent),
      warmAccentSoft: l(warmAccentSoft, other.warmAccentSoft),
      warmAccentSoftEnd: l(warmAccentSoftEnd, other.warmAccentSoftEnd),
      onWarmAccentSoft: l(onWarmAccentSoft, other.onWarmAccentSoft),
      amberAccent: l(amberAccent, other.amberAccent),
      amberSoft: l(amberSoft, other.amberSoft),
      onAmberSoft: l(onAmberSoft, other.onAmberSoft),
      lavenderAccent: l(lavenderAccent, other.lavenderAccent),
      lavenderSoft: l(lavenderSoft, other.lavenderSoft),
      onLavenderSoft: l(onLavenderSoft, other.onLavenderSoft),
      skyAccent: l(skyAccent, other.skyAccent),
      skySoft: l(skySoft, other.skySoft),
      onSkySoft: l(onSkySoft, other.onSkySoft),
      roseAccent: l(roseAccent, other.roseAccent),
      roseSoft: l(roseSoft, other.roseSoft),
      onRoseSoft: l(onRoseSoft, other.onRoseSoft),
      ambientTeal: l(ambientTeal, other.ambientTeal),
      ambientPeach: l(ambientPeach, other.ambientPeach),
      ambientLavender: l(ambientLavender, other.ambientLavender),
      ambientAmber: l(ambientAmber, other.ambientAmber),
      quadrantAuthoritative: l(
        quadrantAuthoritative,
        other.quadrantAuthoritative,
      ),
      quadrantAuthoritarian: l(
        quadrantAuthoritarian,
        other.quadrantAuthoritarian,
      ),
      quadrantPermissive: l(quadrantPermissive, other.quadrantPermissive),
      quadrantNeglectful: l(quadrantNeglectful, other.quadrantNeglectful),
      seriesColors: lList(seriesColors, other.seriesColors),
      avatarBackgrounds: lList(avatarBackgrounds, other.avatarBackgrounds),
      avatarForegrounds: lList(avatarForegrounds, other.avatarForegrounds),
    );
  }
}

extension AppThemeX on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

abstract final class AppTheme {
  static const _fontFamily = 'PlusJakartaSans';

  /// System bar icon contrast matching FamilyFlow's translucent top chrome.
  /// Transparent AppBars default to light icons unless explicitly overridden.
  static SystemUiOverlayStyle overlayStyleFor(Brightness brightness) =>
      brightness == Brightness.light
      ? SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppPalette.light.cardSurface,
          systemNavigationBarIconBrightness: Brightness.dark,
        )
      : SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppPalette.dark.cardSurface,
          systemNavigationBarIconBrightness: Brightness.light,
        );

  static final light = _build(
    brightness: Brightness.light,
    palette: AppPalette.light,
    scheme: const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF137A6E),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFD6EFEA),
      onPrimaryContainer: Color(0xFF09443E),
      secondary: Color(0xFFC25634),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFFCE8DF),
      onSecondaryContainer: Color(0xFF672612),
      tertiary: Color(0xFF8C5C10),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFFFAF0D7),
      onTertiaryContainer: Color(0xFF4F3204),
      error: Color(0xFFBA3838),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFDEBEB),
      onErrorContainer: Color(0xFF691818),
      surface: Color(0xFFFBF9F5),
      onSurface: Color(0xFF1B2422),
      onSurfaceVariant: Color(0xFF4B5955),
      outline: Color(0xFF64726E),
      outlineVariant: Color(0xFFE6DFD4),
      shadow: Color(0xFF1B2422),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFF263330),
      onInverseSurface: Color(0xFFF4F1EB),
      inversePrimary: Color(0xFF6AD5C5),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFF6F2EA),
      surfaceContainer: Color(0xFFEFEAE0),
      surfaceContainerHigh: Color(0xFFE8E2D6),
      surfaceContainerHighest: Color(0xFFE0D9CC),
    ),
  );

  static final dark = _build(
    brightness: Brightness.dark,
    palette: AppPalette.dark,
    scheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF5ED0C0),
      onPrimary: Color(0xFF05332E),
      primaryContainer: Color(0xFF134A44),
      onPrimaryContainer: Color(0xFFD2F3EE),
      secondary: Color(0xFFF29A7A),
      onSecondary: Color(0xFF471A0A),
      secondaryContainer: Color(0xFF522618),
      onSecondaryContainer: Color(0xFFFFE1D5),
      tertiary: Color(0xFFF0C273),
      onTertiary: Color(0xFF3E2904),
      tertiaryContainer: Color(0xFF4A3514),
      onTertiaryContainer: Color(0xFFFDECC8),
      error: Color(0xFFF28B82),
      onError: Color(0xFF521212),
      errorContainer: Color(0xFF5C1E1E),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: Color(0xFF0E1514),
      onSurface: Color(0xFFEDEAE3),
      onSurfaceVariant: Color(0xFFB3C0BC),
      outline: Color(0xFF8C9B96),
      outlineVariant: Color(0xFF273734),
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFFE9E5DD),
      onInverseSurface: Color(0xFF1C2624),
      inversePrimary: Color(0xFF137A6E),
      surfaceContainerLowest: Color(0xFF131C1A),
      surfaceContainerLow: Color(0xFF17211F),
      surfaceContainer: Color(0xFF1E2B28),
      surfaceContainerHigh: Color(0xFF253431),
      surfaceContainerHighest: Color(0xFF2D3E3A),
    ),
  );

  static ThemeData _build({
    required Brightness brightness,
    required AppPalette palette,
    required ColorScheme scheme,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: _fontFamily,
    );

    final textTheme = base.textTheme.copyWith(
      displaySmall: base.textTheme.displaySmall?.copyWith(
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        color: scheme.onSurface,
      ),
      headlineLarge: base.textTheme.headlineLarge?.copyWith(
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        height: 1.2,
        color: scheme.onSurface,
      ),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.25,
        color: scheme.onSurface,
      ),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.32,
        color: scheme.onSurface,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.3,
        color: scheme.onSurface,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        height: 1.35,
        color: scheme.onSurface,
      ),
      titleSmall: base.textTheme.titleSmall?.copyWith(
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: scheme.onSurfaceVariant,
      ),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(
        fontFamily: _fontFamily,
        height: 1.5,
        color: scheme.onSurface,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(
        fontFamily: _fontFamily,
        height: 1.5,
        color: scheme.onSurface,
      ),
      bodySmall: base.textTheme.bodySmall?.copyWith(
        fontFamily: _fontFamily,
        height: 1.45,
        color: scheme.onSurfaceVariant,
      ),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      labelMedium: base.textTheme.labelMedium?.copyWith(
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: scheme.onSurfaceVariant,
      ),
      labelSmall: base.textTheme.labelSmall?.copyWith(
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        color: scheme.onSurfaceVariant,
      ),
    );

    // WCAG 1.4.11 (>= 3:1) border color for interactive controls (fields,
    // buttons, chips, switches) while cards retain a softer warm hairline.
    final controlBorder = brightness == Brightness.light
        ? const Color(0xFF7D8A85)
        : const Color(0xFF6B7C77);

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: controlBorder, width: 1.2),
    );

    return base.copyWith(
      scaffoldBackgroundColor: palette.canvas,
      textTheme: textTheme,
      extensions: [palette],
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.primaryContainer,
        selectionHandleColor: scheme.primary,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: overlayStyleFor(brightness),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: palette.cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: palette.cardBorder),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.cardBorder,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: _fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: BorderSide(color: controlBorder, width: 1.3),
          backgroundColor: palette.cardSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: _fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: _fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.cardSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.error, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.error, width: 1.8),
        ),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        floatingLabelStyle: TextStyle(
          color: scheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: palette.cardSurface,
        selectedColor: scheme.primaryContainer,
        side: BorderSide(color: controlBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: textTheme.labelLarge?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: scheme.onPrimaryContainer,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        showCheckmark: false,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.primaryContainer;
            }
            return palette.cardSurface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.onPrimaryContainer;
            }
            return scheme.onSurface;
          }),
          side: WidgetStatePropertyAll(BorderSide(color: controlBorder)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontFamily: _fontFamily,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: _fontFamily,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        titleTextStyle: textTheme.titleMedium?.copyWith(fontSize: 15.5),
        subtitleTextStyle: textTheme.bodySmall,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: palette.subtleSurface,
        circularTrackColor: palette.subtleSurface,
        linearMinHeight: 8,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.onPrimary;
          return scheme.onSurfaceVariant;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return palette.subtleSurface;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.transparent;
          return controlBorder;
        }),
      ),
    );
  }
}

/// Subtle radius scale used across custom cards and pills.
abstract final class AppRadii {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static double lerp(double a, double b, double t) => lerpDouble(a, b, t) ?? a;
}
