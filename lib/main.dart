import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:health_tracker_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:health_tracker_app/features/dashboard/data/datasources/dashboard_local_data_source.dart';
import 'package:health_tracker_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:health_tracker_app/features/settings/presentation/providers/settings_provider.dart';
import 'package:health_tracker_app/features/tracking/data/datasources/tracking_local_data_source.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/logger.dart';
import 'core/navigation/app_router.dart'; // For goRouterProvider

// Background handler for FCM (runs when app terminated)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  AppLogger.info('Background message: ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Notifications setup
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  final messaging = FirebaseMessaging.instance;
  await messaging.requestPermission();
  final token = await messaging.getToken();
  AppLogger.info('FCM Token: $token');

  // Local notifications init
  final localNotifications = FlutterLocalNotificationsPlugin();
  await localNotifications.initialize(
    const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    ),
  );

  await Hive.initFlutter();
  final authLocalDataSource = AuthLocalDataSource();
  final dashboardLocalDataSource = DashboardLocalDataSource();
  final trackingLocalDataSource = TrackingLocalDataSource();
  final settingsLocalDataSource = SettingsLocalDataSource();
  await authLocalDataSource.init();
  await dashboardLocalDataSource.init();
  await trackingLocalDataSource.init();
  await settingsLocalDataSource.init();
  await Permission.activityRecognition.request();
  AppLogger.info('App initialized successfully');

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final router = ref.watch(goRouterProvider); // Watch the provider
    return MaterialApp.router(
      title: 'Health Tracker',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
