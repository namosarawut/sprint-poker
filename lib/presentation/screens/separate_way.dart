import 'package:flutter/material.dart';
import 'package:sprint_poker/config/app_theme.dart';
import 'package:sprint_poker/hlepers/local_storage_helper.dart';
import 'package:sprint_poker/hlepers/session_store.dart';
import 'package:sprint_poker/routes/routes.dart';
import 'package:universal_html/html.dart' as html;

/// Sends people to the right first page: back to their room, joining a room
/// from an invite link, or creating one.
class SeparateWayScreen extends StatefulWidget {
  const SeparateWayScreen({super.key});

  @override
  State<SeparateWayScreen> createState() => _SeparateWayScreenState();
}

class _SeparateWayScreenState extends State<SeparateWayScreen> {
  @override
  void initState() {
    super.initState();
    final roomId = Uri.parse(html.window.location.href).queryParameters['roomId'];
    final Routes next;
    if (roomId == null) {
      SessionStore.clear();
      next = Routes.crOne;
    } else if (SessionStore.read()?.joinId == roomId) {
      next = Routes.home;
    } else {
      SessionStore.clear();
      next = Routes.joinRoom;
    }
    _open(next);
  }

  Future<void> _open(Routes route) async {
    final navigator = Navigator.of(context);
    if (route != Routes.home) await LocalStorageHelper.instance.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) => navigator.pushReplacementNamed(route.toStringPath()));
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppColors.brand)));
  }
}
