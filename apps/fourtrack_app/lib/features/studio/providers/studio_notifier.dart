import 'dart:async';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fourtrack_ds/fourtrack_ds.dart';
import '../models/studio_state.dart';
import '../models/track_model.dart';
import '../services/audio_engine.dart';

/// Global singleton provider for the real hardware audio engine
final audioEngineProvider = Provider<FourTrackAudioEngine>((ref) {
  final engine = FourTrackAudioEngine();
  ref.onDispose(engine.dispose);
  return engine;
});

/// Studio state notifier coordinating 4-track transport, mixer, and audio engine.
final studioProvider = NotifierProvider<StudioNotifier, StudioState>(StudioNotifier.new);

class StudioNotifier extends Notifier<StudioState> {
  late final FourTrackAudioEngine _audioEngine;
  Timer? _transportTimer;
  Timer? _metronomeTimer;
  Timer? _countInTimer;
  int _metronomeBeatCounter = 0;
  double _liveMicAmplitude = 0.0;
  int? _activeRecordingTrackId;
  bool _isDisposed = false;

  @override
  StudioState build() {
    _audioEngine = ref.watch(audioEngineProvider);
    // Initialize audio context eagerly in background
    _audioEngine.initialize().ignore();
    ref.onDispose(() {
      _isDisposed = true;
      _transportTimer?.cancel();
      _metronomeTimer?.cancel();
      _countInTimer?.cancel();
    });
    return StudioState.initial();
  }

  // --- Metronome & Count-In ---

  void setBpm(int bpm) {
    state = state.copyWith(bpm: bpm.clamp(40, 240));
    if (state.isMetronomeEnabled && (state.isPlaying || state.isRecording)) {
      _startMetronomeClock();
    }
  }

  void toggleMetronome() {
    final willEnable = !state.isMetronomeEnabled;
    state = state.copyWith(isMetronomeEnabled: willEnable);

    if (willEnable && (state.isPlaying || state.isRecording)) {
      _startMetronomeClock();
    } else if (!willEnable && !state.isCountingIn) {
      _metronomeTimer?.cancel();
      state = state.copyWith(isBeatActive: false);
    }
  }

  void setCountInBars(int bars) {
    state = state.copyWith(countInBars: bars.clamp(0, 2));
  }

  void _startMetronomeClock() {
    _metronomeTimer?.cancel();
    final intervalMs = (60000 / state.bpm).round();

    _metronomeTimer = Timer.periodic(Duration(milliseconds: intervalMs), (timer) async {
      _metronomeBeatCounter++;
      final isAccent = (_metronomeBeatCounter % 4) == 1;

      // Pulse visual LED
      state = state.copyWith(isBeatActive: true);
      Future.delayed(const Duration(milliseconds: 70), () {
        if (!_isDisposed) state = state.copyWith(isBeatActive: false);
      });

      // Audio click
      await _audioEngine.playMetronomeTick(isAccent: isAccent);
    });
  }

  // --- Transport Controls ---

  Future<void> play() async {
    if (state.isPlaying || state.isCountingIn) return;

    final hasAnyRecording = state.tracks.any((t) => t.hasRecording && t.audioFilePath != null);
    final maxRecorded = state.maxRecordedDurationSeconds;

    // If at or past the end of recorded audio, auto Return to Zero (rewind to start)
    var startPosition = state.currentPositionSeconds;
    if (hasAnyRecording && maxRecorded > 0 && startPosition >= (maxRecorded - 0.2)) {
      startPosition = 0.0;
      await _audioEngine.seekAll(Duration.zero);
      state = state.copyWith(
        currentPositionSeconds: 0.0,
        playbackProgress: 0.0,
        tapeCounter: 0,
      );
    }

    state = state.copyWith(
      transportStatus: TransportStatus.playing,
      currentPositionSeconds: startPosition,
    );

    if (state.isMetronomeEnabled) {
      _startMetronomeClock();
    }

    if (hasAnyRecording) {
      await _audioEngine.playTracks(
        trackFiles: {for (final t in state.tracks) t.id: t.audioFilePath},
        volumes: {for (final t in state.tracks) t.id: t.volume},
        pans: {for (final t in state.tracks) t.id: t.pan},
        gains: {for (final t in state.tracks) t.id: t.gain},
        mutes: {for (final t in state.tracks) t.id: t.isMuted},
        solos: {for (final t in state.tracks) t.id: t.isSolo},
        masterVolume: state.masterVolume,
        position: Duration(milliseconds: (startPosition * 1000).round()),
        playbackRate: effectivePlaybackRate,
      );
    }

    _startTransportLoop();
  }

