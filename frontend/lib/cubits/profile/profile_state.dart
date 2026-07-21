// lib/cubits/profile/profile_state.dart

import 'package:hotel_ya/models/user_model.dart';

/// Patrón de 4 estados: Initial -> Loading -> Loaded / Error
abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final UserModel user;
  ProfileLoaded({required this.user});
}

class ProfileError extends ProfileState {
  final String message;
  ProfileError({required this.message});
}
