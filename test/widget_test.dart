import 'package:flutter_test/flutter_test.dart';

import 'package:physics/main.dart';

void main() {
  testWidgets('App boots', (tester) async {
    await tester.pumpWidget(const PhysicsApp());
    expect(tester.takeException(), isNull);
  });
}
