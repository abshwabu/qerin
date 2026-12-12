import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../../core/localization/l10n_helpers.dart';
import '../../core/storage/quran_database.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../quran/presentation/quran_reader_widget.dart';

class _SurahReaderData {
  const _SurahReaderData({
    required this.surah,
    required this.ayahs,
    required this.mushafSegments,
    required this.surahsByNumber,
  });

  final QuranSurahRow? surah;
  final List<QuranAyahRow> ayahs;
  final List<MushafLineSegmentRow> mushafSegments;
  final Map<int, QuranSurahRow> surahsByNumber;
}

class SurahReaderScreen extends ConsumerStatefulWidget {
  const SurahReaderScreen({
    super.key,
    required this.surahNumber,
    this.startAyah,
    this.endAyah,
    this.lineReference,
    this.initialPage,
  });

  final int surahNumber;
  final int? startAyah;
  final int? endAyah;
  final String? lineReference;
  final int? initialPage;

  @override
  ConsumerState<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends ConsumerState<SurahReaderScreen> {
  Future<_SurahReaderData>? _loadFuture;
  int? _activeSurahNumber;

  bool get _isFullMushaf =>
      widget.startAyah == null &&
      widget.endAyah == null &&
      (widget.lineReference == null || widget.lineReference!.isEmpty);

  @override
  void initState() {
    super.initState();
    _activeSurahNumber = widget.surahNumber;
    _loadFuture = _load(ref.read(quranDatabaseProvider));
  }

  Future<_SurahReaderData> _load(QuranDatabase db) async {
    final surah = await db.getSurahByNumber(widget.surahNumber);
    if (surah == null) {
      return const _SurahReaderData(
        surah: null,
        ayahs: [],
        mushafSegments: [],
        surahsByNumber: {},
      );
    }

    if (_isFullMushaf) {
      final allSurahs = await db.getAllSurahs();
      final surahsByNumber = {for (final s in allSurahs) s.number: s};
      final startPage = (widget.initialPage ?? surah.pageStart).clamp(1, 604);
      final ayahs = await db.getAyahsForPages(startPage, startPage);
      final segments = await db.getMushafSegmentsForPages(startPage, startPage);
      return _SurahReaderData(
        surah: surah,
        ayahs: ayahs,
        mushafSegments: segments,
        surahsByNumber: surahsByNumber,
      );
    }

    final ayahs = await db.getAyahsForSurah(
      surah.id,
      startAyah: widget.startAyah,
      endAyah: widget.endAyah,
    );
    final segments = await db.getCommitmentMushafSegments(
      surahNumber: surah.number,
      ayahs: ayahs,
      lineReference: widget.lineReference,
    );
    return _SurahReaderData(
      surah: surah,
      ayahs: ayahs,
      mushafSegments: segments,
      surahsByNumber: {surah.number: surah},
    );
  }

  Future<MushafPageBundle> _loadMushafPage(int pageNumber) async {
    final db = ref.read(quranDatabaseProvider);
    final results = await Future.wait([
      db.getAyahsForPages(pageNumber, pageNumber),
      db.getMushafSegmentsForPages(pageNumber, pageNumber),
    ]);
    return MushafPageBundle(
      pageNumber: pageNumber,
      ayahs: results[0] as List<QuranAyahRow>,
      segments: results[1] as List<MushafLineSegmentRow>,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_SurahReaderData>(
      future: _loadFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final data = snapshot.data!;
        final initialSurah = data.surah;

        if (initialSurah == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Text(AppLocalizations.of(context).surahNotFound),
            ),
          );
        }

        final displayedSurah =
            data.surahsByNumber[_activeSurahNumber] ?? initialSurah;
        final surahNamesByNumber = {
          for (final entry in data.surahsByNumber.entries)
            entry.key: entry.value.nameArabic,
        };

        return Scaffold(
          backgroundColor: const Color(0xFFFAF5EA),
          appBar: AppBar(
            backgroundColor: const Color(0xFFFAF5EA),
            title: Text(
              '${displayedSurah.number}. ${localizedSurahName(context, nameTransliteration: displayedSurah.nameTransliteration, nameArabic: displayedSurah.nameArabic, surahNumber: displayedSurah.number)}',
            ),
            actions: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 16),
                child: Center(
                  child: Text(
                    displayedSurah.nameArabic,
                    style: AppTheme.quranTextStyle(
                      fontSize: 20,
                      height: 1.3,
                      color: AppColors.deepForest,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: QuranReaderWidget(
            surahNumber: initialSurah.number,
            ayahs: data.ayahs,
            mushafMode: true,
            surahArabicName: displayedSurah.nameArabic,
            mushafLineSegments: data.mushafSegments,
            surahNamesByNumber: surahNamesByNumber,
            initialPageNumber: _isFullMushaf
                ? (widget.initialPage ?? initialSurah.pageStart).clamp(1, 604)
                : null,
            totalMushafPages: _isFullMushaf ? 604 : null,
            mushafPageLoader: _isFullMushaf ? _loadMushafPage : null,
            onMushafPageChanged: _isFullMushaf
                ? (pageNumber, primarySurahNumber) {
                    if (_activeSurahNumber != primarySurahNumber && mounted) {
                      setState(() {
                        _activeSurahNumber = primarySurahNumber;
                      });
                    }
                  }
                : null,
          ),
        );
      },
    );
  }
}
