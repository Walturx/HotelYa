// lib/repositories/history_repository.dart

import '../configs/generic_response.dart';
import '../models/loyalty_transaction_model.dart';
import '../models/reservation_model.dart';
import '../services/history_service.dart';

/// Repositorio del historial: media entre los cubits y [HistoryService].
class HistoryRepository {
  HistoryRepository({HistoryService? historyService})
      : _historyService = historyService ?? HistoryService();

  final HistoryService _historyService;

  Future<GenericResponse<List<LoyaltyTransactionModel>>> fetchTransactions() =>
      _historyService.fetchTransactions();

  Future<GenericResponse<List<ReservationModel>>> fetchReservations() =>
      _historyService.fetchReservations();
}
