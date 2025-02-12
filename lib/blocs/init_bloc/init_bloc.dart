import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:equatable/equatable.dart';
import 'package:sprint_poker/blocs/home_state_cubit/home_state_cubit.dart';
import 'package:sprint_poker/config/constants.dart';
import 'package:sprint_poker/hlepers/local_storage_helper.dart';
import 'package:sprint_poker/model/room_model.dart';
import 'package:universal_html/html.dart' as html;

part 'init_event.dart';
part 'init_state.dart';

class RoomBloc extends Bloc<RoomEvent, PokerState> {
  late IO.Socket socket;

  // RoomBloc() : super(DataInitial()) {
  //   _initializeSocket();
  //   _registerEventHandlers();
  //   socket.connect();
  // }
  RoomBloc() : super(DataInitial()) {
    _initializeSocket();
    _registerEventHandlers();

    // Attempt to load the saved state from localStorage
    // getRefreshStatus();
    // if(!getRefresh){
    //   RoomModel? savedRoom = loadState();
    //   if (savedRoom != null) {
    //     emit(DataLoaded(savedRoom));
    //   }
    // }
    socket.connect();
  }
  // Future<bool>? getRefreshStatus() async {
  //  bool? createOrJoinRoom = await LocalStorageHelper.instance.getBool(LocalStorageHelper.createOrJoinRoom);
  //  if(!createOrJoinRoom!){
  //    RoomModel? savedRoom = loadState();
  //    if (savedRoom != null) {
  //      print("getDataCash");
  //      emit(DataLoaded(savedRoom));
  //    }
  //  }
  //  return createOrJoinRoom;
  // }
  RoomModel? loadState() {
    final stateJson = html.window.localStorage['room_state'];
    if (stateJson != null) {
      return RoomModel.fromJson(jsonDecode(stateJson));
    }
    return null;
  }
  // void clearAndSaveState(RoomModel room) {
  //   // Clear the previous state
  //   window.localStorage.remove('room_state');
  //
  //   // Save the new state as a JSON string
  //   window.localStorage['room_state'] = jsonEncode(room.toJson());
  // }
  // void _saveRoomState(RoomModel room) {
  //   clearAndSaveState(room); // Save the room state in localStorage
  // }

