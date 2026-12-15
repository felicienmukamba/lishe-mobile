class UserSession {
  const UserSession({
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
    required this.isLocked,
    this.organizationId,
    this.lastPullAt,
  });

  final int userId;
  final int? organizationId;
  final String name;
  final String email;
  final String role;
  final bool isLocked;
  final DateTime? lastPullAt;

  String get roleLabel => switch (role) {
    'enumerator' => 'Enquêteur',
    'supervisor' => 'Superviseur',
    _ => role,
  };
}
