import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint_poker/blocs/select_avatar_cubit/select_avatar_cubit.dart';
import 'package:sprint_poker/presentation/screens/create_room_screen/cr_step_one.dart';

void main() {
  testWidgets('Creating a room asks for a valid name and project', (WidgetTester tester) async {
    await tester.pumpWidget(BlocProvider(
      create: (_) => SelectAvatarCubit(),
      child: const MaterialApp(home: CreateRoomStepOneScreen()),
    ));

    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('Your name is required'), findsOneWidget);
    expect(find.text('Project name is required'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Name123');
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('Only English letters allowed'), findsOneWidget);
  });
}
