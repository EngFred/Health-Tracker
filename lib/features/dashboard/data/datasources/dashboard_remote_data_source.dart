import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:health_tracker_app/core/constants/app_constants.dart';
import 'package:health_tracker_app/core/utils/extensions.dart';
import 'package:health_tracker_app/core/utils/logger.dart';
import 'package:health_tracker_app/shared/models/app_user.dart';
import '../models/dashboard_model.dart';

class DashboardRemoteDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<DashboardModel> getDailySummary() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('No authenticated user');
      }

      final today = DateTime.now().startOfDay;
      final docRef = _firestore
          .collection(AppConstants.dailyLogsCollection)
          .doc(user.uid)
          .collection('dates')
          .doc(today.toIso8601String());

      final doc = await docRef.get();
      if (doc.exists) {
        final data = doc.data()!;
        return DashboardModel.fromJson(data);
      } else {
        // Default empty for new day
        return DashboardModel(
          date: today,
          steps: 0,
          caloriesBurned: 0.0,
          waterIntake: 0.0,
          sleepHours: 0,
          user: AppUser(id: user.uid, email: user.email ?? ''),
        );
      }
    } catch (e) {
      AppLogger.error('Remote summary error: $e');
      rethrow;
    }
  }

  Future<List<DashboardModel>> getHistoricalSummaries({int days = 7}) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('No authenticated user');
      }

      final now = DateTime.now();
      final summaries = <DashboardModel>[];
      for (int i = 0; i < days; i++) {
        final date = now.subtract(Duration(days: i));
        final docRef = _firestore
            .collection(AppConstants.dailyLogsCollection)
            .doc(user.uid)
            .collection('dates')
            .doc(date.startOfDay.toIso8601String());

        final doc = await docRef.get();
        if (doc.exists) {
          final data = doc.data()!;
          summaries.add(DashboardModel.fromJson(data));
        } else {
          summaries.add(DashboardModel(
            date: date,
            steps: 0,
            caloriesBurned: 0.0,
            waterIntake: 0.0,
            sleepHours: 0,
            user: AppUser(id: user.uid, email: user.email ?? ''),
          ));
        }
      }
      return summaries;
    } catch (e) {
      AppLogger.error('Remote historical error: $e');
      rethrow;
    }
  }
}