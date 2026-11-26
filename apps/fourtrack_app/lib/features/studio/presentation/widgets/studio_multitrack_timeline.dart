import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fourtrack_ds/fourtrack_ds.dart';
import '../../providers/studio_notifier.dart';

class StudioMultitrackTimeline extends ConsumerWidget {
  const StudioMultitrackTimeline({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(studioProvider);
    final notifier = ref.read(studioProvider.notifier);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: FtColors.chassisSurface,
        border: Border(
          bottom: BorderSide(color: FtColors.chassisBorder, width: 1.0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                '4-TRACK TAPE LANES',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: FtColors.textMuted,
                ),
              ),
              Text(
                '00:00 - 02:00',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: FtColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // 4 Track Lanes Stacked
          for (final track in state.tracks) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.0),
              child: Row(
                children: [
                  // Lane badge (tap to toggle arm)
                  GestureDetector(
                    onTap: () => notifier.toggleTrackArm(track.id),
                    child: Container(
                      width: 48,
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      decoration: BoxDecoration(
                        color: track.accentColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(
                          color: track.isArmed ? FtColors.recActive : track.accentColor,
                          width: 1.0,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'TRK ${track.id}',
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w900,
                          color: track.isArmed ? FtColors.recActive : track.accentColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Waveform lane preview (interactive tap/drag to seek)
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapDown: (details) {
                            final ratio = (details.localPosition.dx / constraints.maxWidth).clamp(0.0, 1.0);
                            notifier.seekTo(ratio * state.durationSeconds);
                          },
                          onHorizontalDragUpdate: (details) {
                            final ratio = (details.localPosition.dx / constraints.maxWidth).clamp(0.0, 1.0);
                            notifier.seekTo(ratio * state.durationSeconds);
                          },
                          child: FtWaveformPreview(
                            samples: track.waveformData,
                            playheadPosition: state.playbackProgress,
                            accentColor: track.accentColor,
                            isArmed: track.isArmed,
                            height: 20,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
