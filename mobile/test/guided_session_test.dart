import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifz_companion/features/session/guided_session_screen.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

void main() {
  testWidgets(
      'GuidedSessionCompletionPanel requires both confirmations and quality rating',
      (tester) async {
    var attempted = false;
    var selfTested = false;
    String? quality;
    var completedCalled = false;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return GuidedSessionCompletionPanel(
                confirmedAttempted: attempted,
                confirmedSelfTested: selfTested,
                recallQuality: quality,
                submitting: false,
                onConfirmedAttemptedChanged: (v) =>
                    setState(() => attempted = v),
                onConfirmedSelfTestedChanged: (v) =>
                    setState(() => selfTested = v),
                onQualitySelected: (q) => setState(() => quality = q),
                onComplete: () => completedCalled = true,
              );
            },
          ),
        ),
      ),
    );

    final completeBtn = find.byKey(const Key('complete_session_btn'));
    expect(tester.widget<FilledButton>(completeBtn).onPressed, isNull);

    await tester.tap(find.byKey(const Key('confirm_attempted_checkbox')));
    await tester.pump();
    expect(tester.widget<FilledButton>(completeBtn).onPressed, isNull);

    await tester.tap(find.byKey(const Key('confirm_self_tested_checkbox')));
    await tester.pump();
    expect(tester.widget<FilledButton>(completeBtn).onPressed, isNull);

    await tester.tap(find.byKey(const Key('quality_strong')));
    await tester.pump();
    expect(tester.widget<FilledButton>(completeBtn).onPressed, isNotNull);

    await tester.tap(completeBtn);
    await tester.pump();
    expect(completedCalled, isTrue);
  });
}
