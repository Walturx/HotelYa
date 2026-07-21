// lib/services/history_service.dart

import 'package:dio/dio.dart';

/// CONFIGS
import '../configs/api_client.dart';

/// MODELS
import '../models/loyalty_transaction_model.dart';
import '../models/reservation_model.dart';

/// CONFIGS
import '../configs/generic_response.dart';

/// SESSION
import 'session_service.dart';

class HistoryService {
  final Dio _dio = ApiClient.dio;

  /// GET /apis/v1/loyalty/history (requiere token JWT)
  Future<GenericResponse<List<LoyaltyTransactionModel>>>
  fetchTransactions() async {
    try {
      final response = await _dio.get('/apis/v1/loyalty/history');
      final body = response.data as Map<String, dynamic>;

      if (body['success'] != true) {
        return GenericResponse(
          success: false,
          message: body['message'] ?? 'Error al cargar transacciones',
          error: body['error']?.toString(),
        );
      }

      final List<dynamic> jsonList = (body['data'] as List?) ?? [];

      /// CONVERT TO MODEL — el backend no devuelve user_id en cada fila.
      final transactions = jsonList.map((json) {
        return LoyaltyTransactionModel.fromJson({
          ...json as Map<String, dynamic>,
          'user_id': json['user_id'] ?? SessionService.currentUserId,
          'reservation_id': json['reservation_id'] ?? "",
          'reward_redemption_id': json['reward_redemption_id'] ?? "",
        });
      }).toList();

      return GenericResponse(
        success: true,
        data: transactions,
        message: body['message'] ?? 'Transacciones cargadas correctamente',
      );
    } catch (e) {
      return GenericResponse(
        success: false,
        error: e.toString(),
        message: 'Error al cargar transacciones',
      );
    }
  }

  /// GET /apis/v1/reservations (requiere token JWT)
  Future<GenericResponse<List<ReservationModel>>> fetchReservations() async {
    try {
      final response = await _dio.get('/apis/v1/reservations');
      final body = response.data as Map<String, dynamic>;

      if (body['success'] != true) {
        return GenericResponse(
          success: false,
          message: body['message'] ?? 'Error al cargar reservaciones',
          error: body['error']?.toString(),
        );
      }

      final List<dynamic> jsonList = (body['data'] as List?) ?? [];

      /// CONVERT TO MODEL — el backend no devuelve user_id en cada reserva.
      final reservations = jsonList.map((json) {
        return ReservationModel.fromJson({
          ...json as Map<String, dynamic>,
          'user_id': json['user_id'] ?? SessionService.currentUserId,
          'room_id': json['room_id'] ?? "",
          'status': json['status'] ?? "",
          'special_requests': json['special_requests'] ?? "",
        });
      }).toList();

      return GenericResponse(
        success: true,
        data: reservations,
        message: body['message'] ?? 'Reservaciones cargadas correctamente',
      );
    } catch (e) {
      return GenericResponse(
        success: false,
        error: e.toString(),
        message: 'Error al cargar reservaciones',
      );
    }
  }
}
