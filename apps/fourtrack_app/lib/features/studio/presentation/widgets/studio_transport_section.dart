import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fourtrack_ds/fourtrack_ds.dart';
import '../../providers/studio_notifier.dart';

class StudioTransportSection extends ConsumerWidget {
  const StudioTransportSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(studioProvider);
    final notifier = ref.read(studioProvider.notifier);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: FtColors.chassisSurface,
        border: Border(
          top: BorderSide(color: FtColors.chassisBorder, width: 1.0),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: FtTransportBar(
            isPlaying: state.isPlaying,
            isRecording: state.isRecording,
            isPaused: state.isPaused,
            onPlay: notifier.play,
            onRecord: notifier.record,
            onStop: notifier.stop,
            onPause: notifier.pause,
            onRewind: notifier.rewind,
            onFastForward: notifier.fastForward,
            onReturnToZero: notifier.returnToZero,
          ),
        ),
      ),
    );
  }
}
