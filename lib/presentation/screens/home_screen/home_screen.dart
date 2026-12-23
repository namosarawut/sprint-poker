import 'dart:math' as math;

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
import 'package:sprint_poker/presentation/widgets/poker_table.dart';
import 'package:universal_html/html.dart' as html;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List pointData = ["1", "2", "3", "5", "8", "coffee"];
  int countRound = 1;
  IO.Socket? socket;

  List<VoteData> summarizeVotes(List<User> users) {
    Map<String, int> voteSummary = {};

    for (final user in users) {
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
                      context.read<HomeStateCubit>().updateRevalState("false"),
                      context.read<HomeStateCubit>().updatePointBtnState("0"),
                    },
                  countRound = data['round'],
                  print("countRound ; $countRound ; data; ${data['round']}"),
                  if (data['revealCard'])
                    {
                      print("revealCard"),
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
    return Scaffold(
      body: BackgroundImageWidget(
        child: BlocBuilder<RoomBloc, PokerState>(
          builder: (context, state) {
            if (state is DataLoaded) {
              return BlocBuilder<HomeStateCubit, Map<String, String>>(
                builder: (context, homeStateCubitState) {
                  final narrow = MediaQuery.sizeOf(context).width < 900;
                  return CustomScrollView(
                    slivers: [
                      const SliverToBoxAdapter(child: SizedBox(height: 28)),
                      SliverToBoxAdapter(
                        child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Flex(
                          direction: narrow ? Axis.vertical : Axis.horizontal,
                          mainAxisSize: narrow ? MainAxisSize.min : MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Flexible(
                              flex: narrow ? 0 : 1,
                              fit: narrow ? FlexFit.loose : FlexFit.tight,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 16,
                                    runSpacing: 12,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        state.room.roomName,
                                        style: const TextStyle(
                                            fontSize: 40,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            height: 0.8),
                                      ),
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
                                          child: const Text(
                                            "copy invite link",
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.white,
                                              fontWeight: FontWeight.w200,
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
                              width: narrow ? null : 400,
                              padding: narrow ? const EdgeInsets.only(top: 16) : const EdgeInsets.all(16.0),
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
                      ),
                      SliverLayoutBuilder(
                        builder: (context, constraints) => SliverToBoxAdapter(
                          child: Container(
                            // Fill what is left of the screen, but keep the table usable on short ones.
                            height: math.max(
                                420, constraints.viewportMainAxisExtent - constraints.precedingScrollExtent),
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: PokerTable(
                              users: state.room.users,
                              revealCard: state.room.revealCard,
                              isHost: homeStateCubit.state['isHostState'] == "true",
                              voteData: state.room.revealCard ? summarizeVotes(state.room.users) : const [],
                              onReveal: () =>
                                  BlocProvider.of<RoomBloc>(context).add(RevealCards(state.room.joinId)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            } else {
              return  Center(
                child: GifView.network(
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
}
