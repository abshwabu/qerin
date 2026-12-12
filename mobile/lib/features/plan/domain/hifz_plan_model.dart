class HifzPlanModel {
  const HifzPlanModel({
    required this.id,
    required this.level,
    required this.hasTeacher,
    required this.socialMode,
    required this.dailyMinutes,
    required this.dailyLines,
    this.isRevisionOnly = false,
    this.dailyPages,
    required this.sessionTime,
    this.customSessionTime,
    required this.revisionPreference,
    this.startingSurahId,
    required this.pathwaySurahIds,
    this.memorizedCount = 0,
  });

  final int id;
  final String level;
  final bool hasTeacher;
  final String socialMode;
  final int dailyMinutes;
  final int dailyLines;
  final bool isRevisionOnly;
  final int? dailyPages;
  final String sessionTime;
  final String? customSessionTime;
  final String revisionPreference;
  final int? startingSurahId;
  final List<int> pathwaySurahIds;
  final int memorizedCount;

  factory HifzPlanModel.fromJson(
    Map<String, dynamic> json, {
    int memorizedCount = 0,
  }) {
    final pathway = (json['pathway_surah_ids'] as List<dynamic>? ?? [])
        .map((e) => (e as num).toInt())
        .toList();

    return HifzPlanModel(
      id: (json['id'] as num).toInt(),
      level: (json['level'] as String?) ?? 'beginner',
      hasTeacher: (json['has_teacher'] as bool?) ?? false,
      socialMode: (json['social_mode'] as String?) ?? 'independent',
      dailyMinutes: (json['daily_minutes'] as num?)?.toInt() ?? 15,
      dailyLines: (json['daily_lines'] as num?)?.toInt() ?? 3,
      isRevisionOnly: (json['is_revision_only'] as bool?) ??
          memorizedCount >= 114,
      dailyPages: (json['daily_pages'] as num?)?.toInt(),
      sessionTime: (json['session_time'] as String?) ?? 'fajr',
      customSessionTime: json['custom_session_time'] as String?,
      revisionPreference: (json['revision_preference'] as String?) ?? 'balanced',
      startingSurahId: (json['starting_surah_id'] as num?)?.toInt(),
      pathwaySurahIds: pathway,
      memorizedCount: memorizedCount,
    );
  }
}
