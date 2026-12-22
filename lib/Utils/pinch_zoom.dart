import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Instagram-style pinch-to-zoom for any widget (images).
///
/// - Reacts ONLY to a two-finger pinch. One-finger taps, swipes, carousel
///   paging and list scrolling keep working exactly as before.
/// - While pinching, a copy of [child] is shown in the app overlay above
///   everything (so it can grow past its card), over a dimmed backdrop.
/// - When the fingers lift it animates back; the original widget is never
///   resized or moved, so page layout is unchanged.
class PinchZoom extends StatefulWidget {
  final Widget child;
  final double maxScale;
  final VoidCallback? onZoomStart;
  final VoidCallback? onZoomEnd;

  const PinchZoom({
    super.key,
    required this.child,
    this.maxScale = 4.0,
    this.onZoomStart,
    this.onZoomEnd,
  });

  @override
  State<PinchZoom> createState() => _PinchZoomState();
}

class _PinchZoomState extends State<PinchZoom> with SingleTickerProviderStateMixin {
  late final AnimationController _reset;
  final ValueNotifier<_ZoomState> _zoom = ValueNotifier(const _ZoomState(1, Offset.zero));
  OverlayEntry? _entry;
  Rect _rect = Rect.zero;
  Offset _startFocal = Offset.zero;
  _ZoomState _from = const _ZoomState(1, Offset.zero);

  @override
  void initState() {
    super.initState();
    _reset = AnimationController(vsync: this, duration: const Duration(milliseconds: 220))
      ..addListener(() {
        final t = Curves.easeOutCubic.transform(_reset.value);
        _zoom.value = _ZoomState(
          _from.scale + (1 - _from.scale) * t,
          _from.offset * (1 - t),
        );
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _removeOverlay();
      });
  }

  @override
  void dispose() {
    _reset.dispose();
    _removeOverlay(notify: false);
    _zoom.dispose();
    super.dispose();
  }

  void _removeOverlay({bool notify = true}) {
    final had = _entry != null;
    _entry?.remove();
    _entry = null;
    if (had && notify) widget.onZoomEnd?.call();
  }

  void _onStart(ScaleStartDetails d) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    _reset.stop();
    if (_entry == null) {
      _rect = box.localToGlobal(Offset.zero) & box.size;
      _startFocal = d.focalPoint;
      _zoom.value = const _ZoomState(1, Offset.zero);
      _entry = OverlayEntry(builder: _buildOverlay);
      Overlay.of(context, rootOverlay: true).insert(_entry!);
      widget.onZoomStart?.call();
    } else {
      // Caught a new pinch while the previous one was still animating back.
      _startFocal = d.focalPoint - _zoom.value.offset;
    }
  }

  void _onUpdate(ScaleUpdateDetails d) {
    if (_entry == null) return;
    final scale = d.scale.clamp(1.0, widget.maxScale).toDouble();
    _zoom.value = _ZoomState(scale, d.focalPoint - _startFocal);
  }

  void _onEnd(ScaleEndDetails d) {
    if (_entry == null) return;
    _from = _zoom.value;
    _reset.forward(from: 0);
  }

  Widget _buildOverlay(BuildContext context) {
    final focal = _startFocal - _rect.topLeft;
    return Positioned.fill(
      child: IgnorePointer(
        child: ValueListenableBuilder<_ZoomState>(
          valueListenable: _zoom,
          builder: (context, z, _) {
            final dim = ((z.scale - 1) / (widget.maxScale - 1)).clamp(0.0, 1.0) * 0.65;
            return Stack(
              children: [
                Positioned.fill(child: ColoredBox(color: Colors.black.withOpacity(dim))),
                Positioned(
                  left: _rect.left,
                  top: _rect.top,
                  width: _rect.width,
                  height: _rect.height,
                  child: Transform(
                    transform: Matrix4.identity()
                      ..translate(z.offset.dx, z.offset.dy)
                      ..translate(focal.dx, focal.dy)
                      ..scale(z.scale, z.scale)
                      ..translate(-focal.dx, -focal.dy),
                    child: widget.child,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      gestures: {
        _TwoFingerScaleRecognizer: GestureRecognizerFactoryWithHandlers<_TwoFingerScaleRecognizer>(
          () => _TwoFingerScaleRecognizer(),
          (r) {
            r
              ..onStart = _onStart
              ..onUpdate = _onUpdate
              ..onEnd = _onEnd;
          },
        ),
      },
      child: widget.child,
    );
  }
}

class _ZoomState {
  final double scale;
  final Offset offset;
  const _ZoomState(this.scale, this.offset);
}

/// A scale recognizer that only wins the gesture arena once a SECOND finger is
/// down. With one finger it never claims anything, so taps, drags, carousel
/// swipes and scrolling behave as if it were not there.
class _TwoFingerScaleRecognizer extends ScaleGestureRecognizer {
  final Set<int> _pointers = <int>{};

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _pointers.add(event.pointer);
    if (_pointers.length >= 2) resolve(GestureDisposition.accepted);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerUpEvent || event is PointerCancelEvent) {
      _pointers.remove(event.pointer);
    }
    // One finger moving must not let this recognizer win by pan distance.
    if (event is PointerMoveEvent && _pointers.length < 2) return;
    super.handleEvent(event);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    _pointers.clear();
    super.didStopTrackingLastPointer(pointer);
  }
}
