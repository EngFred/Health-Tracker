import 'package:hive_flutter/hive_flutter.dart';
import 'package:health_tracker_app/core/constants/app_constants.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import 'package:health_tracker_app/core/utils/logger.dart';
import '../models/auth_user_model.dart';

class AuthLocalDataSource {
  static const String _userKey = 'current_user';
  Box? _box;
  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) {
      AppLogger.info('AuthLocalDataSource already initialized');
      return;
    }
    try {
      _box = await Hive.openBox(AppConstants.authBox);
      _isInitialized = true;
      AppLogger.info('AuthLocalDataSource initialized');
    } catch (e) {
      AppLogger.error('Auth init error: $e');
      rethrow;
    }
  }

  Future<void> cacheUser(AuthUserModel user) async {
    if (!_isInitialized) {
      await init();
    }
    try {
      await _box?.put(_userKey, user.toJson());
      AppLogger.info('User cached: ${user.id}');
    } catch (e) {
      AppLogger.error('Cache user error: $e');
      throw CacheFailure('Cache failed: $e');
    }
  }

  AuthUserModel? getCachedUser() {
    if (!_isInitialized) {
      // Sync init for read-only
      init().catchError((e) => AppLogger.error('Failed to init for read: $e'));
      return null;
    }
    try {
      final json = _box?.get(_userKey);
      if (json == null) return null;
      return AuthUserModel.fromJson(json as Map<String, dynamic>);
    } catch (e) {
      AppLogger.error('Get cached user error: $e');
      return null;
    }
  }

  Future<void> clearCachedUser() async {
    if (!_isInitialized) {
      await init();
    }
    try {
      await _box?.delete(_userKey);
      AppLogger.info('Cache cleared');
    } catch (e) {
      AppLogger.error('Clear cache error: $e');
      throw CacheFailure('Clear cache failed: $e');
    }
  }

  bool hasCachedUser() {
    if (!_isInitialized) return false;
    return _box?.containsKey(_userKey) ?? false;
  }

  Future<void> dispose() async {
    await _box?.close();
    _isInitialized = false;
  }
}
