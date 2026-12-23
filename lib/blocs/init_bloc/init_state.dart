part of 'init_bloc.dart';

enum ThrowableItem { paper, heart, tomato }

/// Why the person cannot be in the room.
enum RoomProblem { notFound, full, replaced, failed }

class PokerState extends Equatable {
  /// Null until the server has sent the room.
  final RoomModel? room;
  final int? myId;
  final String? myVote;
  final bool connected;
  final RoomProblem? problem;

  const PokerState({this.room, this.myId, this.myVote, this.connected = false, this.problem});

  User? get me => room?.userById(myId);

  @override
  List<Object?> get props => [room, myId, myVote, connected, problem];
}

/// Something that happens once in the room and leaves nothing behind.
sealed class RoomEffect {
  final int fromUserId;
  final int toUserId;

  const RoomEffect(this.fromUserId, this.toUserId);
}

class ItemThrown extends RoomEffect {
  final ThrowableItem item;

  const ItemThrown(super.fromUserId, super.toUserId, this.item);
}

class Nudged extends RoomEffect {
  const Nudged(super.fromUserId, super.toUserId);
}
