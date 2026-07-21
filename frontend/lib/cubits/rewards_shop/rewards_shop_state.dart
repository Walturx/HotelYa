// lib/cubits/rewards_shop/rewards_shop_state.dart

import 'package:hotel_ya/models/user_model.dart';
import 'package:hotel_ya/models/reward_model.dart';

/// Patrón de 4 estados: Initial -> Loading -> Loaded / Error
abstract class RewardsShopState {}

class RewardsShopInitial extends RewardsShopState {}

class RewardsShopLoading extends RewardsShopState {}

class RewardsShopLoaded extends RewardsShopState {
  final UserModel user;
  final List<RewardModel> rewards;
  final int selectedIndex;

  RewardsShopLoaded({
    required this.user,
    required this.rewards,
    this.selectedIndex = -1,
  });

  RewardsShopLoaded copyWith({
    UserModel? user,
    List<RewardModel>? rewards,
    int? selectedIndex,
  }) {
    return RewardsShopLoaded(
      user: user ?? this.user,
      rewards: rewards ?? this.rewards,
      selectedIndex: selectedIndex ?? this.selectedIndex,
    );
  }

  // ── Getters derivados ──────────────────────────────────────────
  int get userStars => user.starsAvailable;

  RewardModel? get selectedReward {
    if (selectedIndex < 0 || selectedIndex >= rewards.length) return null;
    return rewards[selectedIndex];
  }

  int get selectedCost => selectedReward?.starsCost ?? 0;

  int get remainingStars => userStars - selectedCost;

  bool isSelected(int index) => selectedIndex == index;

  bool canAfford(RewardModel reward) => userStars >= reward.starsCost;
}

class RewardsShopError extends RewardsShopState {
  final String message;
  RewardsShopError({required this.message});
}
