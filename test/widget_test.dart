import 'package:flutter_test/flutter_test.dart';

import 'package:saymo_flutter/main.dart';

void main() {
  testWidgets('Приложение стартует и показывает логотип', (tester) async {
    await tester.pumpWidget(const SayMoApp());

    expect(find.text('SAY MO.'), findsOneWidget);
  });
}
