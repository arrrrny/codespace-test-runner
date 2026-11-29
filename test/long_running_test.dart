// A deliberately LONG-RUNNING test suite — the kind you do NOT want occupying a
// shared dev host or a forklift lane. Each case sleeps, so wall time is
// dominated by real elapsed time, exactly like an integration/e2e suite that
// spins up emulators or runs a fuzz matrix.
//
// Run it in a Codespace with `dart run test/long_running_test.dart` and watch a
// remote 4-core machine absorb the load while your local host stays free.
import 'dart:io';

Future<void> _sleep(Duration d) => Future<void>.delayed(d);

void main() async {
  final total = int.tryParse(Platform.environment['TEST_COUNT'] ?? '') ?? 8;
  final seconds = int.tryParse(Platform.environment['TEST_SECONDS'] ?? '') ?? 5;
  final sw = Stopwatch()..start();

  print('long-running suite: $total tests x ${seconds}s each');
  var passed = 0;
  for (var i = 1; i <= total; i++) {
    await _sleep(Duration(seconds: seconds));
    // A real assertion so the suite is not a no-op sleep: i squared is a
    // perfect square, and the running count never exceeds i.
    final ok = (i * i) % i == 0 && passed < i;
    if (!ok) throw StateError('test $i assertion failed');
    passed++;
    print('  [${sw.elapsed.inSeconds}s] test $i/$total passed');
  }

  print('done: $passed/$total green in ${sw.elapsed.inSeconds}s');
  exitCode = passed == total ? 0 : 1;
}