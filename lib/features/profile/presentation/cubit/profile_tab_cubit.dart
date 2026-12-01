import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class ProfileTabCubit extends Cubit<int> {
  ProfileTabCubit() : super(0);

  void changeTab(int index) {
    if (state == index) return;
    emit(index);
  }
}
