/// Controllable time source for feature tests (ADL ARCH-01).
class FakeClock {
  FakeClock(this.time);

  /// Local time on a fixed arbitrary date; only the time of day matters.
  factory FakeClock.at(int hour, int minute, int second) =>
      FakeClock(DateTime(2024, 1, 1, hour, minute, second));

  DateTime time;

  /// How many times the app asked for the current time.
  int calls = 0;

  DateTime call() {
    calls++;
    return time;
  }

  void advance(Duration d) => time = time.add(d);
}
