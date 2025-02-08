part of 'init_bloc.dart';

abstract class PokerState extends Equatable {
  const PokerState();

  @override
  List<Object> get props => [];
}

class DataInitial extends PokerState {}

class DataLoading extends PokerState {}

class DataLoaded extends PokerState {
  final RoomModel room;

  const DataLoaded(this.room);

  @override
  List<Object> get props => [room];
}

class DataError extends PokerState {
  final String message;

  const DataError(this.message);

  @override
  List<Object> get props => [message];
}
