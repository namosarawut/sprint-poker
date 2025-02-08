import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sprint_poker/blocs/home_state_cubit/home_state_cubit.dart';
import 'package:sprint_poker/blocs/init_bloc/init_bloc.dart';
import 'package:sprint_poker/blocs/select_avatar_cubit/select_avatar_cubit.dart';

class BlocList {
  List<BlocProvider> get blocs {
    return [
      BlocProvider<RoomBloc>(create: (_) => RoomBloc()),
      BlocProvider<HomeStateCubit>(create: (_) => HomeStateCubit()),
      BlocProvider<SelectAvatarCubit>(create: (_) => SelectAvatarCubit()),
    ];
  }
}
