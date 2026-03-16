import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:hr_helper/app/controllers/home_controller.dart';

Widget uploadButton() {
  final controller = Get.find<HomeController>();
  return Obx(
    () => SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: controller.isUploading.value ? null : () => controller.uploadDocument(),
        icon: controller.isUploading.value
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.upload_file),
        label: Text(controller.isUploading.value ? 'Uploading...' : 'Upload new document'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    ),
  );
}
