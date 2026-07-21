// lib/pages/qr_reward/qr_reward_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// CUBIT
import 'package:hotel_ya/cubits/qr_reward/qr_reward_cubit.dart';
import 'package:hotel_ya/cubits/qr_reward/qr_reward_state.dart';

/// MODEL
import 'package:hotel_ya/models/reward_model.dart';

/// COMPONENTS
import '../../components/qr_reward/qr_reward_header.dart';
import '../../components/qr_reward/qr_reward_product_card.dart';
import '../../components/qr_reward/qr_reward_qr_card.dart';

/// NAVBAR
import '../../components/custom_bottom_nav.dart';

class QRRewardPage extends StatelessWidget {
  final RewardModel reward;
  final int remainingStars;
  final String qrData;

  const QRRewardPage({
    super.key,
    required this.reward,
    required this.remainingStars,
    required this.qrData,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => QRRewardCubit()
        ..show(
          reward: reward,
          qrData: qrData,
          remainingStars: remainingStars,
        ),
      child: const _QRRewardView(),
    );
  }
}

class _QRRewardView extends StatelessWidget {
  const _QRRewardView();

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
    return BlocBuilder<QRRewardCubit, QRRewardState>(
      builder: (context, state) {
        if (state is QRRewardLoading || state is QRRewardInitial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is QRRewardError) {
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

        final loaded = state as QRRewardLoaded;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F6F1),
          appBar: AppBar(
            backgroundColor: const Color(0xFFF8F6F1),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          bottomNavigationBar: const CustomBottomNav(currentIndex: 2),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 10),

                    /// HEADER
                    const QRRewardHeader(),

                    const SizedBox(height: 30),

                    /// PRODUCT CARD
                    QRRewardProductCard(
                      reward: loaded.reward,
                      icon: getRewardIcon(loaded.reward.type),
                    ),

                    const SizedBox(height: 30),

                    /// QR CARD
                    QRRewardQRCard(
                      qrData: loaded.qrData,
                      remainingStars: loaded.remainingStars,
                    ),

                    const SizedBox(height: 30),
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
