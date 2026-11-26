import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fourtrack_app/main.dart';
import 'package:fourtrack_ds/fourtrack_ds.dart';

void main() {
  testWidgets('FourTrackApp renders Blueprint minimalist landscape interface with Metronome & 4 Channels', (tester) async {
    // Set landscape screen dimensions (e.g. 844 x 390 standard landscape)
    tester.view.physicalSize = const Size(1788, 780);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const ProviderScope(
        child: FourTrackApp(),
      ),
    );

    await tester.pumpAndSettle();

    // 4 Channel strips on the left side
    expect(find.byType(FtChannelStrip), findsNWidgets(4));

    // Input Source Badges
    expect(find.text('IN1'), findsOneWidget);
    expect(find.text('IN2'), findsOneWidget);
    expect(find.text('IN3'), findsOneWidget);
    expect(find.text('IN4'), findsOneWidget);

    // Knobs on channel strips (PAN, TRIM, HI, LO)
    expect(find.text('PAN'), findsNWidgets(4));
    expect(find.text('TRIM'), findsNWidgets(4));
    expect(find.text('HI'), findsNWidgets(4));
    expect(find.text('LO'), findsNWidgets(4));

    // Faders on channel strips
    expect(find.byType(FtFader), findsNWidgets(4));

    // Mute, Solo, Rec buttons on channel strips
    expect(find.text('M'), findsNWidgets(4));
    expect(find.text('S'), findsNWidgets(4));
    expect(find.text('R'), findsNWidgets(4));

    // Metronome Card on the right side
    expect(find.byType(FtMetronomeCard), findsOneWidget);
    expect(find.text('METRONOME'), findsOneWidget);
    expect(find.text('COUNT-IN:'), findsOneWidget);

    // Master & Speed Section with Horizontal Fader & LUFS
    expect(find.text('MASTER & SPEED'), findsOneWidget);
    expect(find.text('MASTER LEVEL'), findsOneWidget);
    expect(find.byType(FtHorizontalFader), findsOneWidget);
    expect(find.text('SPEED'), findsOneWidget);

    // Export button in header
    expect(find.text('EXPORT'), findsOneWidget);

    // Transport buttons (RTZ, REW, FF, STOP, PLAY, REC)
    expect(find.text('RTZ'), findsOneWidget);
    expect(find.text('REW'), findsOneWidget);
    expect(find.text('FF'), findsOneWidget);
    expect(find.text('STOP'), findsOneWidget);
    expect(find.text('PLAY'), findsOneWidget);
    expect(find.text('REC'), findsOneWidget);
  });
}
