import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import 'motion.dart';
import 'theme.dart';

/// Atmospheric top-light palette per tab so each space has its own subtle
/// warmth and color depth instead of a single flat monochrome backdrop.
enum AmbientMood { sunrise, aurora, warmth, companion, calm }

/// Luminous atmospheric canvas behind scaffolds — two soft overlapping radial
/// light washes over the warm porcelain (light) or deep pine (dark) canvas.
class AmbientBackdrop extends StatelessWidget {
  const AmbientBackdrop({
    super.key,
    required this.child,
    this.mood = AmbientMood.sunrise,
  });

  final Widget child;
  final AmbientMood mood;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (leftGlow, rightGlow) = switch (mood) {
      AmbientMood.sunrise => (p.ambientTeal, p.ambientPeach),
      AmbientMood.aurora => (p.ambientTeal, p.ambientLavender),
      AmbientMood.warmth => (p.ambientAmber, p.ambientPeach),
      AmbientMood.companion => (p.ambientPeach, p.ambientLavender),
      AmbientMood.calm => (p.ambientTeal, p.ambientAmber),
    };

    final overlay = AppTheme.overlayStyleFor(Theme.of(context).brightness);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: ColoredBox(
        color: p.canvas,
        child: Stack(
          children: [
            Positioned(
              top: -110,
              left: -90,
              width: 320,
              height: 320,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [leftGlow, leftGlow.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: -70,
              right: -100,
              width: 310,
              height: 310,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [rightGlow, rightGlow.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

/// Soft-bordered elevated surface with a subtle warm-tinted drop shadow and
/// tactile press scale when [onTap] is provided.
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color,
    this.gradient,
    this.borderColor,
    this.radius = AppRadii.lg,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Gradient? gradient;
  final Color? borderColor;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bg = color ?? p.cardSurface;
    final border = borderColor ?? p.cardBorder;
    final br = BorderRadius.circular(radius);

    final inner = Container(
      decoration: BoxDecoration(
        color: gradient == null ? bg : null,
        gradient: gradient,
        borderRadius: br,
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: p.cardShadow,
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: br,
        child: Material(
          type: MaterialType.transparency,
          child: onTap == null
              ? Padding(padding: padding, child: child)
              : InkWell(
                  onTap: onTap,
                  borderRadius: br,
                  child: Padding(padding: padding, child: child),
                ),
        ),
      ),
    );

    if (onTap == null) return inner;
    return PressableScale(child: inner);
  }
}

/// Signature luminous teal surface with a subtle warm coral glow in the corner,
/// directly echoing FamilyFlow's frosted speech-bubble icon.
class HeroSurfaceCard extends StatelessWidget {
  const HeroSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.radius = AppRadii.xl,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final br = BorderRadius.circular(radius);
    return Container(
      decoration: BoxDecoration(
        borderRadius: br,
        boxShadow: [
          BoxShadow(
            color: p.heroEnd.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: br,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [p.heroStart, p.heroEnd],
            ),
          ),
          child: Stack(
            children: [
              // Soft warm coral radiance tucked in the upper-right corner.
              Positioned(
                right: -36,
                top: -36,
                child: IgnorePointer(
                  child: Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          p.heroGlow.withValues(alpha: 0.20),
                          p.heroGlow.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Gentle cool highlight in the lower-left corner for depth.
              Positioned(
                left: -48,
                bottom: -48,
                child: IgnorePointer(
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.12),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(padding: padding, child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// Soft-tinted rounded badge holding a single semantic icon.
class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.background,
    this.foreground,
    this.size = 42,
    this.iconSize = 21,
    this.radius = 13,
  });

  final IconData icon;
  final Color? background;
  final Color? foreground;
  final double size;
  final double iconSize;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? scheme.primaryContainer,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: iconSize,
        color: foreground ?? scheme.onPrimaryContainer,
      ),
    );
  }
}

/// Consistent warm initials avatar keyed by a member's name or uid.
class MemberAvatar extends StatelessWidget {
  const MemberAvatar({
    super.key,
    required this.name,
    this.seed,
    this.radius = 20,
  });

  final String name;
  final String? seed;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette.avatarColors(seed ?? name);
    final initial = name.trim().isEmpty
        ? '?'
        : name.trim().characters.first.toUpperCase();
    return ExcludeSemantics(
      child: Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(color: colors.bg, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Text(
          initial,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            color: colors.fg,
            fontWeight: FontWeight.w700,
            fontSize: radius * 0.82,
          ),
        ),
      ),
    );
  }
}

/// Clean section heading with subtle spacing and optional trailing widget.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.padding = const EdgeInsets.only(bottom: 10),
  });

  final String title;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium;
    return Semantics(
      header: true,
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            Expanded(child: Text(title, style: style)),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// Calm tinted callout box for privacy notes, notices, and gentle warnings.
class SoftCallout extends StatelessWidget {
  const SoftCallout({
    super.key,
    required this.icon,
    required this.text,
    this.background,
    this.foreground,
    this.iconColor,
  });

  final IconData icon;
  final String text;
  final Color? background;
  final Color? foreground;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final p = context.palette;
    final fg = foreground ?? scheme.onSurface;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background ?? p.subtleSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 19, color: iconColor ?? scheme.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rounded brand icon mark with a gentle warm-teal glow behind it.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 92});

  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final radius = size * 0.27;
    return SizedBox(
      width: size + 28,
      height: size + 28,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size + 28,
            height: size + 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  p.heroGlow.withValues(alpha: 0.36),
                  p.heroStart.withValues(alpha: 0.16),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              boxShadow: [
                BoxShadow(
                  color: p.heroEnd.withValues(alpha: 0.24),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: Image.asset(
                'assets/icon/brand_mark.png',
                width: size,
                height: size,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact pill badge with guaranteed accessible contrast.
class SoftPill extends StatelessWidget {
  const SoftPill({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}
