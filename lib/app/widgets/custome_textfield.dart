import 'package:flutter/material.dart';
import 'package:form_field_validator/form_field_validator.dart';
class CustomeTextfield extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final bool obscuretext;
  final String? Function(String?)?validator;
  final TextInputType keyboardType;

  const CustomeTextfield({super.key, required this.controller, required this.hintText, required this.icon, required this.obscuretext, this.validator, required this.keyboardType});

  @override
  Widget build(BuildContext context) {
    return Padding(padding: EdgeInsets.symmetric(vertical: 8),
    child: TextFormField(
      controller: controller,
      obscureText: obscuretext,
      validator: validator,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(icon,color: Colors.blue,),
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none
        ),
        focusedBorder:OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.blue)
    ),
      ),

    ),
    );
  }
}
