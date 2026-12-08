import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/services/token_storage_service.dart';
import '../routes/app_routes.dart';

/// Route guard: protects the categories screen.
/// Users without a stored token are redirected to login (auto-login
/// happens automatically when a token exists).
class AuthGuardMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final storage = Get.find<TokenStorageService>();
    if (!storage.isLoggedIn) {
      return const RouteSettings(name: AppRoutes.login);
    }
    return null;
  }
}
