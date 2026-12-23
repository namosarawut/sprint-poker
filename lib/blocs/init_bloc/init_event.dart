part of 'init_bloc.dart';

abstract class RoomEvent {
  const RoomEvent();
}

class CreateRoom extends RoomEvent {
  final String userName;
  final String roomName;
  final List<String> links;
  final String imgSelect;

  const CreateRoom(this.userName, this.roomName, this.links, this.imgSelect);
}

class JoinRoom extends RoomEvent {
  final String joinId;
  final String name;
  final String imgSelect;

  const JoinRoom(this.joinId, this.name, this.imgSelect);
}

class Vote extends RoomEvent {
  final String vote;

  const Vote(this.vote);
}

class RevealCards extends RoomEvent {
  const RevealCards();
}

class NextRound extends RoomEvent {
  final String nextRoundLink;

  const NextRound(this.nextRoundLink);
}

class ThrowItem extends RoomEvent {
  final int targetUserId;
  final ThrowableItem item;

  const ThrowItem(this.targetUserId, this.item);
}

class Nudge extends RoomEvent {
  final int targetUserId;

  const Nudge(this.targetUserId);
}

class _ConnectionChanged extends RoomEvent {
  final bool connected;

  const _ConnectionChanged(this.connected);
}

class _SessionReceived extends RoomEvent {
  final Map<String, dynamic> data;

  const _SessionReceived(this.data);
}

class _RoomReceived extends RoomEvent {
  final Map<String, dynamic> data;

  const _RoomReceived(this.data);
}

class _ErrorReceived extends RoomEvent {
  final String code;

  const _ErrorReceived(this.code);
}
