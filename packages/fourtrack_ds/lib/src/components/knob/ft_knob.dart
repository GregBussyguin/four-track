import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/spacings.dart';

enum FtKnobType {
  pan, // Center detent, L to R (-1.0 to 1.0)
  continuous, // 0.0 to 1.0 (e.g. Gain, Level)
  bipolar, // -1.0 to +1.0 (e.g. EQ boost/cut)
}

/// Technical Blueprint wireframe potentiometer knob with crisp line indicator.
class FtKnob extends StatefulWidget {
  const FtKnob({
    super.key,
    required this.value,
    required this.onChanged,
    this.type = FtKnobType.continuous,
    this.size = FtSpacing.knobSize,
    this.label,
    this.accentColor = FtColors.knobPointer,
    this.defaultValue,
    this.showValueBadge = true,
    this.valueFormatter,
  });

  final double value; // depends on type (-1..1 or 0..1)
  final ValueChanged<double> onChanged;
  final FtKnobType type;
  final double size;
  final String? label;
  final Color accentColor;
  final double? defaultValue;
  final bool showValueBadge;
  final String Function(double)? valueFormatter;

  @override
  State<FtKnob> createState() => _FtKnobState();
}

class _FtKnobState extends State<FtKnob> {
  bool _isInteracting = false;
  double _dragStartY = 0;
  double _dragStartX = 0;
  double _startValue = 0;

  // Knob travel angle: 270 degrees total (from -135° to +135°)
  static const double minAngle = -135 * (math.pi / 180);
  static const double maxAngle = 135 * (math.pi / 180);

  double get _defaultValue {
    if (widget.defaultValue != null) return widget.defaultValue!;
    return widget.type == FtKnobType.continuous ? 0.0 : 0.0;
  }

  double _getNormalizedValue() {
    if (widget.type == FtKnobType.continuous) {
      return widget.value.clamp(0.0, 1.0);
    } else {
      return ((widget.value.clamp(-1.0, 1.0) + 1.0) / 2.0);
    }
  }

  double _getAngle() {
    final norm = _getNormalizedValue();
    return minAngle + norm * (maxAngle - minAngle);
  }

  void _onPanStart(DragStartDetails details) {
    setState(() {
      _isInteracting = true;
      _dragStartY = details.globalPosition.dy;
      _dragStartX = details.globalPosition.dx;
      _startValue = widget.value;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    // Both vertical (up = increase) and horizontal (right = increase) drag
    final deltaY = _dragStartY - details.globalPosition.dy;
    final deltaX = details.globalPosition.dx - _dragStartX;
    final delta = (deltaY.abs() >= deltaX.abs()) ? deltaY : deltaX;

    const dragSensitivity = 120.0;
    final valueDelta = delta / dragSensitivity;

    if (widget.type == FtKnobType.continuous) {
      final newVal = (_startValue + valueDelta).clamp(0.0, 1.0);
      widget.onChanged(newVal);
    } else {
      var newVal = (_startValue + (valueDelta * 2.0)).clamp(-1.0, 1.0);
      if (newVal.abs() < 0.04) {
        newVal = 0.0;
      }
      widget.onChanged(newVal);
    }
  }

  void _onPanEnd(DragEndDetails details) {
    setState(() => _isInteracting = false);
  }

  void _onDoubleTap() {
    widget.onChanged(_defaultValue);
  }

  String _formatValue() {
    if (widget.valueFormatter != null) {
      return widget.valueFormatter!(widget.value);
    }
    switch (widget.type) {
      case FtKnobType.pan:
        if (widget.value.abs() < 0.04) return 'C';
        if (widget.value < 0) {
          return 'L${(widget.value.abs() * 100).toStringAsFixed(0)}';
        } else {
          return 'R${(widget.value * 100).toStringAsFixed(0)}';
        }
      case FtKnobType.bipolar:
        if (widget.value.abs() < 0.04) return '0 dB';
        final db = (widget.value * 12.0).toStringAsFixed(1);
        return widget.value > 0 ? '+$db' : db;
      case FtKnobType.continuous:
        return (widget.value * 10).toStringAsFixed(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final angle = _getAngle();
    final shouldShowBadge = widget.showValueBadge || _isInteracting;

    return GestureDetector(
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      onDoubleTap: _onDoubleTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: BoxConstraints(
          minWidth: math.max(widget.size, 38.0),
          minHeight: math.max(widget.size, 38.0),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomPaint(
              size: Size(widget.size, widget.size),
              painter: _FtBlueprintKnobPainter(
                angle: angle,
                accentColor: widget.accentColor,
                isInteracting: _isInteracting,
                type: widget.type,
                normalizedValue: _getNormalizedValue(),
              ),
            ),
            if (widget.label != null) ...[
              const SizedBox(height: 1.5),
              Text(
                widget.label!,
                style: const TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: FtColors.textPrimary,
                ),
              ),
            ],
            if (shouldShowBadge) ...[
              const SizedBox(height: 1),
              Text(
                _formatValue(),
                style: TextStyle(
                  fontFamily: 'Courier',
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  color: _isInteracting ? FtColors.textPrimary : FtColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FtBlueprintKnobPainter extends CustomPainter {
  _FtBlueprintKnobPainter({
    required this.angle,
    required this.accentColor,
    required this.isInteracting,
    required this.type,
    required this.normalizedValue,
  });

  final double angle;
  final Color accentColor;
  final bool isInteracting;
  final FtKnobType type;
  final double normalizedValue;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 1.5;

    // 1. Draw outer circle disc (Blueprint wireframe)
    final discPaint = Paint()
      ..color = isInteracting ? FtColors.creamPanel : FtColors.knobBody
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, discPaint);

    final borderPaint = Paint()
      ..color = isInteracting ? FtColors.chassisBorder : FtColors.knobBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, radius, borderPaint);

    // 2. Draw subtle inner position dot or center detent for pan/bipolar
    if (type != FtKnobType.continuous) {
      final detentPaint = Paint()
        ..color = FtColors.chassisBorderSubtle
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(center.dx, center.dy - radius + 3), 0.8, detentPaint);
    }

    // 3. Crisp radial indicator needle from center towards edge
    final pointerDir = angle - (math.pi / 2);
    final indicatorStart = Offset(
      center.dx + math.cos(pointerDir) * (radius * 0.15),
      center.dy + math.sin(pointerDir) * (radius * 0.15),
    );
    final indicatorEnd = Offset(
      center.dx + math.cos(pointerDir) * (radius * 0.88),
      center.dy + math.sin(pointerDir) * (radius * 0.88),
    );

    final needlePaint = Paint()
      ..color = FtColors.knobPointer
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(indicatorStart, indicatorEnd, needlePaint);
  }

  @override
  bool shouldRepaint(covariant _FtBlueprintKnobPainter oldDelegate) {
    return oldDelegate.angle != angle ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.isInteracting != isInteracting ||
        oldDelegate.normalizedValue != normalizedValue;
  }
}
