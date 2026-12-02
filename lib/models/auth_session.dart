class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
    this.refreshToken,
    this.refreshExpiresIn,
  });

  final String accessToken;
  final String tokenType;
  final int expiresIn;
  final String? refreshToken;
  final int? refreshExpiresIn;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final token = json['accessToken'];
    final expiresIn = json['expiresIn'];
    if (token is! String || token.isEmpty) {
      throw const FormatException('The login response has no access token.');
    }
    if (expiresIn is! int || expiresIn <= 0) {
      throw const FormatException('The login response has an invalid expiry.');
    }
    return AuthSession(
      accessToken: token,
      tokenType: json['tokenType'] as String? ?? 'Bearer',
      expiresIn: expiresIn,
      refreshToken: json['refreshToken'] as String?,
      refreshExpiresIn: json['refreshExpiresIn'] as int?,
    );
  }
}
