import 'package:flutter_test/flutter_test.dart';

import 'package:kita_flutter/bootstrap/app_bootstrap.dart';

void main() {
  testWidgets('app boots into the splash screen and shows branding', (
    tester,
  ) async {
    final bootstrap = AppBootstrap.forTesting();

    await tester.pumpWidget(bootstrap.createApp());
    await tester.pump();

    expect(find.text('PustakaLite'), findsOneWidget);
    expect(find.text('Memeriksa sesi...'), findsOneWidget);
  });
}
