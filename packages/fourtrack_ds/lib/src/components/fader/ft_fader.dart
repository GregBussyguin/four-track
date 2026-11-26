import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/typography.dart';
import '../../tokens/spacings.dart';

/// Technical Blueprint linear fader with single hairline track and rectangular wireframe cap.
///
/// [value] is normalized between 0.0 (-∞) and 1.0 (+6dB), with ~0.75 representing unity gain (0dB).
class FtFader extends StatefulWidget {
  const FtFader({
    super.key,
    required this.value,
    required this.onChanged,
    this.height = FtSpacing.faderHeight,
    this.width = 34.0,
    this.accentColor = FtColors.track1,
    this.label,
    this.showScale = false,
    this.unityValue = 0.75, // 0dB position
  });

  final double value; // 0.0 to 1.0
  final ValueChanged<double> onChanged;
  final double height;
  final double width;
  final Color accentColor;
  final String? label;
  final bool showScale;
  final double unityValue;

  @override
  State<FtFader> createState() => _FtFaderState();
}

class _FtFaderState extends State<FtFader> {
  bool _isDragging = false;

  void _handleDrag(DragUpdateDetails details, double usableHeight) {
    if (usableHeight <= 0) return;
    final delta = -details.primaryDelta! / usableHeight;
    final newValue = (widget.value + delta).clamp(0.0, 1.0);
    widget.onChanged(newValue);
  }

  void _handleTap(TapDownDetails details, double usableHeight, double capHeight) {
    if (usableHeight <= 0) return;
    final localY = details.localPosition.dy - (capHeight / 2);
    final normalized = (1.0 - (localY / usableHeight)).clamp(0.0, 1.0);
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(widget.label!, style: FtTypography.controlLabel),
          const SizedBox(height: 2),
        ],
        SizedBox(
          width: widget.width,
          height: widget.height,
          child: _buildFaderTrack(widget.height),
        ),
        if (widget.showScale) ...[
          const SizedBox(height: 2),
          Text(
            _formatDb(widget.value),
            style: const TextStyle(
              fontFamily: 'Courier',
              fontSize: 8,
              fontWeight: FontWeight.w700,
              color: FtColors.textPrimary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFaderTrack(double totalHeight) {
    const faderCapHeight = 14.0;
    const faderCapWidth = 28.0;
    final usableHeight = (totalHeight - faderCapHeight).clamp(1.0, double.infinity);

    return GestureDetector(
      onVerticalDragStart: (_) => setState(() => _isDragging = true),
      onVerticalDragEnd: (_) => setState(() => _isDragging = false),
      onVerticalDragCancel: () => setState(() => _isDragging = false),
      onVerticalDragUpdate: (details) => _handleDrag(details, usableHeight),
      onTapDown: (details) => _handleTap(details, usableHeight, faderCapHeight),
      onDoubleTap: _handleDoubleTap,
      child: Container(
        width: widget.width,
        height: totalHeight,
        color: Colors.transparent, // expand hit test
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Center Hairline Slot
            Container(
              width: 1.0,
              height: totalHeight - 4,
              color: FtColors.faderTrack,
            ),
            // The Rectangular Blueprint Wireframe Fader Cap
            Positioned(
              bottom: widget.value.clamp(0.0, 1.0) * usableHeight,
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
          width: width - 8,
          height: 1.0,
          color: FtColors.faderCapLine,
        ),
      ),
    );
  }
}
