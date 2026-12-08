import '../entities/user_entity.dart';

/// Contract for authentication operations (domain layer).
abstract class AuthRepository {
  Future<UserEntity> login(String email, String password);

  Future<void> register(String email, String password);
}
