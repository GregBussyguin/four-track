import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

/// Real Hardware Audio Engine managing microphone capture, metronome click synthesis,
/// and 4-track synchronized playback.
class FourTrackAudioEngine {
  FourTrackAudioEngine();

  final AudioRecorder _recorder = AudioRecorder();
  final Map<int, AudioPlayer> _players = {
    1: AudioPlayer(playerId: 'ft_track_1'),
    2: AudioPlayer(playerId: 'ft_track_2'),
    3: AudioPlayer(playerId: 'ft_track_3'),
    4: AudioPlayer(playerId: 'ft_track_4'),
  };
  final AudioPlayer _metronomePlayer = AudioPlayer(playerId: 'ft_metronome');

  String? _activeRecordingPath;
  Timer? _amplitudeTimer;

  bool _isInitialized = false;
  String? _hiClickPath;
  String? _loClickPath;

  Future<void> initialize() async {
    if (_isInitialized) return;

    // 1. Configure global AudioContext for multi-track simultaneous playback
    // and mic recording without ducking, pausing, or stealing focus.
    await AudioPlayer.global.setAudioContext(
      AudioContext(
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playAndRecord,
          options: {
            AVAudioSessionOptions.defaultToSpeaker,
            AVAudioSessionOptions.allowBluetooth,
            AVAudioSessionOptions.allowBluetoothA2DP,
            AVAudioSessionOptions.mixWithOthers,
          },
        ),
        android: const AudioContextAndroid(
          isSpeakerphoneOn: true,
          stayAwake: true,
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.media,
          audioFocus: AndroidAudioFocus.none,
        ),
      ),
    );

    // 2. Synthesize in-memory PCM WAV clicks for zero-latency OP-1 metronome
    final tempDir = await getTemporaryDirectory();
    final hiClickFile = File('${tempDir.path}/ft_click_hi.wav');
    final loClickFile = File('${tempDir.path}/ft_click_lo.wav');

    final highClickWav = _generateClickWav(frequencyHz: 1600.0, durationMs: 25);
    final lowClickWav = _generateClickWav(frequencyHz: 880.0, durationMs: 25);

    await hiClickFile.writeAsBytes(highClickWav);
    await loClickFile.writeAsBytes(lowClickWav);
    _hiClickPath = hiClickFile.path;
    _loClickPath = loClickFile.path;

    // 3. Configure audio players
    for (final player in _players.values) {
      await player.setReleaseMode(ReleaseMode.stop);
    }
    await _metronomePlayer.setReleaseMode(ReleaseMode.stop);
    await _metronomePlayer.setVolume(0.85);

