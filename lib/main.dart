import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health_tracker_app/core/bootstrap.dart';
import 'package:health_tracker_app/core/navigation/app_router.dart';
import 'package:health_tracker_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:health_tracker_app/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:health_tracker_app/features/settings/presentation/providers/settings_provider.dart';
import 'package:health_tracker_app/features/tracking/presentation/providers/tracking_providers.dart';
import 'core/theme/app_theme.dart';

void main() async {
  await Bootstrap.initialize();
  runApp(
    ProviderScope(
      overrides: [
        authLocalDataSourceProvider.overrideWithValue(
          Bootstrap.initializedDataSources['auth'],
        ),
        dashboardLocalDataSourceProvider.overrideWithValue(
          Bootstrap.initializedDataSources['dashboard'],
        ),
        trackingLocalDataSourceProvider.overrideWithValue(
          Bootstrap.initializedDataSources['tracking'],
        ),
        settingsLocalDataSourceProvider.overrideWithValue(
          Bootstrap.initializedDataSources['settings'],
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final router = ref.watch(goRouterProvider);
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
