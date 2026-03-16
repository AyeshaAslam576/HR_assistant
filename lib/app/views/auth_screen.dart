import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_helper/app/controllers/auth_controller.dart';
import 'package:hr_helper/app/widgets/login_form.dart';
import 'package:hr_helper/app/widgets/registerform.dart';
import 'package:hr_helper/app/widgets/loginregistertoggle.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AuthController>();

    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: true,
        body: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                  minWidth: constraints.maxWidth,
                ),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 24),
                        Image.asset("assets/logo.png", height: 100, width: 200),
                        const SizedBox(height: 8),
                        const Text(
                          "Smart HR Assistant",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 32),
                        loginRegisterToggle(),
                        const SizedBox(height: 24),
                        Obx(
                          () => controller.isLogin.value
                              ? LoginForm(controller)
                              : registerForm(controller),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
