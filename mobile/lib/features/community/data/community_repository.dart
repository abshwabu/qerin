import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/storage/app_database.dart';

class SharedMilestone {
  const SharedMilestone({required this.key, required this.title});

  final String key;
  final String title;
}

class PartnerOverview {
  const PartnerOverview({
    this.partnershipId,
    this.inviteCode,
    this.status,
    this.partnerName,
    this.shareMyMilestones = false,
    this.completedSessionToday,
    this.activeDaysLast7,
    this.activeDaysLast30,
    this.sharedMilestones = const [],
    this.checkins = const [],
  });

  final int? partnershipId;
  final String? inviteCode;
  final String? status;
  final String? partnerName;
  final bool shareMyMilestones;
  final bool? completedSessionToday;
  final int? activeDaysLast7;
  final int? activeDaysLast30;
  final List<SharedMilestone> sharedMilestones;
  final List<Map<String, dynamic>> checkins;
}

class NotificationPrefsModel {
  const NotificationPrefsModel({
    required this.sessionReminderEnabled,
    required this.revisionReminderEnabled,
    required this.partnerEncouragementEnabled,
    required this.quietHoursStart,
    required this.quietHoursEnd,
  });

  final bool sessionReminderEnabled;
  final bool revisionReminderEnabled;
  final bool partnerEncouragementEnabled;
  final String quietHoursStart;
  final String quietHoursEnd;

  factory NotificationPrefsModel.fromJson(Map<String, dynamic> json) {
    return NotificationPrefsModel(
      sessionReminderEnabled:
          (json['session_reminder_enabled'] as bool?) ?? true,
      revisionReminderEnabled:
          (json['revision_reminder_enabled'] as bool?) ?? true,
      partnerEncouragementEnabled:
          (json['partner_encouragement_enabled'] as bool?) ?? true,
      quietHoursStart: (json['quiet_hours_start'] as String?) ?? '22:00',
      quietHoursEnd: (json['quiet_hours_end'] as String?) ?? '05:00',
    );
  }
}

class CommunityRepository {
  CommunityRepository(this._dio, this._db);

  final Dio _dio;
  final AppDatabase _db;

  static const _cacheKey = 'cached_partner_overview_json';

  Future<PartnerOverview> fetchActivePartnership() async {
    try {
      final resp = await _dio.get<Map<String, dynamic>>('/partners/active');
      final body = resp.data!;
      await _db.setPreference(_cacheKey, jsonEncode(body));
      return _parseOverview(body);
    } on DioException {
      final cachedRaw = await _db.getPreference(_cacheKey);
      if (cachedRaw != null && cachedRaw.isNotEmpty) {
        return _parseOverview(jsonDecode(cachedRaw) as Map<String, dynamic>);
      }
      rethrow;
    }
  }

  PartnerOverview _parseOverview(Map<String, dynamic> body) {
    final p = body['partnership'] as Map<String, dynamic>?;
    if (p == null) {
      return const PartnerOverview();
    }

    final partner = p['partner'] as Map<String, dynamic>?;
    final statusMap = body['partner_status'] as Map<String, dynamic>?;
    final consistency =
        statusMap?['consistency_summary'] as Map<String, dynamic>?;
    final milestones =
        (statusMap?['shared_milestones'] as List<dynamic>? ?? [])
            .map((e) {
              final m = e as Map<String, dynamic>;
              return SharedMilestone(
                key: (m['key'] ?? '').toString(),
                title: (m['title'] ?? '').toString(),
              );
            })
            .toList();
    final checkins = (body['checkins'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();

    return PartnerOverview(
      partnershipId: (p['id'] as num).toInt(),
      inviteCode: p['invite_code'] as String?,
      status: p['status'] as String?,
      partnerName: partner?['name'] as String?,
      shareMyMilestones: (p['share_my_milestones'] as bool?) ?? false,
      completedSessionToday: statusMap?['completed_session_today'] as bool?,
      activeDaysLast7: (consistency?['active_days_last_7'] as num?)?.toInt(),
      activeDaysLast30: (consistency?['active_days_last_30'] as num?)?.toInt(),
      sharedMilestones: milestones,
      checkins: checkins,
    );
  }

  Future<void> createInvite() async {
    await _dio.post<void>('/partners/invite');
  }

  Future<void> acceptInvite(String code) async {
    await _dio.post<void>('/partners/accept', data: {'invite_code': code});
  }

  Future<void> updatePrivacy(bool shareMilestones) async {
    await _dio.patch<void>(
      '/partners/privacy',
      data: {'share_milestones': shareMilestones},
    );
  }

  Future<void> sendCheckin({
    required int partnershipId,
    required String type,
    required String message,
  }) async {
    await _dio.post<void>(
      '/partners/$partnershipId/checkin',
      data: {'type': type, 'message': message},
    );
  }

  Future<void> unpair(int partnershipId) async {
    await _dio.post<void>('/partners/$partnershipId/unpair');
  }

  Future<void> block(int partnershipId, {String? reason}) async {
    await _dio.post<void>(
      '/partners/$partnershipId/block',
      data: {if (reason != null && reason.isNotEmpty) 'reason': reason},
    );
  }

  Future<NotificationPrefsModel> fetchNotificationPrefs() async {
    final resp =
        await _dio.get<Map<String, dynamic>>('/notifications/preferences');
    return NotificationPrefsModel.fromJson(
      resp.data!['data'] as Map<String, dynamic>,
    );
  }

  Future<NotificationPrefsModel> updateNotificationPrefs({
    bool? sessionReminderEnabled,
    bool? revisionReminderEnabled,
    bool? partnerEncouragementEnabled,
  }) async {
    final resp = await _dio.patch<Map<String, dynamic>>(
      '/notifications/preferences',
      data: {
        if (sessionReminderEnabled != null)
          'session_reminder_enabled': sessionReminderEnabled,
        if (revisionReminderEnabled != null)
          'revision_reminder_enabled': revisionReminderEnabled,
        if (partnerEncouragementEnabled != null)
          'partner_encouragement_enabled': partnerEncouragementEnabled,
      },
    );
    return NotificationPrefsModel.fromJson(
      resp.data!['data'] as Map<String, dynamic>,
    );
  }
}

final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  return CommunityRepository(
    ref.watch(dioProvider),
    ref.watch(appDatabaseProvider),
  );
});
