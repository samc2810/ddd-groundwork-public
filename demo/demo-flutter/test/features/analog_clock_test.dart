// Feature tests for docs/clock/analog-clock/examples.md.
// One test per scenario, named after the scenario heading (behavioural rules
// additionally carry their ADL rule ID in brackets).
import 'package:demo_flutter/ui/clock_app.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_clock.dart';

const _tolerance = 0.1;

/// Shows the app with a fresh state, using [clock] as the time source.
Future<void> _showApp(WidgetTester tester, FakeClock clock) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(ClockApp(now: clock.call));
}

/// Time passes: the fake clock moves and the app gets to react.
Future<void> _letTimePass(
  WidgetTester tester,
  FakeClock clock,
  Duration d,
) async {
  clock.advance(d);
  await tester.pump(d);
}

/// Reads a hand's angle as exposed through semantics.
double _angle(WidgetTester tester, String hand) {
  final node = tester.getSemantics(find.bySemanticsIdentifier(hand));
  return double.parse(node.value);
}

void _expectHands(
  WidgetTester tester, {
  required double hour,
  required double minute,
  required double second,
}) {
  expect(_angle(tester, 'hand-hour'), closeTo(hour, _tolerance));
  expect(_angle(tester, 'hand-minute'), closeTo(minute, _tolerance));
  expect(_angle(tester, 'hand-second'), closeTo(second, _tolerance));
}

void main() {
  late SemanticsHandle semantics;

  setUp(() {
    // Feature tests read the UI through semantics.
    semantics = TestWidgetsFlutterBinding.ensureInitialized().ensureSemantics();
  });

  tearDown(() => semantics.dispose());

  testWidgets("Three o'clock", (tester) async {
    await _showApp(tester, FakeClock.at(3, 0, 0));

    _expectHands(tester, hour: 90, minute: 0, second: 0);
  });

  testWidgets('Noon and midnight look the same', (tester) async {
    await _showApp(tester, FakeClock.at(12, 0, 0));
    _expectHands(tester, hour: 0, minute: 0, second: 0);

    await _showApp(tester, FakeClock.at(0, 0, 0));
    _expectHands(tester, hour: 0, minute: 0, second: 0);
  });

  testWidgets('A time between the marks', (tester) async {
    await _showApp(tester, FakeClock.at(10, 10, 30));

    _expectHands(tester, hour: 305.25, minute: 63, second: 180);
  });

  testWidgets('The second hand ticks', (tester) async {
    final clock = FakeClock.at(3, 0, 0);
    await _showApp(tester, clock);

    await _letTimePass(tester, clock, const Duration(seconds: 1));

    expect(_angle(tester, 'hand-second'), closeTo(6, _tolerance));
    expect(_angle(tester, 'hand-minute'), closeTo(0.1, _tolerance));
  });

  testWidgets('The clock keeps ticking', (tester) async {
    final clock = FakeClock.at(3, 0, 0);
    await _showApp(tester, clock);

    for (var second = 0; second < 3; second++) {
      await _letTimePass(tester, clock, const Duration(seconds: 1));
    }

    expect(_angle(tester, 'hand-second'), closeTo(18, _tolerance));
  });

  testWidgets('Rollover at the end of a minute', (tester) async {
    final clock = FakeClock.at(3, 0, 59);
    await _showApp(tester, clock);

    await _letTimePass(tester, clock, const Duration(seconds: 1));

    expect(_angle(tester, 'hand-second'), closeTo(0, _tolerance));
    expect(_angle(tester, 'hand-minute'), closeTo(6, _tolerance));
  });

  testWidgets('Afternoon uses the 12-hour dial', (tester) async {
    await _showApp(tester, FakeClock.at(15, 0, 0));

    expect(_angle(tester, 'hand-hour'), closeTo(90, _tolerance));
  });

  testWidgets('Resuming after a pause', (tester) async {
    final clock = FakeClock.at(3, 0, 0);
    await _showApp(tester, clock);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    clock.time = DateTime(2024, 1, 1, 3, 5, 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(_angle(tester, 'hand-minute'), closeTo(30, _tolerance));
  });

  testWidgets('No leaked timers [ARCH-04]', (tester) async {
    final clock = FakeClock.at(3, 0, 0);
    await _showApp(tester, clock);

    // The clock screen is closed.
    await tester.pumpWidget(const SizedBox.shrink());
    final callsWhenClosed = clock.calls;
    await tester.pump(const Duration(seconds: 5));

    expect(clock.calls, callsWhenClosed, reason: 'no updates after close');
    // flutter_test additionally fails the test if a Timer is still pending.
  });

  testWidgets('The time is announced to screen readers', (tester) async {
    await _showApp(tester, FakeClock.at(15, 4, 9));

    expect(find.bySemanticsLabel('Current time 15:04:09'), findsOneWidget);
  });
}
