/// API configuration: base URL and endpoint paths.
///
/// Change [baseUrl] to your own hosted API (Week 5) when needed.
class ApiConstants {
  static const String baseUrl = 'http://testapi13.runasp.net';

  // Auth endpoints (ASP.NET Core Identity API)
  static const String registerEndpoint = '/register';
  static const String loginEndpoint = '/login';
  static const String refreshEndpoint = '/refresh';

  // Categories endpoints
  static const String categoriesEndpoint = '/api/Categories';
}
