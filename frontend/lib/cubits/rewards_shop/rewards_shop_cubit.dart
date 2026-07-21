// lib/cubits/rewards_shop/rewards_shop_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hotel_ya/cubits/rewards_shop/rewards_shop_state.dart';
import 'package:hotel_ya/repositories/rewards_repository.dart';

class RewardsShopCubit extends Cubit<RewardsShopState> {
  final RewardsRepository _service;

  RewardsShopCubit(this._service) : super(RewardsShopInitial());

  /// Carga el usuario y las recompensas.
  Future<void> loadData() async {
    emit(RewardsShopLoading());
    try {
      final userResponse = await _service.fetchUser();
      final rewardsResponse = await _service.fetchRewards();

      if (userResponse.success &&
          userResponse.hasData &&
          rewardsResponse.success &&
          rewardsResponse.hasData) {
        emit(RewardsShopLoaded(
          user: userResponse.data!,
          rewards: rewardsResponse.data!,
        ));
      } else {
        emit(RewardsShopError(message: 'No se pudieron cargar las recompensas'));
      }
    } catch (e) {
      emit(RewardsShopError(message: 'Error al cargar la tienda: $e'));
    }
  }

  /// Selecciona/deselecciona una recompensa (si el usuario puede pagarla).
  void selectReward(int index) {
    if (state is! RewardsShopLoaded) return;
    final loaded = state as RewardsShopLoaded;

    if (index < 0 || index >= loaded.rewards.length) return;
    if (!loaded.canAfford(loaded.rewards[index])) return;

    final newIndex = loaded.selectedIndex == index ? -1 : index;
    emit(loaded.copyWith(selectedIndex: newIndex));
  }

  /// Canjea la recompensa seleccionada en el backend.
  ///
  /// Devuelve los datos del canje (qr_validation_string, stars_remaining) para
  /// que la pantalla navegue al QR, o null si el canje falló.
  Future<Map<String, dynamic>?> redeemSelectedReward() async {
    if (state is! RewardsShopLoaded) return null;
    final loaded = state as RewardsShopLoaded;

    final reward = loaded.selectedReward;
    if (reward == null) return null;

    final response = await _service.redeemReward(reward.id);

    if (!response.success || !response.hasData) {
      emit(RewardsShopError(message: response.message));
      return null;
    }

    final data = response.data!;

    // Actualizamos las estrellas con el saldo real que devuelve el backend.
    final updatedUser = loaded.user.copyWith(
      starsAvailable: data['stars_remaining'] ?? loaded.user.starsAvailable,
    );

    emit(loaded.copyWith(user: updatedUser, selectedIndex: -1));
    return data;
  }
}
