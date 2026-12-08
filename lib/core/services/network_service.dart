import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../constants/api_constants.dart';

/// Monitors connectivity by combining `connectivity_plus` with a real
/// HTTP HEAD request to the API server. Exposes [isOnline] reactively.
class NetworkService extends GetxController {
  final Connectivity _connectivity = Connectivity();
  final Dio _http = Dio();

  /// True when the device has a network interface AND the server answers.
  final RxBool isOnline = true.obs;

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    _checkNow();
    _subscription = _connectivity.onConnectivityChanged.listen(_onChanged);
  }

  Future<void> _onChanged(List<ConnectivityResult> results) async {
    // Debounce rapid connectivity flapping.
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      final hasInterface =
          results.any((r) => r != ConnectivityResult.none);
      if (!hasInterface) {
        isOnline.value = false;
      } else {
        isOnline.value = await _pingServer();
      }
    });
  }

  Future<void> _checkNow() async {
    final results = await _connectivity.checkConnectivity();
    await _onChanged(results);
  }

  /// Real reachability check: HEAD request to the API base URL.
  /// Any HTTP response (even 4xx/5xx) means the server is reachable.
  Future<bool> _pingServer() async {
    try {
      await _http.head(
        ApiConstants.baseUrl,
        options: Options(
          sendTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
        ),
      );
      return true;
    } on DioException catch (e) {
      return e.response != null;
    } catch (_) {
      return false;
    }
  }

  @override
  void onClose() {
    _debounce?.cancel();
    _subscription?.cancel();
    super.onClose();
  }
}
