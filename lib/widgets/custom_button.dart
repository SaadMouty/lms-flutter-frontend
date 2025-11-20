import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  // Constructor with required fields, including onPressed
  CustomButton({
    super.key,
    required this.buttonBackgroundColor,
    required this.insideText,
    required this.textColor,
    required this.onPressed,  // Fix: Pass the onPressed function here
  });

  final Color buttonBackgroundColor;
  final String insideText;
  final Color textColor;
  final VoidCallback onPressed;  // Fix: Define the type for onPressed

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: buttonBackgroundColor,
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 25,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
      ),
      onPressed: onPressed,  // Fix: Use the passed onPressed function
      child: Text(
        insideText,
        style: TextStyle(
          fontSize: 25,
          color: textColor,
        ),
      ),
    );
  }
}
