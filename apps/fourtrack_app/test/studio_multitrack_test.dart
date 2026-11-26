import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fourtrack_ds/fourtrack_ds.dart';
import 'package:fourtrack_app/features/studio/models/studio_state.dart';
import 'package:fourtrack_app/features/studio/models/track_model.dart';
import 'package:fourtrack_app/features/studio/providers/studio_notifier.dart';
import 'package:fourtrack_app/features/studio/services/audio_engine.dart';

class FakeAudioEngine implements FourTrackAudioEngine {
  double lastPlaybackRate = 1.0;
  Map<int, double>? lastGains;
  Duration? lastSeekPosition;
  int? lastRecordingTrackId;
  Map<int, String?> lastTrackFiles = {};
  String? tempRecordingFile;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> playMetronomeTick({bool isAccent = false}) async {}

  @override
  Future<bool> requestMicPermission() async => true;

  @override
  Future<bool> hasMicPermission() async => true;

  @override
  Future<String?> startRecording({
    required int trackId,
    required void Function(double inputAmplitude) onAmplitudeUpdate,
  }) async {
    lastRecordingTrackId = trackId;
    return tempRecordingFile ?? '/fake/path/$trackId.m4a';
  }

  @override
  Future<String?> stopRecording() async => tempRecordingFile ?? '/fake/path/rec.m4a';

  @override
  Future<void> playTracks({
    required Map<int, String?> trackFiles,
    required Map<int, double> volumes,
    required Map<int, double> pans,
    required Map<int, bool> mutes,
    required Map<int, bool> solos,
    required double masterVolume,
    required Duration position,
    double playbackRate = 1.0,
    Map<int, double>? gains,
    int? recordingTrackId,
  }) async {
    lastPlaybackRate = playbackRate;
    lastGains = gains;
    lastTrackFiles = Map.from(trackFiles);
    lastRecordingTrackId = recordingTrackId;
  }

  @override
  void updateMixerParams({
    required Map<int, double> volumes,
    required Map<int, double> pans,
    required Map<int, bool> mutes,
    required Map<int, bool> solos,
    required double masterVolume,
    Map<int, double>? gains,
  }) {
    lastGains = gains;
  }

  @override
  void setPlaybackRate(double rate) {
    lastPlaybackRate = rate;
  }

  @override
  Future<void> pauseAll() async {}

  @override
  Future<void> stopAll() async {}

  @override
  Future<void> seekAll(Duration position) async {
    lastSeekPosition = position;
  }

  @override
  void dispose() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Studio Multitrack & Playback State Transitions', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: [
          audioEngineProvider.overrideWithValue(FakeAudioEngine()),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('Initial studio state has 4 tracks with all tracks disarmed initially', () {
      final state = container.read(studioProvider);
      expect(state.tracks.length, 4);
      expect(state.tracks[0].isArmed, isFalse);
      expect(state.tracks[1].isArmed, isFalse);
      expect(state.tracks[2].isArmed, isFalse);
      expect(state.tracks[3].isArmed, isFalse);
      expect(state.transportStatus, TransportStatus.stopped);
    });

    test('Toggling arm on Track 2 arms Track 2 exclusively (single-mic recording)', () {
      final notifier = container.read(studioProvider.notifier);

      // Arm track 1 first
      notifier.toggleTrackArm(1);
      var state = container.read(studioProvider);
      expect(state.tracks[0].isArmed, isTrue);

      // Arm track 2
      notifier.toggleTrackArm(2);

      state = container.read(studioProvider);
      expect(state.tracks[0].isArmed, isFalse, reason: 'Track 1 must be disarmed');
      expect(state.tracks[1].isArmed, isTrue, reason: 'Track 2 must be armed');
      expect(state.tracks[1].inputSource, TrackInputSource.mic);
      expect(state.tracks[2].isArmed, isFalse);
      expect(state.tracks[3].isArmed, isFalse);

      // Arm track 3
      notifier.toggleTrackArm(3);
      state = container.read(studioProvider);
      expect(state.tracks[0].isArmed, isFalse);
      expect(state.tracks[1].isArmed, isFalse, reason: 'Track 2 must be disarmed');
      expect(state.tracks[2].isArmed, isTrue, reason: 'Track 3 must be armed');

      // Toggling armed track 3 again disarms it
      notifier.toggleTrackArm(3);
      state = container.read(studioProvider);
      expect(state.tracks[2].isArmed, isFalse);
    });

