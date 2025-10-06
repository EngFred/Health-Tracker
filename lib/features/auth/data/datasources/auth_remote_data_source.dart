import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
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
      // Input validation
      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
        throw ServerFailure('Invalid email format');
      }
      if (password.length < 6) {
        throw ServerFailure('Password must be at least 6 characters');
      }

      final credential = await _auth
          .signInWithEmailAndPassword(
            email: email.trim().toLowerCase(),
            password: password,
          )
          .timeout(const Duration(seconds: 10));

      final user = credential.user;
      if (user == null) {
        throw ServerFailure('No user returned from auth');
      }

      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 10));

      final data = doc.data() ?? {};
      return AuthUserModel(
        id: user.uid,
        email: user.email ?? email,
        displayName: user.displayName ?? data['display_name'] as String?,
        photoUrl: user.photoURL ?? data['photo_url'] as String?,
        createdAt: (data['created_at'] as Timestamp?)?.toDate(),
      );
    } on firebase_auth.FirebaseAuthException catch (e) {
      AppLogger.error('Remote sign in error: ${e.code} - ${e.message}');
      switch (e.code) {
        case 'user-not-found':
          throw ServerFailure('No account found with this email');
        case 'wrong-password':
          throw ServerFailure('Incorrect password');
        case 'invalid-email':
          throw ServerFailure('Invalid email address');
        default:
          throw ServerFailure(e.message ?? 'Sign in failed');
      }
    } catch (e) {
      AppLogger.error('Unexpected sign in error: $e');
      throw ServerFailure(e.toString());
    }
  }

  Future<AuthUserModel> signUpWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      // Input validation
      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
        throw ServerFailure('Invalid email format');
      }
      if (password.length < 6) {
        throw ServerFailure('Password must be at least 6 characters');
      }
      if (displayName != null && displayName.length > 50) {
        throw ServerFailure('Display name too long');
      }

      final credential = await _auth
          .createUserWithEmailAndPassword(
            email: email.trim().toLowerCase(),
            password: password,
          )
          .timeout(const Duration(seconds: 10));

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
            'photo_url': null,
            'created_at': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true))
          .timeout(const Duration(seconds: 10));

      return AuthUserModel(
        id: user.uid,
        email: email,
        displayName: displayName,
        createdAt: DateTime.now(),
      );
    } on firebase_auth.FirebaseAuthException catch (e) {
      AppLogger.error('Remote sign up error: ${e.code} - ${e.message}');
      switch (e.code) {
        case 'email-already-in-use':
          throw ServerFailure('An account already exists for this email');
        case 'invalid-email':
          throw ServerFailure('Invalid email address');
        case 'weak-password':
          throw ServerFailure('Password is too weak');
        default:
          throw ServerFailure(e.message ?? 'Sign up failed');
      }
    } catch (e) {
      AppLogger.error('Unexpected sign up error: $e');
      throw ServerFailure(e.toString());
    }
  }

  Future<AuthUserModel?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) {
      AppLogger.info('No signed-in user, skipping remote fetch');
      return null;
    }

    try {
      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .get()
          .timeout(
            const Duration(seconds: 5),
          ); // Shorter timeout for quick check

      if (!doc.exists) {
        AppLogger.warning('User doc not found in Firestore');
        return null;
      }

      final data = doc.data()!;
      return AuthUserModel(
        id: user.uid,
        email: user.email ?? '',
        displayName: user.displayName ?? data['display_name'] as String?,
        photoUrl: user.photoURL ?? data['photo_url'] as String?,
        createdAt: (data['created_at'] as Timestamp?)?.toDate(),
      );
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        AppLogger.warning('Firestore permission denied for user ${user.uid}');
        return null; // Graceful fallback
      }
      AppLogger.error('Remote get user error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      AppLogger.error('Remote get user error: $e');
      return null; // Don't throw, fallback to local
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut().timeout(const Duration(seconds: 5));
      AppLogger.info('User signed out');
    } catch (e) {
      AppLogger.error('Sign out error: $e');
      throw ServerFailure('Sign out failed: $e');
    }
  }

  // Placeholder for Google (implement later with google_sign_in package)
  Future<AuthUserModel> signInWithGoogle() async {
    throw ServerFailure('Google sign in not implemented yet');
  }

  Stream<firebase_auth.User?> get authStateChanges => _auth.authStateChanges();
}
