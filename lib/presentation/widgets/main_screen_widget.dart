import 'package:flutter/material.dart';

class BackgroundImageWidget extends StatelessWidget {
  Widget? child;
  BackgroundImageWidget({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: NetworkImage('assets_pase/images/bg_image.png'),
            fit: BoxFit.fill,
          ),
        ),
        child: child);
  }
}
