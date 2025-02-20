import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprint_poker/blocs/init_bloc/init_bloc.dart';
import 'package:sprint_poker/blocs/select_avatar_cubit/select_avatar_cubit.dart';
import 'package:sprint_poker/hlepers/local_storage_helper.dart';
import 'package:sprint_poker/presentation/widgets/custom_text_field.dart';
import 'package:sprint_poker/presentation/widgets/main_screen_widget.dart';
import 'package:sprint_poker/routes/routes.dart';
import 'package:universal_html/html.dart' as html;

class JoinRoomScreen extends StatefulWidget {
  const JoinRoomScreen({super.key});

  @override
  State<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends State<JoinRoomScreen> {
  TextEditingController nameController = TextEditingController();
  String roomIdtoJoin = "";
  void getRefId() {
    String currentUrl = html.window.location.href;
    Uri uri = Uri.parse(currentUrl);
    String roomId = uri.queryParameters['roomId'] ?? "roomIdNotFound";
    log('Found roomId: $roomId');
    if (roomId != "roomIdNotFound") {
      roomIdtoJoin = roomId;
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    getRefId();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<SelectAvatarCubit, Map<String, String>>(
        builder: (context, selectAvatarCubitState) {
          return BackgroundImageWidget(
              child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 400,
                child: ListView(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(
                          height: 100,
                        ),
                        const Text(
                          "SprintPoker",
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
                            Navigator.of(context)
                                .pushNamed(Routes.chooseImg.toStringPath());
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
                                      image: NetworkImage(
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
                            child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: CustomTextFormField(
                                  title: "name",
                                  controller: nameController,
                                  icon: Icons.person,
                                  required: true,
                                validator: _validateName,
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
                              var rb = BlocProvider.of<RoomBloc>(context);
                              var navigate = Navigator.of(context);
                              await LocalStorageHelper.instance.saveBool(
                                  LocalStorageHelper.createOrJoinRoom, true);
                              await LocalStorageHelper.instance.saveString(
                                  LocalStorageHelper.userName,
                                  nameController.text.toString());
                              final imgSelect =
                                  selectAvatarCubitState["avatarBtnState"]
                                      .toString();
                              rb.add(JoinRoom(roomIdtoJoin, nameController.text,
                                  imgSelect.toString()));
                              navigate.pushNamed(Routes.home.toStringPath());
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black, // Background color
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    20.0), // Set the border radius
                              ),
                              side: BorderSide.none, // No border
                            ),
                            child: const Text(
                              'Join Poker',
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
}
