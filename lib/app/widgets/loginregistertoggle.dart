import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:hr_helper/app/controllers/auth_controller.dart';

Widget loginRegisterToggle() {
  final controller = Get.find<AuthController>();
  return Obx(
    () => Container(
    height: 50,
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: Colors.grey.shade200,
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              controller.clearForm();
              controller.isLogin.value = true;
            },
            child: Container(
              decoration: BoxDecoration(
                color: controller.isLogin.value
                    ? Colors.white
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Center(
                child: Text(
                  "Login",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ),

        Expanded(
          child: GestureDetector(
            onTap: () {
              controller.clearForm();
              controller.isLogin.value = false;
            },
            child: Container(
              decoration: BoxDecoration(
                color: !controller.isLogin.value
                    ? Colors.white
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Center(
                child: Text(
                  "Register",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  ),
  );
}