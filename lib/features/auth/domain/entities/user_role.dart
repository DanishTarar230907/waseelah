/// Who the user is. Roles are extended by adding an enum value + a dashboard route; routing logic reads [homeRoute].
enum UserRole {
  donor,
  candidate,
  organization,
  business,
  admin;

  /// Matches the Postgres `user_role` enum.
  String get dbValue => name;

  static UserRole fromDb(String? value) => UserRole.values.firstWhere((r) => r.name == value, orElse: () => UserRole.donor);

  /// Root of this role's navigation subtree (used by the role-based router guard).
  String get homeRoute => '/$name';

  /// Candidates and providers must be approved by an admin before they can post or respond.
  bool get requiresVerification => this == candidate || this == organization || this == business;

  bool get isProvider => this == organization || this == business;

  /// Roles a person can choose when registering (admin accounts are created by the project owner only).
  static const List<UserRole> selfRegistrable = [donor, candidate, organization, business];
}
