import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifz_companion/features/auth/presentation/offline_mode_button.dart';

void main() {
  testWidgets('ContinueOfflineButton explains Companion and Ustaz limitation before continuing',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: ContinueOfflineButton(),
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('continue_offline_btn')), findsOneWidget);
    expect(
      find.textContaining('Companion or Ustaz'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('continue_offline_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Use Offline Mode?'), findsOneWidget);
    expect(
      find.textContaining('cannot use the app with a Companion'),
      findsOneWidget,
    );
    expect(find.textContaining('Ustaz'), findsWidgets);
    expect(find.byKey(const Key('confirm_offline_mode_btn')), findsOneWidget);
  });
}
