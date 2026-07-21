// lib/pages/history/history_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// CUBIT
import 'package:hotel_ya/cubits/history/history_cubit.dart';
import 'package:hotel_ya/cubits/history/history_state.dart';

/// SERVICE
import 'package:hotel_ya/repositories/history_repository.dart';

/// COMPONENTS
import '../../components/history/reservation_card.dart';
import '../../components/history/transaction_card.dart';

/// NAVBAR
import '../../components/custom_bottom_nav.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HistoryCubit(HistoryRepository())..loadData(),
      child: const _HistoryView(),
    );
  }
}

class _HistoryView extends StatelessWidget {
  const _HistoryView();

  /// Icono según el tipo de transacción de estrellas.
  IconData _getTransactionIcon(String type) {
    switch (type) {
      case "earned":
        return Icons.add_circle;
      case "spent":
        return Icons.remove_circle;
      default:
        return Icons.star;
    }
  }

  /// Color según el tipo de transacción de estrellas.
  Color _getTransactionColor(String type) {
    switch (type) {
      case "earned":
        return Colors.green;
      case "spent":
        return Colors.redAccent;
      default:
        return Colors.amber;
    }
  }

  /// Estado de una reserva según su fecha de check-out.
  String _getReservationStatus(DateTime checkOut) {
    if (checkOut.isBefore(DateTime.now())) {
      return "completed";
    }
    return "pending";
  }

  /// Color del estado de la reserva.
  Color _getReservationStatusColor(String status) {
    switch (status) {
      case "completed":
        return Colors.green;
      case "pending":
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  /// Texto legible del estado de la reserva.
  String _formatStatus(String status) {
    switch (status) {
      case "completed":
        return "Completada";
      case "pending":
        return "Pendiente";
      default:
        return "Activa";
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryCubit, HistoryState>(
      builder: (context, state) {
        if (state is HistoryLoading || state is HistoryInitial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is HistoryError) {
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

        final loaded = state as HistoryLoaded;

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
          bottomNavigationBar: const CustomBottomNav(currentIndex: 1),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),

                  /// RESERVATIONS TITLE
                  const Text(
                    "Reservas",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 18),

                  /// RESERVATIONS
                  if (loaded.reservations.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("No hay reservas"),
                      ),
                    )
                  else
                    ...List.generate(loaded.reservations.length, (index) {
                      final reservation = loaded.reservations[index];
                      final status =
                          _getReservationStatus(reservation.checkOut);

                      return ReservationCard(
                        reservation: reservation,
                        hotelName: reservation.hotelName,
                        roomTypeName: reservation.roomTypeName,
                        status: status,
                        statusColor: _getReservationStatusColor(status),
                        formattedStatus: _formatStatus(status),
                      );
                    }),

                  const SizedBox(height: 30),

                  /// TRANSACTIONS TITLE
                  const Text(
                    "Movimientos",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 18),

                  /// TRANSACTIONS
                  if (loaded.transactions.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("No hay movimientos"),
                      ),
                    )
                  else
                    ...List.generate(loaded.transactions.length, (index) {
                      final transaction = loaded.transactions[index];

                      return TransactionCard(
                        transaction: transaction,
                        icon: _getTransactionIcon(transaction.type),
                        color: _getTransactionColor(transaction.type),
                        formattedStars: transaction.type == "earned"
                            ? "+${transaction.stars} ⭐"
                            : "-${transaction.stars} ⭐",
                      );
                    }),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
