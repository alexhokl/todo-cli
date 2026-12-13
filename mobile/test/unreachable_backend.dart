import 'package:flutter/widgets.dart';
import 'package:flutter_helper/testing.dart';
import 'package:flutter_test/flutter_test.dart';

/// A backend address on a closed loopback port. A page that builds its own
/// [ItemService] from the settings fails fast with a gRPC `UNAVAILABLE` error
/// instead of waiting on a real server.
const String unreachableBackendUrl = 'http://127.0.0.1:1';

/// Saves [unreachableBackendUrl] as the backend address. Call from `setUp`
/// (or at the start of a test) before pumping a page without a service.
void setUpUnreachableBackend() =>
    setUpInMemoryPrefs({'backend_url': unreachableBackendUrl});

/// Lets real I/O (the gRPC connection attempt) run, pumping frames between
/// slices of real time, until [finder] matches or [attempts] run out. Widget
/// tests run in a fake-async zone where sockets never complete, hence the
/// [WidgetTester.runAsync].
Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  int attempts = 500,
}) async {
  for (var i = 0; i < attempts && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
}

/// Unmounts the pumped page so it disposes the service it built, letting the
/// channel shutdown run on real time.
Future<void> unmountPage(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 10)),
  );
}
