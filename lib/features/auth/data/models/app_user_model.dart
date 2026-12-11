import 'package:study_budy_exam/features/auth/domain/entities/app_user.dart';

class AppUserModel {
  const AppUserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.createdAt,
  });

  final String id;
  final String email;
  final String displayName;
  final Object? createdAt;

  factory AppUserModel.fromMap(String id, Map<String, dynamic> map) {
    return AppUserModel(
      id: id,
      email: map['email'] as String? ?? '',
      displayName: map['displayName'] as String? ?? '',
      createdAt: map['createdAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'email': email,
      if (createdAt != null) 'createdAt': createdAt,
    };
  }

  AppUser toEntity() => AppUser(id: id, email: email, displayName: displayName);
}
