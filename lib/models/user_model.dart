// ============================================================================
// Model: UserModel
// Purpose: Represents an application user account for Login & Register.
// Storage: Saved inside Hive 'users_box' as a Map.
// ============================================================================

class UserModel {
  // Unique identifier for the user account
  final String id;

  // The full display name of the user
  final String name;

  // The unique email address used to log in
  final String email;

  // The password for account authentication
  final String password;

  // Constructor with required user properties
  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
  });

  // Convert UserModel object to a Map so it can be stored directly into Hive
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
    };
  }

  // Create a UserModel object from a Map retrieved from Hive Box
  factory UserModel.fromMap(Map<dynamic, dynamic> map) {
    return UserModel(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      password: map['password']?.toString() ?? '',
    );
  }
}
