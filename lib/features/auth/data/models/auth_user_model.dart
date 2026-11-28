import 'package:supabase_flutter/supabase_flutter.dart';

class AuthUserModel {
  final String id;
  final String email;
  final String familyName;
  final bool isHouseholdSetupCompleted;

  const AuthUserModel({
    required this.id,
    required this.email,
    required this.familyName,
    this.isHouseholdSetupCompleted = false,
  });

  factory AuthUserModel.fromSupabaseUser(
    User user, {
    bool isHouseholdSetupCompleted = false,
  }) {
    return AuthUserModel(
      id: user.id,
      email: user.email ?? '',
      familyName: (user.userMetadata?['family_name'] as String?) ??
          (user.userMetadata?['full_name'] as String?) ??
          (user.userMetadata?['name'] as String?) ??
          'بيتنا',
      isHouseholdSetupCompleted: isHouseholdSetupCompleted,
    );
  }

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      familyName: json['family_name'] as String? ?? 'بيتنا',
      isHouseholdSetupCompleted:
          json['is_household_setup_completed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'family_name': familyName,
      'is_household_setup_completed': isHouseholdSetupCompleted,
    };
  }
}
