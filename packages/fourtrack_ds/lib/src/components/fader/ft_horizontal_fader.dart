import 'package:flutter/material.dart';
import '../../tokens/colors.dart';

/// Horizontal studio fader with Blueprint wireframe cap for Master volume control.
///
/// [value] is normalized between 0.0 (-∞) and 1.0 (+6dB), with ~0.75 representing unity gain (0dB).
class FtHorizontalFader extends StatefulWidget {
  const FtHorizontalFader({
    super.key,
    required this.value,
    required this.onChanged,
    this.width = 130.0,
    this.height = 34.0,
    this.accentColor = FtColors.masterTrack,
    this.label,
    this.showScale = true,
    this.unityValue = 0.75, // 0dB position
  });

  final double value; // 0.0 to 1.0
  final ValueChanged<double> onChanged;
  final double width;
  final double height;
  final Color accentColor;
  final String? label;
  final bool showScale;
  final double unityValue;

  @override
  State<FtHorizontalFader> createState() => _FtHorizontalFaderState();
}

class _FtHorizontalFaderState extends State<FtHorizontalFader> {
  bool _isDragging = false;

  void _handleDrag(DragUpdateDetails details, double usableWidth) {
    if (usableWidth <= 0) return;
    final delta = details.primaryDelta! / usableWidth;
    final newValue = (widget.value + delta).clamp(0.0, 1.0);
    widget.onChanged(newValue);
  }

  void _handleTap(TapDownDetails details, double usableWidth, double faderCapWidth) {
    if (usableWidth <= 0) return;
    final localX = details.localPosition.dx - (faderCapWidth / 2);
    final normalized = (localX / usableWidth).clamp(0.0, 1.0);
    widget.onChanged(normalized);
  }

  void _handleDoubleTap() {
    widget.onChanged(widget.unityValue);
  }

  String _formatDb(double normalized) {
    if (normalized <= 0.01) return '-∞';
    if ((normalized - widget.unityValue).abs() < 0.03) return '0 dB';
    if (normalized > widget.unityValue) {
      final db = ((normalized - widget.unityValue) / (1.0 - widget.unityValue)) * 6.0;
      return '+${db.toStringAsFixed(1)} dB';
    } else {
      final db = ((widget.unityValue - normalized) / widget.unityValue) * 40.0;
      return '-${db.toStringAsFixed(0)} dB';
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite && constraints.maxWidth > 0
            ? constraints.maxWidth
            : widget.width;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.label != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      widget.label!,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: FtColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDb(widget.value),
                    style: const TextStyle(
                      fontFamily: 'Courier',
                      fontSize: 8.5,
                      fontWeight: FontWeight.w700,
                      color: FtColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
            ],
            SizedBox(
              height: widget.height,
              child: _buildFaderTrack(availableWidth),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFaderTrack(double totalWidth) {
    const faderCapWidth = 26.0;
    const faderCapHeight = 16.0;
    final usableWidth = (totalWidth - faderCapWidth).clamp(1.0, double.infinity);

    return GestureDetector(
      onHorizontalDragStart: (_) => setState(() => _isDragging = true),
      onHorizontalDragEnd: (_) => setState(() => _isDragging = false),
      onHorizontalDragCancel: () => setState(() => _isDragging = false),
      onHorizontalDragUpdate: (details) => _handleDrag(details, usableWidth),
      onTapDown: (details) => _handleTap(details, usableWidth, faderCapWidth),
      onDoubleTap: _handleDoubleTap,
      child: Container(
        width: totalWidth,
        height: widget.height,
        color: Colors.transparent, // expand hit test
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            // Center horizontal hairline track
            Container(
              width: totalWidth,
              height: 1.0,
              color: FtColors.faderTrack,
            ),
            // The Fader Cap
            Positioned(
              left: widget.value.clamp(0.0, 1.0) * usableWidth,
              child: _buildFaderCap(faderCapWidth, faderCapHeight),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaderCap(double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: _isDragging ? FtColors.creamPanel : FtColors.faderCap,
        borderRadius: BorderRadius.circular(1),
        border: Border.all(
          color: FtColors.faderCapBorder,
          width: 1.0,
        ),
      ),
      child: Center(
        child: Container(
          width: 1.0,
          height: height - 6,
          color: FtColors.faderCapLine,
        ),
      ),
    );
  }
}
