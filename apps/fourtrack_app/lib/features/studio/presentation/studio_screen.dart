import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fourtrack_ds/fourtrack_ds.dart';
import 'widgets/studio_mixer_section.dart';
import 'widgets/studio_right_panel.dart';

/// Minimalist OP-1 inspired Horizontal Studio Screen.
class StudioScreen extends ConsumerWidget {
  const StudioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: FtColors.chassisBackground,
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: const [
            // Left Side: 4-Channel Mixer Console
            Expanded(
              flex: 5,
              child: StudioMixerSection(),
            ),

            // Right Side: Recording Area, Timeline, Metronome/Count-In, Master & Transport
            Expanded(
              flex: 6,
              child: StudioRightPanel(),
            ),
          ],
        ),
      ),
    );
  }
}
