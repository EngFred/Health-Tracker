import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:health_tracker_app/core/constants/app_constants.dart';
import 'package:health_tracker_app/core/error/failures.dart';
import 'package:health_tracker_app/core/utils/logger.dart';
import '../models/auth_user_model.dart';

class AuthRemoteDataSource {
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<AuthUserModel> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw ServerFailure('No user returned');
      }

      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .get();
      final data = doc.data() ?? {};
      return AuthUserModel(
        id: user.uid,
        email: user.email ?? email,
        displayName: user.displayName ?? data['display_name'] as String?,
        photoUrl: user.photoURL ?? data['photo_url'] as String?,
        createdAt: (data['created_at'] as Timestamp?)?.toDate(),
      );
    } on firebase_auth.FirebaseAuthException catch (e) {
      AppLogger.error('Remote sign in error: ${e.message}');
      throw ServerFailure(e.message ?? 'Sign in failed');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<AuthUserModel> signUpWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw ServerFailure('No user created');
      }

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .set({
            'email': email,
            'display_name': displayName,
            'created_at': FieldValue.serverTimestamp(),
          });

      return AuthUserModel(
        id: user.uid,
        email: email,
        displayName: displayName,
        createdAt: DateTime.now(),
      );
    } on firebase_auth.FirebaseAuthException catch (e) {
      AppLogger.error('Remote sign up error: ${e.message}');
      throw ServerFailure(e.message ?? 'Sign up failed');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  Future<AuthUserModel?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .get();
      if (!doc.exists) return null;

      final data = doc.data()!;
      return AuthUserModel(
        id: user.uid,
        email: user.email ?? '',
        displayName: user.displayName ?? data['display_name'] as String?,
        photoUrl: user.photoURL ?? data['photo_url'] as String?,
        createdAt: (data['created_at'] as Timestamp?)?.toDate(),
      );
    } catch (e) {
      AppLogger.error('Remote get user error: $e');
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw ServerFailure('Sign out failed: $e');
    }
  }

  // Placeholder for Google (implement later)
  Future<AuthUserModel> signInWithGoogle() async {
    throw UnimplementedError('Google sign in not implemented yet');
  }

  Stream<firebase_auth.User?> get authStateChanges => _auth.authStateChanges();
}