    test('Mixer mute, solo, and volume controls work independently across channels', () {
      final notifier = container.read(studioProvider.notifier);

      notifier.setTrackVolume(1, 0.9);
      notifier.setTrackVolume(2, 0.4);
      notifier.toggleTrackMute(1);
      notifier.toggleTrackSolo(3);

      final state = container.read(studioProvider);
      expect(state.tracks[0].volume, 0.9);
      expect(state.tracks[0].isMuted, isTrue);
      expect(state.tracks[1].volume, 0.4);
      expect(state.tracks[1].isMuted, isFalse);
      expect(state.tracks[2].isSolo, isTrue);
    });

    test('maxRecordedDurationSeconds computes the longest recorded track', () {
      final state = StudioState(
        tracks: [
          const TrackModel(
            id: 1,
            name: 'TRACK 1',
            accentColor: FtColors.track1,
            hasRecording: true,
            durationSeconds: 12.5,
          ),
          const TrackModel(
            id: 2,
            name: 'TRACK 2',
            accentColor: FtColors.track2,
            hasRecording: true,
            durationSeconds: 24.0,
          ),
          const TrackModel(
            id: 3,
            name: 'TRACK 3',
            accentColor: FtColors.track3,
            hasRecording: false,
            durationSeconds: 0.0,
          ),
          const TrackModel(
            id: 4,
            name: 'TRACK 4',
            accentColor: FtColors.track4,
            hasRecording: false,
            durationSeconds: 0.0,
          ),
        ],
      );

      expect(state.maxRecordedDurationSeconds, 24.0);
    });

    test('returnToZero resets position, tape counter, and progress', () async {
      final notifier = container.read(studioProvider.notifier);

      await notifier.returnToZero();

      final state = container.read(studioProvider);
      expect(state.currentPositionSeconds, 0.0);
      expect(state.playbackProgress, 0.0);
      expect(state.tapeCounter, 0);
      expect(state.transportStatus, TransportStatus.stopped);
    });

    test('Pitch varispeed adjusts playback rate and informs audio engine', () {
      final fakeEngine = FakeAudioEngine();
      final testContainer = ProviderContainer(
        overrides: [audioEngineProvider.overrideWithValue(fakeEngine)],
      );
      addTearDown(testContainer.dispose);

      final notifier = testContainer.read(studioProvider.notifier);

      // Default initial state is High speed (1.5x) with pitch 0.0
      expect(notifier.effectivePlaybackRate, 1.5);

      // Switch to Normal speed (1X) with pitch 0.0
      notifier.setTapeSpeed(FtTapeSpeed.normal);
      expect(notifier.effectivePlaybackRate, 1.0);
      expect(fakeEngine.lastPlaybackRate, 1.0);

      // Pitch +1.0 on Normal speed (varispeed +15%)
      notifier.setPitchVarispeed(1.0);
      expect(notifier.effectivePlaybackRate, closeTo(1.15, 0.001));
      expect(fakeEngine.lastPlaybackRate, closeTo(1.15, 0.001));

      // Pitch -1.0 on Normal speed (varispeed -15%)
      notifier.setPitchVarispeed(-1.0);
      expect(notifier.effectivePlaybackRate, closeTo(0.85, 0.001));
      expect(fakeEngine.lastPlaybackRate, closeTo(0.85, 0.001));

      // 2X Tape Speed (High speed = 1.5x base)
      notifier.setTapeSpeed(FtTapeSpeed.high);
      notifier.setPitchVarispeed(0.0);
      expect(notifier.effectivePlaybackRate, closeTo(1.5, 0.001));
      expect(fakeEngine.lastPlaybackRate, closeTo(1.5, 0.001));
    });

    test('Track gain (TRIM) updates mixer and passes to audio engine', () {
      final fakeEngine = FakeAudioEngine();
      final testContainer = ProviderContainer(
        overrides: [audioEngineProvider.overrideWithValue(fakeEngine)],
      );
      addTearDown(testContainer.dispose);

      final notifier = testContainer.read(studioProvider.notifier);
      notifier.setTrackGain(1, 0.85);

      final state = testContainer.read(studioProvider);
      expect(state.tracks[0].gain, 0.85);
      expect(fakeEngine.lastGains?[1], 0.85);
    });

    test('seekTo clamps position and commands audio engine seekAll', () async {
      final fakeEngine = FakeAudioEngine();
      final testContainer = ProviderContainer(
        overrides: [audioEngineProvider.overrideWithValue(fakeEngine)],
      );
      addTearDown(testContainer.dispose);

      final notifier = testContainer.read(studioProvider.notifier);
      await notifier.seekTo(15.5);

      final state = testContainer.read(studioProvider);
      expect(state.currentPositionSeconds, 15.5);
      expect(fakeEngine.lastSeekPosition, const Duration(milliseconds: 15500));
    });