  void _initializeSocket() {
    socket = IO.io(baseUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });
  }

  void _registerEventHandlers() {
    on<CreateRoom>(_onCreateRoom);
    on<UpdateRoomData>(_onUpdateRoomData);
    on<JoinRoom>(_onJoinRoom);
    on<Vote>(_onVote);
    on<RevealCards>(_onRevealCards);
    on<NextRound>(_onNextRound);
  }

  Future<void> _onCreateRoom(CreateRoom event, Emitter<PokerState> emit) async {
    final completer = Completer<void>();

    socket.emit('createRoom', {
      'userName': event.userName,
      'roomName': event.roomName,
      'links': event.links,
      'imgSelect': event.imgSelect,
    });

    socket.once('roomCreated', (data) async {
      try {
        RoomModel room = RoomModel.fromJson(data);
        print("data : $data");
        for (var item in data['users']) {
          print("userName: ${item['userName']}");
          if (item['userName'] == event.userName) {
            await LocalStorageHelper.instance.saveString(LocalStorageHelper.userId, "${item['userId']}");
            homeStateCubit.updateUserIdState("${item['userId']}");
            if (item['position'] == "host") {
              homeStateCubit.updateIsHostState("true");
              await LocalStorageHelper.instance.saveBool(LocalStorageHelper.hip, true);
            } else {
              homeStateCubit.updateIsHostState("false");
              await LocalStorageHelper.instance.saveBool(LocalStorageHelper.hip, false);
            }

            print("userId : ${item['userId']}");

            await LocalStorageHelper.instance.saveBool(LocalStorageHelper.createOrJoinRoom, false);
          }
        }
        // _saveRoomState(room);
        emit(DataLoaded(room));
        completer.complete();
      } catch (e) {
        log("create room Error: $e");
        completer.completeError(e);
      }
    });

    await completer.future;
  }

  // Future<void> _onCreateRoom(CreateRoom event, Emitter<PokerState> emit) async {
  //   final completer = Completer<void>();
  //   print("createRoom Working");
  //   print("data: ${event.userName}");
  //   socket.emit('createRoom', {
  //     'userName': event.userName,
  //     'roomName': event.roomName,
  //     'links': event.links,
  //     'imgSelect': event.imgSelect,
  //   });
  //
  //   socket.once('roomCreated', (data) async {
  //     try {
  //       RoomModel room = RoomModel.fromJson(data);
  //       print("data : $data");
  //       for (var item in data['users']) {
  //         print("userName: ${item['userName']}");
  //         if (item['userName'] == event.userName) {
  //           LocalStorageHelper.instance.saveString(LocalStorageHelper.userId, "${item['userId']}");
  //           print("userId : ${item['userId']}");
  //         }
  //       }
  //       emit(DataLoaded(room));
  //       completer.complete();
  //     } catch (e) {
  //       log("create room Error: $e");
  //       completer.completeError(e);
  //     }
  //   });
  //   await completer.future;
  // }

  Future<void> _onUpdateRoomData(UpdateRoomData event, Emitter<PokerState> emit) async {
    final completer = Completer<void>();
    // _saveRoomState(event.room);
    emit(DataLoaded(event.room));

    await completer.future;
  }

  Future<void> _onJoinRoom(JoinRoom event, Emitter<PokerState> emit) async {
    final completer = Completer<void>();

    socket.emit('joinRoom', {
      'joinId': event.joinId,
      'name': event.name,
      'imgSelect': event.imgSelect,
    });

    socket.once('updateRoom', (data) async {
      log("update room");
      try {
        RoomModel room = RoomModel.fromJson(data);
        for (var item in data['users']) {
          print("userName: ${item['userName']}");
          if (item['userName'] == event.name) {
            await LocalStorageHelper.instance.saveString(LocalStorageHelper.userId, "${item['userId']}");
            homeStateCubit.updateUserIdState("${item['userId']}");
            if (item['position'] == "host") {
              homeStateCubit.updateIsHostState("true");
              await LocalStorageHelper.instance.saveBool(LocalStorageHelper.hip, true);
            } else {
              homeStateCubit.updateIsHostState("false");
              await LocalStorageHelper.instance.saveBool(LocalStorageHelper.hip, false);
            }

            print("userId : ${item['userId']}");

            await LocalStorageHelper.instance.saveBool(LocalStorageHelper.createOrJoinRoom, false);
          }
        }
        // _saveRoomState(room);
        emit(DataLoaded(room));
        completer.complete();
      } catch (e) {
        log("update room Error: $e");
        completer.completeError(e);
      }
    });

    await completer.future;
  }

  Future<void> _onVote(Vote event, Emitter<PokerState> emit) async {
    final completer = Completer<void>();
    print("namo _onVote${{
      'joinId': event.joinId.toString(),
      'userId': event.userId,
      'vote': event.vote.toString(),
    }}");
    socket.emit('vote', {
      'joinId': event.joinId.toString(),
      'userId': event.userId,
      'vote': event.vote.toString(),
    });
    socket.once('updateRoom', (data) {
      log("update room");
      try {
        RoomModel room = RoomModel.fromJson(data);
        log("data room");
        // _saveRoomState(room);
        emit(DataLoaded(room));
        completer.complete();
      } catch (e) {
        log("update room Error: $e");
        completer.completeError(e);
      }
    });
    await completer.future;
    // Optional: Await some response or acknowledgment if needed
  }

  Future<void> _onRevealCards(RevealCards event, Emitter<PokerState> emit) async {
    final completer = Completer<void>();
    print("joinId : ${{
      'joinId': event.joinId,
    }}");
    socket.emit('revealCards', {
      'joinId': event.joinId,
    });
    socket.once('updateRoom', (data) {
      log("update room");
      try {
        RoomModel room = RoomModel.fromJson(data);
        // _saveRoomState(room);
        emit(DataLoaded(room));
        completer.complete();
      } catch (e) {
        log("update room Error: $e");
        completer.completeError(e);
      }
    });
    await completer.future;
    // Optional: Await some response or acknowledgment if needed
  }

  Future<void> _onNextRound(NextRound event, Emitter<PokerState> emit) async {
    final completer = Completer<void>();
    print("_onNextRound : ${{
      'joinId': event.joinId,
      'nextRoundLink': event.nextRoundLink,
    }}");
    socket.emit('nextRound', {
      'joinId': event.joinId,
      'nextRoundLink': event.nextRoundLink,
    });
    socket.once('updateRoom', (data) {
      log("update room");
      try {
        RoomModel room = RoomModel.fromJson(data);
        // _saveRoomState(room);
        emit(DataLoaded(room));
        completer.complete();
      } catch (e) {
        log("update room Error: $e");
        completer.completeError(e);
      }
    });
    await completer.future;
    // Optional: Await some response or acknowledgment if needed
  }
}
