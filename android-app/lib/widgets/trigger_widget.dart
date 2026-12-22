import 'package:flutter/material.dart';

import '../theme.dart';

/// A circular pressure-style analog trigger for LT/RT, matching the design's
/// large round trigger buttons. Drag down within the circle = more
/// pressure; releasing snaps back to 0, matching a spring-loaded analog
/// trigger. The fill rises from the bottom like a gauge.
/// 
class TriggerWidget extends StatefulWidget {
  final String label;
  final double size;
  final void Function(double value) onChanged;

  const TriggerWidget({
    super.key,
    required this.label,
    required this.onChanged,
    this.size = 90,
  });

  @override
  State<TriggerWidget> createState() => _TriggerWidgetState();
}

class _TriggerWidgetState extends State<TriggerWidget> {
  double _value = 0;
  int? _activePointer;

  void _update(Offset local) {
    final v = (local.dy / widget.size).clamp(0.0, 1.0);
    if (v == _value) return;
    setState(() => _value = v);
    widget.onChanged(v);
  }

  void _reset() {
    if (_value == 0) return;
    setState(() => _value = 0);
    widget.onChanged(0);
  }

  void _handleDown(PointerDownEvent event) {
    if (_activePointer != null) return;
    _activePointer = event.pointer;
    _update(event.localPosition);
  }

  void _handleMove(PointerMoveEvent event) {
    if (event.pointer != _activePointer) return;
    _update(event.localPosition);
  }

  void _handleUp(PointerEvent event) {
    if (event.pointer != _activePointer) return;
    _activePointer = null;
    _reset();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _handleDown,
      onPointerMove: _handleMove,
      onPointerUp: _handleUp,
      onPointerCancel: _handleUp,
      child: Container(
        width: widget.size,
        height: widget.size,
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.stickFill,
        ),
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            FractionallySizedBox(
              heightFactor: _value.clamp(0.06, 1.0),
              widthFactor: 1,
              child: Container(color: Colors.white.withOpacity(0.55)),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 0),
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  widget.label,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
