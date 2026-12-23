import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprint_poker/blocs/select_avatar_cubit/select_avatar_cubit.dart';
import 'package:sprint_poker/hlepers/local_storage_helper.dart';
import 'package:sprint_poker/hlepers/validators.dart';
import 'package:sprint_poker/presentation/widgets/avatar.dart';
import 'package:sprint_poker/presentation/widgets/brand.dart';
import 'package:sprint_poker/presentation/widgets/custom_text_field.dart';
import 'package:sprint_poker/routes/routes.dart';

class CreateRoomStepOneScreen extends StatefulWidget {
  const CreateRoomStepOneScreen({super.key});

  @override
  State<CreateRoomStepOneScreen> createState() => _CreateRoomStepOneScreenState();
}

class _CreateRoomStepOneScreenState extends State<CreateRoomStepOneScreen> {
  final nameController = TextEditingController();
  final projectNameController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    nameController.dispose();
    projectNameController.dispose();
    super.dispose();
  }

  Future<void> _next(String avatar) async {
    if (!formKey.currentState!.validate()) return;
    final navigator = Navigator.of(context);
    final storage = LocalStorageHelper.instance;
    await storage.saveString(LocalStorageHelper.imgNumber, avatar);
    await storage.saveString(LocalStorageHelper.userName, nameController.text);
    await storage.saveString(LocalStorageHelper.projectName, projectNameController.text);
    navigator.pushNamed(Routes.crTwo.toStringPath());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SelectAvatarCubit, Map<String, String>>(
      builder: (context, state) {
        final avatar = state['avatarBtnState'].toString();
        return EntryShell(
          title: 'Create a room',
          subtitle: 'Step 1 of 2: you and your project',
          children: [
            AvatarField(id: avatar, onChanged: context.read<SelectAvatarCubit>().selectAvatarBtnState),
            const SizedBox(height: 24),
            Form(
              key: formKey,
              child: Column(
                children: [
                  CustomTextFormField(
                    label: 'Your name',
                    title: 'Up to 8 English letters',
                    controller: nameController,
                    icon: Icons.person_outline,
                    required: true,
                    validator: validateName,
                  ),
                  const SizedBox(height: 20),
                  CustomTextFormField(
                    label: 'Project name',
                    title: 'Up to 15 characters',
                    controller: projectNameController,
                    icon: Icons.folder_outlined,
                    required: true,
                    validator: validateProjectName,
                    onSubmitted: (_) => _next(avatar),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            FilledButton(onPressed: () => _next(avatar), child: const Text('Next')),
          ],
        );
      },
    );
  }
}
