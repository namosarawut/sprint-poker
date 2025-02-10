import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprint_poker/blocs/init_bloc/init_bloc.dart';
import 'package:sprint_poker/hlepers/local_storage_helper.dart';
import 'package:sprint_poker/presentation/widgets/custom_text_field.dart';
import 'package:sprint_poker/presentation/widgets/main_screen_widget.dart';
import 'package:sprint_poker/routes/routes.dart';

class CreateRoomStepTwoScreen extends StatefulWidget {
  const CreateRoomStepTwoScreen({super.key});

  @override
  State<CreateRoomStepTwoScreen> createState() => _CreateRoomStepTwoScreenState();
}

class _CreateRoomStepTwoScreenState extends State<CreateRoomStepTwoScreen> {
  TextEditingController issueLinkController = TextEditingController();
  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BackgroundImageWidget(
          child: SizedBox(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(
                height: 100,
              ),
              const Text(
                "Add Link Issue",
                style: TextStyle(
                  fontSize: 28,
                  color: Color(0xff303224),
                  fontWeight: FontWeight.w700,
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
                            title: "Issue Link", controller: issueLinkController, icon: Icons.link, required: true),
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
                      var rb = BlocProvider.of<RoomBloc>(context);
                      var navigate = Navigator.of(context);
                      await LocalStorageHelper.instance.saveBool(LocalStorageHelper.createOrJoinRoom, true);
                      final imgSelect = await LocalStorageHelper.instance.getString(LocalStorageHelper.imgNumber);
                      final userName = await LocalStorageHelper.instance.getString(LocalStorageHelper.userName);
                      final projectName = await LocalStorageHelper.instance.getString(LocalStorageHelper.projectName);
                      rb.add(CreateRoom(userName.toString(), projectName.toString(),
                          issueLinkController.text.split(','), imgSelect.toString()));
                      navigate.pushNamed(Routes.home.toStringPath());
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
                    'Create',
                    style: TextStyle(
                      color: Colors.white, // Text color
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      )),
    );
  }
}
