class UserProfile {
  final String id;
  final String? email;
  final String role;
  final String? firstName;
  final String? lastName;

  UserProfile({
    required this.id,
    this.email,
    required this.role,
    this.firstName,
    this.lastName,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'],
        email: json['email'],
        role: json['role'] ?? 'visitor',
        firstName: json['first_name'],
        lastName: json['last_name'],
      );
}
