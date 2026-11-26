import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../tokens/colors.dart';
import '../../tokens/borders.dart';

/// Minimalist animated cassette tape visualizer with rotating reels and dynamic spools.
class FtTapeDeck extends StatefulWidget {
  const FtTapeDeck({
    super.key,
    required this.isPlaying,
    required this.isRecording,
    this.isFastForwarding = false,
    this.isRewinding = false,
    this.progress = 0.0, // 0.0 (start of tape) to 1.0 (end of tape)
    this.width = 240.0,
    this.height = 130.0,
    this.tapeTitle = 'TAPE 1 - MASTER 4-TRACK',
  });

  final bool isPlaying;
  final bool isRecording;
  final bool isFastForwarding;
  final bool isRewinding;
  final double progress; // 0.0 to 1.0
  final double width;
  final double height;
  final String tapeTitle;

  @override
  State<FtTapeDeck> createState() => _FtTapeDeckState();
}

class _FtTapeDeckState extends State<FtTapeDeck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant FtTapeDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    if (widget.isRewinding) {
      _controller.duration = const Duration(milliseconds: 300);
      _controller.repeat(reverse: true);
    } else if (widget.isFastForwarding) {
      _controller.duration = const Duration(milliseconds: 300);
      _controller.repeat();
    } else if (widget.isPlaying || widget.isRecording) {
      _controller.duration = const Duration(milliseconds: 1400);
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1D1A), // Cassette dark textured shell
        borderRadius: BorderRadius.circular(FtRadius.md),
        border: Border.all(color: const Color(0xFF33312B), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x99000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Cassette Label area
          Positioned(
            top: 2,
            left: 10,
            right: 10,
            child: Container(
              height: 26,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE8E2D1), // Vintage cream label
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: const Color(0xFF3B362A), width: 1.0),
              ),
              child: Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: const BoxDecoration(
                      color: FtColors.tapeReelLabel,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'A',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      widget.tapeTitle,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: Color(0xFF26231C),
                      ),
                    ),
                  ),
                  const Text(
                    'TYPE II / CrO2',
                    style: TextStyle(
                      fontSize: 7.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF7A705E),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Cassette Clear Viewing Window with Reels
          Positioned(
            top: 34,
            left: 16,
            right: 16,
            bottom: 6,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF0C0E11),
                borderRadius: BorderRadius.circular(FtRadius.sm),
                border: Border.all(color: const Color(0xFF2D323B), width: 1.2),
              ),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final rotation = widget.isRewinding
                      ? -_controller.value * 2 * math.pi
                      : _controller.value * 2 * math.pi;

                  final p = widget.progress.clamp(0.0, 1.0);
                  // Left spool shrinks as progress goes from 0 -> 1
                  final leftSpoolRadius = 24.0 * (1.0 - (p * 0.6));
                  // Right spool grows as progress goes from 0 -> 1
                  final rightSpoolRadius = 10.0 + (p * 14.0);

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Left Reel (Supply)
                      _buildReel(
                        rotation: rotation,
                        spoolRadius: leftSpoolRadius,
                      ),
                      // Center Window Scale lines & Head
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 32,
                            height: 2,
                            color: const Color(0xFF22262E),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: 20,
                            height: 12,
                            decoration: BoxDecoration(
                              color: const Color(0xFF3E4552),
                              borderRadius: BorderRadius.circular(1),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: 32,
                            height: 2,
                            color: const Color(0xFF22262E),
                          ),
                        ],
                      ),
                      // Right Reel (Take-up)
                      _buildReel(
                        rotation: rotation,
                        spoolRadius: rightSpoolRadius,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReel({required double rotation, required double spoolRadius}) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Magnetic tape wound around hub
        Container(
          width: spoolRadius * 2,
          height: spoolRadius * 2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF332014), // Dark brown oxide tape
            border: Border.all(color: const Color(0xFF482D1D), width: 1.0),
          ),
        ),
        // White reel hub with 6 teeth sprockets
        Transform.rotate(
          angle: rotation,
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFEDEDED),
              border: Border.all(color: const Color(0xFFB5BAC4), width: 1.5),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Inner center hole
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF0C0E11),
                  ),
                ),
                // 3 cross bars representing the 6 teeth
                for (var i = 0; i < 3; i++)
                  Transform.rotate(
                    angle: i * (math.pi / 3),
                    child: Container(
                      width: 2,
                      height: 22,
                      color: const Color(0xFF0C0E11),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
