import 'package:flutter/material.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:hr_helper/app/controllers/auth_controller.dart';
import 'package:hr_helper/app/widgets/custome_textfield.dart';

Widget LoginForm(AuthController controller) {
  return Form(
    key: controller.formkey,
    child: Column(
      children: [
        CustomeTextfield(
          controller: controller.emailController,
          hintText: "E-Mail Id",
          icon: Icons.email,
          obscuretext: false,
          keyboardType: TextInputType.emailAddress,
          validator: MultiValidator([
            RequiredValidator(errorText: "Email required"),
            EmailValidator(errorText: "Enter valid email"),
          ]),
        ),
        CustomeTextfield(
          controller: controller.passwordController,
          hintText: "Password",
          icon: Icons.lock_outline_rounded,
          obscuretext: true,
          keyboardType: TextInputType.visiblePassword,
          validator: MultiValidator([
            RequiredValidator(errorText: "Password required"),
            MinLengthValidator(6, errorText: "Password must be at least 6 characters"),
          ]),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Obx(
              () => Checkbox(
                value: controller.rememberMe.value,
                onChanged: (value) {
                  controller.rememberMe.value = value ?? false;
                },
              ),
            ),
            const Text("Remember me"),
            const Spacer(),
            TextButton(
              onPressed: () => controller.forgotPassword(),
              child: const Text("Forgot Password?"),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Obx(
          () => SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: controller.isLoadingEmail.value || controller.isLoadingGoogle.value
                  ? null
                  : () {
                      if (controller.formkey.currentState!.validate()) {
                        controller.login();
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff124cb7),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: controller.isLoadingEmail.value
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text("Login", style: TextStyle(fontSize: 16, color: Colors.white)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Obx(
          () => SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: controller.isLoadingEmail.value || controller.isLoadingGoogle.value ? null : () => controller.loginWithGoogle(),
              icon: controller.isLoadingGoogle.value
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Image.asset("assets/google_logo.png", height: 20, width: 20),
              label: Text(
                controller.isLoadingGoogle.value ? "Signing in..." : "Sign in with Google",
                style: const TextStyle(fontSize: 16),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.blue),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
