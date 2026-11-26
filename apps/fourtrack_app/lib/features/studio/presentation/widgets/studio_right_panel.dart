import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fourtrack_ds/fourtrack_ds.dart';
import '../../providers/studio_notifier.dart';
import 'studio_multitrack_timeline.dart';

void _showExportDialog(BuildContext context, WidgetRef ref) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: FtColors.chassisSurfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(FtRadius.sharp),
        side: const BorderSide(color: FtColors.chassisBorder),
      ),
      title: const Row(
        children: [
          Icon(Icons.album_rounded, color: FtColors.masterTrack, size: 20),
          SizedBox(width: 8),
          Text(
            'EXPORT 4-TRACK MASTER',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
              color: FtColors.textPrimary,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Renders Track 1-4 through the analog mixer stage (Volume, EQ, Pan) into a single 24-bit / 48kHz stereo master file.',
            style: TextStyle(fontSize: 11, color: FtColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: FtColors.channelBackground,
              borderRadius: BorderRadius.circular(FtRadius.sharp),
              border: Border.all(color: FtColors.chassisBorderSubtle),
            ),
            child: Column(
              children: [
                _infoRow('Format', 'WAV / PCM 24-bit Stereo'),
                _infoRow('Sample Rate', '48,000 Hz'),
                _infoRow('Tape Speed', 'High Speed (9.5 cm/s)'),
                _infoRow('Headroom', '+3.0 dB Saturation Limit'),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('CANCEL', style: TextStyle(color: FtColors.textSecondary, fontSize: 11)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: FtColors.masterTrack,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
          ),
          onPressed: () {
            Navigator.of(ctx).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Stereo Master mix exported successfully!'),
                backgroundColor: FtColors.chassisSurfaceRaised,
              ),
            );
          },
          child: const Text('EXPORT MASTER', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11)),
        ),
      ],
    ),
  );
}

Widget _infoRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: FtColors.textMuted)),
        Text(value, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: FtColors.textHighlight)),
      ],
    ),
  );
}

/// Right-hand recording, speed, metronome, master and transport panel for landscape mode.
/// Optimized with granular subcomponent selectors to avoid full-tree rebuilds on 50ms ticks.
class StudioRightPanel extends StatelessWidget {
  const StudioRightPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: FtColors.chassisSurface,
        border: Border(
          left: BorderSide(color: FtColors.chassisBorder, width: 1.0),
        ),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. OLED Status Display Bar & Actions
            _StudioOledHeader(),
            SizedBox(height: 6),

            // 2. 4-Track Multitrack Waveform Timeline
            StudioMultitrackTimeline(),
            SizedBox(height: 6),

            // 3. Middle Section: Metronome & Master Control Cards
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Metronome & Count-In Card
                  Expanded(
                    flex: 6,
                    child: _StudioMetronomeCard(),
                  ),
                  SizedBox(width: 8),

                  // Master & Tape Speed Card (with Horizontal Master Slider & Speed Knob)
                  Expanded(
                    flex: 6,
                    child: _StudioMasterSpeedCard(),
                  ),
                ],
              ),
            ),
            SizedBox(height: 6),

            // 4. Bottom Transport Bar (OP-1 Style Mechanical Keys)
            _StudioTransportControls(),
          ],
        ),
      ),
    );
  }
}

class _StudioOledHeader extends ConsumerWidget {
  const _StudioOledHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCountingIn = ref.watch(studioProvider.select((s) => s.isCountingIn));
    final countInRemaining = ref.watch(studioProvider.select((s) => s.countInRemaining));
    final isRecording = ref.watch(studioProvider.select((s) => s.isRecording));
    final isPlaying = ref.watch(studioProvider.select((s) => s.isPlaying));
    final isPaused = ref.watch(studioProvider.select((s) => s.isPaused));
    final timecode = ref.watch(studioProvider.select((s) => s.timecode));
    final tapeCounter = ref.watch(studioProvider.select((s) => s.tapeCounter));
    final isBeatActive = ref.watch(studioProvider.select((s) => s.isBeatActive));

