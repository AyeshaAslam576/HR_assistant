import 'package:flutter/material.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:hr_helper/app/controllers/auth_controller.dart';
import 'package:hr_helper/app/widgets/custome_textfield.dart';
Widget registerForm(AuthController controller) {

  return Form(

    key: controller.formkey,

    child: Column(

      children: [

        /// NAME
        CustomeTextfield(
          controller: controller.nameController,
          hintText: "Full Name",
          icon: Icons.person_outline,
keyboardType: TextInputType.text,
          obscuretext: false,
          validator: RequiredValidator(
              errorText: "Name is required"),
        ),

        /// EMAIL
        CustomeTextfield(
          controller: controller.emailController,
          hintText: "Email",
          icon: Icons.email_outlined,
obscuretext: false,
          keyboardType: TextInputType.emailAddress,
          validator: MultiValidator([
            RequiredValidator(errorText: "Email required"),
            EmailValidator(errorText: "Enter valid email"),
          ]),
        ),

        /// PHONE
        CustomeTextfield(
          obscuretext: false,
          keyboardType: TextInputType.phone,
          controller: controller.callController,
          hintText: "Phone Number",
          icon: Icons.phone,


          validator: RequiredValidator(
              errorText: "Phone number required"),
        ),

        /// PASSWORD
        CustomeTextfield(
          controller: controller.passwordController,
          hintText: "Password",
          icon: Icons.lock_outline,
         obscuretext: true,
          keyboardType: TextInputType.visiblePassword,

          validator: MultiValidator([
            RequiredValidator(errorText: "Password required"),
            MinLengthValidator(6,
                errorText: "Minimum 6 characters"),
          ]),
        ),

        const SizedBox(height: 15),

        /// ROLE SELECTION
        Row(
          children: [

            Obx(() => Radio(
              value: "employee",
              groupValue: controller.selectedRole.value,
              onChanged: (value) {
                controller.selectedRole.value = value!;
              },
            )),

            const Text("Employee"),

            const SizedBox(width: 20),

            Obx(() => Radio(
              value: "admin",
              groupValue: controller.selectedRole.value,
              onChanged: (value) {
                controller.selectedRole.value = value!;
              },
            )),

            const Text("HR Manager"),

          ],
        ),

        const SizedBox(height: 10),

        /// REGISTER BUTTON
        Obx(
          () => SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: controller.isLoadingEmail.value
                  ? null
                  : () {
                      if (controller.formkey.currentState!.validate()) {
                        controller.register(controller.selectedRole.value);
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
                  : const Text(
                      "Register",
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
            ),
          ),
        ),

      ],
    ),
  );
}