// lib/cubits/history/history_state.dart

import 'package:hotel_ya/models/loyalty_transaction_model.dart';
import 'package:hotel_ya/models/reservation_model.dart';

/// Patrón de 4 estados: Initial -> Loading -> Loaded / Error
abstract class HistoryState {}

class HistoryInitial extends HistoryState {}

class HistoryLoading extends HistoryState {}

class HistoryLoaded extends HistoryState {
  final List<LoyaltyTransactionModel> transactions;
  final List<ReservationModel> reservations;

  HistoryLoaded({
    required this.transactions,
    required this.reservations,
  });
}

class HistoryError extends HistoryState {
  final String message;
  HistoryError({required this.message});
}
