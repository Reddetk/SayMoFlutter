import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_design/saymo_design.dart';
import 'package:saymo_flutter/main.dart';

void main() {
  testWidgets('App opens Launch Screen', (tester) async {
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    expect(find.byType(AppLogo), findsOneWidget);
    expect(find.text('Вход'), findsOneWidget);
    expect(find.text('Попробовать бесплатно'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
