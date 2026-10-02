import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/main.dart';
import 'package:saymo_flutter/design_system/branding/app_logo.dart';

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
