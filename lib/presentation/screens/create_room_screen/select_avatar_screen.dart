import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprint_poker/blocs/select_avatar_cubit/select_avatar_cubit.dart';
import 'package:sprint_poker/hlepers/local_storage_helper.dart';
import 'package:sprint_poker/presentation/widgets/main_screen_widget.dart';

class SelectAvatarScreen extends StatefulWidget {
  const SelectAvatarScreen({Key? key}) : super(key: key);

  @override
  State<SelectAvatarScreen> createState() => _SelectAvatarScreenState();
}

class _SelectAvatarScreenState extends State<SelectAvatarScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BackgroundImageWidget(child: BlocBuilder<SelectAvatarCubit, Map<String, String>>(
        builder: (context, selectAvatarCubitState) {
          return ListView(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 100,
                  ),
                  Text(
                    "Select Avatar",
                    style: TextStyle(
                      fontSize: 28,
                      color: Color(0xff303224),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Container(
                    width: 400,
                    // height: 220,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: Colors.white,
                    ),
                    // padding: const EdgeInsets.all(16.0),
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Wrap(
                          spacing: 10.0, // ระยะห่างระหว่าง item แนวนอน
                          runSpacing: 10.0, // ระยะห่างระหว่าง item แนวตั้ง
                          children: List.generate(10, (index) {
                            return Padding(
                              padding: const EdgeInsets.all(0.0),
                              child: GestureDetector(
                                onTap: () async {
                                  context.read<SelectAvatarCubit>().selectAvatarBtnState("${index + 1}");
                                },
                                child: Stack(
                                  children: [
                                    Container(
                                      width: 80,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(100),
                                        color:
                                            int.parse(selectAvatarCubitState["avatarBtnState"].toString()) == index + 1
                                                ? Colors.lightBlueAccent
                                                : Colors.transparent,
                                      ),
                                    ),
                                    Positioned(
                                      left: 5,
                                      top: 5,
                                      child: ClipOval(
                                        child: Image.network(
                                          'assets_pase/images/${index + 1}.png', // Image path
                                          width: 70,
                                          height: 70,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 60,
                  ),
                  SizedBox(
                    width: 300,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black, // Background color
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20.0), // Set the border radius
                        ),
                        side: BorderSide.none, // No border
                      ),
                      child: const Text(
                        'OK',
                        style: TextStyle(
                          color: Colors.white, // Text color
                        ),
                      ),
                    ),
                  )
                ],
              )
            ],
          );
        },
      )),
    );
  }
}

//
// import 'package:flutter/material.dart';
//
// class ImageGridWidget extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: Container(
//           width: MediaQuery.of(context).size.width - 64,
//           height: 200,
//           color: Colors.white,
//           child: GridView.builder(
//             gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: 4, // 4 images in a row
//               crossAxisSpacing: 10, // Horizontal spacing between images
//               mainAxisSpacing: 10,  // Vertical spacing between images
//             ),
//             itemCount: 8, // Total 8 images
//             itemBuilder: (context, index) {
//               return Image.network(
//                 'https://via.placeholder.com/50', // Sample image URL
//                 width: 50,
//                 height: 50,
//                 fit: BoxFit.cover,
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// void main() {
//   runApp(MaterialApp(
//     home: ImageGridWidget(),
//   ));
// }
