part of '../../common.dart';

/// Mockup press ripple: circle from the pointer, scale 0→1 and fade in 480ms.
///
/// Home tiles, gallery controls, and overlay actions share this host. Reduced
/// motion skips the ripple and the optional 1px press offset.
class PressRippleHost extends StatefulWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final bool pressOffset;

  const PressRippleHost({
    super.key,
    required this.child,
    required this.borderRadius,
    this.pressOffset = false,
  });

  @override
  State<PressRippleHost> createState() => _PressRippleHostState();
}

class _PressRippleHostState extends State<PressRippleHost>
    with TickerProviderStateMixin {
  late final AnimationController _ripple;
  late final AnimationController _press;
  Offset? _origin;

  @override
  void initState() {
    super.initState();
    _ripple =
        AnimationController(vsync: this, duration: OtherConstants.pressRipple)
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && mounted) {
              setState(() => _origin = null);
            }
          });
    _press = AnimationController(
      vsync: this,
      duration: OtherConstants.motionFast,
    );
  }

  @override
  void dispose() {
    _ripple.dispose();
    _press.dispose();
    super.dispose();
  }

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  void _onPointerDown(PointerDownEvent event) {
    if (_reduceMotion) {
      return;
    }
    setState(() => _origin = event.localPosition);
    _ripple.forward(from: 0.0);
    if (widget.pressOffset) {
      _press.forward();
    }
  }

  void _onPointerEnd(PointerEvent event) {
    if (widget.pressOffset && !_reduceMotion) {
      _press.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Listener(
        onPointerDown: _onPointerDown,
        onPointerUp: _onPointerEnd,
        onPointerCancel: _onPointerEnd,
        child: AnimatedBuilder(
          animation: _press,
          builder: (context, child) {
            final dy = widget.pressOffset && !_reduceMotion
                ? OtherConstants.easeStandard.transform(_press.value)
                : 0.0;
            return Transform.translate(offset: Offset(0.0, dy), child: child);
          },
          child: ClipRRect(
            borderRadius: widget.borderRadius,
            child: Stack(
              children: [
                widget.child,
                if (_origin != null)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedBuilder(
                        animation: _ripple,
                        builder: (context, _) {
                          return CustomPaint(
                            painter: PressRipplePainter(
                              origin: _origin!,
                              progress: OtherConstants.pressRippleCurve
                                  .transform(_ripple.value),
                              color: PaletteColors.text().withValues(
                                alpha: 0.28,
                              ),
                            ),
                          );
                        },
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

class PressRipplePainter extends CustomPainter {
  final Offset origin;
  final double progress;
  final Color color;

  const PressRipplePainter({
    required this.origin,
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Mockup ripple diameter is `max(width, height) * 2`.
    final maxRadius = size.width > size.height ? size.width : size.height;
    final radius = maxRadius * progress;
    final paint = Paint()
      ..color = color.withValues(alpha: color.a * (1.0 - progress));
    canvas.drawCircle(origin, radius, paint);
  }

  @override
  bool shouldRepaint(covariant PressRipplePainter oldDelegate) {
    return oldDelegate.origin != origin ||
        oldDelegate.progress != progress ||
        oldDelegate.color != color;
  }
}
