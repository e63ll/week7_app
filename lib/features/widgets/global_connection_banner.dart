import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/services/network_service.dart';

/// Global offline banner displayed above the app content whenever the
/// device is offline. Mounted via `GetMaterialApp.builder`.
class GlobalConnectionBanner extends StatelessWidget {
  final Widget child;

  const GlobalConnectionBanner({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final network = Get.find<NetworkService>();
    return Stack(
      children: [
        child,
        Obx(
          () => network.isOnline.value
              ? const SizedBox.shrink()
              : Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    color: Colors.red.shade700,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.wifi_off, color: Colors.white, size: 16),
                        SizedBox(width: 8),
                        Text(
                          'No internet connection — working offline',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
