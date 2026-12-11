import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../../../core/storage/quran_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import 'mushaf_ornaments.dart';
import 'quran_audio_controller.dart';

/// Bundle of Medina Mushaf data for a single page (1..604).
class MushafPageBundle {
  const MushafPageBundle({
    required this.pageNumber,
    required this.ayahs,
    required this.segments,
  });

  final int pageNumber;
  final List<QuranAyahRow> ayahs;
  final List<MushafLineSegmentRow> segments;
}

/// Reusable Quran reader widget used by both standalone Surah reading
/// (exact 15-line Medina Mushaf pages) and daily commitment / revision sessions.
class QuranReaderWidget extends ConsumerStatefulWidget {
  const QuranReaderWidget({
    super.key,
    required this.surahNumber,
    required this.ayahs,
    this.enableAudioControls = true,
    this.mushafMode = false,
    this.surahArabicName,
    this.mushafLineSegments = const [],
    this.surahNamesByNumber = const {},
    this.initialPageNumber,
    this.totalMushafPages,
    this.mushafPageLoader,
    this.onMushafPageChanged,
  });

  final int surahNumber;
  final List<QuranAyahRow> ayahs;
  final bool enableAudioControls;
  final bool mushafMode;
  final String? surahArabicName;
  final List<MushafLineSegmentRow> mushafLineSegments;
  final Map<int, String> surahNamesByNumber;

  /// Starting Medina Mushaf page (1..604) when using [mushafPageLoader].
  final int? initialPageNumber;

  /// Total Medina Mushaf pages (defaults to 604 when [mushafPageLoader] is set).
  final int? totalMushafPages;

  /// Lazy loader for any Medina Mushaf page (1..604) to support seamless
  /// horizontal swiping across surahs.
  final Future<MushafPageBundle> Function(int pageNumber)? mushafPageLoader;

  /// Called when the visible Medina Mushaf page changes.
  final void Function(int pageNumber, int primarySurahNumber)?
      onMushafPageChanged;

  @override
  ConsumerState<QuranReaderWidget> createState() => _QuranReaderWidgetState();
}

class _QuranReaderWidgetState extends ConsumerState<QuranReaderWidget> {
  static const double _fixedAyahFontSize = 24.0;
  static const double _mushafBaseFontSize = 22.0;

  bool _hideAllText = false;
  final Set<int> _revealedAyahIds = {};
  final List<TapGestureRecognizer> _mushafRecognizers = [];

  PageController? _pageController;
  final Map<int, MushafPageBundle> _loadedPages = {};
  final Set<int> _loadingPages = {};
  int _currentMushafPage = 1;

  bool get _isDynamicMushaf =>
      widget.mushafMode && widget.mushafPageLoader != null;

  int get _totalPages => widget.totalMushafPages ?? 604;

  @override
  void dispose() {
    _pageController?.dispose();
    for (final r in _mushafRecognizers) {
      r.dispose();
    }
    super.dispose();
  }

  void _clearRecognizers() {
    for (final r in _mushafRecognizers) {
      r.dispose();
    }
    _mushafRecognizers.clear();
  }

