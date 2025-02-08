import 'package:flutter_bloc/flutter_bloc.dart';

final homeStateCubit = HomeStateCubit();

class HomeStateCubit extends Cubit<Map<String, String>> {
  HomeStateCubit()
      : super({
          'dropdownValue': '',
          'revalState': 'false',
          'pointBtnState': '',
          'userIdState': '',
          'isHostState': '',
        });

  void updateDropdownValue(String newValue) {
    emit({
      ...state,
      'dropdownValue': newValue,
    });
  }

  void updateRevalState(String newValue) {
    emit({
      ...state,
      'revalState': newValue,
    });
  }

  void updatePointBtnState(String newValue) {
    emit({
      ...state,
      'pointBtnState': newValue,
    });
  }

  void updateUserIdState(String newValue) {
    print("updateUserIdState : $newValue");
    emit({
      ...state,
      'userIdState': newValue,
    });
  }

  void updateIsHostState(String newValue) {
    print("updateIsHostState : $newValue");
    emit({
      ...state,
      'isHostState': newValue,
    });
  }
}
