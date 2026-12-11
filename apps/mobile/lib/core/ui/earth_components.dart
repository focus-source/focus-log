import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:focus_log/app/theme.dart';

/// Smooth, calm fade + subtle slide page route that respects reduced motion.
PageRoute<T> earthPageRoute<T>(WidgetBuilder builder) {
  return PageRouteBuilder<T>(
    pageBuilder: (BuildContext context, _, _) => builder(context),
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) {
      if (MediaQuery.disableAnimationsOf(context)) {
        return child;
      }
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Hairline-bordered warm earth card with optional tinted accent strip.
class EarthCard extends StatelessWidget {
  const EarthCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.backgroundColor,
    this.borderColor,
    this.leftAccentColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? leftAccentColor;

  @override
  Widget build(BuildContext context) {
    final p = FocusLogPalette.of(context);
    final bg = backgroundColor ?? p.surface;
    final border = borderColor ?? p.borderHairline;

    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: border, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: leftAccentColor == null
            ? Padding(padding: padding, child: child)
            : IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Container(width: 4, color: leftAccentColor),
                    Expanded(child: Padding(padding: padding, child: child)),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Crisp uppercase eyebrow label in earth palette.
class EarthSectionLabel extends StatelessWidget {
  const EarthSectionLabel(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = FocusLogPalette.of(context);
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
        color: color ?? p.inkMuted,
      ),
    );
  }
}

/// Animated radial countdown ring with a calm 4-second breathing earth halo.
/// Automatically disables halo pulsing when `MediaQuery.disableAnimationsOf` is true.
class BreathingFocusRing extends StatefulWidget {
  const BreathingFocusRing({
    super.key,
    required this.progress,
    required this.centerChild,
    this.accentColor,
    this.haloColor,
    this.size = 236,
    this.paused = false,
  });

  final double progress;
  final Widget centerChild;
  final Color? accentColor;
  final Color? haloColor;
  final double size;
  final bool paused;

  @override
  State<BreathingFocusRing> createState() => _BreathingFocusRingState();
}

class _BreathingFocusRingState extends State<BreathingFocusRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(BreathingFocusRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.paused != widget.paused) {
      _syncAnimation();
    }
  }

  bool get _shouldAnimate =>
      !MediaQuery.disableAnimationsOf(context) &&
      !widget.paused &&
      WidgetsBinding.instance is WidgetsFlutterBinding;

  void _syncAnimation() {
    if (!_shouldAnimate) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = FocusLogPalette.of(context);
    final accent = widget.accentColor ?? p.moss;
    final halo = widget.haloColor ?? p.mossContainer;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          final breath = Curves.easeInOutSine.transform(_controller.value);
          return Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Transform.scale(
                scale: 0.94 + (breath * 0.08),
                child: Container(
                  width: widget.size * 0.88,
                  height: widget.size * 0.88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: <Color>[
                        halo.withValues(alpha: 0.42 + breath * 0.25),
                        halo.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              CustomPaint(
                size: Size.square(widget.size),
                painter: _FocusRingPainter(
                  progress: widget.progress.clamp(0.0, 1.0),
                  trackColor: p.borderHairline,
                  accentColor: accent,
                ),
              ),
              ?child,
            ],
          );
        },
        child: widget.centerChild,
      ),
    );
  }
}

class _FocusRingPainter extends CustomPainter {
  const _FocusRingPainter({
    required this.progress,
    required this.trackColor,
    required this.accentColor,
  });

  final double progress;
  final Color trackColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 8.0;
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth * 2) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final arcPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(_FocusRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.accentColor != accentColor;
  }
}

/// Organic animated voice waveform for the <300 ms interruption capture sheet.
class VoiceWaveformVisualizer extends StatefulWidget {
  const VoiceWaveformVisualizer({
    super.key,
    this.barCount = 11,
    this.height = 44,
    this.color,
  });

  final int barCount;
  final double height;
  final Color? color;

  @override
  State<VoiceWaveformVisualizer> createState() =>
      _VoiceWaveformVisualizerState();
}

class _VoiceWaveformVisualizerState extends State<VoiceWaveformVisualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shouldAnimate =
        !MediaQuery.disableAnimationsOf(context) &&
        WidgetsBinding.instance is WidgetsFlutterBinding;
    if (!shouldAnimate) {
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
    final barColor = widget.color ?? FocusLogPalette.of(context).terracotta;
    final reduced = MediaQuery.disableAnimationsOf(context);

    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List<Widget>.generate(widget.barCount, (int index) {
              final phase =
                  (index / widget.barCount) * 2 * math.pi +
                  (reduced ? 0.0 : _controller.value * 2 * math.pi);
              final factor = 0.28 + 0.72 * ((math.sin(phase) + 1) / 2);
              return Container(
                width: 4.5,
                height: widget.height * factor,
                margin: const EdgeInsets.symmetric(horizontal: 2.5),
                decoration: BoxDecoration(
                  color: barColor.withValues(alpha: 0.65 + factor * 0.35),
                  borderRadius: BorderRadius.circular(99),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}

/// Clean earth-toned comparison bar for shielded vs unshielded completion rates.
class EarthComparisonBar extends StatelessWidget {
  const EarthComparisonBar({
    super.key,
    required this.label,
    required this.ratio,
    required this.color,
  });

  final String label;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = FocusLogPalette.of(context);
    final pct = (ratio.clamp(0.0, 1.0) * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            Text(
              '$pct%',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontFeatures: FocusLogTheme.tabularFigures,
                color: p.inkPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: p.recessed,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
