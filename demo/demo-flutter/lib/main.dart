import 'package:flutter/material.dart';

import 'ui/clock_app.dart';

// The only place that reads the system time (ADL ARCH-01).
void main() => runApp(const ClockApp(now: DateTime.now));
