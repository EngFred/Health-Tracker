import 'package:equatable/equatable.dart';
import 'package:health_tracker_app/shared/models/app_user.dart';

class AuthUserModel extends Equatable {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final DateTime? createdAt;

  const AuthUserModel({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.createdAt,
  });

  // Map to domain (boundary)
  AppUser toEntity() => AppUser(
    id: id,
    email: email,
    displayName: displayName,
    photoUrl: photoUrl,
    createdAt: createdAt,
  );

  factory AuthUserModel.fromEntity(AppUser user) => AuthUserModel(
    id: user.id,
    email: user.email,
    displayName: user.displayName,
    photoUrl: user.photoUrl,
    createdAt: user.createdAt,
  );

  // Manual toJson (Firebase keys)
  Map<String, dynamic> toJson() => <String, dynamic>{
    'uid': id,
    'email': email,
    'display_name': displayName,
    'photo_url': photoUrl,
    'created_at': createdAt?.toIso8601String(),
  };

  factory AuthUserModel.fromJson(Map<String, dynamic> json) => AuthUserModel(
    id: json['uid'] as String? ?? json['id'] as String,
    email: json['email'] as String,
    displayName: json['display_name'] as String?,
    photoUrl: json['photo_url'] as String?,
    createdAt: json['created_at'] != null
        ? DateTime.parse(json['created_at'] as String)
        : null,
  );

  @override
  List<Object?> get props => [id, email, displayName, photoUrl, createdAt];
}
