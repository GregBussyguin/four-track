import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fourtrack_ds/fourtrack_ds.dart';
import '../../models/track_model.dart';
import '../../providers/studio_notifier.dart';

/// 4-Channel Mixer Section designed for landscape orientation.
class StudioMixerSection extends StatelessWidget {
  const StudioMixerSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: FtColors.chassisBackground,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _StudioTrackChannelStrip(trackId: 1)),
          Expanded(child: _StudioTrackChannelStrip(trackId: 2)),
          Expanded(child: _StudioTrackChannelStrip(trackId: 3)),
          Expanded(child: _StudioTrackChannelStrip(trackId: 4)),
        ],
      ),
    );
  }
}

class _StudioTrackChannelStrip extends ConsumerWidget {
  const _StudioTrackChannelStrip({required this.trackId});

  final int trackId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(
      studioProvider.select(
        (s) => s.tracks.firstWhere(
          (t) => t.id == trackId,
          orElse: () => TrackModel(
            id: trackId,
            name: 'TRACK $trackId',
            accentColor: FtColors.track1,
          ),
        ),
      ),
    );
    final notifier = ref.read(studioProvider.notifier);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.0),
      child: FtChannelStrip(
        trackNumber: track.id,
        trackName: track.name,
        accentColor: track.accentColor,
        volume: track.volume,
        pan: track.pan,
        gain: track.gain,
        eqHigh: track.eqHigh,
        eqLow: track.eqLow,
        isMuted: track.isMuted,
        isSolo: track.isSolo,
        isArmed: track.isArmed,
        vuLevel: track.vuLevel,
        inputSource: track.inputSource == TrackInputSource.mic ? 'MIC' : 'TAPE',
        onInputSourceChanged: (val) {
          notifier.setTrackInputSource(
            track.id,
            val == 'MIC' ? TrackInputSource.mic : TrackInputSource.tape,
          );
        },
        onVolumeChanged: (val) => notifier.setTrackVolume(track.id, val),
        onPanChanged: (val) => notifier.setTrackPan(track.id, val),
        onGainChanged: (val) => notifier.setTrackGain(track.id, val),
        onEqHighChanged: (val) => notifier.setTrackEqHigh(track.id, val),
        onEqLowChanged: (val) => notifier.setTrackEqLow(track.id, val),
        onMuteToggle: () => notifier.toggleTrackMute(track.id),
        onSoloToggle: () => notifier.toggleTrackSolo(track.id),
        onArmToggle: () => notifier.toggleTrackArm(track.id),
      ),
    );
  }
}
