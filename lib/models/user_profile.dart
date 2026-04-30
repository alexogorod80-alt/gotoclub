class UserProfile {
  final String id;
  final String? email;
  final String role;
  final String? firstName;
  final String? lastName;
  final String? clubId;
  final List<String> favoriteClubs;
  final List<String> favoriteMenuItems;

  UserProfile({
    required this.id,
    this.email,
    required this.role,
    this.firstName,
    this.lastName,
    this.clubId,
    this.favoriteClubs = const [],
    this.favoriteMenuItems = const [],
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'],
        email: json['email'],
        role: json['role'] ?? 'visitor',
        firstName: json['first_name'],
        lastName: json['last_name'],
        clubId: json['club_id'],
        favoriteClubs: List<String>.from(json['favorite_clubs'] ?? []),
        favoriteMenuItems: List<String>.from(json['favorite_menu_items'] ?? []),
      );
}
