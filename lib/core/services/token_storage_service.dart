import 'package:get_storage/get_storage.dart';

/// Persists auth data (access token, refresh token, user email) in GetStorage.
class TokenStorageService {
  final GetStorage _box = GetStorage();

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userEmailKey = 'user_email';

  String? get accessToken => _box.read(_accessTokenKey) as String?;

  String? get refreshToken => _box.read(_refreshTokenKey) as String?;

  String? get userEmail => _box.read(_userEmailKey) as String?;

  /// True when a non-empty access token exists (auto-login check).
  bool get isLoggedIn => accessToken != null && accessToken!.isNotEmpty;

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    required String userEmail,
  }) async {
    await _box.write(_accessTokenKey, accessToken);
    await _box.write(_refreshTokenKey, refreshToken);
    await _box.write(_userEmailKey, userEmail);
  }

  Future<void> clearTokens() async {
    await _box.remove(_accessTokenKey);
    await _box.remove(_refreshTokenKey);
    await _box.remove(_userEmailKey);
  }
}
