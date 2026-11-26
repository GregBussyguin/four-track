import 'package:flutter/material.dart';
import 'colors.dart';

class FtRadius {
  const FtRadius._();

  static const double sharp = 2.0;
  static const double sm = 4.0;
  static const double md = 8.0;
  static const double lg = 12.0;
  static const double round = 999.0;
}

class FtBorder {
  const FtBorder._();

  static Border get chassis => Border.all(
        color: FtColors.chassisBorder,
        width: 1.0,
      );

  static Border get chassisSubtle => Border.all(
        color: FtColors.chassisBorderSubtle,
        width: 1.0,
      );

  static Border get channelStrip => const Border(
        right: BorderSide(color: FtColors.channelStripDivider, width: 1.5),
        left: BorderSide(color: FtColors.chassisBorderSubtle, width: 0.5),
      );

  static Border get recessWell => Border.all(
        color: Colors.black.withValues(alpha: 0.6),
        width: 1.5,
      );
}
