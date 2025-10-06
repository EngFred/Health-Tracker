import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:health_tracker_app/firebase_options.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:health_tracker_app/core/adapters/hive_adapters.dart';
import 'package:health_tracker_app/core/services/notification_service.dart';
import 'package:health_tracker_app/core/utils/logger.dart';
import 'package:health_tracker_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:health_tracker_app/features/dashboard/data/datasources/dashboard_local_data_source.dart';
import 'package:health_tracker_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:health_tracker_app/features/tracking/data/datasources/tracking_local_data_source.dart';

class Bootstrap {
  static Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();

    try {
      // Firebase
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      // Notifications
      await NotificationService().initialize();

      // Hive
      await Hive.initFlutter();
      Hive.registerAdapter(AuthUserModelAdapter());
      Hive.registerAdapter(SettingsModelAdapter());

      // Data sources
      final authLocalDataSource = AuthLocalDataSource();
      final dashboardLocalDataSource = DashboardLocalDataSource();
      final trackingLocalDataSource = TrackingLocalDataSource();
      final settingsLocalDataSource = SettingsLocalDataSource();

      await Future.wait([
        authLocalDataSource.init(),
        dashboardLocalDataSource.init(),
        trackingLocalDataSource.init(),
        settingsLocalDataSource.init(),
      ]);

      // Permissions
      final permissionStatus = await Permission.activityRecognition.request();
      if (permissionStatus.isDenied) {
        AppLogger.warning('Activity recognition permission denied');
      }

      if (kDebugMode) {
        AppLogger.info('App bootstrapped successfully');
      }

      // Store for DI (use a global or pass via callback if needed)
      _initializedDataSources = {
        'auth': authLocalDataSource,
        'dashboard': dashboardLocalDataSource,
        'tracking': trackingLocalDataSource,
        'settings': settingsLocalDataSource,
      };
    } catch (e) {
      AppLogger.error('Bootstrap error: $e');
      rethrow;
    }
  }

  static Map<String, dynamic> get initializedDataSources =>
      _initializedDataSources;
  static Map<String, dynamic> _initializedDataSources = {};
}
