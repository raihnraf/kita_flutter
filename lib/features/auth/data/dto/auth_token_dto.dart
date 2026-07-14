class AuthTokenDTO {
  const AuthTokenDTO({
    required this.accessToken,
    this.refreshToken,
  });

  factory AuthTokenDTO.fromJson(Map<String, dynamic> json) {
    return AuthTokenDTO(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String?,
    );
  }

  final String accessToken;
  final String? refreshToken;
}
