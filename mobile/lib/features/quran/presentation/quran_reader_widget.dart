import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../../../core/storage/quran_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import 'quran_audio_controller.dart';

/// Reusable Quran reader widget used by both standalone Surah reading
/// and memorization/revision sessions.
class QuranReaderWidget extends ConsumerStatefulWidget {
  const QuranReaderWidget({
    super.key,
    required this.surahNumber,
    required this.ayahs,
    this.enableAudioControls = true,
  });

  final int surahNumber;
  final List<QuranAyahRow> ayahs;
  final bool enableAudioControls;

  @override
  ConsumerState<QuranReaderWidget> createState() => _QuranReaderWidgetState();
}

class _QuranReaderWidgetState extends ConsumerState<QuranReaderWidget> {
  double _fontSize = 26.0;
  bool _hideAllText = false;
  final Set<int> _revealedAyahIds = {};

  @override
  void initState() {
    super.initState();
    if (widget.enableAudioControls) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(quranAudioControllerProvider.notifier).loadRange(
              surahNumber: widget.surahNumber,
              ayahs: widget.ayahs,
            );
      });
    }
  }

  @override
  void didUpdateWidget(covariant QuranReaderWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enableAudioControls &&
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
      color: AppColors.offWhite,
      child: Column(
        children: [
          _buildReaderToolbar(context, l10n),
          Expanded(
            child: ListView.separated(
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
                final isHidden =
                    _hideAllText && !_revealedAyahIds.contains(ayah.id);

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
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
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
                                        .read(quranAudioControllerProvider
                                            .notifier)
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
                                fontSize: _fontSize,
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
            ),
          ),
          if (widget.enableAudioControls)
            _buildAudioBar(context, l10n, audioState),
        ],
      ),
    );
  }

  Widget _buildReaderToolbar(BuildContext context, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          IconButton(
            key: const Key('decrease_font_btn'),
            tooltip: l10n.decreaseFontSize,
            icon: const Icon(Icons.text_decrease_rounded),
            onPressed: _fontSize > 18
                ? () => setState(() => _fontSize -= 2)
                : null,
          ),
          Text(
            '${_fontSize.toInt()}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          IconButton(
            key: const Key('increase_font_btn'),
            tooltip: l10n.increaseFontSize,
            icon: const Icon(Icons.text_increase_rounded),
            onPressed: _fontSize < 38
                ? () => setState(() => _fontSize += 2)
                : null,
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
