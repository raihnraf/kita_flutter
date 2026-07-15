class ProfileUserDTO {
  const ProfileUserDTO({
    required this.fullName,
    required this.email,
    required this.activeLoansCount,
  });

  factory ProfileUserDTO.fromJson(Map<String, dynamic> json) {
    return ProfileUserDTO(
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      activeLoansCount: json['active_loans_count'] as int? ?? 0,
    );
  }

  final String fullName;
  final String email;
  final int activeLoansCount;
}
