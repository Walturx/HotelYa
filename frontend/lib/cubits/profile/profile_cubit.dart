// lib/cubits/profile/profile_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hotel_ya/cubits/profile/profile_state.dart';
import 'package:hotel_ya/models/user_model.dart';
import 'package:hotel_ya/repositories/user_repository.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final UserRepository _userRepository;

  ProfileCubit(this._userRepository) : super(ProfileInitial());

  /// Carga el usuario actual.
  Future<void> loadUser() async {
    emit(ProfileLoading());
    try {
      final response = await _userRepository.fetchUser();
      if (response.success && response.hasData) {
        emit(ProfileLoaded(user: response.data!));
      } else {
        emit(ProfileError(message: response.message));
      }
    } catch (e) {
      emit(ProfileError(message: 'Error al cargar el perfil: $e'));
    }
  }

  /// Persiste los cambios del usuario en el backend y refresca la vista.
  Future<void> updateProfile(UserModel updated) async {
    final response = await _userRepository.updateUser(updated);
    if (response.success && response.hasData) {
      emit(ProfileLoaded(user: response.data!));
    } else {
      emit(ProfileError(message: response.message));
    }
  }
}
