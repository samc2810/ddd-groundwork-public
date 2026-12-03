import 'dart:async';

import 'package:flutter/material.dart';

import '../domain/hand_angles.dart';
import 'clock_painter.dart';

/// Analogue clock showing the time given by [now], refreshed once per second.
///
/// Spec: docs/clock/analog-clock/description.md
class AnalogClock extends StatefulWidget {
  const AnalogClock({super.key, required this.now});

  final Now now;

  @override
  State<AnalogClock> createState() => _AnalogClockState();
}

class _AnalogClockState extends State<AnalogClock> with WidgetsBindingObserver {
  late DateTime _time;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _time = widget.now();
    _scheduleNextTick();
  }

  /// Wakes up at the start of the next second so the display does not drift.
  void _scheduleNextTick() {
    final untilNextSecond = Duration(milliseconds: 1000 - _time.millisecond);
    _timer = Timer(untilNextSecond, _tick);
  }

  void _tick() {
    setState(() => _time = widget.now());
    _scheduleNextTick();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Show the current time immediately after a pause, not the stale time.
    if (state == AppLifecycleState.resumed) {
      _timer?.cancel();
      _tick();
    }
  }

  @override
  void dispose() {
    // ADL ARCH-04: no leaked timers.
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final angles = handAnglesFor(_time);

    return Semantics(
      container: true,
      label: 'Current time ${_formatTime(_time)}',
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: CustomPaint(
              painter: ClockPainter(
                angles: angles,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          _handSemantics('hand-hour', angles.hour),
          _handSemantics('hand-minute', angles.minute),
          _handSemantics('hand-second', angles.second),
        ],
      ),
    );
  }

  /// Exposes a hand's angle so feature tests (and assistive tools) can read it.
  Widget _handSemantics(String identifier, double degrees) {
    return Semantics(
      container: true,
      identifier: identifier,
      value: degrees.toStringAsFixed(2),
      child: const SizedBox.expand(),
    );
  }

  static String _formatTime(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(t.hour)}:${two(t.minute)}:${two(t.second)}';
  }
}
