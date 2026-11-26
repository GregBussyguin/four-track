import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../knob/ft_knob.dart';
import '../buttons/ft_toggle_switch.dart';

/// Minimalist Blueprint Metronome and Count-In control module in warm beige paper.
class FtMetronomeCard extends StatelessWidget {
  const FtMetronomeCard({
    super.key,
    required this.bpm,
    required this.isEnabled,
    required this.countInBars, // 0 = Off, 1 = 1 Bar, 2 = 2 Bars
    required this.isBeatActive,
    required this.onBpmChanged,
    required this.onToggleEnabled,
    required this.onCountInChanged,
  });

  final int bpm;
  final bool isEnabled;
  final int countInBars;
  final bool isBeatActive;
  final ValueChanged<int> onBpmChanged;
  final VoidCallback onToggleEnabled;
  final ValueChanged<int> onCountInChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: FtColors.channelBackground,
        borderRadius: BorderRadius.circular(1),
        border: Border.all(color: FtColors.chassisBorder, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Header: Title + Beat Pulse + ON/OFF
          Row(
            children: [
              // Beat Pulse Box
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: (isEnabled && isBeatActive)
                      ? FtColors.recActive
                      : FtColors.creamPanelDark,
                  borderRadius: BorderRadius.circular(1),
                  border: Border.all(color: FtColors.chassisBorder, width: 0.8),
                ),
              ),
              const SizedBox(width: 5),
              const Text(
                'METRONOME',
                style: TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w900,
                  color: FtColors.textPrimary,
                  letterSpacing: 0.8,
                ),
              ),
              const Spacer(),
              // ON / OFF Toggle
              GestureDetector(
                onTap: onToggleEnabled,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: isEnabled ? FtColors.chassisBorder : FtColors.creamPanel,
                    borderRadius: BorderRadius.circular(1),
                    border: Border.all(color: FtColors.chassisBorder, width: 1.0),
                  ),
                  child: Text(
                    isEnabled ? 'ON' : 'OFF',
                    style: TextStyle(
                      fontFamily: 'Courier',
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      color: isEnabled ? Colors.white : FtColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),

          // BPM Display & Controls
          Row(
            children: [
              // BPM Technical Box
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: FtColors.lcdBackground,
                  borderRadius: BorderRadius.circular(1),
                  border: Border.all(color: FtColors.chassisBorder, width: 1.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'BPM',
                      style: TextStyle(
                        fontSize: 7,
                        fontWeight: FontWeight.w700,
                        color: FtColors.textMuted,
                      ),
                    ),
                    Text(
                      '$bpm',
                      style: const TextStyle(
                        fontFamily: 'Courier',
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: FtColors.textPrimary,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),

              // Stepper buttons (- / +)
              Column(
                children: [
                  _buildStepBtn('+', () => onBpmChanged((bpm + 1).clamp(40, 240))),
                  const SizedBox(height: 2),
                  _buildStepBtn('-', () => onBpmChanged((bpm - 1).clamp(40, 240))),
                ],
              ),
              const Spacer(),

              // Tempo Rotary Knob
              FtKnob(
                value: ((bpm - 40) / 200.0).clamp(0.0, 1.0),
                onChanged: (v) {
                  final newBpm = (40 + (v * 200)).round();
                  onBpmChanged(newBpm);
                },
                type: FtKnobType.continuous,
                size: 22,
                label: 'TEMPO',
                showValueBadge: false,
              ),
            ],
          ),
          const SizedBox(height: 4),

          // Count-In Selector
          Row(
            children: [
              const Text(
                'COUNT-IN:',
                style: TextStyle(
                  fontSize: 7.5,
                  fontWeight: FontWeight.w800,
                  color: FtColors.textSecondary,
                  letterSpacing: 0.4,
                ),
              ),
              const Spacer(),
              FtToggleSwitch<int>(
                options: const [0, 1, 2],
                selected: countInBars,
                labelBuilder: (bars) {
                  if (bars == 0) return 'OFF';
                  if (bars == 1) return '1 BAR';
                  return '2 BARS';
                },
                onChanged: onCountInChanged,
                accentColor: FtColors.chassisBorder,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepBtn(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 20,
        height: 12,
        decoration: BoxDecoration(
          color: FtColors.creamPanel,
          borderRadius: BorderRadius.circular(1),
          border: Border.all(color: FtColors.chassisBorder, width: 0.8),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            color: FtColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
