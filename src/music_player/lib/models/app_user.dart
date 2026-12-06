class AppUser {
  const AppUser({
    required this.id,
    required this.firstName,
    required this.surname,
    required this.email,
    required this.username,
    required this.role,
    required this.isActive,
  });

  final int id;
  final String firstName;
  final String surname;
  final String email;
  final String username;
  final String role;
  final bool isActive;

  bool get isArtist => role == 'artist';
  bool get isListener => role == 'listener';

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as int,
      firstName: json['first_name'] as String,
      surname: json['surname'] as String,
      email: json['email'] as String,
      username: json['username'] as String,
      role: json['role'] as String,
      isActive: json['is_active'] as bool,
    );
  }
}
