part of 'init_bloc.dart';

abstract class RoomEvent extends Equatable {
  const RoomEvent();

  @override
  List<Object> get props => [];
}

class CreateRoom extends RoomEvent {
  final String userName;
  final String roomName;
  final List<String> links;
  final String imgSelect;

  const CreateRoom(this.userName, this.roomName, this.links, this.imgSelect);
}

class UpdateRoomData extends RoomEvent {
  final RoomModel room;

  const UpdateRoomData(this.room);
}

class JoinRoom extends RoomEvent {
  final String joinId;
  final String name;
  final String imgSelect;

  const JoinRoom(this.joinId, this.name, this.imgSelect);
}

class Vote extends RoomEvent {
  final String joinId;
  final int userId;
  final String vote;

  const Vote(this.joinId, this.userId, this.vote);
}

class RevealCards extends RoomEvent {
  final String joinId;

  const RevealCards(this.joinId);
}

class NextRound extends RoomEvent {
  final String joinId;
  final String nextRoundLink;

  const NextRound(this.joinId, this.nextRoundLink);
}
