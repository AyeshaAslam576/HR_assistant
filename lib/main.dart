import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hr_helper/app/controllers/auth_controller.dart';
import 'package:hr_helper/app/core/app_theme.py.dart';
import 'package:hr_helper/app/provider/api_provider.dart';
import 'package:hr_helper/app/routes/app_pages.dart';
import 'package:hr_helper/app/routes/app_routes.dart';
import 'package:hr_helper/app/services/firebase_service.dart';
import 'package:hr_helper/app/services/storage_service.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await GetStorage.init();

  await Get.putAsync<StorageService>(() => StorageService().init());
  Get.put<FirebaseAuthService>(FirebaseAuthService());
  Get.put<AuthController>(AuthController());
  await Get.putAsync<ApiProvider>(() => ApiProvider().init());

  runApp(const MyApp());
}

String _getInitialRoute() {
  final storage = Get.find<StorageService>();
  if (FirebaseAuth.instance.currentUser != null && storage.isLoggedIn) {
    return AppRoutes.main_shell;
  }
  return AppRoutes.auth_screen;
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: _getInitialRoute(),
      getPages: AppPages.pages,
    );
  }
}
