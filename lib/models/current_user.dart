class CurrentUser {
  const CurrentUser({
    required this.id,
    this.email,
    required this.fullName,
    required this.role,
    this.companyId,
    required this.isActive,
    this.twoFactorEnabled = false,
  });

  final String id;
  final String? email;
  final String fullName;
  final String role;
  final int? companyId;
  final bool isActive;
  final bool twoFactorEnabled;

  factory CurrentUser.fromJson(Map<String, dynamic> json) {
    return CurrentUser(
      id: json['id'] as String,
      email: json['email'] as String?,
      fullName: json['fullName'] as String? ?? '',
      role: json['role'] as String? ?? '',
      companyId: json['companyId'] as int?,
      isActive: json['isActive'] as bool? ?? false,
      twoFactorEnabled: json['twoFactorEnabled'] as bool? ?? false,
    );
  }
}
