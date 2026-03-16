import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:get/get.dart';
import 'package:hr_helper/app/controllers/chat_controller.dart';
import 'package:hr_helper/app/core/app_colors.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ask a question'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: const ChatContent(),
    );
  }
}

/// Content only – used inside MainShell
class ChatContent extends StatelessWidget {
  const ChatContent({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ChatController>();

    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            behavior: HitTestBehavior.opaque,
            child: Obx(
              () {
                if (controller.messages.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.chat_bubble_outline_rounded, size: 80, color: Colors.grey[400]),
                          const SizedBox(height: 20),
                          Text(
                            'Ask anything about your documents',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 17, color: Colors.grey[600], fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Get instant answers powered by AI',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: controller.messages.length,
                  itemBuilder: (context, index) {
                    final msg = controller.messages[index];
                    return _ChatBubble(role: msg.role, text: msg.text);
                  },
                );
              },
            ),
          ),
        ),
        _buildInput(context, controller),
      ],
    );
  }

  Widget _buildInput(BuildContext context, ChatController controller) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: 12 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: Get.isDarkMode ? Colors.grey[900] : Colors.grey[100],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller.inputController,
              decoration: InputDecoration(
                hintText: 'Type your question...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              textInputAction: TextInputAction.send,
              onSubmitted: (value) => controller.sendQuestion(value),
            ),
          ),
          const SizedBox(width: 8),
          Obx(
            () => IconButton.filled(
              onPressed: controller.isAsking.value
                  ? null
                  : () => controller.sendQuestion(controller.inputController.text),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.appBar,
                foregroundColor: AppColors.appBarForeground,
              ),
              icon: controller.isAsking.value
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.send),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final String role;
  final String text;

  const _ChatBubble({required this.role, required this.text});

  @override
  Widget build(BuildContext context) {
    final isUser = role == 'user';

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
        decoration: BoxDecoration(
          color: isUser ? AppColors.appBar : Colors.grey[200],
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
        ),
        child: MarkdownBody(
          data: text,
          shrinkWrap: true,
          selectable: true,
          styleSheet: MarkdownStyleSheet(
            p: TextStyle(
              fontSize: 15,
              color: isUser ? AppColors.appBarForeground : Colors.black87,
              height: 1.4,
            ),
            listBullet: TextStyle(
              fontSize: 15,
              color: isUser ? AppColors.appBarForeground : Colors.black87,
            ),
            h1: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isUser ? AppColors.appBarForeground : Colors.black87,
            ),
            h2: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isUser ? AppColors.appBarForeground : Colors.black87,
            ),
            h3: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isUser ? AppColors.appBarForeground : Colors.black87,
            ),
            strong: TextStyle(
              fontWeight: FontWeight.bold,
              color: isUser ? AppColors.appBarForeground : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }
}
