// lib/pages/rewards_shop/rewards_shop_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// CUBIT
import 'package:hotel_ya/cubits/rewards_shop/rewards_shop_cubit.dart';
import 'package:hotel_ya/cubits/rewards_shop/rewards_shop_state.dart';

/// SERVICE
import 'package:hotel_ya/repositories/rewards_repository.dart';

/// COMPONENTS
import '../../components/rewards/rewards_summary_card.dart';
import '../../components/rewards/reward_card.dart';
import '../../components/rewards/rewards_footer.dart';

/// NAVBAR
import '../../components/custom_bottom_nav.dart';

class RewardsShopPage extends StatelessWidget {
  const RewardsShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RewardsShopCubit(RewardsRepository())..loadData(),
      child: const _RewardsShopView(),
    );
  }
}

class _RewardsShopView extends StatelessWidget {
  const _RewardsShopView();

  /// Icono según el tipo de recompensa.
  IconData getRewardIcon(String type) {
    switch (type) {
      case "food":
        return Icons.icecream;
      case "drink":
        return Icons.local_drink;
      case "hotel":
        return Icons.hotel;
      default:
        return Icons.card_giftcard;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RewardsShopCubit, RewardsShopState>(
      builder: (context, state) {
        if (state is RewardsShopLoading || state is RewardsShopInitial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is RewardsShopError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  state.message,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        final loaded = state as RewardsShopLoaded;
        final cubit = context.read<RewardsShopCubit>();

        return Scaffold(
          backgroundColor: const Color(0xFFF8F6F1),
          bottomNavigationBar: const CustomBottomNav(currentIndex: 2),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),

                    /// TITLE
                    const Text(
                      "Tienda de Recompensas",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      "Canjea tus estrellas por recompensas",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),

                    const SizedBox(height: 30),

                    /// SUMMARY
                    RewardsSummaryCard(
                      stars: loaded.userStars,
                      remainingStars: loaded.remainingStars,
                    ),

                    const SizedBox(height: 30),

                    /// REWARDS LIST
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: loaded.rewards.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 18),
                      itemBuilder: (_, index) {
                        final reward = loaded.rewards[index];

                        return RewardCard(
                          reward: reward,
                          isSelected: loaded.isSelected(index),
                          canAfford: loaded.canAfford(reward),
                          icon: getRewardIcon(reward.type),
                          onTap: () => cubit.selectReward(index),
                        );
                      },
                    ),

                    const SizedBox(height: 30),

                    /// FOOTER
                    RewardsFooter(
                      selectedCost: loaded.selectedCost,
                      hasSelection: loaded.selectedReward != null,
                      onContinue: () async {
                        final reward = loaded.selectedReward;
                        if (reward == null) return;

                        // El canje se procesa en el backend y devuelve el QR real.
                        final result = await cubit.redeemSelectedReward();

                        if (!context.mounted || result == null) return;

                        context.push('/qr', extra: {
                          'reward': reward,
                          'remainingStars':
                              result['stars_remaining'] ?? loaded.remainingStars,
                          'qrData': result['qr_validation_string'] ?? '',
                        });
                      },
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
