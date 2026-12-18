import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Black · Graphite · Gold design language for the nightlife app.
///
/// Every colour, gradient and surface treatment used by the Home, Venue and
/// Subscription screens resolves through here, so the three screens stay in
/// visual lockstep and a palette tweak is a one-file change.
class AppTheme {
  AppTheme._();

  // ---- Base surfaces -------------------------------------------------
  static const Color ink = Color(0xFF07070A);
  static const Color surface = Color(0xFF121216);
  static const Color surfaceRaised = Color(0xFF1B1B20);

  // ---- Gold ramp -----------------------------------------------------
  static const Color goldLight = Color(0xFFF7E7A8);
  static const Color gold = Color(0xFFE5C158);
  static const Color goldCore = Color(0xFFD4AF37);
  static const Color goldDeep = Color(0xFFB38728);
  static const Color goldShadow = Color(0xFF8A6415);

  // ---- Text ----------------------------------------------------------
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB3B3B3);

  // Lifted from #7A7B7F, which sat at ~4.0:1 on the near-black ground and
  // failed WCAG AA for the 11–12px labels it is used on.
  static const Color textMuted = Color(0xFF9195A0);

  /// Primary gold sweep used for CTAs, the Gold plan card and accents.
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldLight, gold, goldCore, goldDeep],
    stops: [0.0, 0.32, 0.68, 1.0],
  );

  /// Flatter gold for wide pill buttons where the 4-stop ramp bands.
  static const LinearGradient goldButton = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [gold, goldCore, goldDeep],
  );

  /// Silver ramp for the secondary (Silver) plan card.
  static const LinearGradient silverGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE8E8EC), Color(0xFFC9C9D1), Color(0xFF9A9AA4)],
  );

  /// Bottom-up scrim that keeps poster text legible over bright artwork.
  static LinearGradient posterScrim({double strength = 0.92}) => LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          Colors.black.withOpacity(strength),
          Colors.black.withOpacity(strength * 0.55),
          Colors.transparent,
        ],
        stops: const [0.0, 0.38, 1.0],
      );
}

/// Frosted glass panel — the repeating surface across all three screens.
///
/// Wraps the blur + translucent fill + hairline border trio that was
/// previously copy-pasted into every card, so radius/opacity stay uniform.
class GlassPanel extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final double blur;
  final double opacity;
  final Color? borderColor;
  final Gradient? gradient;

  const GlassPanel({
    super.key,
    required this.child,
    this.radius = 20,
    this.padding,
    this.blur = 12,
    this.opacity = 0.06,
    this.borderColor,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: gradient == null ? Colors.white.withOpacity(opacity) : null,
            gradient: gradient,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: borderColor ?? Colors.white.withOpacity(0.14),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Paints text with the gold ramp. Used for the "Pass" in Club Pass and for
/// the italic accent words in section headings.
class GoldText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Gradient? gradient;
  final TextAlign? textAlign;

  const GoldText(
    this.text, {
    super.key,
    required this.style,
    this.gradient,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) =>
          (gradient ?? AppTheme.goldGradient).createShader(
        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
      ),
      blendMode: BlendMode.srcIn,
      child: Text(
        text,
        textAlign: textAlign,
        style: style.copyWith(color: Colors.white),
      ),
    );
  }
}

/// A slow specular highlight that travels across gold surfaces, giving the
/// premium plan cards and CTAs a sense of polished metal rather than a flat
/// fill. Purely decorative — it never intercepts pointer events.
class GoldSheen extends StatelessWidget {
  final Widget child;
  final double radius;
  final Duration period;

  const GoldSheen({
    super.key,
    required this.child,
    this.radius = 24,
    this.period = const Duration(milliseconds: 2600),
  });

  @override
  Widget build(BuildContext context) {
    // The shimmer has to shade the real content — running it over an empty
    // overlay box produces no visible highlight at all.
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Animate(
        onPlay: (c) => c.repeat(),
        effects: [
          ShimmerEffect(
            duration: period,
            delay: const Duration(milliseconds: 1200),
            color: Colors.white.withOpacity(0.45),
            angle: 0.5,
          ),
        ],
        child: child,
      ),
    );
  }
}

/// Soft radial glow placed behind a hero element (the centre subscription
/// crown, the featured poster) to lift it off the black background.
class GlowHalo extends StatelessWidget {
  final Widget child;
  final Color color;
  final double spread;

  const GlowHalo({
    super.key,
    required this.child,
    this.color = AppTheme.goldCore,
    this.spread = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.32),
                    blurRadius: spread,
                    spreadRadius: spread / 5,
                  ),
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Continuous vertical float — used on the hero poster so the screen never
/// feels completely static while idle.
class FloatLoop extends StatefulWidget {
  final Widget child;
  final double amplitude;
  final Duration period;

