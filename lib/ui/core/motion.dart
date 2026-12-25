import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Shared motion timings and curves aligned with Emil Kowalski's animation
/// standards: strong custom ease-out, GPU-only transforms/opacity, sub-300ms
/// UI budgets, interruptible press physics, and gentle reduced-motion fades.
abstract final class AppMotion {
  static const Duration pressDown = Duration(milliseconds: 115);
  static const Duration pressUp = Duration(milliseconds: 185);
  static const Duration micro = Duration(milliseconds: 170);
  static const Duration standard = Duration(milliseconds: 240);
  static const Duration reducedFade = Duration(milliseconds: 140);
  static const Duration gauge = Duration(milliseconds: 420);

  /// Strong ease-out (`cubic-bezier(0.23, 1, 0.32, 1)`).
  static const Curve easeOut = Cubic(0.23, 1, 0.32, 1);

  /// Strong ease-in-out (`cubic-bezier(0.77, 0, 0.175, 1)`) for on-screen moves.
  static const Curve easeInOut = Cubic(0.77, 0, 0.175, 1);

  /// Subtle springy settle for milestone & check-in feedback.
  static const Curve pop = Curves.easeOutBack;
}

/// One-shot calm staggered entrance (`translateY` + `opacity` + subtle scale).
///
/// Under reduced motion, drops movement & scaling while retaining a brief,
/// gentle opacity fade. Always settles cleanly within ~300ms + [delay].
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offsetY = 10,
    this.startScale = 0.97,
    this.duration = AppMotion.standard,
  });

  final Widget child;
  final Duration delay;
  final double offsetY;
  final double startScale;
  final Duration duration;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  Timer? _timer;
  bool _started = false;
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    if (_started) return;
    _started = true;
    if (_reduced) {
      _controller.duration = AppMotion.reducedFade;
      _controller.forward();
      return;
    }
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.easeOut,
    );
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: curved,
        child: widget.child,
        builder: (context, child) {
          final v = curved.value;
          if (_reduced) {
            return Opacity(opacity: v.clamp(0.0, 1.0), child: child);
          }
          final dy = widget.offsetY * (1 - v);
          final scale = widget.startScale + (1 - widget.startScale) * v;
          return Opacity(
            opacity: v.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, dy),
              child: Transform.scale(scale: scale, child: child),
            ),
          );
        },
      ),
    );
  }
}

/// Tactile asymmetric press scale: quick press-down (115ms), smooth release (185ms).
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.pressedScale = 0.97,
  });

  final Widget child;
  final bool enabled;
  final double pressedScale;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _set(bool v) {
    if (!widget.enabled || _pressed == v) return;
    setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce || !widget.enabled) return widget.child;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: _pressed ? AppMotion.pressDown : AppMotion.pressUp,
        curve: AppMotion.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Three soft gently-pulsing dots for the Assistant's active thinking state.
class ThinkingDots extends StatefulWidget {
  const ThinkingDots({super.key, required this.color});

  final Color color;

  @override
  State<ThinkingDots> createState() => _ThinkingDotsState();
}

class _ThinkingDotsState extends State<ThinkingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 960),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Builder(
                builder: (context) {
                  if (reduce) {
                    return _dot(widget.color.withValues(alpha: 0.75), 1.0);
                  }
                  final phase = (_controller.value - i * 0.18) % 1.0;
                  final wave = phase < 0.5 ? (phase * 2) : ((1 - phase) * 2);
                  final t = AppMotion.easeOut.transform(wave);
                  return _dot(
                    widget.color.withValues(alpha: 0.35 + 0.65 * t),
                    0.85 + 0.25 * t,
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _dot(Color color, double scale) => Transform.scale(
    scale: scale,
    child: Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}
