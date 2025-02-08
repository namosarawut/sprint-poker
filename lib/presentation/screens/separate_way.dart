import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:sprint_poker/hlepers/local_storage_helper.dart';
import 'package:sprint_poker/presentation/screens/create_room_screen/cr_step_one.dart';
import 'package:sprint_poker/presentation/screens/join_room_screen/join_room.dart';
import 'package:sprint_poker/routes/routes.dart';
import 'package:universal_html/html.dart';

class SeparateWayScreen extends StatefulWidget {
  const SeparateWayScreen({super.key});

  @override
  State<SeparateWayScreen> createState() => _SeparateWayScreenState();
}

class _SeparateWayScreenState extends State<SeparateWayScreen> {
  int countg = 0;
  void getRefId() async {
    var navigator = Navigator.of(context);
    await LocalStorageHelper.instance.clear();
    String currentUrl = window.location.href;
    Uri uri = Uri.parse(currentUrl);
    String roomId = uri.queryParameters['roomId'] ?? "roomIdNotFound";
    log('Found roomId: $roomId');
    if (roomId == "roomIdNotFound") {
      Future.microtask(() => navigator.pushReplacementNamed(Routes.crOne.toStringPath()));
    } else {
      Future.microtask(() => navigator.pushReplacementNamed(Routes.joinRoom.toStringPath()));
    }
  }

  Future<void> initApp() async {
    await LocalStorageHelper.instance.saveString(LocalStorageHelper.imgNumber, "3");
  }

  @override
  void initState() {
    // TODO: implement initState
    getRefId();
    initApp();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
        body: Center(
      child: CircularProgressIndicator(color: Color(0xffF5C50F)),
    ));
  }
}