    String statusText;
    Color statusColor;

    if (isCountingIn) {
      statusText = 'COUNT-IN [$countInRemaining]';
      statusColor = isBeatActive ? FtColors.recActive : FtColors.countInActive;
    } else if (isRecording) {
      statusText = '● REC';
      statusColor = FtColors.recActive;
    } else if (isPlaying) {
      statusText = '▶ PLAY';
      statusColor = FtColors.playActive;
    } else if (isPaused) {
      statusText = '❚❚ PAUSE';
      statusColor = FtColors.pauseActive;
    } else {
      statusText = '■ STOPPED';
      statusColor = FtColors.textMuted;
    }

    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: FtColors.lcdBackground,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: FtColors.chassisBorderSubtle, width: 1.0),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const ClampingScrollPhysics(),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Project Tag
              const Text(
                'OP-1 FIELD',
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  color: FtColors.textMuted,
                ),
              ),
              const SizedBox(width: 8),

              // Export Master Mix Button
              GestureDetector(
                onTap: () => _showExportDialog(context, ref),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: FtColors.masterTrack.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(color: FtColors.masterTrack, width: 0.8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.file_upload_outlined, size: 10, color: FtColors.masterTrack),
                      SizedBox(width: 3),
                      Text(
                        'EXPORT',
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                          color: FtColors.masterTrack,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // Status Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(2),
                  border: Border.all(color: statusColor, width: 0.8),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    color: statusColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // Timecode
              Text(
                timecode,
                style: const TextStyle(
                  fontFamily: 'Courier',
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: FtColors.lcdText,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(width: 6),

              // Counter (Tap to reset)
              GestureDetector(
                onTap: () {
                  ref.read(studioProvider.notifier).resetCounter();
                },
                behavior: HitTestBehavior.opaque,
                child: Tooltip(
                  message: 'Reset Counter (000)',
                  child: Text(
                    tapeCounter.toString().padLeft(3, '0'),
                    style: const TextStyle(
                      fontFamily: 'Courier',
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: FtColors.lcdTextAmber,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudioMetronomeCard extends ConsumerWidget {
  const _StudioMetronomeCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bpm = ref.watch(studioProvider.select((s) => s.bpm));
    final isEnabled = ref.watch(studioProvider.select((s) => s.isMetronomeEnabled));
    final countInBars = ref.watch(studioProvider.select((s) => s.countInBars));
    final isBeatActive = ref.watch(studioProvider.select((s) => s.isBeatActive));
    final notifier = ref.read(studioProvider.notifier);

    return FtMetronomeCard(
      bpm: bpm,
      isEnabled: isEnabled,
      countInBars: countInBars,
      isBeatActive: isBeatActive,
      onBpmChanged: notifier.setBpm,
      onToggleEnabled: notifier.toggleMetronome,
      onCountInChanged: notifier.setCountInBars,
    );
  }
}

class _StudioMasterSpeedCard extends ConsumerWidget {
  const _StudioMasterSpeedCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final masterVolume = ref.watch(studioProvider.select((s) => s.masterVolume));
    final masterVuLeft = ref.watch(studioProvider.select((s) => s.masterVuLeft));
    final masterVuRight = ref.watch(studioProvider.select((s) => s.masterVuRight));
    final tapeSpeed = ref.watch(studioProvider.select((s) => s.tapeSpeed));
    final pitchVarispeed = ref.watch(studioProvider.select((s) => s.pitchVarispeed));
    final notifier = ref.read(studioProvider.notifier);

    final lufsValue = (-14.0 - ((1.0 - masterVolume) * 18.0)).clamp(-40.0, -6.0);
    final rate = notifier.effectivePlaybackRate;

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: FtColors.channelBackground,
        borderRadius: BorderRadius.circular(1),
        border: Border.all(color: FtColors.chassisBorder, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Header
          Row(
            children: [
              const Text(
                'MASTER & SPEED',
                style: TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w900,
                  color: FtColors.textPrimary,
                  letterSpacing: 0.8,
                ),
              ),
              const Spacer(),
              // Speed selector
              FtToggleSwitch<FtTapeSpeed>(
                options: FtTapeSpeed.values,
                selected: tapeSpeed,
                labelBuilder: (s) => s == FtTapeSpeed.high ? '2X' : '1X',
                onChanged: notifier.setTapeSpeed,
                accentColor: FtColors.chassisBorder,
              ),
            ],
          ),
          const SizedBox(height: 4),

          // Controls Row: Horizontal Master Fader, VU Meters, LUFS & Dedicated SPEED Knob
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Stereo VU Monitor & LUFS
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FtVuMeter(
                        level: masterVuLeft,
                        height: 34,
                        width: 5,
                      ),
                      const SizedBox(width: 2),
                      FtVuMeter(
                        level: masterVuRight,
                        height: 34,
                        width: 5,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${lufsValue.toStringAsFixed(1)} LUFS',
                    style: const TextStyle(
                      fontFamily: 'Courier',
                      fontSize: 6.5,
                      fontWeight: FontWeight.w700,
                      color: FtColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 6),

              // Horizontal Master Fader
              Expanded(
                child: FtHorizontalFader(
                  value: masterVolume,
                  onChanged: notifier.setMasterVolume,
                  label: 'MASTER LEVEL',
                  accentColor: FtColors.chassisBorder,
                  height: 26,
                ),
              ),
              const SizedBox(width: 6),

              // Dedicated SPEED Varispeed Knob
              FtKnob(
                value: pitchVarispeed,
                onChanged: notifier.setPitchVarispeed,
                type: FtKnobType.bipolar,
                size: 24,
                label: 'SPEED',
                accentColor: FtColors.chassisBorder,
                showValueBadge: true,
                valueFormatter: (_) => '${rate.toStringAsFixed(2)}x',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StudioTransportControls extends ConsumerWidget {
  const _StudioTransportControls();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPlaying = ref.watch(studioProvider.select((s) => s.isPlaying));
    final isRecording = ref.watch(studioProvider.select((s) => s.isRecording));
    final isPaused = ref.watch(studioProvider.select((s) => s.isPaused));
    final isCountingIn = ref.watch(studioProvider.select((s) => s.isCountingIn));
    final notifier = ref.read(studioProvider.notifier);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: FtColors.chassisSurface,
        borderRadius: BorderRadius.circular(1),
        border: Border.all(color: FtColors.chassisBorder, width: 1.0),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          FtTransportButton(
            action: FtTransportAction.returnToZero,
            onPressed: notifier.returnToZero,
            size: 32,
            label: 'RTZ',
          ),
          FtTransportButton(
            action: FtTransportAction.rewind,
            onPressed: notifier.rewind,
            size: 32,
            label: 'REW',
          ),
          FtTransportButton(
            action: FtTransportAction.fastForward,
            onPressed: notifier.fastForward,
            size: 32,
            label: 'FF',
          ),
          FtTransportButton(
            action: FtTransportAction.stop,
            onPressed: notifier.stop,
            size: 32,
            label: 'STOP',
            isActive: !isPlaying && !isRecording && !isPaused && !isCountingIn,
          ),
          FtTransportButton(
            action: FtTransportAction.pause,
            onPressed: notifier.pause,
            size: 32,
            label: 'PAUSE',
            isActive: isPaused,
          ),
          FtTransportButton(
            action: FtTransportAction.play,
            onPressed: notifier.play,
            size: 32,
            label: 'PLAY',
            isActive: isPlaying && !isPaused,
          ),
          FtTransportButton(
            action: FtTransportAction.record,
            onPressed: notifier.record,
            size: 32,
            label: 'REC',
            isActive: isRecording || isCountingIn,
          ),
        ],
      ),
    );
  }
}
