import 'package:flutter/material.dart';
import 'package:sprint_poker/presentation/screens/create_room_screen/select_avatar_screen.dart';
import 'package:sprint_poker/presentation/screens/create_room_screen/cr_step_one.dart';
import 'package:sprint_poker/presentation/screens/create_room_screen/cr_step_two.dart';
import 'package:sprint_poker/presentation/screens/home_screen/home_screen.dart';
import 'package:sprint_poker/presentation/screens/join_room_screen/join_room.dart';
import 'package:sprint_poker/presentation/screens/main_screen.dart';
import 'package:sprint_poker/presentation/screens/separate_way.dart';
import 'package:sprint_poker/routes/routing_data.dart';

enum Routes { mainScreen, initial, crOne, crTwo, joinRoom, separateWay, chooseImg, home }

extension TypeCoverter on Routes {
  String toStringPath() {
    switch (this) {
      case Routes.initial:
        return '/';
      case Routes.mainScreen:
        return '/home';
      case Routes.crOne:
        return '/crOne';
      case Routes.crTwo:
        return '/crTwo';
      case Routes.joinRoom:
        return '/joinRoom';
      case Routes.separateWay:
        return '/separateWay';
      case Routes.chooseImg:
        return '/chooseImg';
      case Routes.home:
        return '/home';
    }
  }
}

extension StringExtension on String {
  RoutingData get getRoutingData {
    var uriData = Uri.parse(this);
    return RoutingData(route: uriData.path, queryParameters: uriData.queryParameters);
  }
}

Route<dynamic> generateRoute(RouteSettings settings) {
  var routingData = settings.name?.getRoutingData;

  switch (routingData?.route) {
    case "/":
      return MaterialPageRoute(builder: (_) => const SeparateWayScreen(), settings: settings);
    case "/mainScreen":
      return MaterialPageRoute(builder: (_) => const MainScreen(), settings: settings);
    case "/crOne":
      return MaterialPageRoute(builder: (_) => const CreateRoomStepOneScreen(), settings: settings);
    case "/crTwo":
      return MaterialPageRoute(builder: (_) => const CreateRoomStepTwoScreen(), settings: settings);
    case "/joinRoom":
      return MaterialPageRoute(builder: (_) => const JoinRoomScreen(), settings: settings);
    case "/separateWay":
      return MaterialPageRoute(builder: (_) => const SeparateWayScreen(), settings: settings);
    case "/chooseImg":
      return MaterialPageRoute(builder: (_) => const SelectAvatarScreen(), settings: settings);
    case "/home":
      return MaterialPageRoute(builder: (_) => const HomeScreen(), settings: settings);
    default:
      return MaterialPageRoute(builder: (_) => const SeparateWayScreen(), settings: settings);
  }
}
