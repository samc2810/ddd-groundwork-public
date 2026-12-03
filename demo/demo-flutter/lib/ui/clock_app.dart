import 'package:flutter/material.dart';

import '../domain/hand_angles.dart';
import 'analog_clock.dart';

/// The whole app: a single screen with a small analogue clock.
class ClockApp extends StatelessWidget {
  const ClockApp({super.key, required this.now});

  final Now now;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Analog Clock',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.blueGrey),
      home: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240, maxHeight: 240),
            child: AspectRatio(aspectRatio: 1, child: AnalogClock(now: now)),
          ),
        ),
      ),
    );
  }
}
