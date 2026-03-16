import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_helper/app/controllers/home_controller.dart';
import 'package:hr_helper/app/controllers/main_shell_controller.dart';
import 'package:hr_helper/app/services/storage_service.dart';

import '../widgets/Document_list.dart';
import '../widgets/search_fields.dart';
import '../widgets/upload_button.dart';
import 'package:hr_helper/app/core/app_colors.dart';

/// Content only – used inside MainShell
class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  void _onAskQuestion() {
    Get.find<MainShellController>().switchToChat();
  }

  @override
  Widget build(BuildContext context) {
    final storage = Get.find<StorageService>();
    final isAdmin = storage.isAdmin;
    final homeController = Get.find<HomeController>();

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => homeController.loadDocuments(),
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  searchField(),
                  const SizedBox(height: 20),
                  _AskQuestionCard(onTap: _onAskQuestion),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent documents',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      Obx(
                        () => Text(
                          '${homeController.documentsCount}',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 320,
                    child: documentsList(),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
        if (isAdmin)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: uploadButton(),
          ),
        ],
      ),
    );
  }
}

class _AskQuestionCard extends StatelessWidget {
  final VoidCallback onTap;

  const _AskQuestionCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.appBar,
                AppColors.appBar.withOpacity(0.8),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.appBarForeground.withOpacity(0.25),
                child: const Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: AppColors.appBarForeground,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ask a question',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.appBarForeground,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Chat with your documents',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.appBarForeground.withOpacity(0.9),
                          ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.appBarForeground.withOpacity(0.8)),
            ],
          ),
        ),
      ),
    );
  }
}
