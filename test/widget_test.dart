import 'package:flutter_test/flutter_test.dart';
import 'package:gorbho/main.dart';

void main() {
  testWidgets('Splash -> Privacy -> Login flow renders expected copy', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const GorbhoApp());

    // Advance past the splash animation so the brand name appears.
    await tester.pump(const Duration(milliseconds: 1700));
    expect(find.text('Gorbho'), findsOneWidget);

    // Advance past the splash timer to transition to the privacy screen.
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(find.text('Your data is private'), findsOneWidget);
    expect(
      find.text(
        'Your information is protected, and whatever you share stays with you',
      ),
      findsOneWidget,
    );
    expect(find.text('Next'), findsOneWidget);

    // Tap Next to move to the Login screen.
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign In'), findsWidgets);
  });
}
