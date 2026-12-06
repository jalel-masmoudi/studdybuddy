import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/auth/data/models/app_user_model.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';

void main() {
  group('AppUserModel', () {
    test('fromMap and toEntity map Firestore fields to AppUser', () {
      final model = AppUserModel.fromMap('uid-1', {
        'displayName': 'Sara Ali',
        'email': 'sara@uni.edu',
      });

      expect(
        model.toEntity(),
        const AppUser(
          id: 'uid-1',
          email: 'sara@uni.edu',
          displayName: 'Sara Ali',
        ),
      );
    });

    test('toCreateMap includes displayName, email, and server timestamp', () {
      const model = AppUserModel(
        id: 'uid-1',
        email: 'sara@uni.edu',
        displayName: 'Sara Ali',
      );

      final map = model.toCreateMap();

      expect(map['displayName'], 'Sara Ali');
      expect(map['email'], 'sara@uni.edu');
      expect(map['createdAt'], isA<FieldValue>());
    });
  });
}
