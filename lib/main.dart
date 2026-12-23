import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprint_poker/blocs/blocs.dart';
import 'package:sprint_poker/config/app_theme.dart';
import 'package:sprint_poker/hlepers/session_store.dart';
import 'package:sprint_poker/routes/routes.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    // Start One Trust Cookie Accept Embedded
    return MultiBlocProvider(
        providers: [
          ...BlocList().blocs,
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: "Sprint Poker",
          theme: buildAppTheme(),
          initialRoute: "/separateWay",
          onGenerateInitialRoutes: (initialRoute) =>
              [generateRoute(RouteSettings(name: _firstRoute(initialRoute)))],
          onGenerateRoute: (settings) => generateRoute(settings),
          navigatorObservers: [CurrentRouteObserver.instance],
        ));
  }
}

/// After a refresh the browser asks for the room page, which only works for
/// someone who still has a seat to go back to.
String _firstRoute(String requested) =>
    requested == Routes.home.toStringPath() && SessionStore.read() == null
        ? Routes.separateWay.toStringPath()
        : requested;

class CurrentRouteObserver extends RouteObserver<PageRoute<dynamic>> {
  CurrentRouteObserver._();

  static final instance = CurrentRouteObserver._();
  static final _stack = <String>[];

  String _name = "";
  String _last = "";

  String get name => _name;
  String get last => _last;
  List<String> get stack => _stack;

  void _sendScreenView(PageRoute<dynamic> route) {
    var screenName = route.settings.name;
    _name = screenName ?? "";
    // do something with it, ie. send it to analytics service collector
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (route is PageRoute) {
      _sendScreenView(route);
    }
    var name = route.settings.name ?? "";
    _stack.add(name);
    _last = name;
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (newRoute is PageRoute) {
      _sendScreenView(newRoute);
    }
    var name = newRoute?.settings.name ?? "";
    if (_stack.isNotEmpty) {
      _stack.removeLast();
    }
    _stack.add(name);
    _last = name;
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (route is PageRoute) {
      _sendScreenView(route);
    }
    if (_stack.isNotEmpty) {
      _stack.removeLast();
    }
    var name = previousRoute?.settings.name ?? "";
    _last = name;
  }
}