  @override
  void initState() {
    super.initState();
    if (_isDynamicMushaf) {
      _currentMushafPage = (widget.initialPageNumber ?? 1).clamp(1, _totalPages);
      _pageController = PageController(initialPage: _currentMushafPage - 1);
      if (widget.mushafLineSegments.isNotEmpty) {
        _loadedPages[_currentMushafPage] = MushafPageBundle(
          pageNumber: _currentMushafPage,
          ayahs: widget.ayahs,
          segments: widget.mushafLineSegments,
        );
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _ensurePageLoaded(_currentMushafPage, syncAudio: true);
        _prefetchAdjacent(_currentMushafPage);
      });
    } else if (widget.mushafMode) {
      _pageController = PageController();
      if (widget.enableAudioControls) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ref.read(quranAudioControllerProvider.notifier).loadRange(
                surahNumber: widget.surahNumber,
                ayahs: widget.ayahs,
              );
        });
      }
    } else if (widget.enableAudioControls) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(quranAudioControllerProvider.notifier).loadRange(
              surahNumber: widget.surahNumber,
              ayahs: widget.ayahs,
            );
      });
    }
  }

  Future<void> _ensurePageLoaded(
    int pageNumber, {
    bool syncAudio = false,
  }) async {
    final loader = widget.mushafPageLoader;
    if (loader == null || pageNumber < 1 || pageNumber > _totalPages) return;

    MushafPageBundle? bundle = _loadedPages[pageNumber];
    if (bundle == null) {
      if (_loadingPages.contains(pageNumber)) return;
      _loadingPages.add(pageNumber);
      try {
        bundle = await loader(pageNumber);
        if (!mounted) return;
        setState(() {
          _loadedPages[pageNumber] = bundle!;
        });
      } finally {
        _loadingPages.remove(pageNumber);
      }
    }

    if (!mounted) return;
    if (pageNumber == _currentMushafPage) {
      final primarySurah = bundle.segments.isNotEmpty
          ? bundle.segments.first.surahNumber
          : widget.surahNumber;
      widget.onMushafPageChanged?.call(pageNumber, primarySurah);
      if (syncAudio && widget.enableAudioControls && bundle.ayahs.isNotEmpty) {
        ref.read(quranAudioControllerProvider.notifier).loadRange(
              surahNumber: primarySurah,
              ayahs: bundle.ayahs,
            );
      }
    }
  }

  void _prefetchAdjacent(int pageNumber) {
    if (pageNumber + 1 <= _totalPages) {
      _ensurePageLoaded(pageNumber + 1);
    }
    if (pageNumber - 1 >= 1) {
      _ensurePageLoaded(pageNumber - 1);
    }
  }

  void _onDynamicPageChanged(int pageIndex) {
    final pageNumber = pageIndex + 1;
    if (_currentMushafPage == pageNumber) return;
    setState(() {
      _currentMushafPage = pageNumber;
    });
    _ensurePageLoaded(pageNumber, syncAudio: true);
    _prefetchAdjacent(pageNumber);
  }

  @override
  void didUpdateWidget(covariant QuranReaderWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isDynamicMushaf &&
        widget.enableAudioControls &&
        (oldWidget.surahNumber != widget.surahNumber ||
            oldWidget.ayahs.length != widget.ayahs.length)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(quranAudioControllerProvider.notifier).loadRange(
              surahNumber: widget.surahNumber,
              ayahs: widget.ayahs,
            );
      });
    }
  }

  void _toggleHideAll() {
    setState(() {
      _hideAllText = !_hideAllText;
      _revealedAyahIds.clear();
    });
  }

  void _toggleRevealAyah(int ayahId) {
    if (!_hideAllText) return;
    setState(() {
      if (_revealedAyahIds.contains(ayahId)) {
        _revealedAyahIds.remove(ayahId);
      } else {
        _revealedAyahIds.add(ayahId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final audioState = widget.enableAudioControls
        ? ref.watch(quranAudioControllerProvider)
        : const QuranAudioState();

    return Container(
      color: widget.mushafMode ? const Color(0xFFFAF5EA) : AppColors.offWhite,
      child: Column(
        children: [
          _buildReaderToolbar(context, l10n),
          Expanded(
            child: widget.mushafMode
                ? _buildMushafView(context, l10n, audioState)
                : _buildAyahByAyahView(context, l10n, audioState),
          ),
          if (widget.enableAudioControls)
            _buildAudioBar(context, l10n, audioState),
        ],
      ),
    );
  }

  List<MushafLineSegmentRow> _fallbackSegmentsFromAyahs() {
    final segments = <MushafLineSegmentRow>[];
    var id = 1;
    final pages = <int, List<QuranAyahRow>>{};
    for (final ayah in widget.ayahs) {
      pages.putIfAbsent(ayah.pageNumber, () => []).add(ayah);
    }

    for (final entry in pages.entries) {
      final pageNumber = entry.key;
      final pageAyahs = entry.value;
      var lineCursor = 1;

      if (pageAyahs.first.numberInSurah == 1 && widget.surahArabicName != null) {
        segments.add(
          MushafLineSegmentRow(
            id: id++,
            pageNumber: pageNumber,
            lineNumber: lineCursor++,
            segmentOrder: 0,
            lineType: 'surah_header',
            surahNumber: widget.surahNumber,
            ayahId: null,
            numberInSurah: null,
            textUthmani: widget.surahArabicName!,
            hasAyahEnd: 0,
          ),
        );
        if (widget.surahNumber != 1 && widget.surahNumber != 9) {
          segments.add(
            MushafLineSegmentRow(
              id: id++,
              pageNumber: pageNumber,
              lineNumber: lineCursor++,
              segmentOrder: 0,
              lineType: 'basmalah',
              surahNumber: widget.surahNumber,
              ayahId: null,
              numberInSurah: null,
              textUthmani: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
              hasAyahEnd: 0,
            ),
          );
        }
      }

      final byLine = <int, List<QuranAyahRow>>{};
      for (final ayah in pageAyahs) {
        final ln = ayah.lineStart ?? lineCursor;
        byLine.putIfAbsent(ln, () => []).add(ayah);
      }
      final sortedLines = byLine.keys.toList()..sort();
      for (final ln in sortedLines) {
        final lineAyahs = byLine[ln]!;
        for (var order = 0; order < lineAyahs.length; order++) {
          final ayah = lineAyahs[order];
          segments.add(
            MushafLineSegmentRow(
              id: id++,
              pageNumber: pageNumber,
              lineNumber: ln,
              segmentOrder: order,
              lineType: 'text',
              surahNumber: widget.surahNumber,
              ayahId: ayah.id,
              numberInSurah: ayah.numberInSurah,
              textUthmani: ayah.textUthmani.trim(),
              hasAyahEnd: 1,
            ),
          );
        }
      }
    }
    return segments;
  }

  Widget _buildMushafView(
    BuildContext context,
    AppLocalizations l10n,
    QuranAudioState audioState,
  ) {
    _clearRecognizers();

    if (_isDynamicMushaf) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: PageView.builder(
          key: const Key('mushaf_page_view'),
          controller: _pageController,
          itemCount: _totalPages,
          onPageChanged: _onDynamicPageChanged,
          itemBuilder: (context, pageIdx) {
            final pageNumber = pageIdx + 1;
            final bundle = _loadedPages[pageNumber];
            if (bundle == null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _ensurePageLoaded(pageNumber);
              });
              return const Center(child: CircularProgressIndicator());
            }

            final ayahIndexById = <int, int>{};
            for (var i = 0; i < bundle.ayahs.length; i++) {
              ayahIndexById[bundle.ayahs[i].id] = i;
            }
            final juzNumber =
                bundle.ayahs.isNotEmpty ? bundle.ayahs.first.juzNumber : 1;

            final linesMap = <int, List<MushafLineSegmentRow>>{};
            for (final seg in bundle.segments) {
              linesMap.putIfAbsent(seg.lineNumber, () => []).add(seg);
            }

            if (linesMap.isEmpty) {
              return const SizedBox.shrink();
            }

            return _buildMedinaMushafPage(
              pageNumber: pageNumber,
              juzNumber: juzNumber,
              linesMap: linesMap,
              ayahIndexById: ayahIndexById,
              audioState: audioState,
            );
          },
        ),
      );
    }

    final segments = widget.mushafLineSegments.isNotEmpty
        ? widget.mushafLineSegments
        : _fallbackSegmentsFromAyahs();

    // Map ayahId -> index in widget.ayahs for audio playback & highlighting.
    final ayahIndexById = <int, int>{};
    final juzByPage = <int, int>{};
    for (var i = 0; i < widget.ayahs.length; i++) {
      final ayah = widget.ayahs[i];
      ayahIndexById[ayah.id] = i;
      juzByPage.putIfAbsent(ayah.pageNumber, () => ayah.juzNumber);
    }

    // Group segments by pageNumber -> lineNumber -> ordered segments.
    final pageLines = <int, Map<int, List<MushafLineSegmentRow>>>{};
    for (final seg in segments) {
      pageLines
          .putIfAbsent(seg.pageNumber, () => {})
          .putIfAbsent(seg.lineNumber, () => [])
          .add(seg);
    }

    final pageNumbers = pageLines.keys.toList()..sort();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: PageView.builder(
        key: const Key('mushaf_page_view'),
        controller: _pageController,
        itemCount: pageNumbers.length,
        itemBuilder: (context, pageIdx) {
          final pageNumber = pageNumbers[pageIdx];
          final linesMap = pageLines[pageNumber]!;
          final juzNumber = juzByPage[pageNumber] ??
              (widget.ayahs.isNotEmpty ? widget.ayahs.first.juzNumber : 1);

          return _buildMedinaMushafPage(
            pageNumber: pageNumber,
            juzNumber: juzNumber,
            linesMap: linesMap,
            ayahIndexById: ayahIndexById,
            audioState: audioState,
          );
        },
      ),
    );
  }

  Widget _buildMedinaMushafPage({
    required int pageNumber,
    required int juzNumber,
    required Map<int, List<MushafLineSegmentRow>> linesMap,
    required Map<int, int> ayahIndexById,
    required QuranAudioState audioState,
  }) {
    final isOpeningPage = pageNumber == 1 || pageNumber == 2;
    final sortedLineNumbers = linesMap.keys.toList()..sort();
    final firstSeg = linesMap[sortedLineNumbers.first]!.first;
    final headerSurahNumber = firstSeg.surahNumber;
    final headerSurahName = widget.surahNamesByNumber[headerSurahNumber] ??
        widget.surahArabicName;

    const headerStyle = TextStyle(
      fontSize: 13,
      color: Color(0xFF4B6443),
      fontWeight: FontWeight.w600,
    );

    return KeyedSubtree(
      key: Key('mushaf_page_$pageNumber'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            const headerBarHeight = 26.0;
            const frameVerticalChrome = 18.0;
            final availableForLines =
                (constraints.maxHeight - headerBarHeight - frameVerticalChrome)
                    .clamp(240.0, 900.0);

            final lineCount = sortedLineNumbers.length.clamp(1, 15);
            final isCommitmentSlice =
                !isOpeningPage && !_isDynamicMushaf && lineCount < 15;
            final lineHeight = isOpeningPage
                ? ((availableForLines - 40) / lineCount).clamp(32.0, 52.0)
                : isCommitmentSlice
                    ? 44.0
                    : (availableForLines / 15).clamp(24.0, 52.0);

            final lineWidgets = <Widget>[];
            for (final lineNum in sortedLineNumbers) {
              final lineSegments = linesMap[lineNum]!;
              lineWidgets.add(
                KeyedSubtree(
                  key: Key('mushaf_page_${pageNumber}_line_$lineNum'),
                  child: _buildMushafLine(
                    lineSegments: lineSegments,
                    lineHeight: lineHeight,
                    ayahIndexById: ayahIndexById,
                    audioState: audioState,
                  ),
                ),
              );
            }

            final pageBody = Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: lineWidgets,
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Classic Madani Mushaf page top bar: Surah | Page | Juz
                SizedBox(
                  height: headerBarHeight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            headerSurahName != null
                                ? 'سُورَةُ $headerSurahName'
                                : toArabicIndicDigits(headerSurahNumber),
                            style: headerStyle,
                          ),
                          Text(
                            toArabicIndicDigits(pageNumber),
                            style: headerStyle,
                          ),
                          Text(
                            'الجزء ${toArabicIndicDigits(juzNumber)}',
                            style: headerStyle,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: isOpeningPage
                      ? Center(
                          child: MushafOpeningPageFrame(child: pageBody),
                        )
                      : isCommitmentSlice
                          ? Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFAF5EA),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFFD8CEB8),
                                    width: 1.0,
                                  ),
                                ),
                                child: pageBody,
                              ),
                            )
                          : Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAF5EA),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFFD8CEB8),
                                  width: 1.0,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final w in lineWidgets)
                                    Expanded(child: w),
                                ],
                              ),
                            ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMushafLine({
    required List<MushafLineSegmentRow> lineSegments,
    required double lineHeight,
    required Map<int, int> ayahIndexById,
    required QuranAudioState audioState,
  }) {
    final first = lineSegments.first;

    if (first.lineType == 'surah_header') {
      return SizedBox(
        height: lineHeight,
        child: Center(
          child: MushafSurahBanner(
            surahArabicName: first.textUthmani,
            height: lineHeight - 2,
          ),
        ),
      );
    }

    if (first.lineType == 'basmalah') {
      return SizedBox(
        height: lineHeight,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              first.textUthmani,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              maxLines: 1,
              softWrap: false,
              textScaler: TextScaler.noScaling,
              style: AppTheme.quranTextStyle(
                fontSize: _mushafBaseFontSize * 0.92,
                height: 1.4,
                color: const Color(0xFF141414),
              ),
            ),
          ),
        ),
      );
    }

    const markerSize = 21.0;
    final spans = <InlineSpan>[];

    for (var i = 0; i < lineSegments.length; i++) {
      final seg = lineSegments[i];
      final ayahId = seg.ayahId;
      final globalIndex = ayahId != null ? ayahIndexById[ayahId] : null;
      final isCurrentAudio = widget.enableAudioControls &&
          audioState.isPlaying &&
          globalIndex != null &&
          audioState.currentIndex == globalIndex;
      final isHidden =
          _hideAllText && ayahId != null && !_revealedAyahIds.contains(ayahId);

      void onAyahTap() {
        if (_hideAllText && ayahId != null) {
          _toggleRevealAyah(ayahId);
        } else if (widget.enableAudioControls && globalIndex != null) {
          ref.read(quranAudioControllerProvider.notifier).playIndex(globalIndex);
        }
      }

      final recognizer = TapGestureRecognizer()..onTap = onAyahTap;
      _mushafRecognizers.add(recognizer);

      final segmentText = seg.textUthmani.trim();
      if (segmentText.isNotEmpty) {
        final display = isHidden ? ' ••••• ' : segmentText;
        spans.add(
          TextSpan(
            text: i < lineSegments.length - 1 || seg.hasAyahEnd == 1
                ? '$display '
                : display,
            recognizer: recognizer,
            style: AppTheme.quranTextStyle(
              fontSize: _mushafBaseFontSize,
              height: 1.5,
              color: isHidden ? AppColors.inkMuted : const Color(0xFF141414),
            ).copyWith(
              backgroundColor:
                  isCurrentAudio ? AppColors.warmSandLight : null,
            ),
          ),
        );
      }

      if (seg.hasAyahEnd == 1 && seg.numberInSurah != null) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: GestureDetector(
              onTap: onAyahTap,
              child: MushafAyahMarker(
                ayahNumber: seg.numberInSurah!,
                size: markerSize,
                highlighted: isCurrentAudio,
              ),
            ),
          ),
        );
        if (i < lineSegments.length - 1) {
          spans.add(const TextSpan(text: ' '));
        }
      }
    }

    return SizedBox(
      height: lineHeight,
      width: double.infinity,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Align(
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: Text.rich(
              TextSpan(children: spans),
              maxLines: 1,
              softWrap: false,
              textAlign: TextAlign.center,
              textScaler: TextScaler.noScaling,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAyahByAyahView(
    BuildContext context,
    AppLocalizations l10n,
    QuranAudioState audioState,
  ) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      itemCount: widget.ayahs.length,
      separatorBuilder: (_, __) => const Divider(
        height: 28,
        color: AppColors.border,
      ),
      itemBuilder: (context, index) {
        final ayah = widget.ayahs[index];
        final isCurrentAudio = widget.enableAudioControls &&
            audioState.isPlaying &&
            audioState.currentIndex == index;
        final isHidden = _hideAllText && !_revealedAyahIds.contains(ayah.id);

        return InkWell(
          key: ValueKey('ayah_tile_${ayah.id}'),
          borderRadius: BorderRadius.circular(12),
          onTap: () => _toggleRevealAyah(ayah.id),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isCurrentAudio
                  ? AppColors.warmSandLight.withValues(alpha: 0.65)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isCurrentAudio
                    ? AppColors.deepForest
                    : AppColors.border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warmSandLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        ayah.verseKey,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.deepForest,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          l10n.pageJuzLabel(
                            ayah.pageNumber,
                            ayah.juzNumber,
                          ),
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppColors.inkMuted),
                        ),
                        if (widget.enableAudioControls) ...[
                          const SizedBox(width: 8),
                          IconButton(
                            icon: Icon(
                              isCurrentAudio
                                  ? Icons.graphic_eq_rounded
                                  : Icons.play_circle_outline_rounded,
                              color: AppColors.deepForest,
                            ),
                            onPressed: () => ref
                                .read(quranAudioControllerProvider.notifier)
                                .playIndex(index),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (isHidden)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.offWhite,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      l10n.tapToRevealAyah(ayah.numberInSurah),
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: AppColors.inkMuted),
                    ),
                  )
                else
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      ayah.textUthmani,
                      textAlign: TextAlign.right,
                      style: AppTheme.quranTextStyle(
                        fontSize: _fixedAyahFontSize,
                        height: 2.0,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReaderToolbar(BuildContext context, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: widget.mushafMode ? const Color(0xFFF5EFE0) : AppColors.surface,
        border: const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (widget.mushafMode)
            Text(
              'مُصْحَفُ الْمَدِينَة',
              textDirection: TextDirection.rtl,
              style: AppTheme.quranTextStyle(
                fontSize: 15,
                height: 1.3,
                color: const Color(0xFF4B6443),
              ),
            ),
          const Spacer(),
          TextButton.icon(
            key: const Key('toggle_hide_text_btn'),
            onPressed: _toggleHideAll,
            icon: Icon(
              _hideAllText
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              size: 18,
            ),
            label: Text(_hideAllText ? l10n.showText : l10n.hideText),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioBar(
    BuildContext context,
    AppLocalizations l10n,
    QuranAudioState audioState,
  ) {
    final controller = ref.read(quranAudioControllerProvider.notifier);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.deepForest,
                    foregroundColor: AppColors.offWhite,
                  ),
                  onPressed: controller.togglePlayPause,
                  icon: Icon(
                    audioState.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        audioState.currentAyah != null
                            ? l10n.ayahLabel(audioState.currentAyah!.verseKey)
                            : l10n.readyToPlay,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        l10n.repeatSpeedLabel(
                          audioState.currentRepeat,
                          audioState.repeatPerAyah,
                          '${audioState.speed}',
                        ),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.inkMuted,
                            ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<int>(
                  tooltip: l10n.repeatRangeTooltip,
                  initialValue: audioState.repeatPerAyah,
                  onSelected: controller.setRepeatPerAyah,
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 1,
                      child: Text(l10n.repeatPerAyahMenu(1)),
                    ),
                    PopupMenuItem(
                      value: 3,
                      child: Text(l10n.repeatPerAyahMenu(3)),
                    ),
                    PopupMenuItem(
                      value: 5,
                      child: Text(l10n.repeatPerAyahMenu(5)),
                    ),
                    PopupMenuItem(
                      value: 10,
                      child: Text(l10n.repeatPerAyahMenu(10)),
                    ),
                  ],
                  child: Chip(
                    label: Text('${audioState.repeatPerAyah}x'),
                    backgroundColor: AppColors.warmSandLight,
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  tooltip: l10n.repeatRangeTooltip,
                  onPressed: controller.toggleRepeatRange,
                  style: audioState.loopMode != QuranLoopMode.off
                      ? IconButton.styleFrom(
                          backgroundColor: AppColors.warmSandLight,
                        )
                      : null,
                  icon: Icon(
                    audioState.loopMode == QuranLoopMode.ayah
                        ? Icons.repeat_one_rounded
                        : Icons.repeat_rounded,
                    color: audioState.loopMode != QuranLoopMode.off
                        ? AppColors.deepForest
                        : AppColors.inkMuted,
                  ),
                ),
                PopupMenuButton<double>(
                  tooltip: l10n.playbackSpeedTooltip,
                  initialValue: audioState.speed,
                  onSelected: controller.setSpeed,
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 0.75, child: Text('0.75x')),
                    PopupMenuItem(value: 1.0, child: Text('1.0x')),
                    PopupMenuItem(value: 1.25, child: Text('1.25x')),
                    PopupMenuItem(value: 1.5, child: Text('1.5x')),
                  ],
                  child: Text(
                    '${audioState.speed}x',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.deepForest,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: audioState.isRangeCached
                      ? l10n.audioCachedTooltip
                      : l10n.cacheAudioTooltip,
                  onPressed: audioState.isCaching || audioState.isRangeCached
                      ? null
                      : controller.cacheCurrentRange,
                  icon: audioState.isCaching
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          audioState.isRangeCached
                              ? Icons.offline_pin_rounded
                              : Icons.download_for_offline_outlined,
                          color: audioState.isRangeCached
                              ? AppColors.deepForest
                              : AppColors.inkMuted,
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
