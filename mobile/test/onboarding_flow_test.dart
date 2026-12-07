import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifz_companion/features/onboarding/onboarding_screen.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

void main() {
  testWidgets('OnboardingScreen advances through 3 steps', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: OnboardingScreen(),
        ),
      ),
    );

    await tester.pump();
    expect(find.text('Step 1 of 3'), findsOneWidget);
    expect(find.text('Your starting point'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Step 2 of 3'), findsOneWidget);
    expect(find.text('Your daily commitment'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Step 3 of 3'), findsOneWidget);
    expect(find.text('Begin My Plan'), findsOneWidget);
  });
}
