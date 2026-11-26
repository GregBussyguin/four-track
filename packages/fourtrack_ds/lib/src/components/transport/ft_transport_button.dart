import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/spacings.dart';

enum FtTransportAction {
  record,
  play,
  stop,
  pause,
  rewind,
  fastForward,
  returnToZero,
}

/// Technical Blueprint transport button with crisp wireframe and active state.
class FtTransportButton extends StatefulWidget {
  const FtTransportButton({
    super.key,
    required this.action,
    required this.onPressed,
    this.isActive = false,
    this.size = FtSpacing.transportButtonSize,
    this.label,
  });

  final FtTransportAction action;
  final VoidCallback onPressed;
  final bool isActive;
  final double size;
  final String? label;

  @override
  State<FtTransportButton> createState() => _FtTransportButtonState();
}

class _FtTransportButtonState extends State<FtTransportButton> {
  bool _isPressed = false;

  Color get _activeColor {
    switch (widget.action) {
      case FtTransportAction.record:
        return FtColors.recActive;
      case FtTransportAction.play:
        return FtColors.playActive;
      case FtTransportAction.pause:
        return FtColors.pauseActive;
      default:
        return FtColors.chassisBorder;
    }
  }

  Widget _buildIcon() {
    final iconColor = widget.isActive
        ? (widget.action == FtTransportAction.record || widget.action == FtTransportAction.play
            ? Colors.white
            : FtColors.textPrimary)
        : (_isPressed ? FtColors.textPrimary : FtColors.textSecondary);

    switch (widget.action) {
      case FtTransportAction.record:
        return Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.isActive ? Colors.white : FtColors.recActive,
          ),
        );
      case FtTransportAction.play:
        return Icon(
          Icons.play_arrow_rounded,
          size: 20,
          color: iconColor,
        );
      case FtTransportAction.stop:
        return Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(1),
            color: iconColor,
          ),
        );
      case FtTransportAction.pause:
        return Icon(
          Icons.pause_rounded,
          size: 18,
          color: iconColor,
        );
      case FtTransportAction.rewind:
        return Icon(
          Icons.fast_rewind_rounded,
          size: 18,
          color: iconColor,
        );
      case FtTransportAction.fastForward:
        return Icon(
          Icons.fast_forward_rounded,
          size: 18,
          color: iconColor,
        );
      case FtTransportAction.returnToZero:
        return Icon(
          Icons.first_page_rounded,
          size: 18,
          color: iconColor,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) {
            setState(() => _isPressed = false);
            widget.onPressed();
          },
          onTapCancel: () => setState(() => _isPressed = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 70),
            width: widget.size,
            height: widget.size * 0.8,
            decoration: BoxDecoration(
              color: widget.isActive
                  ? _activeColor
                  : (_isPressed ? FtColors.creamPanelDark : FtColors.opKeycap),
              borderRadius: BorderRadius.circular(1),
              border: Border.all(
                color: widget.isActive ? _activeColor : FtColors.chassisBorder,
                width: 1.0,
              ),
            ),
            child: Center(
              child: _buildIcon(),
            ),
          ),
        ),
        if (widget.label != null) ...[
          const SizedBox(height: 2),
          Text(
            widget.label!,
            style: TextStyle(
              fontFamily: 'Courier',
              fontSize: 8,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
              color: widget.isActive ? FtColors.textPrimary : FtColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
