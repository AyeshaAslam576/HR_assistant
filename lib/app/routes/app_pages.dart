import 'package:get/get.dart';
import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:hr_helper/app/controllers/chat_controller.dart';
import 'package:hr_helper/app/controllers/home_controller.dart';
import 'package:hr_helper/app/controllers/main_shell_controller.dart';
import 'package:hr_helper/app/routes/app_routes.dart';
import 'package:hr_helper/app/views/auth_screen.dart';
import 'package:hr_helper/app/views/chat_view.dart';
import 'package:hr_helper/app/views/home_view.dart';
import 'package:hr_helper/app/views/main_shell_view.dart';
import 'package:hr_helper/app/views/pdf_viewer_view.dart';

class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.auth_screen, page: () => const AuthScreen()),
    GetPage(
      name: AppRoutes.main_shell,
      page: () => const MainShellScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<MainShellController>(() => MainShellController());
        Get.lazyPut<HomeController>(() => HomeController());
        Get.lazyPut<ChatController>(() => ChatController());
      }),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const MainShellScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<MainShellController>(() => MainShellController());
        Get.lazyPut<HomeController>(() => HomeController());
        Get.lazyPut<ChatController>(() => ChatController());
      }),
    ),
    GetPage(
      name: AppRoutes.chat,
      page: () => const ChatScreen(),
      binding: BindingsBuilder(() => Get.lazyPut<ChatController>(() => ChatController())),
    ),
    GetPage(name: AppRoutes.pdf_viewer, page: () => const PdfViewerScreen()),
  ];
}