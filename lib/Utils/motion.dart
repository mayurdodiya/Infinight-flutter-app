import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Shared motion toolkit for the app. Every helper here is a pure
/// presentation wrapper — it never changes what a widget does, only how
/// it appears/responds. Built entirely on `flutter_animate` (already a
/// project dependency), so no new packages are introduced.
class Motion {
  Motion._();

  /// Standard entrance timing used across the app so every screen feels
  /// like it belongs to the same product.
  static const Duration entranceDuration = Duration(milliseconds: 450);
  static const Duration staggerStep = Duration(milliseconds: 80);
  static const Curve entranceCurve = Curves.easeOutCubic;
}

/// Fade + slide-up entrance, optionally delayed for staggering a list of
/// widgets (card 0 appears first, card 1 shortly after, etc.).
///
/// Usage: wrap any widget — `MyCard().entrance(index: i)` reads more
/// naturally at call sites than a nested widget, so this is exposed as
/// an extension instead of a `Widget` subclass.
extension EntranceAnimation on Widget {
  Widget entrance({int index = 0, Duration? delay, double slideFrom = 0.12}) {
    final effectiveDelay = delay ?? (Motion.staggerStep * index);
    return this
        .animate(delay: effectiveDelay)
        .fadeIn(duration: Motion.entranceDuration, curve: Motion.entranceCurve)
        .slideY(
          begin: slideFrom,
          end: 0,
          duration: Motion.entranceDuration,
          curve: Motion.entranceCurve,
        );
  }

  /// Softer variant for large hero blocks (cards, images) — scales in
  /// slightly instead of sliding, reads as "settling into place".
  Widget heroEntrance({Duration? delay}) {
    return this
        .animate(delay: delay ?? Duration.zero)
        .fadeIn(duration: 550.ms, curve: Motion.entranceCurve)
        .scale(
          begin: const Offset(0.94, 0.94),
          end: const Offset(1, 1),
          duration: 550.ms,
          curve: Motion.entranceCurve,
        );
  }
}

/// Press-down micro-interaction for tappable cards/buttons — scales to
/// 0.96 on press and springs back on release, exactly like iOS/Android
/// native touch feedback on premium apps. Wrap the existing InkWell /
/// GestureDetector's child with this; the tap handler itself is
/// untouched, so functionality never changes.
class TapScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scaleTo;

  const TapScale({
    super.key,
    required this.child,
    this.onTap,
    this.scaleTo = 0.96,
  });

  @override
  State<TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<TapScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.scaleTo : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Horizontal shake for form validation failures — a small, familiar
/// "that's not right" cue. Call [shake] from existing validation code;
/// it plays the animation without altering any validation logic.
class ShakeOnError extends StatefulWidget {
  final Widget child;
  final ShakeController controller;

  const ShakeOnError({super.key, required this.child, required this.controller});

  @override
  State<ShakeOnError> createState() => _ShakeOnErrorState();
}

class ShakeController extends ChangeNotifier {
  void Function()? _trigger;

  void shake() => _trigger?.call();

  void _attach(void Function() trigger) => _trigger = trigger;
}

class _ShakeOnErrorState extends State<ShakeOnError> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final Animation<double> _offset = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: -8.0), weight: 1),
    TweenSequenceItem(tween: Tween(begin: -8.0, end: 8.0), weight: 2),
    TweenSequenceItem(tween: Tween(begin: 8.0, end: -6.0), weight: 2),
    TweenSequenceItem(tween: Tween(begin: -6.0, end: 0.0), weight: 1),
  ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

  @override
  void initState() {
    super.initState();
    widget.controller._attach(() => _controller.forward(from: 0));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _offset,
      builder: (context, child) => Transform.translate(offset: Offset(_offset.value, 0), child: child),
      child: widget.child,
    );
  }
}
