import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint_poker/main.dart';

void main() {
  group('CurrentRouteObserver', () {
    test('CurrentRouteObserver has a name', () {
      final currentRouteObserver = CurrentRouteObserver.instance;
      expect(currentRouteObserver.name, '');
    });

    test('CurrentRouteObserver has a last', () {
      final currentRouteObserver = CurrentRouteObserver.instance;
      expect(currentRouteObserver.last, '');
    });

    test('CurrentRouteObserver has a stack', () {
      final currentRouteObserver = CurrentRouteObserver.instance;
      expect(currentRouteObserver.stack, []);
    });

    test('CurrentRouteObserver has a didPush method', () {
      final currentRouteObserver = CurrentRouteObserver.instance;
      expect(currentRouteObserver.didPush, isA<Function>());
    });
  });

  group('MyApp', () {
    testWidgets('MyApp builds without error', (WidgetTester tester) async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(const MyApp());

      // Verify that MyApp is built.
      expect(find.byType(MyApp), findsOneWidget);
    });

    testWidgets('MyApp has a MaterialApp', (WidgetTester tester) async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(const MyApp());

      // Verify that MaterialApp is built.
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('MyApp has a MultiBlocProvider', (WidgetTester tester) async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(const MyApp());

      // Verify that MultiBlocProvider is built.
      expect(find.byType(MultiBlocProvider), findsOneWidget);
    });
  });
}
