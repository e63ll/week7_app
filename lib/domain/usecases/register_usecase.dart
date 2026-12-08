import '../repositories/auth_repository.dart';

/// Use case: create a new account.
class RegisterUseCase {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  Future<void> call(String email, String password) =>
      repository.register(email, password);
}
