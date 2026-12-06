import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/app_user.dart';

/// Data model mapping between Firebase Auth / Firestore and [AppUser].
class AppUserModel {
  const AppUserModel({
    required this.id,
    required this.email,
    required this.displayName,
  });

  final String id;
  final String email;
  final String displayName;

  /// Creates an [AppUserModel] from a Firestore `users/{uid}` map.
  factory AppUserModel.fromMap(String id, Map<String, Object?> data) {
    return AppUserModel(
      id: id,
      email: (data['email'] as String?) ?? '',
      displayName: (data['displayName'] as String?) ?? '',
    );
  }

  /// Creates an [AppUserModel] from a [User] in Firebase Auth.
  factory AppUserModel.fromFirebaseUser(User user) {
    return AppUserModel(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
    );
  }

  /// Serializes the initial `users/{uid}` payload with server creation timestamp.
  Map<String, Object?> toCreateMap() => <String, Object?>{
    'displayName': displayName,
    'email': email,
    'createdAt': FieldValue.serverTimestamp(),
  };

  /// Converts this data model into a pure domain [AppUser].
  AppUser toEntity() => AppUser(id: id, email: email, displayName: displayName);
}
