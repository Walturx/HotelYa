// lib/cubits/history/history_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hotel_ya/cubits/history/history_state.dart';
import 'package:hotel_ya/repositories/history_repository.dart';

class HistoryCubit extends Cubit<HistoryState> {
  final HistoryRepository _historyRepository;

  HistoryCubit(this._historyRepository) : super(HistoryInitial());

  /// Carga las reservas y las transacciones de estrellas del usuario.
  Future<void> loadData() async {
    emit(HistoryLoading());
    try {
      final transactionsResponse = await _historyRepository.fetchTransactions();
      final reservationsResponse = await _historyRepository.fetchReservations();

      emit(HistoryLoaded(
        transactions: transactionsResponse.data ?? [],
        reservations: reservationsResponse.data ?? [],
      ));
    } catch (e) {
      emit(HistoryError(message: 'Error al cargar el historial: $e'));
    }
  }
}
