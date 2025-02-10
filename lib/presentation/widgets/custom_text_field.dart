import 'package:flutter/material.dart';

enum TextFieldType { singleLine, multiLine }

class CustomTextFormField extends StatelessWidget {
  final String title;
  final TextEditingController controller;
  final IconData icon;
  final bool required;
  final String? errorRequiredMessage;
  final TextFieldType type;
  const CustomTextFormField(
      {Key? key,
      required this.title,
      required this.controller,
      required this.icon,
      required this.required,
      this.errorRequiredMessage,
      this.type = TextFieldType.singleLine})
      : super(key: key);
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: type == TextFieldType.multiLine ? 8 : 1,
      style: const TextStyle(
        fontSize: 16,
        color: Color(0xff858080), // Text color when typing
        fontWeight: FontWeight.bold,
      ),
      validator: (value) {
        if (required == true && (value == null || value.isEmpty)) {
          return errorRequiredMessage;
        }
        return null;
      },
      decoration: InputDecoration(
        hintText: title,
        hintStyle: const TextStyle(
          fontSize: 16,
          color: Color(0xffD9D3D3),
          fontWeight: FontWeight.bold,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Icon(
            icon,
            color: const Color(0xffD9D3D3),
          ),
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20.0),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20.0),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20.0),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 10.0),
      ),
    );
  }
}

class CustomTextFormFieldMultiLine extends StatelessWidget {
  final String title;
  final TextEditingController controller;
  final IconData icon;
  final int maxLines;
  const CustomTextFormFieldMultiLine(
      {Key? key,
      required this.title,
      required this.controller,
      required this.icon,
      this.maxLines = 8})
      : super(key: key);
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(
        fontSize: 16,
        color: Color(0xff858080), // Text color when typing
        fontWeight: FontWeight.bold,
      ),
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: title,
        hintStyle: const TextStyle(
          fontSize: 16,
          color: Color(0xffD9D3D3),
          fontWeight: FontWeight.bold,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Icon(
            icon,
            color: const Color(0xffD9D3D3),
          ),
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20.0),
          borderSide: BorderSide.none, // Removes the frame
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20.0),
          borderSide: BorderSide.none, // Removes the frame
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20.0),
          borderSide: BorderSide.none, // Removes the frame
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 10.0),
      ),
    );
  }
}
