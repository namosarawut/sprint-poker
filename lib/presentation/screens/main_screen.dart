
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprint_poker/blocs/init_bloc/init_bloc.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:sprint_poker/config/constants.dart';
import 'package:sprint_poker/hlepers/local_storage_helper.dart';
import 'package:sprint_poker/model/room_model.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final TextEditingController userNameController = TextEditingController();

  final TextEditingController roomNameController = TextEditingController();

  final TextEditingController linksController = TextEditingController();

  final TextEditingController imgSelectController = TextEditingController();
  IO.Socket? socket;
  void connect() async {
    try {
      socket = IO.io(baseUrl, <String, dynamic>{
        "transports": ["websocket"],
        "autoConnect": false,
      });
      socket!.connect();
      socket!.onConnect((data) {
        socket!.on(
            "updateRoom", (data) => {BlocProvider.of<RoomBloc>(context).add(UpdateRoomData(RoomModel.fromJson(data)))});
      });
      print("Connected : ${socket!.connected}");
    } catch (e) {
      print("error: $e");
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    connect();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Poker Planning'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: userNameController,
              decoration: const InputDecoration(labelText: 'User Name'),
            ),
            TextField(
              controller: roomNameController,
              decoration: const InputDecoration(labelText: 'Room Name'),
            ),
            TextField(
              controller: linksController,
              decoration: const InputDecoration(labelText: 'Links (comma separated)'),
            ),
            TextField(
              controller: imgSelectController,
              decoration: const InputDecoration(labelText: 'Image Select'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                final userName = userNameController.text;
                final roomName = roomNameController.text;
                final links = linksController.text.split(',');
                final imgSelect = imgSelectController.text;

                BlocProvider.of<RoomBloc>(context).add(CreateRoom(userName, roomName, links, imgSelect));
                // context.read<RoomBloc>().add(CreateRoom(userName, roomName, links, imgSelect));
              },
              child: const Text('Create Room'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                var bl = BlocProvider.of<RoomBloc>(context);
                final joinId = roomNameController.text;
                final name = userNameController.text;
                final imgSelect = imgSelectController.text;
                await LocalStorageHelper.instance.saveBool(LocalStorageHelper.createOrJoinRoom, true);
                bl.add(JoinRoom(joinId, name, imgSelect));
              },
              child: const Text('Join Room'),
            ),
            const SizedBox(height: 20),
            BlocBuilder<RoomBloc, PokerState>(
              builder: (context, state) {
                // if (state.roomName.isEmpty) {
                //   return Text('No room data : ${state.joinId}');
                // }
                if (state is DataLoaded) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Room Name: ${state.room.roomName}'),
                      Text('Round: ${state.room.round}'),
                      Text('Current Link: ${state.room.linkRound}'),
                      Text('Reveal Card: ${state.room.revealCard}'),
                      const Text('Users:'),
                      ...state.room.users.map((user) => Text('${user.userName} ${user.vote}')).toList(),
                    ],
                  );
                } else {
                  return const Text('No room data ');
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