  Future<void> record() async {
    if (state.isRecording || state.isCountingIn) return;

    final maxRecorded = state.maxRecordedDurationSeconds;
    // If tape head is at the end of previous recordings, auto rewind to 0 for synchronized overdubbing
    if (maxRecorded > 0 && state.currentPositionSeconds >= (maxRecorded - 0.2)) {
      state = state.copyWith(
        currentPositionSeconds: 0.0,
        playbackProgress: 0.0,
        tapeCounter: 0,
      );
      await _audioEngine.seekAll(Duration.zero);
    }

    // Check count-in
    if (state.countInBars > 0) {
      await _executeCountIn();
      return;
    }

    await _startActualRecording();
  }

  Future<void> _executeCountIn() async {
    final totalBeats = state.countInBars * 4;
    final intervalMs = (60000 / state.bpm).round();

    state = state.copyWith(
      isCountingIn: true,
      countInRemaining: totalBeats,
      transportStatus: TransportStatus.stopped,
    );

    var currentBeat = totalBeats;
    _countInTimer?.cancel();

    // Trigger immediate first beat click & visual
    final isFirstAccent = (currentBeat % 4) == 0;
    await _audioEngine.playMetronomeTick(isAccent: isFirstAccent);
    state = state.copyWith(isBeatActive: true);
    Future.delayed(const Duration(milliseconds: 70), () {
      if (!_isDisposed) state = state.copyWith(isBeatActive: false);
    });

    _countInTimer = Timer.periodic(Duration(milliseconds: intervalMs), (timer) async {
      currentBeat--;
      if (currentBeat <= 0) {
        timer.cancel();
        state = state.copyWith(isCountingIn: false, countInRemaining: 0);
        await _startActualRecording();
      } else {
        final isAccent = (currentBeat % 4) == 0;
        await _audioEngine.playMetronomeTick(isAccent: isAccent);
        state = state.copyWith(
          countInRemaining: currentBeat,
          isBeatActive: true,
        );
        Future.delayed(const Duration(milliseconds: 70), () {
          if (!_isDisposed) state = state.copyWith(isBeatActive: false);
        });
      }
    });
  }

  Future<void> _startActualRecording() async {
    var currentTracks = state.tracks;
    // Find armed track
    TrackModel? armedTrack = currentTracks.where((t) => t.isArmed).firstOrNull;

    // If none armed, pick the first track without recording, or Track 1
    armedTrack ??= currentTracks.firstWhere(
      (t) => !t.hasRecording,
      orElse: () => currentTracks.first,
    );

    final targetId = armedTrack.id;
    _activeRecordingTrackId = targetId;

    // Ensure ONLY the target track is armed and set to mic input
    currentTracks = currentTracks.map((t) {
      if (t.id == targetId) {
        return t.copyWith(
          isArmed: true,
          inputSource: TrackInputSource.mic,
        );
      }
      return t.copyWith(
        isArmed: false,
        inputSource: t.hasRecording ? TrackInputSource.tape : t.inputSource,
      );
    }).toList();

    state = state.copyWith(
      tracks: currentTracks,
      transportStatus: TransportStatus.recording,
      isCountingIn: false,
    );

    if (state.isMetronomeEnabled) {
      _startMetronomeClock();
    }

    // 1. Start real physical microphone recording on the armed track
    await _audioEngine.startRecording(
      trackId: targetId,
      onAmplitudeUpdate: (amp) {
        _liveMicAmplitude = amp;
      },
    );

    // 2. Playback other previously recorded tracks simultaneously (Overdubbing)
    await _audioEngine.playTracks(
      trackFiles: {for (final t in currentTracks) t.id: t.audioFilePath},
      volumes: {for (final t in currentTracks) t.id: t.volume},
      pans: {for (final t in currentTracks) t.id: t.pan},
      gains: {for (final t in currentTracks) t.id: t.gain},
      mutes: {for (final t in currentTracks) t.id: t.isMuted},
      solos: {for (final t in currentTracks) t.id: t.isSolo},
      masterVolume: state.masterVolume,
      position: Duration(milliseconds: (state.currentPositionSeconds * 1000).round()),
      playbackRate: effectivePlaybackRate,
      recordingTrackId: targetId,
    );

    _startTransportLoop();
  }

