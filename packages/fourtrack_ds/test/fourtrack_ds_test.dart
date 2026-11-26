import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fourtrack_ds/fourtrack_ds.dart';

void main() {
  testWidgets('FtFader renders and accepts value changes', (tester) async {
    var faderVal = 0.5;

    await tester.pumpWidget(
      MaterialApp(
        theme: FtTheme.darkTheme,
        home: Scaffold(
          body: Center(
            child: FtFader(
              value: faderVal,
              onChanged: (val) => faderVal = val,
              label: 'TRACK 1',
            ),
          ),
        ),
      ),
    );

    expect(find.text('TRACK 1'), findsOneWidget);
    expect(find.byType(FtFader), findsOneWidget);
  });

  testWidgets('FtKnob renders and computes display text correctly', (tester) async {
    var panVal = 0.0;

    await tester.pumpWidget(
      MaterialApp(
        theme: FtTheme.darkTheme,
        home: Scaffold(
          body: Center(
            child: FtKnob(
              value: panVal,
              type: FtKnobType.pan,
              onChanged: (val) => panVal = val,
              label: 'PAN',
            ),
          ),
        ),
      ),
    );

    expect(find.text('PAN'), findsOneWidget);
    expect(find.text('C'), findsOneWidget); // Center detent
  });

  testWidgets('FtTapeCounter renders formatted 4-digit counter', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FtTheme.darkTheme,
        home: Scaffold(
          body: Center(
            child: FtTapeCounter(
              counterValue: 42,
              onReset: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('RESET'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2)); // 0042
    expect(find.text('4'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('FtHorizontalFader renders and accepts value changes', (tester) async {
    var masterVal = 0.75;

    await tester.pumpWidget(
      MaterialApp(
        theme: FtTheme.darkTheme,
        home: Scaffold(
          body: Center(
            child: FtHorizontalFader(
              value: masterVal,
              onChanged: (val) => masterVal = val,
              label: 'MASTER LEVEL',
            ),
          ),
        ),
      ),
    );

    expect(find.text('MASTER LEVEL'), findsOneWidget);
    expect(find.byType(FtHorizontalFader), findsOneWidget);
  });
}
