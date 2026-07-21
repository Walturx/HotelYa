// lib/cubits/qr_reward/qr_reward_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hotel_ya/cubits/qr_reward/qr_reward_state.dart';
import 'package:hotel_ya/models/reward_model.dart';

class QRRewardCubit extends Cubit<QRRewardState> {
  QRRewardCubit() : super(QRRewardInitial());

  /// Muestra el QR del canje. El string del QR (qr_validation_string) y las
  /// estrellas restantes vienen del backend por navegación.
  void show({
    required RewardModel reward,
    required String qrData,
    required int remainingStars,
  }) {
    emit(QRRewardLoaded(
      reward: reward,
      qrData: qrData,
      remainingStars: remainingStars,
    ));
  }
}
