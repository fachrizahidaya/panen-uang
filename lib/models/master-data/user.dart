class User {
  final String id;
  final String referenceId;
  final String username;
  final String role;
  final String name;
  final String? token;
  final String? password;
  final int? isActive;

  User(
      {required this.id,
      required this.referenceId,
      required this.username,
      required this.role,
      required this.name,
      this.token,
      this.password,
      this.isActive});
}
