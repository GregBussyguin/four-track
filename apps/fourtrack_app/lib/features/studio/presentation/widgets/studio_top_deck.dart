import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fourtrack_ds/fourtrack_ds.dart';
import '../../providers/studio_notifier.dart';

class StudioTopDeck extends ConsumerWidget {
  const StudioTopDeck({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(studioProvider);
    final notifier = ref.read(studioProvider.notifier);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: FtSpacing.md,
        vertical: FtSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: FtColors.chassisSurface,
        border: const Border(
          bottom: BorderSide(color: FtColors.chassisBorder, width: 1.0),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 750;

          return Wrap(
            spacing: FtSpacing.md,
            runSpacing: FtSpacing.sm,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // 1. Cassette Tape Deck
              FtTapeDeck(
                isPlaying: state.isPlaying,
                isRecording: state.isRecording,
                isRewinding: state.isRewinding,
                isFastForwarding: state.isFastForwarding,
                progress: state.playbackProgress,
                width: isCompact ? 220 : 250,
                height: 125,
                tapeTitle: state.projectName,
              ),

              // 2. Dual Analog Needle VU Meters (Master L & R)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FtNeedleMeter(
                    level: state.masterVuLeft,
                    label: 'LEFT',
                    width: isCompact ? 95 : 110,
                    height: 80,
                  ),
                  const SizedBox(width: 8),
                  FtNeedleMeter(
                    level: state.masterVuRight,
                    label: 'RIGHT',
                    width: isCompact ? 95 : 110,
                    height: 80,
                  ),
                ],
              ),

              // 3. LCD Screen & Tape Counter
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 240),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FtLcdScreen(
                      projectName: state.projectName,
                      timecode: state.timecode,
                      isRecording: state.isRecording,
                      statusMessage: state.isRecording
                          ? 'RECORDING'
                          : (state.isPlaying ? 'PLAYING' : 'STOPPED'),
                      tapeSpeed: state.tapeSpeed == FtTapeSpeed.high
                          ? 'HIGH (9.5 cm/s)'
                          : 'NORM (4.75 cm/s)',
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        FtTapeCounter(
                          counterValue: state.tapeCounter,
                          onReset: notifier.resetCounter,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
