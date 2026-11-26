import 'package:fourtrack_ds/fourtrack_ds.dart';
import 'track_model.dart';

enum TransportStatus {
  stopped,
  playing,
  recording,
  paused,
  rewinding,
  fastForwarding,
}

/// Root state for the 4-track studio recorder.
class StudioState {
  const StudioState({
    required this.tracks,
    this.transportStatus = TransportStatus.stopped,
    this.tapeCounter = 0,
    this.playbackProgress = 0.0,
    this.masterVolume = 0.75, // 0 dB unity gain
    this.masterVuLeft = 0.0,
    this.masterVuRight = 0.0,
    this.tapeSpeed = FtTapeSpeed.high,
    this.pitchVarispeed = 0.0,
    this.headphoneVolume = 0.8,
    this.projectName = 'PORTASTUDIO 01',
    this.durationSeconds = 120, // 2 minutes total cassette length
    this.currentPositionSeconds = 0.0,
    this.bpm = 120,
    this.isMetronomeEnabled = false,
    this.isBeatActive = false,
    this.countInBars = 1, // 0 = off, 1 = 1 bar (4 beats), 2 = 2 bars (8 beats)
    this.isCountingIn = false,
    this.countInRemaining = 0,
  });

  final List<TrackModel> tracks;
  final TransportStatus transportStatus;
  final int tapeCounter;
  final double playbackProgress; // 0.0 to 1.0
  final double masterVolume; // 0.0 to 1.0
  final double masterVuLeft;
  final double masterVuRight;
  final FtTapeSpeed tapeSpeed;
  final double pitchVarispeed; // -1.0 to 1.0
  final double headphoneVolume;
  final String projectName;
  final double durationSeconds;
  final double currentPositionSeconds;
  final int bpm;
  final bool isMetronomeEnabled;
  final bool isBeatActive;
  final int countInBars;
  final bool isCountingIn;
  final int countInRemaining;

  bool get isPlaying => transportStatus == TransportStatus.playing;
  bool get isRecording => transportStatus == TransportStatus.recording;
  bool get isPaused => transportStatus == TransportStatus.paused;
  bool get isRewinding => transportStatus == TransportStatus.rewinding;
  bool get isFastForwarding => transportStatus == TransportStatus.fastForwarding;

  double get maxRecordedDurationSeconds {
    final recordedTracks = tracks.where((t) => t.hasRecording);
    if (recordedTracks.isEmpty) return 0.0;
    return recordedTracks
        .map((t) => t.durationSeconds)
        .fold(0.0, (prev, curr) => curr > prev ? curr : prev);
  }

  String get timecode {
    final totalSec = currentPositionSeconds.floor();
    final mins = (totalSec ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSec % 60).toString().padLeft(2, '0');
    final centis = ((currentPositionSeconds - totalSec) * 100)
        .floor()
        .toString()
        .padLeft(2, '0');
    return '$mins:$secs.$centis';
  }

  StudioState copyWith({
    List<TrackModel>? tracks,
    TransportStatus? transportStatus,
    int? tapeCounter,
    double? playbackProgress,
    double? masterVolume,
    double? masterVuLeft,
    double? masterVuRight,
    FtTapeSpeed? tapeSpeed,
    double? pitchVarispeed,
    double? headphoneVolume,
    String? projectName,
    double? durationSeconds,
    double? currentPositionSeconds,
    int? bpm,
    bool? isMetronomeEnabled,
    bool? isBeatActive,
    int? countInBars,
    bool? isCountingIn,
    int? countInRemaining,
  }) {
    return StudioState(
      tracks: tracks ?? this.tracks,
      transportStatus: transportStatus ?? this.transportStatus,
      tapeCounter: tapeCounter ?? this.tapeCounter,
      playbackProgress: playbackProgress ?? this.playbackProgress,
      masterVolume: masterVolume ?? this.masterVolume,
      masterVuLeft: masterVuLeft ?? this.masterVuLeft,
      masterVuRight: masterVuRight ?? this.masterVuRight,
      tapeSpeed: tapeSpeed ?? this.tapeSpeed,
      pitchVarispeed: pitchVarispeed ?? this.pitchVarispeed,
      headphoneVolume: headphoneVolume ?? this.headphoneVolume,
      projectName: projectName ?? this.projectName,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      currentPositionSeconds:
          currentPositionSeconds ?? this.currentPositionSeconds,
      bpm: bpm ?? this.bpm,
      isMetronomeEnabled: isMetronomeEnabled ?? this.isMetronomeEnabled,
      isBeatActive: isBeatActive ?? this.isBeatActive,
      countInBars: countInBars ?? this.countInBars,
      isCountingIn: isCountingIn ?? this.isCountingIn,
      countInRemaining: countInRemaining ?? this.countInRemaining,
    );
  }

  factory StudioState.initial() {
    return StudioState(
      tracks: TrackModel.defaultTracks(),
    );
  }
}
