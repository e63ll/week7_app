import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'core/services/network_service.dart';
import 'core/theme/app_theme.dart';
import 'data/local/category_local_source.dart';
import 'data/local/drift/app_database.dart';
import 'data/local/drift/category_drift_local_source.dart';
import 'data/local/hive/category_hive_local_source.dart';
import 'features/widgets/global_connection_banner.dart';

/// Storage engine switch — flip this single flag to change the local
/// storage engine: `false` = Drift (SQLite), `true` = Hive (NoSQL).
const bool useHiveStorage = false;

/// Entry point — initializes storage, picks the local engine,
/// starts the network monitor and runs the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();

  final CategoryLocalSource localSource;
  if (useHiveStorage) {
    await Hive.initFlutter();
    final hiveSource = CategoryHiveLocalSource();
    await hiveSource.init();
    localSource = hiveSource;
  } else {
    localSource = CategoryDriftLocalSource(AppDatabase());
  }

  Get.put<NetworkService>(NetworkService());
  runApp(MyApp(localSource: localSource));
}

class MyApp extends StatelessWidget {
  final CategoryLocalSource localSource;

  const MyApp({super.key, required this.localSource});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Week 7 — Offline-First Categories',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: AppRoutes.splash,
      initialBinding: InitialBinding(localSource),
      getPages: AppPages.pages,
      builder: (context, child) =>
          GlobalConnectionBanner(child: child ?? const SizedBox()),
    );
  }
}
