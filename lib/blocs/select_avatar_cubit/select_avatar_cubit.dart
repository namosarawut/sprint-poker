import 'package:flutter_bloc/flutter_bloc.dart';

class SelectAvatarCubit extends Cubit<Map<String, String>> {
  SelectAvatarCubit()
      : super({
          'avatarBtnState': '1',
        });
  void selectAvatarBtnState(String newValue) {
    emit({
      ...state,
      'avatarBtnState': newValue,
    });
  }
}