  const FloatLoop({
    super.key,
    required this.child,
    this.amplitude = 6,
    this.period = const Duration(milliseconds: 3800),
  });

  @override
  State<FloatLoop> createState() => _FloatLoopState();
}

class _FloatLoopState extends State<FloatLoop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.period)..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, math.sin(_c.value * 2 * math.pi) * widget.amplitude),
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// Animated segmented control (Plans · Benefits · Corporate · Diamond and the
/// venue category row). The active pill physically slides between slots
/// instead of cross-fading, which reads as one continuous object.
class SegmentedPills extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;
  final bool goldActive;
  final EdgeInsetsGeometry padding;

  const SegmentedPills({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.goldActive = false,
    this.padding = const EdgeInsets.all(5),
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final resolved = padding.resolve(Directionality.of(context));
        final innerWidth = constraints.maxWidth - resolved.horizontal;
        final slot = innerWidth / labels.length;

        return GlassPanel(
          radius: 30,
          blur: 14,
          opacity: 0.07,
          padding: padding,
          child: SizedBox(
            height: 42,
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  left: slot * selected,
                  top: 0,
                  bottom: 0,
                  width: slot,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: goldActive ? AppTheme.goldGradient : null,
                      color: goldActive ? null : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: (goldActive ? AppTheme.goldCore : Colors.white)
                              .withOpacity(0.28),
                          blurRadius: 16,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: List.generate(labels.length, (i) {
                    final active = i == selected;
                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onChanged(i),
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 240),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w500,
                              color: active
                                  ? Colors.black
                                  : AppTheme.textSecondary,
                            ),
                            child: Text(
                              labels[i],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Continuously scrolling "what's happening right now" strip.
///
/// Renders the message list twice and translates by exactly one segment
/// width, so the loop wraps with no visible seam. The segment is measured
/// after first layout rather than assumed, so changing the copy never
/// desynchronises the wrap point.
class LiveTicker extends StatefulWidget {
  final List<String> messages;
  final Duration cycle;
  final double height;

  const LiveTicker({
    super.key,
    required this.messages,
    this.cycle = const Duration(seconds: 24),
    this.height = 38,
  });

  @override
  State<LiveTicker> createState() => _LiveTickerState();
}

class _LiveTickerState extends State<LiveTicker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.cycle)..repeat();

  final GlobalKey _segmentKey = GlobalKey();
  double _segmentWidth = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    final box = _segmentKey.currentContext?.findRenderObject() as RenderBox?;
    final w = box?.size.width ?? 0;
    if (w > 0 && w != _segmentWidth && mounted) {
      setState(() => _segmentWidth = w);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _segment({Key? key}) {
    return Row(
      key: key,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final m in widget.messages) ...[
          const SizedBox(width: 20),
          const Icon(Icons.auto_awesome, size: 10, color: AppTheme.gold),
          const SizedBox(width: 10),
          Text(
            m.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
        ],
        const SizedBox(width: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: const Color(0xFF0C0C0F),
        border: Border(
          top: BorderSide(color: AppTheme.gold.withOpacity(0.35)),
          bottom: BorderSide(color: AppTheme.gold.withOpacity(0.35)),
        ),
      ),
      child: Row(
        children: [
          // Fixed LIVE flag so the strip reads as "now" even mid-scroll.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            height: double.infinity,
            decoration: const BoxDecoration(gradient: AppTheme.goldGradient),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .fadeIn(duration: 700.ms)
                    .then()
                    .fadeOut(duration: 700.ms),
                const SizedBox(width: 6),
                const Text(
                  'LIVE',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ClipRect(
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, child) {
                  final dx =
                      _segmentWidth == 0 ? 0.0 : -_c.value * _segmentWidth;
                  return Transform.translate(
                    offset: Offset(dx, 0),
                    // OverflowBox lets the doubled Row exceed the viewport
                    // instead of throwing a RenderFlex overflow.
                    child: OverflowBox(
                      alignment: Alignment.centerLeft,
                      maxWidth: double.infinity,
                      child: child,
                    ),
                  );
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _segment(key: _segmentKey),
                    _segment(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Section heading in the reference style: bold white word followed by an
/// italic gold accent word ("Subscription *plans*").
class AccentHeading extends StatelessWidget {
  final String lead;
  final String accent;
  final double size;
  final Widget? trailing;

  const AccentHeading({
    super.key,
    required this.lead,
    required this.accent,
    this.size = 20,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    // spaceBetween + a loose Flexible, NOT a Spacer: a Spacer is flex:1 and
    // would split the row evenly with the text, ellipsising headings like
    // "Popular social feeds" while half the row sits empty.
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: RichText(
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$lead ',
                  style: TextStyle(
                    fontSize: size,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                TextSpan(
                  text: accent,
                  style: TextStyle(
                    fontSize: size,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.gold,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 10), trailing!],
      ],
    );
  }
}
