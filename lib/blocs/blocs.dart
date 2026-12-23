import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprint_poker/blocs/init_bloc/init_bloc.dart';
import 'package:sprint_poker/blocs/select_avatar_cubit/select_avatar_cubit.dart';

class BlocList {
  List<BlocProvider> get blocs {
    return [
      // Not lazy: connecting on the first page wakes the server while people fill in the form.
      BlocProvider<RoomBloc>(create: (_) => RoomBloc(), lazy: false),
      BlocProvider<SelectAvatarCubit>(create: (_) => SelectAvatarCubit()),
    ];
  }
}
