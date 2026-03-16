import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_helper/app/controllers/home_controller.dart';

Widget searchField() {
  final controller = Get.find<HomeController>();
  return TextField(
    controller: controller.searchInputController,
    decoration: const InputDecoration(
      hintText: "Search documents...",
      prefixIcon: Icon(Icons.search),
      border: OutlineInputBorder(),
    ),
    onChanged: controller.onSearchChanged,
    onSubmitted: (_) => controller.loadDocuments(),
  );
}

Widget askField() {
  final controller = Get.find<HomeController>();

  return TextField(
    controller: controller.askTextController,
    decoration: InputDecoration(
      hintText: "Ask anything...",
      prefixIcon: const Icon(Icons.question_answer),
      suffix: IconButton(
        onPressed: () {
          final q = controller.askTextController.text.trim();
          if (q.isNotEmpty) {
            controller.askQuestion(q);
            controller.askTextController.clear();
          }
        },
        icon: const Icon(Icons.send),
      ),
      border: const OutlineInputBorder(),
    ),
    onSubmitted: (v) {
      if (v.trim().isNotEmpty) {
        controller.askQuestion(v.trim());
        controller.askTextController.clear();
      }
    },
  );
}
