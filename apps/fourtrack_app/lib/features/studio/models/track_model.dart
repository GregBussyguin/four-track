import 'package:flutter/material.dart';
import 'package:fourtrack_ds/fourtrack_ds.dart';

enum TrackInputSource {
  mic, // Phone microphone or external plugged device (Line In)
  tape, // Recorded tape audio track
}

/// Domain model representing a single track in the 4-track recorder.
class TrackModel {
  const TrackModel({
    required this.id,
    required this.name,
    required this.accentColor,
    this.volume = 0.75, // Unity gain (0 dB)
    this.pan = 0.0, // Center
    this.gain = 0.5, // 12 o'clock
    this.eqHigh = 0.0, // Flat
    this.eqLow = 0.0, // Flat
    this.isMuted = false,
    this.isSolo = false,
    this.isArmed = false,
    this.inputSource = TrackInputSource.mic,
    this.audioFilePath,
    this.vuLevel = 0.0,
    this.waveformData = const [],
    this.hasRecording = false,
    this.durationSeconds = 0.0,
  });

  final int id; // 1, 2, 3, 4
  final String name;
  final Color accentColor;
  final double volume; // 0.0 to 1.0
  final double pan; // -1.0 to 1.0
  final double gain; // 0.0 to 1.0
  final double eqHigh; // -1.0 to 1.0
  final double eqLow; // -1.0 to 1.0
  final bool isMuted;
  final bool isSolo;
  final bool isArmed;
  final TrackInputSource inputSource;
  final String? audioFilePath;
  final double vuLevel; // 0.0 to 1.0
  final List<double> waveformData;
  final bool hasRecording;
  final double durationSeconds;

  TrackModel copyWith({
    int? id,
    String? name,
    Color? accentColor,
    double? volume,
    double? pan,
    double? gain,
    double? eqHigh,
    double? eqLow,
    bool? isMuted,
    bool? isSolo,
    bool? isArmed,
    TrackInputSource? inputSource,
    String? audioFilePath,
    double? vuLevel,
    List<double>? waveformData,
    bool? hasRecording,
    double? durationSeconds,
  }) {
    return TrackModel(
      id: id ?? this.id,
      name: name ?? this.name,
      accentColor: accentColor ?? this.accentColor,
      volume: volume ?? this.volume,
      pan: pan ?? this.pan,
      gain: gain ?? this.gain,
      eqHigh: eqHigh ?? this.eqHigh,
      eqLow: eqLow ?? this.eqLow,
      isMuted: isMuted ?? this.isMuted,
      isSolo: isSolo ?? this.isSolo,
      isArmed: isArmed ?? this.isArmed,
      inputSource: inputSource ?? this.inputSource,
      audioFilePath: audioFilePath ?? this.audioFilePath,
      vuLevel: vuLevel ?? this.vuLevel,
      waveformData: waveformData ?? this.waveformData,
      hasRecording: hasRecording ?? this.hasRecording,
      durationSeconds: durationSeconds ?? this.durationSeconds,
    );
  }

  static List<TrackModel> defaultTracks() {
    return [
      const TrackModel(
        id: 1,
        name: 'TRACK 1',
        accentColor: FtColors.track1,
        hasRecording: false,
        waveformData: [],
      ),
      const TrackModel(
        id: 2,
        name: 'TRACK 2',
        accentColor: FtColors.track2,
        hasRecording: false,
        waveformData: [],
      ),
      const TrackModel(
        id: 3,
        name: 'TRACK 3',
        accentColor: FtColors.track3,
        hasRecording: false,
        waveformData: [],
      ),
      const TrackModel(
        id: 4,
        name: 'TRACK 4',
        accentColor: FtColors.track4,
        hasRecording: false,
        waveformData: [],
      ),
    ];
  }
}
