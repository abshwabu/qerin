class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.preferredLanguage,
    required this.dailyGoalMinutes,
    this.level = 'beginner',
    this.onboardingCompletedAt,
    this.isOfflineGuest = false,
  });

  final int id;
  final String name;
  final String email;
  final String preferredLanguage;
  final int dailyGoalMinutes;
  final String level;
  final DateTime? onboardingCompletedAt;
  final bool isOfflineGuest;

  bool get hasCompletedOnboarding => onboardingCompletedAt != null;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final completedStr = json['onboarding_completed_at'] as String?;
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? 'Offline Learner',
      email: (json['email'] as String?) ?? '',
      preferredLanguage: (json['preferred_language'] as String?) ?? 'en',
      dailyGoalMinutes: (json['daily_goal_minutes'] as num?)?.toInt() ?? 15,
      level: (json['level'] as String?) ?? 'beginner',
      onboardingCompletedAt:
          completedStr != null ? DateTime.tryParse(completedStr) : null,
      isOfflineGuest: json['is_offline_guest'] == true,
    );
  }

  UserModel copyWith({
    String? name,
    String? preferredLanguage,
    int? dailyGoalMinutes,
    String? level,
    DateTime? onboardingCompletedAt,
    bool? isOfflineGuest,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      level: level ?? this.level,
      onboardingCompletedAt:
          onboardingCompletedAt ?? this.onboardingCompletedAt,
      isOfflineGuest: isOfflineGuest ?? this.isOfflineGuest,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'preferred_language': preferredLanguage,
      'daily_goal_minutes': dailyGoalMinutes,
      'level': level,
      'onboarding_completed_at': onboardingCompletedAt?.toIso8601String(),
      'is_offline_guest': isOfflineGuest,
    };
  }
}