    test('resetCounter zeroes tape counter', () {
      final notifier = container.read(studioProvider.notifier);
      notifier.resetCounter();

      final state = container.read(studioProvider);
      expect(state.tapeCounter, 0);
    });

    test('Sequential recording across all 4 tracks works with overdubbing and auto-RTZ', () async {
      final tempDir = await Directory.systemTemp.createTemp('ft_test_');
      final tempFile = File('${tempDir.path}/test_rec.m4a');
      await tempFile.writeAsBytes(List.filled(200, 0));

      final fakeEngine = FakeAudioEngine();
      fakeEngine.tempRecordingFile = tempFile.path;

      final testContainer = ProviderContainer(
        overrides: [audioEngineProvider.overrideWithValue(fakeEngine)],
      );
      addTearDown(() async {
        testContainer.dispose();
        if (tempDir.existsSync()) {
          await tempDir.delete(recursive: true);
        }
      });

      final notifier = testContainer.read(studioProvider.notifier);

      // Disable count-in for fast deterministic test execution
      notifier.setCountInBars(0);

      // 1. Record Track 1
      await notifier.record();
      expect(testContainer.read(studioProvider).isRecording, isTrue);
      expect(fakeEngine.lastRecordingTrackId, 1);

      // Advance position simulating 5 seconds recorded
      await notifier.seekTo(5.0);
      await notifier.stop();

      var state = testContainer.read(studioProvider);
      expect(state.tracks[0].hasRecording, isTrue);
      expect(state.tracks[0].isArmed, isFalse);
      expect(state.tracks[0].inputSource, TrackInputSource.tape);
      expect(state.currentPositionSeconds, 0.0, reason: 'Must auto-RTZ after recording');

      // 2. Record Track 2 (auto-picks Track 2 since Track 1 has recording)
      await notifier.record();
      expect(fakeEngine.lastRecordingTrackId, 2);
      expect(fakeEngine.lastTrackFiles[1], isNotNull, reason: 'Track 1 file must be in playTracks overdub list');
      await notifier.seekTo(6.0);
      await notifier.stop();

      state = testContainer.read(studioProvider);
      expect(state.tracks[1].hasRecording, isTrue);
      expect(state.tracks[1].isArmed, isFalse);
      expect(state.currentPositionSeconds, 0.0);

      // 3. Record Track 3 (auto-picks Track 3 since Tracks 1 & 2 have recordings)
      await notifier.record();
      expect(fakeEngine.lastRecordingTrackId, 3);
      expect(fakeEngine.lastTrackFiles[1], isNotNull);
      expect(fakeEngine.lastTrackFiles[2], isNotNull);
      await notifier.seekTo(7.0);
      await notifier.stop();

      state = testContainer.read(studioProvider);
      expect(state.tracks[2].hasRecording, isTrue);
      expect(state.tracks[2].isArmed, isFalse);
      expect(state.currentPositionSeconds, 0.0);

      // 4. Record Track 4 (auto-picks Track 4 since Tracks 1, 2, 3 have recordings)
      await notifier.record();
      expect(fakeEngine.lastRecordingTrackId, 4);
      expect(fakeEngine.lastTrackFiles[1], isNotNull);
      expect(fakeEngine.lastTrackFiles[2], isNotNull);
      expect(fakeEngine.lastTrackFiles[3], isNotNull);
      await notifier.seekTo(8.0);
      await notifier.stop();

      state = testContainer.read(studioProvider);
      expect(state.tracks[3].hasRecording, isTrue);
      expect(state.tracks[3].isArmed, isFalse);
      expect(state.currentPositionSeconds, 0.0);

      // All 4 tracks now have recordings
      expect(state.tracks.every((t) => t.hasRecording), isTrue);

      // 5. Test manual re-arm and overdub on Track 2 specifically
      notifier.toggleTrackArm(2);
      expect(testContainer.read(studioProvider).tracks[1].isArmed, isTrue);

      await notifier.record();
      expect(fakeEngine.lastRecordingTrackId, 2, reason: 'Must record specifically on manually armed Track 2');
      expect(fakeEngine.lastTrackFiles[1], isNotNull);
      expect(fakeEngine.lastTrackFiles[3], isNotNull);
      expect(fakeEngine.lastTrackFiles[4], isNotNull);
      await notifier.stop();

      state = testContainer.read(studioProvider);
      expect(state.tracks[1].isArmed, isFalse);
      expect(state.tracks[1].hasRecording, isTrue);
    });
  });
}
