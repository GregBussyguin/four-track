import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fourtrack_ds/fourtrack_ds.dart';
import 'features/studio/presentation/studio_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(
    const ProviderScope(
      child: FourTrackApp(),
    ),
  );
}

class FourTrackApp extends StatelessWidget {
  const FourTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FourTrack Studio',
      debugShowCheckedModeBanner: false,
      theme: FtTheme.darkTheme,
      home: const StudioScreen(),
    );
  }
}
