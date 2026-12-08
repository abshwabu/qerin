import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifz_companion/core/storage/quran_database.dart';
import 'package:hifz_companion/features/quran/presentation/quran_audio_controller.dart';
import 'package:hifz_companion/features/quran/presentation/quran_reader_widget.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

void main() {
  const sampleAyahs = [
    QuranAyahRow(
      id: 1,
      surahId: 112,
      numberInSurah: 1,
      globalNumber: 6222,
      verseKey: '112:1',
      textUthmani: 'قُلْ هُوَ ٱللَّهُ أَحَدٌ',
      juzNumber: 30,
      hizbNumber: 60,
      rubElHizbNumber: 240,
      pageNumber: 604,
      lineStart: 4,
      lineEnd: 4,
      sajda: 0,
    ),
    QuranAyahRow(
      id: 2,
      surahId: 112,
      numberInSurah: 2,
      globalNumber: 6223,
      verseKey: '112:2',
      textUthmani: 'ٱللَّهُ ٱلصَّمَدُ',
      juzNumber: 30,
      hizbNumber: 60,
      rubElHizbNumber: 240,
      pageNumber: 604,
      lineStart: 4,
      lineEnd: 4,
      sajda: 0,
    ),
  ];

  testWidgets('QuranReaderWidget toggles hide/show text and per-ayah tap-to-reveal',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: QuranReaderWidget(
              surahNumber: 112,
              ayahs: sampleAyahs,
              enableAudioControls: false,
            ),
          ),
        ),
      ),
    );

    expect(find.text('قُلْ هُوَ ٱللَّهُ أَحَدٌ'), findsOneWidget);
    expect(find.text('ٱللَّهُ ٱلصَّمَدُ'), findsOneWidget);

    // Hide all text
    await tester.tap(find.byKey(const Key('toggle_hide_text_btn')));
    await tester.pump();

    expect(find.text('قُلْ هُوَ ٱللَّهُ أَحَدٌ'), findsNothing);
    expect(find.text('Tap to reveal ayah 1'), findsOneWidget);
    expect(find.text('Tap to reveal ayah 2'), findsOneWidget);

    // Tap first ayah to reveal only the first ayah
    await tester.tap(find.byKey(const ValueKey('ayah_tile_1')));
    await tester.pump();

    expect(find.text('قُلْ هُوَ ٱللَّهُ أَحَدٌ'), findsOneWidget);
    expect(find.text('Tap to reveal ayah 2'), findsOneWidget);

    // Show all text again
    await tester.tap(find.byKey(const Key('toggle_hide_text_btn')));
    await tester.pump();

    expect(find.text('قُلْ هُوَ ٱللَّهُ أَحَدٌ'), findsOneWidget);
    expect(find.text('ٱللَّهُ ٱلصَّمَدُ'), findsOneWidget);
  });

  testWidgets('QuranReaderWidget renders continuous Hafs Mushaf layout in mushafMode',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: QuranReaderWidget(
              surahNumber: 112,
              ayahs: sampleAyahs,
              enableAudioControls: false,
              mushafMode: true,
              surahArabicName: 'الإخلاص',
            ),
          ),
        ),
      ),
    );

    expect(find.text('سُورَةُ الإخلاص'), findsOneWidget);
    expect(find.text('بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ'), findsOneWidget);
    expect(find.text('— ٦٠٤ —'), findsOneWidget);
  });

  test('PlaybackRepeatEngine repeats each ayah N times and loops range when enabled', () {
    // Repeat 1st ayah (index 0) up to 3x
    final r1 = PlaybackRepeatEngine.nextStep(
      currentIndex: 0,
      totalAyahs: 2,
      currentRepeat: 1,
      repeatPerAyah: 3,
      repeatRange: true,
    );
    expect(r1.nextIndex, 0);
    expect(r1.nextRepeat, 2);
    expect(r1.finished, isFalse);

    // After 3rd repeat on index 0, advance to index 1
    final r2 = PlaybackRepeatEngine.nextStep(
      currentIndex: 0,
      totalAyahs: 2,
      currentRepeat: 3,
      repeatPerAyah: 3,
      repeatRange: true,
    );
    expect(r2.nextIndex, 1);
    expect(r2.nextRepeat, 1);
    expect(r2.finished, isFalse);

    // At end of range with repeatRange=true, loop back to index 0
    final r3 = PlaybackRepeatEngine.nextStep(
      currentIndex: 1,
      totalAyahs: 2,
      currentRepeat: 3,
      repeatPerAyah: 3,
      repeatRange: true,
    );
    expect(r3.nextIndex, 0);
    expect(r3.nextRepeat, 1);
    expect(r3.finished, isFalse);

    // At end of range with repeatRange=false, finish playback
    final r4 = PlaybackRepeatEngine.nextStep(
      currentIndex: 1,
      totalAyahs: 2,
      currentRepeat: 3,
      repeatPerAyah: 3,
      repeatRange: false,
    );
    expect(r4.finished, isTrue);

    // When loopAyah=true, stay on currentIndex indefinitely
    final rLoopAyah = PlaybackRepeatEngine.nextStep(
      currentIndex: 1,
      totalAyahs: 2,
      currentRepeat: 1,
      repeatPerAyah: 1,
      repeatRange: false,
      loopAyah: true,
    );
    expect(rLoopAyah.nextIndex, 1);
    expect(rLoopAyah.nextRepeat, 1);
    expect(rLoopAyah.finished, isFalse);
  });
}
