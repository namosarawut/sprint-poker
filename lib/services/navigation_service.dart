import 'package:flutter/material.dart';

class NavigationService {
  final GlobalKey<NavigatorState> navigatorKey;

  NavigationService(this.navigatorKey);

  Future<dynamic> navigateTo(String routeName) {
    return navigatorKey.currentState!.pushNamed(routeName);
  }

  void goBack() {
    return navigatorKey.currentState!.pop();
  }

  Future<void> showDialogGlobal(Widget dialog) {
    return showDialog(
      context: navigatorKey.currentState!.overlay!.context,
      builder: (BuildContext context) => dialog,
    );
  }
}
