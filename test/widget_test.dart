import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:payverify_ethiopia/app/app.dart';
import 'package:payverify_ethiopia/app/theme/app_theme.dart';
import 'package:payverify_ethiopia/features/authentication/login_screen.dart';
import 'package:payverify_ethiopia/shared/providers/app_providers.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  Future<Widget> buildApp({bool seenOnboarding = false}) async {
    SharedPreferences.setMockInitialValues({
      'has_seen_onboarding': seenOnboarding,
    });
    final prefs = await SharedPreferences.getInstance();
    return ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const PayVerifyApp(),
    );
  }

  testWidgets('Splash routes to onboarding when not seen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(await buildApp(seenOnboarding: false));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.text('Verify Every Payment'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('Splash routes to login when onboarding already seen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(await buildApp(seenOnboarding: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
  });

  testWidgets('Onboarding skip persists state and goes to login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(await buildApp(seenOnboarding: false));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip').first);
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('has_seen_onboarding'), isTrue);
  });

  testWidgets('Login shows validation errors for invalid input', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(body: LoginScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Clear prefilled values then submit.
    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), 'bad-email');
    await tester.enterText(fields.at(1), '123');
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Enter a valid email or Ethiopian phone number'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Password must be at least 6 characters'),
      findsOneWidget,
    );
  });

  testWidgets('Mock owner login opens owner shell and logout works', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(await buildApp(seenOnboarding: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Owner').first);
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsWidgets);
    expect(find.textContaining('Selam Pharmacy'), findsWidgets);
    expect(
      find.textContaining("Owner's Private Account Balance"),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out').last);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Cashier home hides owner balance and shows claim workflow', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(await buildApp(seenOnboarding: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cashier').first);
    await tester.pumpAndSettle();

    expect(find.text('Cashier Desk'), findsOneWidget);
    expect(find.text('Mark as Claimed'), findsWidgets);
    expect(find.textContaining('owner balance hidden'), findsOneWidget);
    expect(
      find.textContaining("Owner's Private Account Balance"),
      findsNothing,
    );
  });

  testWidgets('Manager dashboard hides owner balance', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(await buildApp(seenOnboarding: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Manager').first);
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsWidgets);
    expect(find.textContaining('Selam Pharmacy'), findsWidgets);
    expect(
      find.textContaining("Owner's Private Account Balance"),
      findsNothing,
    );
  });

  testWidgets('Registration entry point opens wizard and validates step 1', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(await buildApp(seenOnboarding: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Create account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create account'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.text('Register your business'), findsOneWidget);
    expect(find.textContaining('Step 1 of 4'), findsOneWidget);

    await tester.ensureVisible(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Business name is required.'), findsOneWidget);
    expect(find.text('Owner name is required.'), findsOneWidget);
  });
}
