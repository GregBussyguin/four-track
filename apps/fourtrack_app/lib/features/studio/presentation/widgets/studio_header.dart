import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fourtrack_ds/fourtrack_ds.dart';
import '../../providers/studio_notifier.dart';

class StudioHeader extends ConsumerWidget {
  const StudioHeader({super.key});

  void _showBounceDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: FtColors.chassisSurfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FtRadius.md),
          side: const BorderSide(color: FtColors.chassisBorder),
        ),
        title: Row(
          children: const [
            Icon(Icons.album_rounded, color: FtColors.masterTrack, size: 20),
            SizedBox(width: 8),
            Text(
              'BOUNCE 4-TRACK STEREO MIX',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.0,
                color: FtColors.textPrimary,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Renders Track 1-4 through the analog mixer stage (Faders, EQ, Pan) into a single 24-bit / 48kHz stereo master file.',
              style: TextStyle(fontSize: 12, color: FtColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: FtColors.channelWell,
                borderRadius: BorderRadius.circular(FtRadius.sm),
                border: Border.all(color: FtColors.chassisBorderSubtle),
              ),
              child: Column(
                children: [
                  _infoRow('Format', 'WAV / PCM 24-bit Stereo'),
                  _infoRow('Sample Rate', '48,000 Hz'),
                  _infoRow('Tape Speed', 'High Speed (9.5 cm/s)'),
                  _infoRow('Headroom', '+3.0 dB Saturation Limit'),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('CANCEL', style: TextStyle(color: FtColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: FtColors.masterTrack,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Stereo Master mix bounced successfully!'),
                  backgroundColor: FtColors.chassisSurfaceRaised,
                ),
              );
            },
            child: const Text('EXPORT MASTER', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  static Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: FtColors.textMuted)),
          Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: FtColors.textHighlight)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: FtColors.chassisSurface,
        border: Border(
          bottom: BorderSide(color: FtColors.chassisBorder, width: 1.0),
        ),
      ),
      child: Row(
        children: [
          // Brand / Model Minimalist Badge
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: FtColors.tapeReelLabel,
                  borderRadius: BorderRadius.circular(2),
                ),
                child: const Text(
                  'FOURTRACK',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          const Expanded(
            child: Text(
              'PORTASTUDIO // 4-CH CASSETTE RECORDER',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
                color: FtColors.textSecondary,
              ),
            ),
          ),
          // Session actions
          IconButton(
            tooltip: 'New Blank Tape',
            icon: const Icon(Icons.note_add_outlined, size: 18, color: FtColors.textSecondary),
            onPressed: () => ref.read(studioProvider.notifier).newBlankTape(),
          ),
          IconButton(
            tooltip: 'Load Demo 4-Track Stems',
            icon: const Icon(Icons.library_music_outlined, size: 18, color: FtColors.textSecondary),
            onPressed: () => ref.read(studioProvider.notifier).loadDemoSession(),
          ),
          const SizedBox(width: 4),
          // Bounce Mix Button
          GestureDetector(
            onTap: () => _showBounceDialog(context, ref),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: FtColors.chassisSurfaceRaised,
                borderRadius: BorderRadius.circular(FtRadius.sm),
                border: Border.all(color: FtColors.masterTrack.withValues(alpha: 0.6)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.radio_button_checked, size: 11, color: FtColors.masterTrack),
                  SizedBox(width: 4),
                  Text(
                    'BOUNCE',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.6,
                      color: FtColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
