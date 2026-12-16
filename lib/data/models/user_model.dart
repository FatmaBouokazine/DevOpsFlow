import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    super.photoUrl,
    super.preferredLanguage,
    super.preferredTheme,
    required super.createdAt,
  });

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      name: entity.name,
      email: entity.email,
      photoUrl: entity.photoUrl,
      preferredLanguage: entity.preferredLanguage,
      preferredTheme: entity.preferredTheme,
      createdAt: entity.createdAt,
    );
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    return UserModel(
      id: id,
      name: map['name'] as String? ?? 'DevOps Engineer',
      email: map['email'] as String? ?? '',
      photoUrl: map['photoUrl'] as String?,
      preferredLanguage: map['preferredLanguage'] as String? ?? 'en',
      preferredTheme: map['preferredTheme'] as String? ?? 'dark',
      createdAt: parseDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'preferredLanguage': preferredLanguage,
      'preferredTheme': preferredTheme,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
