import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprint_poker/blocs/select_avatar_cubit/select_avatar_cubit.dart';
import 'package:sprint_poker/hlepers/local_storage_helper.dart';
import 'package:sprint_poker/presentation/widgets/custom_text_field.dart';
import 'package:sprint_poker/presentation/widgets/main_screen_widget.dart';
import 'package:sprint_poker/routes/routes.dart';

class CreateRoomStepOneScreen extends StatefulWidget {
  const CreateRoomStepOneScreen({Key? key}) : super(key: key);

  @override
  State<CreateRoomStepOneScreen> createState() => _CreateRoomStepOneScreenState();
}

class _CreateRoomStepOneScreenState extends State<CreateRoomStepOneScreen> {
  TextEditingController nameController = TextEditingController();
  TextEditingController projectNameController = TextEditingController();
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<SelectAvatarCubit, Map<String, String>>(
        builder: (context, selectAvatarCubitState) {
          return BackgroundImageWidget(
              child: SizedBox(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: ListView(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(
                              height: 100,
                            ),
                             Text(
                              "SprintPoker \n assets_pase/images/${int.parse(selectAvatarCubitState["avatarBtnState"].toString())}.png",
                              style: TextStyle(
                                fontSize: 28,
                                color: Color(0xff303224),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(
                              height: 30,
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.of(context).pushNamed(Routes.chooseImg.toStringPath());
                              },
                              child: Stack(
                                children: [
                                  Container(
                                    height: 100,
                                    width: 100,
                                    decoration: BoxDecoration(
                                        color: Colors.white30,
                                        borderRadius: BorderRadius.circular(100),
                                        image: DecorationImage(
                                          image: AssetImage(
                                              'assets_pase/images/${int.parse(selectAvatarCubitState["avatarBtnState"].toString())}.png'),
                                          fit: BoxFit.fill,
                                        )),
                                  ),
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: Container(
                                      height: 30,
                                      width: 30,
                                      decoration: BoxDecoration(
                                        color: const Color(0xff303224),
                                        borderRadius: BorderRadius.circular(100),
                                      ),
                                      child: const Icon(
                                        Icons.add,
                                        color: Color(0xffffffff),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(
                              height: 30,
                            ),
                            Form(
                                key: formKey,
                                child: Column(
                                  children: [
                                    Container(
                                      width: 400,
                                      padding: const EdgeInsets.all(20.0),
                                      child: CustomTextFormField(
                                          title: "name",
                                          controller: nameController,
                                          icon: Icons.person,
                                          required: true,
                                        validator: _validateName, 

                                      ),
                                    ),
                                    Container(
                                      width: 400,
                                      padding: const EdgeInsets.all(20.0),
                                      child: CustomTextFormField(
                                        title: "Project Name",
                                        controller: projectNameController,
                                        icon: Icons.pages_rounded,
                                        required: true,
                                        validator: _validateProjectName,
                                      ),
                                    ),
                                  ],
                                )),
                            const SizedBox(
                              height: 50,
                            ),
                            SizedBox(
                              width: 300,
                              height: 44,
                              child: ElevatedButton(
                                onPressed: () async {
                                  if (formKey.currentState!.validate()) {
                                    var navigator = Navigator.of(context);
                                    await LocalStorageHelper.instance.saveString(
                                        LocalStorageHelper.imgNumber, "${selectAvatarCubitState["avatarBtnState"]}");
                                    LocalStorageHelper.instance
                                        .saveString(LocalStorageHelper.userName, nameController.text.toString());
                                    LocalStorageHelper.instance.saveString(
                                        LocalStorageHelper.projectName, projectNameController.text.toString());
                                    navigator.pushNamed(Routes.crTwo.toStringPath());
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black, // Background color
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20.0), // Set the border radius
                                  ),
                                  side: BorderSide.none, // No border
                                ),
                                child: const Text(
                                  'Next',
                                  style: TextStyle(
                                    color: Colors.white, // Text color
                                  ),
                                ),
                              ),
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ));
        },
      ),
    );
  }
  String? _validateName(String? value) {
    if (value == null || value.isEmpty) {
      return "Name is required";
    }
    if (!RegExp(r"^[a-zA-Z]+$").hasMatch(value)) {
      return "Only English letters allowed";
    }
    if (value.length > 8) {
      return "Max 8 characters";
    }
    return null;
  }
  String? _validateProjectName(String? value) {
    if (value == null || value.isEmpty) {
      return "ProjectName is required";
    }

    if (value.length > 15) {
      return "Max 15 characters";
    }
    return null;
  }
}



