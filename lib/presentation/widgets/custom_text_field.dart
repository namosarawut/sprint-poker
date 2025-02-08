import 'package:flutter/material.dart';

class CustomTextFormField extends StatelessWidget {
  final String? title;
  final TextEditingController? controller;
  final IconData? icon;
  final bool? required;
  final String? errorRequiredMessage;
  const CustomTextFormField(
      {Key? key,
      required this.title,
      required this.controller,
      required this.icon,
      this.required = false,
      this.errorRequiredMessage})
      : super(key: key);
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: title == "Issue Link" ? 8 : 1,
      style: const TextStyle(
        fontSize: 16,
        color: Color(0xff858080), // Text color when typing
        fontWeight: FontWeight.bold,
      ),
      validator: (value) {
        var validator = Validator();
        validator.value = value;

        if (required == true && validator.isBlank) {
          return errorRequiredMessage ?? 'please input ${title ?? ''}';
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

class CustomTextFormFieldIssue extends StatelessWidget {
  final String? title;
  final TextEditingController? controller;
  final IconData? icon;
  const CustomTextFormFieldIssue({Key? key, required this.title, required this.controller, required this.icon})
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
      maxLines: 8,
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

class Validator {
  String? value;

  bool get isBlank => (value == null || value!.trim().isEmpty);
  bool get isNotBlank => ((value != null) && (value!.trim().isNotEmpty));
}
