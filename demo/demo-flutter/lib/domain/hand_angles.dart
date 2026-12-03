/// Source of the current time. Injected so tests can control it (ADL ARCH-01).
typedef Now = DateTime Function();

/// Angles of the three clock hands in degrees, clockwise from 12 o'clock.
class HandAngles {
  const HandAngles({
    required this.hour,
    required this.minute,
    required this.second,
  });

  final double hour;
  final double minute;
  final double second;
}

/// Computes the hand angles for [time] on a 12-hour dial (ADL ARCH-03).
///
/// See docs/clock/analog-clock/description.md, "Business Rules".
HandAngles handAnglesFor(DateTime time) {
  final seconds = time.second;
  final minutes = time.minute;
  final hours = time.hour % 12;

  return HandAngles(
    second: seconds * 6.0,
    minute: (minutes + seconds / 60) * 6.0,
    hour: (hours + minutes / 60 + seconds / 3600) * 30.0,
  );
}
