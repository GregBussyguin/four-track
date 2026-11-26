import 'package:flutter/material.dart';
import '../../tokens/colors.dart';

/// Blueprint track header box with track number [ 1 ] and input name [ IN 1 ].
class FtTrackBadge extends StatelessWidget {
  const FtTrackBadge({
    super.key,
    required this.trackNumber,
    required this.accentColor,
    this.isArmed = false,
    this.onArmToggle,
    this.onInputToggle,
    this.trackName,
    this.inputLabel = 'IN',
  });

  final int trackNumber;
  final Color accentColor;
  final bool isArmed;
  final VoidCallback? onArmToggle;
  final VoidCallback? onInputToggle;
  final String? trackName;
  final String inputLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: FtColors.creamPanel,
        borderRadius: BorderRadius.circular(1),
        border: Border.all(color: FtColors.chassisBorder, width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Track Number Box (Solid filled if armed)
          GestureDetector(
            onTap: onArmToggle,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: isArmed ? FtColors.recActive : FtColors.chassisBorder,
                border: const Border(
                  right: BorderSide(color: FtColors.chassisBorder, width: 1.0),
                ),
              ),
              child: Text(
                '$trackNumber',
                style: const TextStyle(
                  fontFamily: 'Courier',
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          // Input Source Name (Tappable to toggle IN/TAPE)
          GestureDetector(
            onTap: onInputToggle ?? onArmToggle,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              child: Text(
                '$inputLabel$trackNumber',
                style: const TextStyle(
                  fontFamily: 'Courier',
                  fontSize: 8.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: FtColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
