import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:sprint_poker/config/constants.dart';
import 'package:sprint_poker/hlepers/session_store.dart';
import 'package:sprint_poker/model/room_model.dart';

part 'init_event.dart';
part 'init_state.dart';

/// The one connection to the server, and the room it is in.
class RoomBloc extends Bloc<RoomEvent, PokerState> {
  late final io.Socket _socket;
  final _effects = StreamController<RoomEffect>.broadcast();

  RoomBloc() : super(const PokerState()) {
    on<CreateRoom>(_onCreateRoom);
    on<JoinRoom>(_onJoinRoom);
    on<Vote>(_onVote);
    on<RevealCards>((_, __) => _socket.emit('revealCards', {}));
    on<NextRound>((event, _) => _socket.emit('nextRound', {'nextRoundLink': event.nextRoundLink}));
    on<ThrowItem>((event, _) =>
        _socket.emit('throwItem', {'targetUserId': event.targetUserId, 'item': event.item.name}));
    on<Nudge>((event, _) => _socket.emit('nudge', {'targetUserId': event.targetUserId}));
    on<_ConnectionChanged>(_onConnectionChanged);
    on<_SessionReceived>(_onSession);
    on<_RoomReceived>(_onRoom);
    on<_ErrorReceived>(_onError);
    _connect();
  }

  Stream<RoomEffect> get effects => _effects.stream;

  void _connect() {
    _socket = io.io(baseUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });
    Map<String, dynamic> map(dynamic data) => Map<String, dynamic>.from(data);
    _socket
      ..onConnect((_) => add(const _ConnectionChanged(true)))
      ..onDisconnect((_) => add(const _ConnectionChanged(false)))
      ..on('session', (data) => add(_SessionReceived(map(data))))
      ..on('roomCreated', (data) => add(_RoomReceived(map(data))))
      ..on('updateRoom', (data) => add(_RoomReceived(map(data))))
      ..on('roomError', (data) => add(_ErrorReceived('${map(data)['code']}')))
      ..on('itemThrown', (data) {
        final item = ThrowableItem.values.asNameMap()[data['item']];
        if (item != null) _effects.add(ItemThrown(data['fromUserId'], data['toUserId'], item));
      })
      ..on('nudged', (data) => _effects.add(Nudged(data['fromUserId'], data['toUserId'])))
      ..connect();
  }

  void _onCreateRoom(CreateRoom event, Emitter<PokerState> emit) {
    SessionStore.clear();
    emit(PokerState(connected: state.connected));
    _socket.emit('createRoom', {
      'userName': event.userName,
      'roomName': event.roomName,
      'links': event.links,
      'imgSelect': event.imgSelect,
    });
  }

  void _onJoinRoom(JoinRoom event, Emitter<PokerState> emit) {
    SessionStore.clear();
    emit(PokerState(connected: state.connected));
    _socket.emit('joinRoom', {'joinId': event.joinId, 'name': event.name, 'imgSelect': event.imgSelect});
  }

  void _onVote(Vote event, Emitter<PokerState> emit) {
    _socket.emit('vote', {'vote': event.vote});
    emit(PokerState(room: state.room, myId: state.myId, myVote: event.vote, connected: state.connected));
  }

  /// After a dropped connection or a refresh, asks for the old seat back.
  void _onConnectionChanged(_ConnectionChanged event, Emitter<PokerState> emit) {
    emit(PokerState(
      room: state.room,
      myId: state.myId,
      myVote: state.myVote,
      connected: event.connected,
      problem: state.problem,
    ));
    final session = SessionStore.read();
    if (event.connected && session != null) {
      _socket.emit('rejoinRoom', {'joinId': session.joinId, 'token': session.token});
    }
  }

  void _onSession(_SessionReceived event, Emitter<PokerState> emit) {
    final session = RoomSession.fromJson(event.data);
    SessionStore.save(session);
    emit(PokerState(
      room: state.room,
      myId: session.userId,
      myVote: event.data['vote'],
      connected: state.connected,
    ));
  }

  void _onRoom(_RoomReceived event, Emitter<PokerState> emit) {
    final room = RoomModel.fromJson(event.data);
    final sameRound = state.room == null || state.room!.round == room.round;
    emit(PokerState(
      room: room,
      myId: state.myId,
      myVote: sameRound ? state.myVote : null,
      connected: state.connected,
    ));
  }

  void _onError(_ErrorReceived event, Emitter<PokerState> emit) {
    final problem = switch (event.code) {
      'ROOM_NOT_FOUND' => RoomProblem.notFound,
      'ROOM_FULL' => RoomProblem.full,
      'REPLACED' => RoomProblem.replaced,
      // The rest only matter when there is no room to fall back to.
      _ => state.room == null ? RoomProblem.failed : null,
    };
    if (problem == null) return;
    SessionStore.clear();
    emit(PokerState(connected: state.connected, problem: problem));
  }

  @override
  Future<void> close() {
    _socket.dispose();
    _effects.close();
    return super.close();
  }
}
