import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:hr_helper/app/controllers/home_controller.dart';

Widget StatCard(String value, String label) {
  return SizedBox(
    width: 80,
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        Text(label),
      ],
    ),
  );
}

Widget quickStats() {
  final controller = Get.find<HomeController>();
  return Obx(
    () => Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        StatCard(controller.documentsCount.toString(), 'Docs'),
        StatCard(controller.qaCount.value.toString(), 'Q&A'),
        StatCard(controller.avgScore.value > 0 ? controller.avgScore.value.toStringAsFixed(1) : '—', 'avg'),
      ],
    ),
  );
}
