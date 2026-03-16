import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:hr_helper/app/provider/api_provider.dart';

class ChatMessage {
  final String role; // 'user' | 'assistant'
  final String text;

  ChatMessage({required this.role, required this.text});
}

class ChatController extends GetxController {
  final ApiProvider api = Get.find<ApiProvider>();

  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxBool isAsking = false.obs;
  final inputController = TextEditingController();

  @override
  void onClose() {
    inputController.dispose();
    super.onClose();
  }

  Future<void> sendQuestion(String question) async {
    final q = question.trim();
    if (q.isEmpty) return;

    inputController.clear();
    messages.add(ChatMessage(role: 'user', text: q));
    isAsking.value = true;

    try {
      final result = await api.askQuestion(q);
      final answer = result['answer'] ?? result['response'] ?? result['result'] ?? 'No answer returned.';
      messages.add(ChatMessage(role: 'assistant', text: answer.toString()));
    } catch (e) {
      final msg = e.toString();
      final friendly = msg.contains('connection timeout') || msg.contains('Connection timeout')
          ? 'Could not reach the server. Check your connection and that the backend is running.'
          : msg;
      messages.add(ChatMessage(role: 'assistant', text: 'Error: $friendly'));
    } finally {
      isAsking.value = false;
    }
  }
}
