import 'package:flutter/material.dart';
import 'package:universal_html/html.dart' as html;

class LinkButton extends StatelessWidget {
  final String url;
  final String text;

  const LinkButton({
    Key? key,
    required this.url,
    required this.text,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        html.window.open(url, '_blank'); // Opens the URL in a new tab
      },
      child: Text(
        text,
        style: const TextStyle(
          decoration: TextDecoration.underline, // Underlined text for a link-like appearance
          color: Colors.white, // Link color (optional, can remove if no color)
        ),
      ),
    );
  }
}
