import 'package:flutter/material.dart';

import '../theme.dart';

/// A self-contained analog joystick. Reports normalized (x, y) in [-1, 1]
/// via [onChanged], with y positive = up (already flipped from screen
/// coordinates) to match typical gamepad axis conventions.
class JoystickWidget extends StatefulWidget {
  final double size;
  final void Function(double x, double y) onChanged;
  final String? label;

  /// Callback saat stick ditekan sebagai tombol (L3 / R3 pada layout Xbox dan
  /// PlayStation). Null berarti stick tidak bisa diklik.
  final void Function(bool pressed)? onClick;

  const JoystickWidget({
    super.key,
    required this.onChanged,
    this.size = 140,
    this.label,
    this.onClick,
  });

  @override
  State<JoystickWidget> createState() => _JoystickWidgetState();
}

class _JoystickWidgetState extends State<JoystickWidget> {
  Offset _knob = Offset.zero; // relative to center, in [-1,1] * radius
  bool _clickDown = false;

  void _updateFromLocal(Offset localPos, double radius) {
    final center = Offset(radius, radius);
    var delta = localPos - center;
    final maxLen = (radius - 26).clamp(10.0, radius); // leave room so knob doesn't clip
    if (delta.distance > maxLen) {
      delta = Offset.fromDirection(delta.direction, maxLen);
    }
    setState(() => _knob = delta);
    final nx = (delta.dx / maxLen).clamp(-1.0, 1.0);
    final ny = (-delta.dy / maxLen).clamp(-1.0, 1.0); // flip: up = positive
    widget.onChanged(nx, ny);
  }

  void _reset() {
    setState(() => _knob = Offset.zero);
    widget.onChanged(0, 0);
  }

  void _releaseClick() {
    if (_clickDown) {
      _clickDown = false;
      widget.onClick?.call(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.size / 2;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Listener(
          onPointerDown: (_) {
            // Don't move the knob on a simple tap (L3/R3 click). Movement is
            // tracked on pointer move to avoid accidental analog jitter.
          },
          onPointerMove: (e) => _updateFromLocal(e.localPosition, radius),
          onPointerUp: (_) {
            _reset();
            _releaseClick();
          },
          onPointerCancel: (_) {
            _reset();
            _releaseClick();
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // Tap is used only for stick-click (L3/R3). We don't reset position
            // on tap end because Listener already handles pointer lifecycle.
            onTapDown: widget.onClick == null
                ? null
                : (_) {
                    _clickDown = true;
                    widget.onClick!(true);
                  },
            onTapUp: widget.onClick == null ? null : (_) => _releaseClick(),
            onTapCancel: widget.onClick == null ? null : _releaseClick,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.stickFill,
                border: Border.all(color: AppColors.stickBorder, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Center(
                child: Transform.translate(
                  offset: _knob,
                  child: Container(
                    width: widget.size * 0.5,
                    height: widget.size * 0.5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: widget.onClick == null
                        ? null
                        : Icon(
                            Icons.keyboard_arrow_down,
                            size: widget.size * 0.16,
                            color: AppColors.stickFill.withOpacity(0.25),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (widget.label != null) ...[
          const SizedBox(height: 4),
          Text(widget.label!, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11)),
        ]
      ],
    );
  }
}
