import 'package:cinexa/main.dart';
import 'package:cinexa/screens/auth/login_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app boots to login flow', (tester) async {
    await tester.pumpWidget(const CinexaApp());

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
