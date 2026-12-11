import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifz_companion/core/storage/quran_database.dart';
import 'package:hifz_companion/features/quran/presentation/mushaf_ornaments.dart';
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
    expect(find.byKey(const Key('decrease_font_btn')), findsNothing);
    expect(find.byKey(const Key('increase_font_btn')), findsNothing);
  });

  testWidgets('QuranReaderWidget renders exact 15-line Medina Mushaf page with title art and no font controls',
      (tester) async {
    final page604Segments = <MushafLineSegmentRow>[
      const MushafLineSegmentRow(
        id: 1,
        pageNumber: 604,
        lineNumber: 1,
        segmentOrder: 0,
        lineType: 'surah_header',
        surahNumber: 112,
        ayahId: null,
        numberInSurah: null,
        textUthmani: 'الإخلاص',
        hasAyahEnd: 0,
      ),
      const MushafLineSegmentRow(
        id: 2,
        pageNumber: 604,
        lineNumber: 2,
        segmentOrder: 0,
        lineType: 'basmalah',
        surahNumber: 112,
        ayahId: null,
        numberInSurah: null,
        textUthmani: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
        hasAyahEnd: 0,
      ),
      for (var line = 3; line <= 15; line++)
        MushafLineSegmentRow(
          id: line,
          pageNumber: 604,
          lineNumber: line,
          segmentOrder: 0,
          lineType: 'text',
          surahNumber: 112,
          ayahId: 1,
          numberInSurah: 1,
          textUthmani: 'قُلْ هُوَ ٱللَّهُ أَحَدٌ',
          hasAyahEnd: line == 3 ? 1 : 0,
        ),
    ];

    await tester.pumpWidget(
      ProviderScope(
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
              mushafLineSegments: page604Segments,
              surahNamesByNumber: const {112: 'الإخلاص'},
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('decrease_font_btn')), findsNothing);
    expect(find.byKey(const Key('increase_font_btn')), findsNothing);
    expect(find.byType(MushafOpeningPageFrame), findsNothing);
    expect(find.byType(MushafSurahBanner), findsOneWidget);
    expect(find.text('بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ'), findsOneWidget);
    expect(find.text('٦٠٤'), findsOneWidget);
    for (var line = 1; line <= 15; line++) {
      expect(find.byKey(Key('mushaf_page_604_line_$line')), findsOneWidget);
    }
  });

  testWidgets('QuranReaderWidget uses ornate opening frame on Al-Fatiha (page 1) and Baqarah (page 2)',
      (tester) async {
    final fatihaSegments = <MushafLineSegmentRow>[
      const MushafLineSegmentRow(
        id: 1,
        pageNumber: 1,
        lineNumber: 1,
        segmentOrder: 0,
        lineType: 'surah_header',
        surahNumber: 1,
        ayahId: null,
        numberInSurah: null,
        textUthmani: 'الفاتحة',
        hasAyahEnd: 0,
      ),
      for (var line = 2; line <= 8; line++)
        MushafLineSegmentRow(
          id: line,
          pageNumber: 1,
          lineNumber: line,
          segmentOrder: 0,
          lineType: 'text',
          surahNumber: 1,
          ayahId: line,
          numberInSurah: line - 1,
          textUthmani: 'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَـٰلَمِينَ',
          hasAyahEnd: 1,
        ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: QuranReaderWidget(
              surahNumber: 1,
              ayahs: const [
                QuranAyahRow(
                  id: 2,
                  surahId: 1,
                  numberInSurah: 1,
                  globalNumber: 1,
                  verseKey: '1:1',
                  textUthmani: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
                  juzNumber: 1,
                  hizbNumber: 1,
                  rubElHizbNumber: 1,
                  pageNumber: 1,
                  lineStart: 2,
                  lineEnd: 2,
                  sajda: 0,
                ),
              ],
              enableAudioControls: false,
              mushafMode: true,
              surahArabicName: 'الفاتحة',
              mushafLineSegments: fatihaSegments,
              surahNamesByNumber: const {1: 'الفاتحة'},
            ),
          ),
        ),
      ),
    );

    expect(find.byType(MushafOpeningPageFrame), findsOneWidget);
    for (var line = 1; line <= 8; line++) {
      expect(find.byKey(Key('mushaf_page_1_line_$line')), findsOneWidget);
    }
    expect(find.byKey(const Key('mushaf_page_1_line_9')), findsNothing);
  });

  testWidgets('Swiping sideways on final page of Al-Fatiha opens Al-Baqarah (page 2)',
      (tester) async {
    int? reportedPage;
    int? reportedSurah;

    const page1Bundle = MushafPageBundle(
      pageNumber: 1,
      ayahs: [
        QuranAyahRow(
          id: 1,
          surahId: 1,
          numberInSurah: 1,
          globalNumber: 1,
          verseKey: '1:1',
          textUthmani: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
          juzNumber: 1,
          hizbNumber: 1,
          rubElHizbNumber: 1,
          pageNumber: 1,
          lineStart: 2,
          lineEnd: 2,
          sajda: 0,
        ),
      ],
      segments: [
        MushafLineSegmentRow(
          id: 1,
          pageNumber: 1,
          lineNumber: 1,
          segmentOrder: 0,
          lineType: 'surah_header',
          surahNumber: 1,
          ayahId: null,
          numberInSurah: null,
          textUthmani: 'الفاتحة',
          hasAyahEnd: 0,
        ),
        MushafLineSegmentRow(
          id: 2,
          pageNumber: 1,
          lineNumber: 2,
          segmentOrder: 0,
          lineType: 'text',
          surahNumber: 1,
          ayahId: 1,
          numberInSurah: 1,
          textUthmani: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
          hasAyahEnd: 1,
        ),
      ],
    );

    const page2Bundle = MushafPageBundle(
      pageNumber: 2,
      ayahs: [
        QuranAyahRow(
          id: 8,
          surahId: 2,
          numberInSurah: 1,
          globalNumber: 8,
          verseKey: '2:1',
          textUthmani: 'الٓمٓ',
          juzNumber: 1,
          hizbNumber: 1,
          rubElHizbNumber: 1,
          pageNumber: 2,
          lineStart: 3,
          lineEnd: 3,
          sajda: 0,
        ),
      ],
      segments: [
        MushafLineSegmentRow(
          id: 10,
          pageNumber: 2,
          lineNumber: 1,
          segmentOrder: 0,
          lineType: 'surah_header',
          surahNumber: 2,
          ayahId: null,
          numberInSurah: null,
          textUthmani: 'البقرة',
          hasAyahEnd: 0,
        ),
        MushafLineSegmentRow(
          id: 11,
          pageNumber: 2,
          lineNumber: 2,
          segmentOrder: 0,
          lineType: 'basmalah',
          surahNumber: 2,
          ayahId: null,
          numberInSurah: null,
          textUthmani: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
          hasAyahEnd: 0,
        ),
        MushafLineSegmentRow(
          id: 12,
          pageNumber: 2,
          lineNumber: 3,
          segmentOrder: 0,
          lineType: 'text',
          surahNumber: 2,
          ayahId: 8,
          numberInSurah: 1,
          textUthmani: 'الٓمٓ',
          hasAyahEnd: 1,
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: QuranReaderWidget(
              surahNumber: 1,
              ayahs: page1Bundle.ayahs,
              enableAudioControls: false,
              mushafMode: true,
              surahArabicName: 'الفاتحة',
              mushafLineSegments: page1Bundle.segments,
              surahNamesByNumber: const {1: 'الفاتحة', 2: 'البقرة'},
              initialPageNumber: 1,
              totalMushafPages: 2,
              mushafPageLoader: (page) async =>
                  page == 1 ? page1Bundle : page2Bundle,
              onMushafPageChanged: (page, surah) {
                reportedPage = page;
                reportedSurah = surah;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('mushaf_page_1')), findsOneWidget);
    expect(find.byKey(const Key('mushaf_page_2')), findsNothing);

    // Swipe sideways (left-to-right in RTL Mushaf) to turn to the next page (Page 2 / Al-Baqarah).
    await tester.fling(
      find.byKey(const Key('mushaf_page_view')),
      const Offset(400, 0),
      1000,
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('mushaf_page_2')), findsOneWidget);
    expect(find.byKey(const Key('mushaf_page_1')), findsNothing);
    expect(reportedPage, 2);
    expect(reportedSurah, 2);
  });

  test('parseMushafLineReference parses single-line and multi-line Medina references', () {
    final multi = parseMushafLineReference('Page 604, Lines 3–5');
    expect(multi, isNotNull);
    expect(multi!.pageNumber, 604);
    expect(multi.startLine, 3);
    expect(multi.endLine, 5);
    expect(multi.lineCount, 3);
    expect(multi.toCanonicalReference(), 'Page 604, Lines 3–5');

    final single = parseMushafLineReference('Page 187, Line 2');
    expect(single, isNotNull);
    expect(single!.pageNumber, 187);
    expect(single.startLine, 2);
    expect(single.endLine, 2);
    expect(single.lineCount, 1);
    expect(single.toCanonicalReference(), 'Page 187, Line 2');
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
