import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/storage/app_database.dart';
import '../domain/user_model.dart';

class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

class AuthRepository {
  AuthRepository({
    required Dio dio,
    required FlutterSecureStorage storage,
    required AppDatabase db,
  })  : _dio = dio,
        _storage = storage,
        _db = db;

  final Dio _dio;
  final FlutterSecureStorage _storage;
  final AppDatabase _db;

  Future<UserModel?> restoreSession() async {
    final token = await _storage.read(key: 'auth_token');
    if (token == null || token.isEmpty) {
      final isOffline = await _db.getPreference('offline_mode');
      if (isOffline == 'true') {
        final rawJson = await _db.getPreference('cached_user_json');
        if (rawJson != null && rawJson.isNotEmpty) {
          return UserModel.fromJson(
            jsonDecode(rawJson) as Map<String, dynamic>,
          );
        }
        return const UserModel(
          id: 0,
          name: 'Offline Learner',
          email: '',
          preferredLanguage: 'en',
          dailyGoalMinutes: 15,
          isOfflineGuest: true,
        );
      }
      return null;
    }

    try {
      return await fetchProfile();
    } on DioException {
      final rawJson = await _db.getPreference('cached_user_json');
      if (rawJson != null && rawJson.isNotEmpty) {
        return UserModel.fromJson(
          jsonDecode(rawJson) as Map<String, dynamic>,
        );
      }
      final cached = await _db.getCachedUserProfile();
      if (cached == null) return null;
      return UserModel(
        id: cached.id,
        name: cached.name,
        email: cached.email,
        preferredLanguage: cached.preferredLanguage,
        dailyGoalMinutes: cached.dailyGoalMinutes,
      );
    }
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String preferredLanguage,
    int dailyGoalMinutes = 15,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
          'preferred_language': preferredLanguage,
          'daily_goal_minutes': dailyGoalMinutes,
        },
      );
      return _handleAuthResponse(response.data!);
    } on DioException catch (e) {
      throw AuthException(_extractError(e));
    }
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );
      return _handleAuthResponse(response.data!);
    } on DioException catch (e) {
      throw AuthException(_extractError(e));
    }
  }

  Future<void> forgotPassword({required String email}) async {
    try {
      await _dio.post<void>(
        '/auth/forgot-password',
        data: {'email': email},
      );
    } on DioException catch (e) {
      throw AuthException(_extractError(e));
    }
  }

  Future<UserModel> fetchProfile() async {
    final response = await _dio.get<Map<String, dynamic>>('/profile');
    final data = response.data!['data'] as Map<String, dynamic>;
    final user = UserModel.fromJson(data);
    await _cacheUser(user);
    return user;
  }

  Future<UserModel> updateProfile({
    String? name,
    String? preferredLanguage,
    int? dailyGoalMinutes,
  }) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/profile',
        data: {
          if (name != null) 'name': name,
          if (preferredLanguage != null)
            'preferred_language': preferredLanguage,
          if (dailyGoalMinutes != null) 'daily_goal_minutes': dailyGoalMinutes,
        },
      );
      final data = response.data!['data'] as Map<String, dynamic>;
      final user = UserModel.fromJson(data);
      await _cacheUser(user);
      return user;
    } on DioException catch (e) {
      throw AuthException(_extractError(e));
    }
  }

  Future<UserModel> enterOfflineMode({
    required String preferredLanguage,
    int dailyGoalMinutes = 15,
  }) async {
    await _storage.delete(key: 'auth_token');
    await _db.setPreference('offline_mode', 'true');
    final guest = UserModel(
      id: 0,
      name: 'Offline Learner',
      email: '',
      preferredLanguage: preferredLanguage,
      dailyGoalMinutes: dailyGoalMinutes,
      isOfflineGuest: true,
    );
    await _cacheUser(guest);
    return guest;
  }

  Future<void> logout() async {
    final isOffline = await _db.getPreference('offline_mode') == 'true';
    try {
      if (!isOffline) {
        await _dio.post<void>('/auth/logout');
      }
    } on DioException {
      // Clear local credentials even if offline.
    } finally {
      await _storage.delete(key: 'auth_token');
      await _db.setPreference('offline_mode', '');
      await _db.clearCachedUserProfiles();
      await _db.setPreference('cached_user_json', '');
      await _db.setPreference('cached_hifz_plan_json', '');
      await _db.setPreference('cached_journey_json', '');
      await _db.setPreference('completed_commitment_date', '');
      await _db.setPreference('cached_today_target_json', '');
      await _db.setPreference('cached_salah_overview_json', '');
      await _db.setPreference('cached_partner_overview_json', '');
    }
  }

  Future<UserModel> _handleAuthResponse(Map<String, dynamic> payload) async {
    final token = payload['token'] as String;
    final userJson = payload['user'] as Map<String, dynamic>;
    final user = UserModel.fromJson(userJson);

    await _db.setPreference('offline_mode', '');
    await _storage.write(key: 'auth_token', value: token);
    await cacheUser(user);
    return user;
  }

  Future<void> cacheUser(UserModel user) async {
    await _cacheUser(user);
  }

  Future<void> _cacheUser(UserModel user) async {
    await _db.upsertUserProfile(
      id: user.id,
      name: user.name,
      email: user.email,
      preferredLanguage: user.preferredLanguage,
      dailyGoalMinutes: user.dailyGoalMinutes,
    );
    await _db.setPreference('cached_user_json', jsonEncode(user.toJson()));
  }

  String _extractError(DioException error) {
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      if (data['errors'] is Map<String, dynamic>) {
        final errors = data['errors'] as Map<String, dynamic>;
        final firstList = errors.values.first;
        if (firstList is List && firstList.isNotEmpty) {
          return firstList.first.toString();
        }
      }
      if (data['message'] is String) {
        return data['message'] as String;
      }
    }
    return error.message ?? 'Unable to reach server. Please try again.';
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    dio: ref.watch(dioProvider),
    storage: ref.watch(secureStorageProvider),
    db: ref.watch(appDatabaseProvider),
  );
});
