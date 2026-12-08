import 'package:get/get.dart';

import '../../features/auth/views/login_page.dart';
import '../../features/auth/views/register_page.dart';
import '../../features/categories/views/categories_page.dart';
import '../../features/splash/views/splash_page.dart';
import '../bindings/categories_binding.dart';
import '../middlewares/auth_guard_middleware.dart';
import 'app_routes.dart';

/// All application routes with their bindings and middlewares.
class AppPages {
  static final List<GetPage> pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashPage(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterPage(),
    ),
    GetPage(
      name: AppRoutes.categories,
      page: () => const CategoriesPage(),
      binding: CategoriesBinding(),
      middlewares: [AuthGuardMiddleware()],
    ),
  ];
}
