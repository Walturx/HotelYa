// lib/cubits/qr_reward/qr_reward_state.dart

import 'package:hotel_ya/models/reward_model.dart';

/// Patrón de 4 estados: Initial -> Loading -> Loaded / Error
abstract class QRRewardState {}

class QRRewardInitial extends QRRewardState {}

class QRRewardLoading extends QRRewardState {}

class QRRewardLoaded extends QRRewardState {
  final RewardModel reward;
  final String qrData;
  final int remainingStars;

  QRRewardLoaded({
    required this.reward,
    required this.qrData,
    required this.remainingStars,
  });
}

class QRRewardError extends QRRewardState {
  final String message;
  QRRewardError({required this.message});
}
