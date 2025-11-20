import 'package:flutter/material.dart';

// ignore: must_be_immutable
class CustomFormTextField extends StatelessWidget {
  CustomFormTextField({super.key,
    this.hintText,
    this.onChanged,
    this.obscureText = false,
    required this.filledColor,
    required this.hintTextColor,
    required this.hintTextSize,
    this.controller,
    required this.validator,
    this.keyboardType,
  });
  String? hintText;
  bool? obscureText;
  Color filledColor;
  Color hintTextColor;
  double hintTextSize;
  final TextInputType? keyboardType;
  Function(String)? onChanged;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  @override
  Widget build(BuildContext context) {
    return Container(
      child: TextFormField(
        controller: controller,
        obscureText: obscureText!,
        validator: validator,
        onChanged: onChanged,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          fillColor: filledColor,
          filled: true,
          hintText: hintText,
          contentPadding: EdgeInsets.only(top: 10, bottom: 10, left: 20),
          hintStyle: TextStyle(
            color: hintTextColor,
            fontSize: hintTextSize,
            fontWeight: FontWeight.normal,
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white),
            borderRadius: BorderRadius.circular(30),
          ),
          border: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white),
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
    );
  }
}
