import 'package:hive_flutter/hive_flutter.dart';
import 'package:health_tracker_app/core/constants/app_constants.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import 'package:health_tracker_app/core/utils/logger.dart';
import '../models/auth_user_model.dart';

class AuthLocalDataSource {
  static const String _userKey = 'current_user';
  late Box _box;

  Future<void> init() async {
    _box = await Hive.openBox(AppConstants.authBox);
  }

  Future<void> cacheUser(AuthUserModel user) async {
    try {
      await _box.put(_userKey, user.toJson());
      AppLogger.info('User cached');
    } catch (e) {
      throw CacheFailure('Cache failed: $e');
    }
  }

  AuthUserModel? getCachedUser() {
    try {
      final json = _box.get(_userKey);
      if (json == null) return null;
      return AuthUserModel.fromJson(json as Map<String, dynamic>);
    } catch (e) {
      AppLogger.error('Get cached user error: $e');
      return null;
    }
  }

  Future<void> clearCachedUser() async {
    try {
      await _box.delete(_userKey);
      AppLogger.info('Cache cleared');
    } catch (e) {
      throw CacheFailure('Clear cache failed: $e');
    }
  }

  bool hasCachedUser() => _box.containsKey(_userKey);
}
