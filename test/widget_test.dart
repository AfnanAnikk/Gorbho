import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gorbho/main.dart';
import 'package:gorbho/models/delivery_assessment.dart';
import 'package:gorbho/screens/login_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('DeliveryPredictionEngine differentiates low-risk vs high-risk profiles', () {
    final lowRisk = DeliveryPredictionEngine.evaluate(
      const DeliveryAssessmentInput(
        maternalAge: 26,
        heightCm: 162,
        weightKg: 60,
        gestationalWeek: 37,
        previousBirths: 1,
        priorCSections: 0,
        systolicBp: 116,
        diastolicBp: 74,
        fastingSugarMgDl: 88,
        presentation: FetalPresentation.cephalic,
        riskFactors: {},
      ),
    );

    final highRisk = DeliveryPredictionEngine.evaluate(
      const DeliveryAssessmentInput(
        maternalAge: 36,
        heightCm: 158,
        weightKg: 78,
        gestationalWeek: 38,
        previousBirths: 2,
        priorCSections: 2,
        systolicBp: 148,
        diastolicBp: 94,
        fastingSugarMgDl: 112,
        presentation: FetalPresentation.breech,
        riskFactors: {'placenta_previa'},
      ),
    );

    expect(lowRisk.tier, DeliveryOutlookTier.normalLikely);
    expect(lowRisk.normalPercent, greaterThan(65));
    expect(highRisk.tier, DeliveryOutlookTier.cSectionLikely);
    expect(highRisk.cSectionPercent, greaterThan(75));
  });

  testWidgets('Splash -> Privacy -> Goals onboarding flow renders cleanly', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const GorbhoApp());

    // Advance past the 2.8s splash timer + 700ms fade transition to PrivacyScreen.
    await tester.pump(const Duration(milliseconds: 2900));
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('Your data is private'), findsOneWidget);
    expect(
      find.text(
        'Your information is protected, and whatever you share stays with you.',
      ),
      findsOneWidget,
    );
    expect(find.text('Next'), findsOneWidget);

    // Tap Next to move to GoalsScreen (Step 1 of onboarding).
    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('What are your goals?'), findsOneWidget);
    expect(
      find.text('Get a second opinion on your delivery plan'),
      findsOneWidget,
    );
  });

  testWidgets('Login navigates to Forgot Password and into 5-tab MainShellScreen', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(
        home: LoginScreen(),
      ),
    );

    expect(find.text('Welcome back'), findsOneWidget);

    // Open Forgot Password flow and return.
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text('Reset password'), findsOneWidget);

    await tester.tap(find.text('Back to Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    // Sign in via Google button into MainShellScreen.
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.text('Delivery Plan Second Opinion'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Delivery'), findsOneWidget);
    expect(find.text('Vitals'), findsOneWidget);
    expect(find.text('Care'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Open the Delivery Plan Outlook report from Home.
    await tester.tap(find.text('View report'));
    await tester.pumpAndSettle();
    expect(find.text('Delivery Plan Outlook'), findsOneWidget);
    expect(find.text('Questions for your OB-GYN'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    // Switch through all 5 bottom navigation tabs.
    await tester.tap(find.text('Delivery'));
    await tester.pumpAndSettle();
    expect(find.text('Delivery Plan Check'), findsOneWidget);

    await tester.tap(find.text('Vitals'));
    await tester.pumpAndSettle();
    expect(find.text('Vitals & Health'), findsOneWidget);

    await tester.tap(find.text('Care'));
    await tester.pumpAndSettle();
    expect(find.text('Prep & Care'), findsOneWidget);
    expect(
      find.text('Discuss delivery preferences with OB-GYN'),
      findsOneWidget,
    );

    // Enter multi-delete mode via "- Del" button beside "+ Add", select items
    // across Birth Plan and Hospital Bag, and confirm deletion in the dialog.
    await tester.tap(find.text('Del'));
    await tester.pumpAndSettle();

    // All 3 categories are now visible in one scrollable list.
    await tester.tap(find.text('Discuss delivery preferences with OB-GYN'));
    await tester.pumpAndSettle();

    final hospitalBagItem =
        find.text('Prenatal records, lab reports & ID folder');
    await tester.ensureVisible(hospitalBagItem);
    await tester.tap(hospitalBagItem);
    await tester.pumpAndSettle();

    expect(find.text('Delete (2)'), findsOneWidget);
    await tester.tap(find.text('Delete (2)'));
    await tester.pumpAndSettle();

    // Confirmation dialog shows cross-category breakdown.
    expect(find.text('Delete 2 items?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(
      find.text('Discuss delivery preferences with OB-GYN'),
      findsNothing,
    );

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Your maternal goals'), findsOneWidget);

    // Switch units to Imperial and verify "136.7 lbs" renders on a single line.
    await tester.tap(find.text('Imperial'));
    await tester.pumpAndSettle();
    final imperialWeightFinder = find.text('136.7 lbs');
    expect(imperialWeightFinder, findsOneWidget);
    final weightText = tester.widget<Text>(imperialWeightFinder);
    expect(weightText.maxLines, 1);
    expect(weightText.softWrap, isFalse);
  });
}
