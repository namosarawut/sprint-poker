import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gif_view/gif_view.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:sprint_poker/blocs/home_state_cubit/home_state_cubit.dart';
import 'package:sprint_poker/blocs/init_bloc/init_bloc.dart';
import 'package:sprint_poker/config/constants.dart';
import 'package:sprint_poker/hlepers/local_storage_helper.dart';
import 'package:sprint_poker/model/room_model.dart';
import 'package:sprint_poker/model/vote_model.dart';
import 'package:sprint_poker/presentation/widgets/link_button.dart';
import 'package:sprint_poker/presentation/widgets/main_screen_widget.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:universal_html/html.dart' as html;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<VoteData> voteData = [];
  List pointData = ["1", "2", "3", "5", "8", "coffee"];
  int countRound = 1;
  List dataUsers = [
    {
      "text": "0",
      "user": jsonEncode({"userId": 0, "userName": "jhon", "position": "test", "vote": "coffee", "imgSelect": "989"}),
      "xOffset": 353,
      "yOffset": 140
    }
  ];
  IO.Socket? socket;

  List<VoteData> summarizeVotes(List dataUsers) {
    Map<String, int> voteSummary = {};

    for (Map<String, dynamic> entry in dataUsers) {
      var userEncoded = entry['user'];
      User user = User.fromJson(jsonDecode(userEncoded));
      String vote = user.vote;

      // ตรวจสอบว่าเป็นตัวเลขเท่านั้น และไม่ใช่ "coffee" หรือ "-"
      if (RegExp(r'^\d+$').hasMatch(vote)) {
        if (voteSummary.containsKey(vote)) {
          voteSummary[vote] = voteSummary[vote]! + 1;
        } else {
          voteSummary[vote] = 1;
        }
      }
    }

    return voteSummary.entries.map((e) => VoteData(e.key, e.value)).toList();
  }

  void connect() async {
    try {
      socket = IO.io(baseUrl, <String, dynamic>{
        "transports": ["websocket"],
        "autoConnect": false,
      });
      socket!.connect();
      socket!.onConnect((data) {
        socket!.on(
            "updateRoom",
            (data) => {
                  print("updateRoom"),
                  print("data new : $data"),
                  if (data['round'] != countRound)
                    {
                      print("countRound not balanced"),
                      voteData.clear(),
                      context.read<HomeStateCubit>().updateRevalState("false"),
                      context.read<HomeStateCubit>().updatePointBtnState("0"),
                    },
                  countRound = data['round'],
                  print("countRound ; $countRound ; data; ${data['round']}"),
                  if (data['revealCard'])
                    {
                      print("revealCard"),
                      voteData.addAll(summarizeVotes(dataUsers)),
                      voteData.removeAt(0),
                      context.read<HomeStateCubit>().updateRevalState("true"),
                    },
                  BlocProvider.of<RoomBloc>(context).add(UpdateRoomData(RoomModel.fromJson(data))),
                });
      });
      print("Connected : ${socket!.connected}");
    } catch (e) {
      print("error: ${e}");
    }
  }

  init() async {
    await LocalStorageHelper.instance.saveString(LocalStorageHelper.voteNumber, "1");
  }

  @override
  void initState() {
    // TODO: implement initState
    connect();
    init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> cardsData = [
      {"text": "0", "xOffset": 353, "yOffset": 140},
      {"text": "1", "xOffset": 675, "yOffset": 330},
      {"text": "2", "xOffset": 600, "yOffset": 330},
      {"text": "3", "xOffset": 525, "yOffset": 330},
      {"text": "4", "xOffset": 450, "yOffset": 330},
      {"text": "5", "xOffset": 375, "yOffset": 330},
      {"text": "6", "xOffset": 300, "yOffset": 300},
      {"text": "7", "xOffset": 227, "yOffset": 235},
      {"text": "8", "xOffset": 227, "yOffset": 170},
      {"text": "9", "xOffset": 300, "yOffset": 35},
      {"text": "10", "xOffset": 375, "yOffset": 5},
      {"text": "11", "xOffset": 450, "yOffset": 5},
      {"text": "12", "xOffset": 525, "yOffset": 5},
      {"text": "13", "xOffset": 600, "yOffset": 5},
      {"text": "14", "xOffset": 675, "yOffset": 5},
      {"text": "15", "xOffset": 750, "yOffset": 5},
      {"text": "16", "xOffset": 825, "yOffset": 5},
      {"text": "17", "xOffset": 900, "yOffset": 5},
      {"text": "18", "xOffset": 975, "yOffset": 5},
      {"text": "19", "xOffset": 1050, "yOffset": 35},
      {"text": "20", "xOffset": 1060, "yOffset": 170},
      {"text": "21", "xOffset": 1060, "yOffset": 235},
      {"text": "22", "xOffset": 1050, "yOffset": 300},
      {"text": "23", "xOffset": 975, "yOffset": 330},
      {"text": "24", "xOffset": 900, "yOffset": 330},
      {"text": "25", "xOffset": 825, "yOffset": 330},
      {"text": "26", "xOffset": 750, "yOffset": 330},
    ];

    return Scaffold(
      body: BackgroundImageWidget(
        child: BlocBuilder<RoomBloc, PokerState>(
          builder: (context, state) {
            if (state is DataLoaded) {
              dataUsers.clear();
              dataUsers.add({
                "text": "0",
                "user": jsonEncode(
                    {"userId": 0, "userName": "jhon", "position": "test", "vote": "coffee", "imgSelect": "989"}),
                "xOffset": 353,
                "yOffset": 140
              });
              for (var i = 0; i < state.room.users.length; i++) {
                Map<String, Object> myDict = {
                  "text": "${cardsData[i + 1]['text']}",
                  "user": jsonEncode(state.room.users[i]),
                  "xOffset": cardsData[i + 1]['xOffset'],
                  "yOffset": cardsData[i + 1]['yOffset']
                };
                dataUsers.add(myDict);
              }

              print("dataUsers : ${dataUsers}");

              return BlocBuilder<HomeStateCubit, Map<String, String>>(
                builder: (context, homeStateCubitState) {
                  return Column(
                    children: [
                      const SizedBox(
                        height: 28,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        state.room.roomName,
                                        style: const TextStyle(
                                            fontSize: 40,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            height: 0.8),
                                      ),
                                      const SizedBox(width: 16),
                                      GestureDetector(
                                        onTap: () {
                                          String currentUrl = html.window.location.origin;

                                          print(currentUrl);
                                          Clipboard.setData(
                                              ClipboardData(text: '$currentUrl/?roomId=${state.room.joinId}'));
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Copied to clipboard')),
                                          );
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                          decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(10), color: const Color(0xff303224)),
                                          child: const Center(
                                            child: Text(
                                              "copy invite link",
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.white,
                                                fontWeight: FontWeight.w200,
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                  const SizedBox(
                                    height: 16,
                                  ),
                                  LinkButton(
                                    url: state.room.linkRound,
                                    text: state.room.linkRound,
                                  ),
                                  const SizedBox(
                                    height: 16,
                                  ),
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Visibility(
                                          visible: homeStateCubit.state['isHostState'] == "true" ? true : false,
                                          child: Container(
                                            height: 30,
                                            alignment: Alignment.centerLeft,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(20), // ปรับ border radius ตามต้องการ
                                              border: Border.all(color: Colors.yellow, width: 2), // กำหนดสี border
                                            ),
                                            child: DropdownButtonHideUnderline(
                                              child: DropdownButton<String>(
                                                isExpanded: true,
                                                icon: const Padding(
                                                  padding:
                                                      EdgeInsets.only(right: 10.0), // ระยะห่างระหว่างขอบขวากับไอค่อน
                                                  child: Icon(
                                                    Icons.arrow_drop_down,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                                hint: Padding(
                                                  padding: const EdgeInsets.only(
                                                      left: 10.0), // ระยะห่างระหว่างขอบซ้ายกับข้อความ
                                                  child: Text(
                                                    state.room.linkRound,
                                                    style: const TextStyle(color: Colors.grey),
                                                  ),
                                                ),
                                                items: state.room.links.map((String value) {
                                                  return DropdownMenuItem<String>(
                                                    value: value,
                                                    child: Text(value),
                                                  );
                                                }).toList(),
                                                onChanged: (String? newValue) {
                                                  BlocProvider.of<RoomBloc>(context)
                                                      .add(NextRound(state.room.joinId, newValue!));
                                                  context.read<HomeStateCubit>().updateDropdownValue(newValue);
                                                },
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const Spacer()
                                    ],
                                  )
                                ],
                              ),
                            ),
                            Container(
                              width: 400,
                              padding: const EdgeInsets.all(16.0),
                              child: Wrap(
                                spacing: 10.0, // ระยะห่างระหว่าง item แนวนอน
                                runSpacing: 10.0, // ระยะห่างระหว่าง item แนวตั้ง
                                children: List.generate(pointData.length, (index) {
                                  return Stack(
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(100), // มุมโค้ง
                                          color: homeStateCubitState['pointBtnState'] == pointData[index].toString()
                                              ? Colors.lightBlue
                                              : Colors.transparent, // สีพื้นหลัง
                                        ),
                                        height: 60,
                                        width: 60,
                                      ),
                                      Positioned(
                                        top: 5,
                                        left: 5,
                                        child: GestureDetector(
                                          onTap: () {
                                            if (!state.room.revealCard) {
                                              BlocProvider.of<RoomBloc>(context).add(Vote(
                                                  state.room.joinId,
                                                  int.parse(homeStateCubit.state['userIdState'] == ""
                                                      ? "0"
                                                      : homeStateCubit.state['userIdState'].toString()),
                                                  pointData[index].toString()));
                                              // socket!.on("updateRoom", (data) => {BlocProvider.of<RoomBloc>(context).add(UpdateRoomData(RoomModel.fromJson(data)))});
                                              LocalStorageHelper.instance
                                                  .saveString(LocalStorageHelper.voteNumber, "${index + 1}");
                                              context
                                                  .read<HomeStateCubit>()
                                                  .updatePointBtnState(pointData[index].toString());
                                            }
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(100), // มุมโค้ง
                                              color: const Color(0xff303224), // สีพื้นหลัง
                                            ),
                                            height: 50,
                                            width: 50,
                                            child: Center(
                                              child: Text(
                                                pointData[index].toString(), // แสดงลำดับเลข index (เริ่มจาก 1)
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w200,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                    ],
                                  );
                                }),
                              ),
                            )
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          // Container ตรงกลาง (ลักษณะวงรี)
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(100), // มุมโค้ง
                              color: Colors.transparent, // สีพื้นหลัง
                            ),
                            height: 450,
                            width: MediaQuery.of(context).size.width - 32,
                          ),

                          ...dataUsers.map((card) {
                            // print("'isHostState' : ${homeStateCubit.state['isHostState']}");
                            // print("'revealCard' : ${homeStateCubitState['revealCard']}");
                            // print("'homeStateCubitState' : ${homeStateCubitState.toString()}");
                            return Positioned(
                              // left: centerX ,
                              // top: centerY ,
                              bottom: card['yOffset'],
                              right: card['xOffset'],
                              child: card['text'] == "0"
                                  ? Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(50), // มุมโค้ง
                                        color: state.room.revealCard ? Colors.white : Color(0xff303224), // สีพื้นหลัง
                                      ),
                                      height: 180,
                                      width: 700,
                                      child: state.room.revealCard
                                          ? SfCircularChart(
                                              title: ChartTitle(text: 'Vote Summary'),
                                              legend: Legend(isVisible: true),
                                              series: <CircularSeries>[
                                                PieSeries<VoteData, String>(
                                                  dataSource: voteData,
                                                  xValueMapper: (VoteData data, _) => data.vote,
                                                  yValueMapper: (VoteData data, _) => data.count,
                                                  dataLabelMapper: (VoteData data, _) => '${data.vote}: ${data.count}',
                                                  dataLabelSettings: DataLabelSettings(isVisible: true),
                                                ),
                                              ],
                                            )
                                          : Visibility(
                                              visible: homeStateCubit.state['isHostState'] == "true" ? true : false,
                                              child: Center(
                                                child: GestureDetector(
                                                  onTap: () {
                                                    BlocProvider.of<RoomBloc>(context)
                                                        .add(RevealCards(state.room.joinId));
                                                  },
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      borderRadius: BorderRadius.circular(50), // มุมโค้ง
                                                      color: Colors.grey, // สีพื้นหลัง
                                                    ),
                                                    height: 50,
                                                    width: 200,
                                                    child: const Center(
                                                      child: Text(
                                                        "Open",
                                                        style: TextStyle(
                                                          fontSize: 18,
                                                          color: Color(0xff303224),
                                                          fontWeight: FontWeight.w700,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                    )
                                  : buildCard(
                                      User.fromJson(jsonDecode(card['user'])).vote,
                                      "${card['text']}",
                                      User.fromJson(jsonDecode(card['user'])).imgSelect,
                                      User.fromJson(jsonDecode(card['user'])).userName,
                                      state.room.revealCard,
                                    ),
                            );
                          }).toList(),
                        ],
                      ),
                    ],
                  );
                },
              );
            } else {
              return  Center(
                child: GifView.asset(
                  'assets_pase/images/bloc_loading.gif',
                  height: 200,
                  width: 200,
                  frameRate: 30,
                ),
              );

            }
          },
        ),
      ),
    );
  }

  Widget buildCard(String text, String index, String imgSelect, String username, bool revealCard) {
    if (index == "7" || index == "8") {
      return Row(
        children: [
          Card(
            color: Color(0xff303224),
            child: SizedBox(
              width: 50, // ขนาดการ์ด
              height: 50,
              child: Center(
                child: revealCard
                    ? text == "coffee"
                    ? Icon(
                  Icons.coffee,
                  color: Colors.white,
                  size: 30,
                )
                    : Text(
                  text,
                  style: const TextStyle(color: Colors.white),
                )
                    : Text(
                  text == "-" ? "" : "Voted",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
          const SizedBox(
            width: 8,
          ),
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
                color: Colors.white30,
                borderRadius: BorderRadius.circular(100),
                image: DecorationImage(
                  image: AssetImage('assets_pase/images/$imgSelect.png'),
                  fit: BoxFit.cover,
                )),
          ),
          const SizedBox(
            width: 8,
          ),
          Text(
            username,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xff303224),
              fontWeight: FontWeight.w700,
            ),
          ),

        ],
      );
    }else if (index == "9" || index == "10"|| index == "11"|| index == "12"|| index == "13"|| index == "14"|| index == "15"|| index == "16"|| index == "17"|| index == "18"|| index == "19") {
      return Column(
        children: [
          Card(
            color: Color(0xff303224),
            child: SizedBox(
              width: 50, // ขนาดการ์ด
              height: 50,
              child: Center(
                child: revealCard
                    ? text == "coffee"
                    ? Icon(
                  Icons.coffee,
                  color: Colors.white,
                  size: 30,
                )
                    : Text(
                  text,
                  style: const TextStyle(color: Colors.white),
                )
                    : Text(
                  text == "-" ? "" : "Voted",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
          const SizedBox(
            height: 8,
          ),
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
                color: Colors.white30,
                borderRadius: BorderRadius.circular(100),
                image: DecorationImage(
                  image: AssetImage('assets_pase/images/$imgSelect.png'),
                  fit: BoxFit.cover,
                )),
          ),
          const SizedBox(
            height: 8,
          ),
          Text(
            username,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xff303224),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
    }  else if (index == "20" || index == "21") {
      return Row(
        children: [
          Text(
            username,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xff303224),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(
            width: 4,
          ),
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
                color: Colors.white30,
                borderRadius: BorderRadius.circular(100),
                image: DecorationImage(
                  image: AssetImage('assets_pase/images/$imgSelect.png'),
                  fit: BoxFit.cover,
                )),
          ),
          const SizedBox(
            width: 8,
          ),
          Card(
            color: Color(0xff303224),
            child: SizedBox(
              width: 50, // ขนาดการ์ด
              height: 50,
              child: Center(
                child: revealCard
                    ? text == "coffee"
                    ? Icon(
                  Icons.coffee,
                  color: Colors.white,
                  size: 30,
                )
                    : Text(
                  text,
                  style: const TextStyle(color: Colors.white),
                )
                    : Text(
                  text == "-" ? "" : "Voted",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      );
    } else {
      return Column(
        children: [
          Text(
            username,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xff303224),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(
            height: 8,
          ),
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
                color: Colors.white30,
                borderRadius: BorderRadius.circular(100),
                image: DecorationImage(
                  image: AssetImage('assets_pase/images/$imgSelect.png'),
                  fit: BoxFit.cover,
                )),
          ),
          Card(
            color: Color(0xff303224),
            child: SizedBox(
              width: 50, // ขนาดการ์ด
              height: 50,
              child: Center(
                child: revealCard
                    ? text == "coffee"
                    ? Icon(
                  Icons.coffee,
                  color: Colors.white,
                  size: 30,
                )
                    : Text(
                  text,
                  style: const TextStyle(color: Colors.white),
                )
                    : Text(
                  text == "-" ? "" : "Voted",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      );
    }
  }
}