    _isInitialized = true;
  }

  /// Play an analog-style click sound for metronome / count-in
  Future<void> playMetronomeTick({bool isAccent = false}) async {
    try {
      if (!_isInitialized) await initialize();
      final path = isAccent ? _hiClickPath : _loClickPath;
      if (path != null) {
        await _metronomePlayer.stop();
        await _metronomePlayer.play(
          DeviceFileSource(path),
          mode: PlayerMode.lowLatency,
        );
      }
    } catch (_) {
      // Non-critical audio click
    }
  }

  /// Request microphone permission from user
  Future<bool> requestMicPermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  /// Check if microphone permission is granted
  Future<bool> hasMicPermission() async {
    return await _recorder.hasPermission();
  }

  /// Start recording on an armed track from the device microphone
  Future<String?> startRecording({
    required int trackId,
    required void Function(double inputAmplitude) onAmplitudeUpdate,
  }) async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      final granted = await requestMicPermission();
      if (!granted) return null;
    }

    if (await _recorder.isRecording()) {
      try {
        await _recorder.stop();
      } catch (_) {}
    }

    final docDir = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final filePath = '${docDir.path}/fourtrack_${trackId}_$timestamp.m4a';

    _activeRecordingPath = filePath;

    // Start native microphone recorder without pausing/ducking on concurrent multi-track playback
    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 192000,
        sampleRate: 44100,
        numChannels: 1,
        audioInterruption: AudioInterruptionMode.none,
        androidConfig: AndroidRecordConfig(
          muteAudio: false,
          audioSource: AndroidAudioSource.mic,
        ),
      ),
      path: filePath,
    );

    // Live amplitude meter ticker (50ms / 20fps)
    _amplitudeTimer?.cancel();
    _amplitudeTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) async {
      try {
        final amplitude = await _recorder.getAmplitude();
        final currentDb = amplitude.current;
        var linearLevel = 0.0;
        if (currentDb > -60.0) {
          linearLevel = ((currentDb + 60.0) / 60.0).clamp(0.0, 1.0);
        }
        onAmplitudeUpdate(linearLevel);
      } catch (_) {}
    });

    return filePath;
  }

  /// Stop active microphone recording and return the saved audio file path
  Future<String?> stopRecording() async {
    _amplitudeTimer?.cancel();
    try {
      final path = await _recorder.stop();
      final finalPath = path ?? _activeRecordingPath;
      _activeRecordingPath = null;
      return finalPath;
    } catch (_) {}

    final fallback = _activeRecordingPath;
    _activeRecordingPath = null;
    return fallback;
  }

  double _currentPlaybackRate = 1.0;

  /// Start synchronized multi-track playback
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
    if (!_isInitialized) await initialize();

    _currentPlaybackRate = playbackRate.clamp(0.5, 2.0);
    final hasSolo = solos.values.any((s) => s);
    final futures = <Future<void>>[];

    for (var trackId = 1; trackId <= 4; trackId++) {
      // Do not play the track currently being recorded (overdubbing)
      if (trackId == recordingTrackId) {
        futures.add(_players[trackId]!.stop());
        continue;
      }

      final filePath = trackFiles[trackId];
      if (filePath == null || !File(filePath).existsSync() || File(filePath).lengthSync() == 0) {
        futures.add(_players[trackId]!.stop());
        continue;
      }

      final player = _players[trackId]!;
      final isMuted = mutes[trackId] ?? false;
      final isSolo = solos[trackId] ?? false;
      final isAudible = hasSolo ? isSolo : !isMuted;

      final rawVol = volumes[trackId] ?? 0.75;
      final trimMultiplier = gains != null ? ((gains[trackId] ?? 0.5) * 2.0).clamp(0.0, 2.0) : 1.0;
      final effectiveVol = isAudible ? (rawVol * trimMultiplier * masterVolume).clamp(0.0, 1.0) : 0.0;

      futures.add(() async {
        try {
          await player.setVolume(effectiveVol);
          await player.setBalance(pans[trackId] ?? 0.0);
          await player.setPlaybackRate(_currentPlaybackRate);

          if (position <= const Duration(milliseconds: 100)) {
            await player.play(DeviceFileSource(filePath), position: Duration.zero);
          } else {
            await player.play(DeviceFileSource(filePath), position: position);
          }
          // Re-apply rate right after start for reliable Android MediaPlayer behavior
          await player.setPlaybackRate(_currentPlaybackRate);
        } catch (_) {
          // Ignore individual player error on bad seek
        }
      }());
    }

    await Future.wait(futures);
  }

  /// Update mixer volumes, pans, and trim gain in real-time while playing
  void updateMixerParams({
    required Map<int, double> volumes,
    required Map<int, double> pans,
    required Map<int, bool> mutes,
    required Map<int, bool> solos,
    required double masterVolume,
    Map<int, double>? gains,
  }) {
    final hasSolo = solos.values.any((s) => s);

    for (var trackId = 1; trackId <= 4; trackId++) {
      final player = _players[trackId];
      if (player == null) continue;

      final isMuted = mutes[trackId] ?? false;
      final isSolo = solos[trackId] ?? false;
      final isAudible = hasSolo ? isSolo : !isMuted;
      final rawVol = volumes[trackId] ?? 0.75;
      final trimMultiplier = gains != null ? ((gains[trackId] ?? 0.5) * 2.0).clamp(0.0, 2.0) : 1.0;
      final effectiveVol = isAudible ? (rawVol * trimMultiplier * masterVolume).clamp(0.0, 1.0) : 0.0;

      player.setVolume(effectiveVol).ignore();
      player.setBalance(pans[trackId] ?? 0.0).ignore();
    }
  }

  /// Set playback rate (speed & pitch varispeed) in real-time across all 4 players
  void setPlaybackRate(double rate) {
    _currentPlaybackRate = rate.clamp(0.5, 2.0);
    for (final player in _players.values) {
      player.setPlaybackRate(_currentPlaybackRate).ignore();
    }
  }

  /// Pause all playing tracks
  Future<void> pauseAll() async {
    final futures = <Future<void>>[];
    for (final player in _players.values) {
      futures.add(player.pause());
    }
    await Future.wait(futures);
  }

  /// Stop all playing tracks
  Future<void> stopAll() async {
    _amplitudeTimer?.cancel();
    if (await _recorder.isRecording()) {
      try {
        await _recorder.stop();
      } catch (_) {}
    }
    final futures = <Future<void>>[];
    for (final player in _players.values) {
      futures.add(player.stop());
    }
    await Future.wait(futures);
  }

  /// Seek all tracks to a specific position
  Future<void> seekAll(Duration position) async {
    final futures = <Future<void>>[];
    for (final player in _players.values) {
      futures.add(player.seek(position));
    }
    await Future.wait(futures);
  }

  void dispose() {
    _amplitudeTimer?.cancel();
    _recorder.dispose();
    _metronomePlayer.dispose();
    for (final player in _players.values) {
      player.dispose();
    }
  }

  /// Generate a clean, resonant short woodblock click WAV in memory
  static Uint8List _generateClickWav({
    required double frequencyHz,
    required int durationMs,
    int sampleRate = 44100,
  }) {
    final numSamples = (sampleRate * (durationMs / 1000.0)).round();
    final dataSize = numSamples * 2; // 16-bit mono
    final totalFileSize = 44 + dataSize;
    final buffer = ByteData(totalFileSize);

    // RIFF header
    buffer.setUint8(0, 0x52); // 'R'
    buffer.setUint8(1, 0x49); // 'I'
    buffer.setUint8(2, 0x46); // 'F'
    buffer.setUint8(3, 0x46); // 'F'
    buffer.setUint32(4, totalFileSize - 8, Endian.little);
    buffer.setUint8(8, 0x57); // 'W'
    buffer.setUint8(9, 0x41); // 'A'
    buffer.setUint8(10, 0x56); // 'V'
    buffer.setUint8(11, 0x45); // 'E'

    // fmt subchunk
    buffer.setUint8(12, 0x66); // 'f'
    buffer.setUint8(13, 0x6D); // 'm'
    buffer.setUint8(14, 0x74); // 't'
    buffer.setUint8(15, 0x20); // ' '
    buffer.setUint32(16, 16, Endian.little); // Subchunk1Size
    buffer.setUint16(20, 1, Endian.little); // AudioFormat: PCM
    buffer.setUint16(22, 1, Endian.little); // NumChannels: 1 (Mono)
    buffer.setUint32(24, sampleRate, Endian.little); // SampleRate
    buffer.setUint32(28, sampleRate * 2, Endian.little); // ByteRate
    buffer.setUint16(32, 2, Endian.little); // BlockAlign
    buffer.setUint16(34, 16, Endian.little); // BitsPerSample

    // data subchunk
    buffer.setUint8(36, 0x64); // 'd'
    buffer.setUint8(37, 0x61); // 'a'
    buffer.setUint8(38, 0x74); // 't'
    buffer.setUint8(39, 0x61); // 'a'
    buffer.setUint32(40, dataSize, Endian.little);

    // PCM Samples: Sine wave with quick exponential decay envelope
    final twoPiF = 2.0 * pi * frequencyHz;
    for (var i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      final envelope = exp(-t * 80.0); // Fast percussive decay
      final sample = (sin(twoPiF * t) * envelope * 28000.0).clamp(-32767.0, 32767.0).toInt();
      buffer.setInt16(44 + (i * 2), sample, Endian.little);
    }

    return buffer.buffer.asUint8List();
  }
}
