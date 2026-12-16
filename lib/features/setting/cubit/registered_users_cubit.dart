import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/extensions/string_extension.dart';
import '../../../core/networking/type_response.dart';
import '../../auth/data/models/user_model.dart';
import '../data/registered_users_repository.dart';

part 'registered_users_state.dart';

class RegisteredUsersCubit extends Cubit<RegisteredUsersState> {
  RegisteredUsersCubit({required this.registeredUsersRepository})
      : super(RegisteredUsersInitial());

  final BaseRegisteredUsersRepository registeredUsersRepository;

  Future<void> loadRegisteredUsers() async {
    emit(RegisteredUsersLoadingState());
    final response = await registeredUsersRepository.getAllRegisteredUsers();
    if (response is Success<String, List<UserModel>>) {
      emit(RegisteredUsersSuccessState(users: response.success));
    } else if (response is Failure<String, List<UserModel>>) {
      emit(RegisteredUsersErrorState(error: response.failure.validate()));
    }
  }
}
