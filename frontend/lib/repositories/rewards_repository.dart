// lib/repositories/rewards_repository.dart

import '../configs/generic_response.dart';
import '../models/user_model.dart';
import '../models/reward_model.dart';
import '../services/rewards_shop_service.dart';

/// Repositorio de la tienda de premios: media entre los cubits y
/// [RewardsShopService] (backend de fidelización).
class RewardsRepository {
  RewardsRepository({RewardsShopService? rewardsService})
      : _rewardsService = rewardsService ?? RewardsShopService();

  final RewardsShopService _rewardsService;

  Future<GenericResponse<UserModel>> fetchUser() => _rewardsService.fetchUser();

  Future<GenericResponse<List<RewardModel>>> fetchRewards() =>
      _rewardsService.fetchRewards();

  Future<GenericResponse<Map<String, dynamic>>> redeemReward(String rewardId) =>
      _rewardsService.redeemReward(rewardId);
}
