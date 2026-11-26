import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import 'ft_transport_button.dart';

/// Complete transport controls bar in Blueprint technical wireframe aesthetic.
class FtTransportBar extends StatelessWidget {
  const FtTransportBar({
    super.key,
    required this.isPlaying,
    required this.isRecording,
    required this.isPaused,
    required this.onPlay,
    required this.onRecord,
    required this.onStop,
    required this.onPause,
    required this.onRewind,
    required this.onFastForward,
    required this.onReturnToZero,
    this.buttonSize = 36.0,
  });

  final bool isPlaying;
  final bool isRecording;
  final bool isPaused;
  final VoidCallback onPlay;
  final VoidCallback onRecord;
  final VoidCallback onStop;
  final VoidCallback onPause;
  final VoidCallback onRewind;
  final VoidCallback onFastForward;
  final VoidCallback onReturnToZero;
  final double buttonSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: FtColors.chassisSurface,
        borderRadius: BorderRadius.circular(1),
        border: Border.all(color: FtColors.chassisBorder, width: 1.0),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FtTransportButton(
              action: FtTransportAction.returnToZero,
              onPressed: onReturnToZero,
              size: buttonSize,
              label: 'RTZ',
            ),
            const SizedBox(width: 4),
            FtTransportButton(
              action: FtTransportAction.rewind,
              onPressed: onRewind,
              size: buttonSize,
              label: 'REW',
            ),
            const SizedBox(width: 4),
            FtTransportButton(
              action: FtTransportAction.fastForward,
              onPressed: onFastForward,
              size: buttonSize,
              label: 'FF',
            ),
            const SizedBox(width: 4),
            FtTransportButton(
              action: FtTransportAction.stop,
              onPressed: onStop,
              size: buttonSize,
              label: 'STOP',
              isActive: !isPlaying && !isRecording && !isPaused,
            ),
            const SizedBox(width: 4),
            FtTransportButton(
              action: FtTransportAction.pause,
              onPressed: onPause,
              size: buttonSize,
              label: 'PAUSE',
              isActive: isPaused,
            ),
            const SizedBox(width: 4),
            FtTransportButton(
              action: FtTransportAction.play,
              onPressed: onPlay,
              size: buttonSize,
              label: 'PLAY',
              isActive: isPlaying && !isPaused,
            ),
            const SizedBox(width: 4),
            FtTransportButton(
              action: FtTransportAction.record,
              onPressed: onRecord,
              size: buttonSize,
              label: 'REC',
              isActive: isRecording,
            ),
          ],
        ),
      ),
    );
  }
}
