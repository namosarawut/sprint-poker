import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprint_poker/blocs/init_bloc/init_bloc.dart';
import 'package:sprint_poker/hlepers/local_storage_helper.dart';
import 'package:sprint_poker/hlepers/validators.dart';
import 'package:sprint_poker/presentation/widgets/brand.dart';
import 'package:sprint_poker/presentation/widgets/custom_text_field.dart';
import 'package:sprint_poker/routes/routes.dart';

class CreateRoomStepTwoScreen extends StatefulWidget {
  const CreateRoomStepTwoScreen({super.key});

  @override
  State<CreateRoomStepTwoScreen> createState() => _CreateRoomStepTwoScreenState();
}

class _CreateRoomStepTwoScreenState extends State<CreateRoomStepTwoScreen> {
  final issueLinkController = TextEditingController();

  @override
  void dispose() {
    issueLinkController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final roomBloc = BlocProvider.of<RoomBloc>(context);
    final navigator = Navigator.of(context);
    final storage = LocalStorageHelper.instance;
    await storage.saveBool(LocalStorageHelper.createOrJoinRoom, true);
    final imgSelect = await storage.getString(LocalStorageHelper.imgNumber);
    final userName = await storage.getString(LocalStorageHelper.userName);
    final projectName = await storage.getString(LocalStorageHelper.projectName);
    roomBloc.add(CreateRoom(userName.toString(), projectName.toString(), parseIssueLinks(issueLinkController.text),
        imgSelect.toString()));
    navigator.pushNamed(Routes.home.toStringPath());
  }

  @override
  Widget build(BuildContext context) {
    return EntryShell(
      title: 'Add your issues',
      subtitle: 'Step 2 of 2: what the team will estimate',
      children: [
        CustomTextFormField(
          label: 'Issue links (optional)',
          title: 'Paste one link per line',
          controller: issueLinkController,
          icon: Icons.link,
          required: false,
          type: TextFieldType.multiLine,
        ),
        const SizedBox(height: 32),
        FilledButton(onPressed: _create, child: const Text('Create room')),
        const SizedBox(height: 8),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Back')),
      ],
    );
  }
}
