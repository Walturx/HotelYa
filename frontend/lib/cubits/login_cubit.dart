import 'package:bloc/bloc.dart';
import 'package:hotel_ya/cubits/login_state.dart';
import 'package:hotel_ya/repositories/user_repository.dart';

class AuthCubit extends Cubit<AuthState> {
  final UserRepository _userRepository = UserRepository();
  AuthCubit() : super(AuthInitial());
  bool get isLoading => state is AuthLoading;

  Future<void> login(String email, String password) async {
    emit(AuthLoading());
    try {
      final response = await _userRepository.loginWithEmail(email, password);

      if (response.success) {
        emit(AuthLoggedIn(token: response.data!.id));
      } else {
        emit(AuthError(error: response.message));
      }
    } catch (e) {
      emit(AuthError(error: e.toString()));
    }
  }

  Future<void> logout() async {
    await _userRepository.logout();
    emit(AuthLoggedOut());
  }

  Future<void> register(
    String name,
    String phone,
    String birthdate,
    String email,
    String password, {
    String lastname = '',
    String documentNumber = '',
    String nationality = '',
  }) async {
    emit(AuthLoading());
    try {
      final response = await _userRepository.registerWithEmail(
        email,
        password,
        name: name,
        lastname: lastname,
        phone: phone,
        birthdate: birthdate,
        documentNumber: documentNumber,
        nationality: nationality,
      );
      if (response.success) {
        emit(AuthRegistered());
      } else {
        emit(AuthError(error: response.message));
      }
    } catch (e) {
      emit(AuthError(error: e.toString()));
    }
  }
}
