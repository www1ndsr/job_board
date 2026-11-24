class UserProfile {
  final String name;
  final String email;
  final String university;
  final String faculty;
  final List<String> skills;

  const UserProfile({
    required this.name,
    required this.email,
    required this.university,
    required this.faculty,
    required this.skills,
  });
}
