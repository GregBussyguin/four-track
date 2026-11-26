import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/borders.dart';
import '../../tokens/typography.dart';
import '../../tokens/spacings.dart';

/// Mechanical / LCD 4-digit tape counter with dedicated tactile RESET button.
class FtTapeCounter extends StatelessWidget {
  const FtTapeCounter({
    super.key,
    required this.counterValue,
    required this.onReset,
    this.label = 'TAPE COUNTER',
  });

  final int counterValue;
  final VoidCallback onReset;
  final String label;

  @override
  Widget build(BuildContext context) {
    // Format to 4 digits (e.g. 0000, 0142)
    final digits = counterValue.clamp(0, 9999).toString().padLeft(4, '0');

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: FtTypography.scaleLabelMuted),
        const SizedBox(height: 3),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 4-digit mechanical display
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: FtColors.lcdBackground,
                borderRadius: BorderRadius.circular(FtRadius.sharp),
                border: Border.all(color: FtColors.chassisBorder, width: 1.2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x66000000),
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < digits.length; i++) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: const BoxDecoration(
                        border: Border(
                          right: BorderSide(
                            color: Color(0x2200FFC2),
                            width: 0.5,
                          ),
                        ),
                      ),
                      child: Text(
                        digits[i],
                        style: FtTypography.tapeCounter,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: FtSpacing.xs),
            // Physical RESET push button
            GestureDetector(
              onTap: onReset,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E333D),
                  borderRadius: BorderRadius.circular(FtRadius.sharp),
                  border: Border.all(color: const Color(0xFF4A5160), width: 1.0),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x44000000),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: const Text(
                  'RESET',
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: FtColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