  Future<void> pause() async {
    _countInTimer?.cancel();
    if (state.isCountingIn) {
      state = state.copyWith(isCountingIn: false, countInRemaining: 0);
      return;
    }

    if (state.isPaused) {
      await play();
    } else if (state.isPlaying || state.isRecording) {
      final isRec = state.isRecording;
      state = state.copyWith(transportStatus: TransportStatus.paused);
      _transportTimer?.cancel();
      if (!state.isMetronomeEnabled) _metronomeTimer?.cancel();

      if (isRec) {
        await _finishRecording();
      } else {
        await _audioEngine.pauseAll();
      }
      _zeroMeters();
    }
  }

  Future<void> stop() async {
    _countInTimer?.cancel();
    final wasCountingIn = state.isCountingIn;
    final wasRecording = state.isRecording;

    state = state.copyWith(
      transportStatus: TransportStatus.stopped,
      isCountingIn: false,
      countInRemaining: 0,
    );
    _transportTimer?.cancel();
    if (!state.isMetronomeEnabled) {
      _metronomeTimer?.cancel();
      state = state.copyWith(isBeatActive: false);
    }

    if (wasRecording) {
      await _finishRecording();
    } else if (!wasCountingIn) {
      await _audioEngine.stopAll();
    }
    _zeroMeters();
  }

  Future<void> _finishRecording() async {
    final recordedPath = await _audioEngine.stopRecording();
    await _audioEngine.stopAll();

    final targetTrackId = _activeRecordingTrackId ?? state.tracks.where((t) => t.isArmed).firstOrNull?.id;
    _activeRecordingTrackId = null;
    final recordedDuration = state.currentPositionSeconds;

    if (targetTrackId != null &&
        recordedPath != null &&
        File(recordedPath).existsSync() &&
        File(recordedPath).lengthSync() > 100) {
      state = state.copyWith(
        tracks: state.tracks.map((t) {
          if (t.id == targetTrackId) {
            return t.copyWith(
              audioFilePath: recordedPath,
              hasRecording: true,
              durationSeconds: recordedDuration,
              isArmed: false, // Disarm after successful recording so next track can be armed
              inputSource: TrackInputSource.tape, // Switch to tape playback mode
            );
          }
          return t;
        }).toList(),
        currentPositionSeconds: 0.0,
        playbackProgress: 0.0,
        tapeCounter: 0,
      );
      await _audioEngine.seekAll(Duration.zero);
    } else {
      // Disarm even if recording was empty
      state = state.copyWith(
        tracks: state.tracks.map((t) {
          if (t.id == targetTrackId) {
            return t.copyWith(isArmed: false);
          }
          return t;
        }).toList(),
      );
    }
  }

  Future<void> rewind() async {
    _countInTimer?.cancel();
    await _audioEngine.pauseAll();
    state = state.copyWith(
      transportStatus: TransportStatus.rewinding,
      isCountingIn: false,
    );
    _startFastTransportLoop(-1.0);
  }

  Future<void> fastForward() async {
    _countInTimer?.cancel();
    await _audioEngine.pauseAll();
    state = state.copyWith(
      transportStatus: TransportStatus.fastForwarding,
      isCountingIn: false,
    );
    _startFastTransportLoop(1.0);
  }

  Future<void> returnToZero() async {
    await stop();
    state = state.copyWith(
      currentPositionSeconds: 0.0,
      playbackProgress: 0.0,
      tapeCounter: 0,
    );
    await _audioEngine.seekAll(Duration.zero);
  }

  Future<void> seekTo(double seconds) async {
    final clamped = seconds.clamp(0.0, state.durationSeconds);
    final progress = clamped / state.durationSeconds;
    final counter = (clamped * 8.3).floor();

    state = state.copyWith(
      currentPositionSeconds: clamped,
      playbackProgress: progress,
      tapeCounter: counter,
    );

    await _audioEngine.seekAll(Duration(milliseconds: (clamped * 1000).round()));
  }

  void resetCounter() {
    state = state.copyWith(tapeCounter: 0);
  }

  // --- Track Mixer Controls ---

  void setTrackVolume(int trackId, double volume) {
    state = state.copyWith(
      tracks: state.tracks.map((t) {
        return t.id == trackId ? t.copyWith(volume: volume) : t;
      }).toList(),
    );
    _syncMixerWithAudioEngine();
  }

  void setTrackPan(int trackId, double pan) {
    state = state.copyWith(
      tracks: state.tracks.map((t) {
        return t.id == trackId ? t.copyWith(pan: pan) : t;
      }).toList(),
    );
    _syncMixerWithAudioEngine();
  }

