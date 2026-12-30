import 'package:akwarium/services/crash_reporting.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('early errors are delivered once a sink is attached', () async {
    final reporting = CrashReporting();
    final sent = <(Object, bool)>[];
    reporting.recordUncaughtError(StateError('early'), StackTrace.empty);
    reporting.recordFlutterError(
      FlutterErrorDetails(exception: StateError('silent'), silent: true),
    );
    reporting.attach((error, stack, {required fatal, reason}) async {
      sent.add((error, fatal));
    });

    expect(sent.single.$2, isTrue);
    expect('${sent.single.$1}', contains('early'));
  });

  test('a failing sink never throws back into the error handler', () async {
    final reporting = CrashReporting()
      ..attach((error, stack, {required fatal, reason}) => throw StateError('x'));
    expect(
      reporting.recordUncaughtError(StateError('boom'), StackTrace.empty),
      isTrue,
    );
    await Future<void>.delayed(Duration.zero);
  });
}
