import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprint_poker/blocs/init_bloc/init_bloc.dart';
import 'package:sprint_poker/blocs/select_avatar_cubit/select_avatar_cubit.dart';
import 'package:sprint_poker/hlepers/local_storage_helper.dart';
import 'package:sprint_poker/hlepers/validators.dart';
import 'package:sprint_poker/presentation/widgets/avatar.dart';
import 'package:sprint_poker/presentation/widgets/brand.dart';
import 'package:sprint_poker/presentation/widgets/custom_text_field.dart';
import 'package:sprint_poker/routes/routes.dart';
import 'package:universal_html/html.dart' as html;

class JoinRoomScreen extends StatefulWidget {
  const JoinRoomScreen({super.key});

  @override
  State<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends State<JoinRoomScreen> {
  final nameController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final String roomId = Uri.parse(html.window.location.href).queryParameters['roomId'] ?? '';

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  Future<void> _join(String avatar) async {
    if (!formKey.currentState!.validate()) return;
    final roomBloc = BlocProvider.of<RoomBloc>(context);
    final navigator = Navigator.of(context);
    final storage = LocalStorageHelper.instance;
    await storage.saveBool(LocalStorageHelper.createOrJoinRoom, true);
    await storage.saveString(LocalStorageHelper.userName, nameController.text);
    roomBloc.add(JoinRoom(roomId, nameController.text, avatar));
    navigator.pushNamed(Routes.home.toStringPath());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SelectAvatarCubit, Map<String, String>>(
      builder: (context, state) {
        final avatar = state['avatarBtnState'].toString();
        return EntryShell(
          title: 'Join the room',
          subtitle: 'Your team is waiting. Tell them who you are.',
          children: [
            AvatarField(id: avatar, onChanged: context.read<SelectAvatarCubit>().selectAvatarBtnState),
            const SizedBox(height: 24),
            Form(
              key: formKey,
              child: CustomTextFormField(
                label: 'Your name',
                title: 'Up to 8 English letters',
                controller: nameController,
                icon: Icons.person_outline,
                required: true,
                validator: validateName,
                onSubmitted: (_) => _join(avatar),
              ),
            ),
            const SizedBox(height: 32),
            FilledButton(onPressed: () => _join(avatar), child: const Text('Join room')),
          ],
        );
      },
    );
  }
}