  void setTrackGain(int trackId, double gain) {
    state = state.copyWith(
      tracks: state.tracks.map((t) {
        return t.id == trackId ? t.copyWith(gain: gain) : t;
      }).toList(),
    );
    _syncMixerWithAudioEngine();
  }

  void setTrackEqHigh(int trackId, double eqHigh) {
    state = state.copyWith(
      tracks: state.tracks.map((t) {
        return t.id == trackId ? t.copyWith(eqHigh: eqHigh) : t;
      }).toList(),
    );
  }

  void setTrackEqLow(int trackId, double eqLow) {
    state = state.copyWith(
      tracks: state.tracks.map((t) {
        return t.id == trackId ? t.copyWith(eqLow: eqLow) : t;
      }).toList(),
    );
  }

  void toggleTrackMute(int trackId) {
    state = state.copyWith(
      tracks: state.tracks.map((t) {
        return t.id == trackId ? t.copyWith(isMuted: !t.isMuted) : t;
      }).toList(),
    );
    _syncMixerWithAudioEngine();
  }

  void toggleTrackSolo(int trackId) {
    state = state.copyWith(
      tracks: state.tracks.map((t) {
        return t.id == trackId ? t.copyWith(isSolo: !t.isSolo) : t;
      }).toList(),
    );
    _syncMixerWithAudioEngine();
  }

  void toggleTrackArm(int trackId) {
    state = state.copyWith(
      tracks: state.tracks.map((t) {
        if (t.id == trackId) {
          final willArm = !t.isArmed;
          return t.copyWith(
            isArmed: willArm,
            inputSource: willArm ? TrackInputSource.mic : (t.hasRecording ? TrackInputSource.tape : TrackInputSource.mic),
          );
        } else {
          // Disarm other tracks so only 1 track records from the mic at a time
          return t.copyWith(
            isArmed: false,
            inputSource: t.hasRecording ? TrackInputSource.tape : t.inputSource,
          );
        }
      }).toList(),
    );
  }

  void setTrackInputSource(int trackId, TrackInputSource source) {
    state = state.copyWith(
      tracks: state.tracks.map((t) {
        return t.id == trackId ? t.copyWith(inputSource: source) : t;
      }).toList(),
    );
  }

  void renameTrack(int trackId, String newName) {
    state = state.copyWith(
      tracks: state.tracks.map((t) {
        return t.id == trackId ? t.copyWith(name: newName) : t;
      }).toList(),
    );
  }

  void setMasterVolume(double volume) {
    state = state.copyWith(masterVolume: volume);
    _syncMixerWithAudioEngine();
  }

  double get effectivePlaybackRate {
    final baseSpeed = state.tapeSpeed == FtTapeSpeed.high ? 1.5 : 1.0;
    final varispeedFactor = 1.0 + (state.pitchVarispeed * 0.15);
    return (baseSpeed * varispeedFactor).clamp(0.5, 2.0);
  }

  void setTapeSpeed(FtTapeSpeed speed) {
    state = state.copyWith(tapeSpeed: speed);
    _audioEngine.setPlaybackRate(effectivePlaybackRate);
  }

  void setPitchVarispeed(double pitch) {
    state = state.copyWith(pitchVarispeed: pitch.clamp(-1.0, 1.0));
    _audioEngine.setPlaybackRate(effectivePlaybackRate);
  }

  void setHeadphoneVolume(double vol) {
    state = state.copyWith(headphoneVolume: vol);
  }

  void setProjectName(String name) {
    state = state.copyWith(projectName: name);
  }

  void newBlankTape() {
    stop();
    state = StudioState.initial();
  }

  void loadDemoSession() {
    stop();
    state = StudioState.initial();
  }

  void _syncMixerWithAudioEngine() {
    _audioEngine.updateMixerParams(
      volumes: {for (final t in state.tracks) t.id: t.volume},
      pans: {for (final t in state.tracks) t.id: t.pan},
      gains: {for (final t in state.tracks) t.id: t.gain},
      mutes: {for (final t in state.tracks) t.id: t.isMuted},
      solos: {for (final t in state.tracks) t.id: t.isSolo},
      masterVolume: state.masterVolume,
    );
  }

  // --- Transport Ticker & Live Metering ---

