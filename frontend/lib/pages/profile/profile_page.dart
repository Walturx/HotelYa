// lib/pages/profile/profile_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// CUBIT
import 'package:hotel_ya/cubits/profile/profile_cubit.dart';
import 'package:hotel_ya/cubits/profile/profile_state.dart';

/// SERVICE
import 'package:hotel_ya/repositories/user_repository.dart';

/// MODEL
import 'package:hotel_ya/models/user_model.dart';

/// COMPONENTS
import '../../components/profile/profile_header.dart';
import '../../components/profile/profile_info_card.dart';
import '../../components/profile/profile_action_buttons.dart';
import '../../components/profile/edit_profile_modal.dart';

/// NAVBAR
import '../../components/custom_bottom_nav.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileCubit(UserRepository())..loadUser(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  /// Abre el modal de edición pasando el cubit existente con BlocProvider.value
  /// (showModalBottomSheet usa un contexto fuera del árbol del BlocProvider).
  void _openEditModal(BuildContext context, UserModel user) {
    final cubit = context.read<ProfileCubit>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: EditProfileModal(user: user),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        if (state is ProfileLoading || state is ProfileInitial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is ProfileError) {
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

        final user = (state as ProfileLoaded).user;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F6F1),
          bottomNavigationBar: const CustomBottomNav(currentIndex: 1),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),

                    /// HEADER
                    ProfileHeader(
                      user: user,
                      onEdit: () => _openEditModal(context, user),
                    ),

                    const SizedBox(height: 24),

                    /// INFO CARD
                    ProfileInfoCard(user: user),

                    const SizedBox(height: 24),

                    /// ACTION BUTTONS
                    ProfileActionButtons(
                      onEdit: () => _openEditModal(context, user),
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
