import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_helper/app/controllers/auth_controller.dart';
import 'package:hr_helper/app/controllers/chat_controller.dart';
import 'package:hr_helper/app/controllers/home_controller.dart';
import 'package:hr_helper/app/controllers/main_shell_controller.dart';
import 'package:hr_helper/app/core/app_colors.dart';

import 'chat_view.dart';
import 'home_view.dart';
import 'profile_view.dart';

class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shellController = Get.find<MainShellController>();

    return Obx(() {
      final index = shellController.currentIndex.value;
      final titles = ['Smart HR Assistant', 'Ask a question', 'Profile'];
      return Scaffold(
        appBar: AppBar(
          title: Text(titles[index]),
          actions: [
            if (index == 0)
              IconButton(
                icon: const Icon(Icons.person_outline),
                onPressed: () => shellController.setIndex(2),
                tooltip: 'Profile',
              ),
          ],
        ),
        body: IndexedStack(
          index: index,
          children: const [
            HomeTab(),
            ChatTab(),
            ProfileTab(),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: index,
            onTap: shellController.setIndex,
            selectedItemColor: AppColors.appBar,
            unselectedItemColor: Colors.grey[600],
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.chat_bubble_outline),
                activeIcon: Icon(Icons.chat_bubble),
                label: 'Chat',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        ),
      );
    });
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomeContent();
  }
}

class ChatTab extends StatelessWidget {
  const ChatTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const ChatContent();
  }
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfileScreen();
  }
}