  void _startTransportLoop() {
    _transportTimer?.cancel();
    const tickDuration = Duration(milliseconds: 50);

    _transportTimer = Timer.periodic(tickDuration, (timer) async {
      if (!state.isPlaying && !state.isRecording) {
        timer.cancel();
        return;
      }

      final deltaSec = 0.05 * effectivePlaybackRate;

      final newPos = state.currentPositionSeconds + deltaSec;

      // When playing (not recording), auto-stop when all recorded audio ends
      final hasAnyRecording = state.tracks.any((t) => t.hasRecording);
      final maxRecorded = state.maxRecordedDurationSeconds;
      if (state.isPlaying && hasAnyRecording && maxRecorded > 0 && newPos >= maxRecorded) {
        await stop();
        // Return to zero so user can press play again immediately
        state = state.copyWith(
          currentPositionSeconds: 0.0,
          playbackProgress: 0.0,
          tapeCounter: 0,
        );
        return;
      }

      if (newPos >= state.durationSeconds) {
        await stop();
        return;
      }

      final progress = newPos / state.durationSeconds;
      final newCounter = (newPos * 8.3).floor();

      // Update VU meters from live microphone amplitude or track playback
      final hasSolo = state.tracks.any((t) => t.isSolo);
      var sumLeft = 0.0;
      var sumRight = 0.0;

      final updatedTracks = state.tracks.map((track) {
        final isAudible = hasSolo ? track.isSolo : !track.isMuted;
        if (!isAudible) {
          return track.copyWith(vuLevel: 0.0);
        }

        var trackLevel = 0.0;

        // If recording or monitoring on this armed track, use REAL MIC amplitude
        if (track.isArmed && track.inputSource == TrackInputSource.mic) {
          // Multiply mic amplitude by input TRIM pre-amp and track volume
          trackLevel = (_liveMicAmplitude * (track.gain * 1.5) * track.volume).clamp(0.0, 1.0);
        } else if (track.hasRecording) {
          // Playback track level simulation / envelope with trim gain & EQ response
          final trimMultiplier = (track.gain * 2.0).clamp(0.0, 2.0);
          final eqBoost = (1.0 + (track.eqHigh * 0.15) + (track.eqLow * 0.15)).clamp(0.1, 1.5);
          trackLevel = (0.65 * track.volume * trimMultiplier * eqBoost).clamp(0.0, 1.0);
        }

        // Add real live waveform sample during recording
        var waves = track.waveformData;
        if (state.isRecording && track.isArmed) {
          waves = List<double>.from(waves)..add(trackLevel);
          if (waves.length > 80) waves = waves.sublist(waves.length - 80);
        }

        final panL = ((1.0 - track.pan) / 2.0).clamp(0.0, 1.0);
        final panR = ((1.0 + track.pan) / 2.0).clamp(0.0, 1.0);

        sumLeft += trackLevel * panL;
        sumRight += trackLevel * panR;

        return track.copyWith(
          vuLevel: trackLevel,
          waveformData: waves,
        );
      }).toList();

      final masterLeft = (sumLeft * 0.5 * state.masterVolume).clamp(0.0, 1.0);
      final masterRight = (sumRight * 0.5 * state.masterVolume).clamp(0.0, 1.0);

      state = state.copyWith(
        tracks: updatedTracks,
        currentPositionSeconds: newPos,
        playbackProgress: progress,
        tapeCounter: newCounter,
        masterVuLeft: masterLeft,
        masterVuRight: masterRight,
      );
    });
  }

  void _startFastTransportLoop(double direction) {
    _transportTimer?.cancel();
    _zeroMeters();

    const tickDuration = Duration(milliseconds: 50);
    _transportTimer = Timer.periodic(tickDuration, (timer) {
      if (!state.isRewinding && !state.isFastForwarding) {
        timer.cancel();
        return;
      }

      final deltaSec = 0.5 * direction;
      var newPos = state.currentPositionSeconds + deltaSec;

      if (newPos <= 0.0) {
        newPos = 0.0;
        stop();
      } else if (newPos >= state.durationSeconds) {
        newPos = state.durationSeconds;
        stop();
      }

      final progress = newPos / state.durationSeconds;
      final newCounter = (newPos * 8.3).floor();

      state = state.copyWith(
        currentPositionSeconds: newPos,
        playbackProgress: progress,
        tapeCounter: newCounter,
      );
    });
  }

  void _zeroMeters() {
    state = state.copyWith(
      masterVuLeft: 0.0,
      masterVuRight: 0.0,
      tracks: state.tracks.map((t) => t.copyWith(vuLevel: 0.0)).toList(),
    );
  }
}
