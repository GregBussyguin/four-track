import 'package:flutter/material.dart';
import 'colors.dart';

/// Clean technical and analog studio typography for fourtrack DS.
class FtTypography {
  const FtTypography._();

  static const String fontMono = 'Courier'; // Fallback to monospace family

  // Tape Counter / LCD Digital Display
  static const TextStyle tapeCounter = TextStyle(
    fontFamily: fontMono,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    letterSpacing: 3.5,
    color: FtColors.lcdText,
  );

  static const TextStyle lcdDisplay = TextStyle(
    fontFamily: fontMono,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.2,
    color: FtColors.lcdText,
  );

  // Track Numbers (Large minimalist numerals 1, 2, 3, 4)
  static const TextStyle trackHeader = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.0,
    color: FtColors.textPrimary,
  );

  // dB and Control Scale Markings
  static const TextStyle scaleLabel = TextStyle(
    fontSize: 9,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.4,
    color: FtColors.scaleMarkingActive,
  );

  static const TextStyle scaleLabelMuted = TextStyle(
    fontSize: 8,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
    color: FtColors.scaleMarking,
  );

  // Knob and Control Sub-labels (PAN, GAIN, EQ HI, EQ LOW)
  static const TextStyle controlLabel = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
    color: FtColors.textSecondary,
  );

  // Value Display (e.g. "-3.5 dB", "L32", "0 dB")
  static const TextStyle valueBadge = TextStyle(
    fontFamily: fontMono,
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: FtColors.textHighlight,
  );

  // General UI labels
  static const TextStyle buttonLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
    color: FtColors.textPrimary,
  );

  static const TextStyle sectionHeader = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.5,
    color: FtColors.textSecondary,
  );
}
