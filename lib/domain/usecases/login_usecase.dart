import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Use case: sign in and receive tokens.
class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  Future<UserEntity> call(String email, String password) =>
      repository.login(email, password);
}
