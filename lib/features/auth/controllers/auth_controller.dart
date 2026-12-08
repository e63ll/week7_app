import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/services/token_storage_service.dart';
import '../../../domain/usecases/login_usecase.dart';
import '../../../domain/usecases/register_usecase.dart';

/// Authentication controller — login, register, logout and session state.
/// Tokens are persisted in GetStorage via [TokenStorageService].
class AuthController extends GetxController {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final TokenStorageService storage;

  AuthController(this.loginUseCase, this.registerUseCase, this.storage);

  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  /// Signs in, saves tokens and returns true on success.
  Future<bool> login(String email, String password) async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final user = await loginUseCase(email.trim(), password);
      await storage.saveTokens(
        accessToken: user.accessToken,
        refreshToken: user.refreshToken,
        userEmail: user.email,
      );
      return true;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Creates an account. Returns true on success (user then logs in).
  Future<bool> register(String email, String password) async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      await registerUseCase(email.trim(), password);
      return true;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Clears stored tokens and returns to the login screen.
  Future<void> logout() async {
    await storage.clearTokens();
    Get.offAllNamed(AppRoutes.login);
  }
}
