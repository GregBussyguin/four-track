import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/borders.dart';

/// Minimalist backlit LCD status display matrix.
class FtLcdScreen extends StatelessWidget {
  const FtLcdScreen({
    super.key,
    required this.projectName,
    required this.timecode,
    required this.isRecording,
    required this.statusMessage,
    required this.tapeSpeed,
    this.sampleRate = '24-BIT / 48kHz',
    this.width = 240.0,
  });

  final String projectName;
  final String timecode;
  final bool isRecording;
  final String statusMessage;
  final String tapeSpeed;
  final String sampleRate;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: FtColors.lcdBackground,
        borderRadius: BorderRadius.circular(FtRadius.sharp),
        border: Border.all(color: const Color(0xFF1B231D), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Row 1: Project Name & REC indicator dot
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  projectName.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: FtColors.lcdText,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isRecording ? FtColors.recActive : Colors.transparent,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isRecording ? 'REC' : 'STBY',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      color: isRecording ? FtColors.recActive : FtColors.lcdTextDim,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 3),

          // Row 2: Timecode Large LCD Digits
          Text(
            timecode,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: FtColors.lcdText,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 3),

          // Row 3: Status info & Tape speed
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  statusMessage,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    color: FtColors.lcdTextDim,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                tapeSpeed,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  color: FtColors.lcdTextDim,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
