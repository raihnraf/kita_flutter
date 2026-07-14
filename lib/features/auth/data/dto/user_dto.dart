class UserDTO {
  const UserDTO({
    required this.fullName,
    required this.email,
    required this.activeLoansCount,
  });

  factory UserDTO.fromJson(Map<String, dynamic> json) {
    return UserDTO(
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      activeLoansCount: json['active_loans_count'] as int? ?? 0,
    );
  }

  final String fullName;
  final String email;
  final int activeLoansCount;
}
