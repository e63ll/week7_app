/// Domain entity representing the authenticated user session.
class UserEntity {
  final String email;
  final String accessToken;
  final String refreshToken;
  final int expiresIn;

  const UserEntity({
    required this.email,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
  });
}
