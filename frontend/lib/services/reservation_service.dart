// lib/services/reservation_service.dart

import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

import '../configs/api_client.dart';
import '../configs/generic_response.dart';

class ReservationService {
  final Dio _dio = ApiClient.dio;

  /// POST /apis/v1/reservations (requiere token JWT).
  ///
  /// Crea la reserva en estado 'pending' y devuelve su id (reservation_id).
  Future<GenericResponse<String>> createReservation({
    required String roomId,
    required DateTime checkIn,
    required DateTime checkOut,
    required double totalPrice,
    required int adults,
    required int children,
    required List<Map<String, dynamic>> guests,
    String specialRequests = '',
  }) async {
    try {
      final fmt = DateFormat('yyyy-MM-dd');

      final response = await _dio.post('/apis/v1/reservations', data: {
        'room_id': roomId,
        'check_in': fmt.format(checkIn),
        'check_out': fmt.format(checkOut),
        'total_price': totalPrice,
        'adults': adults,
        'children': children,
        'special_requests': specialRequests,
        // Mapeamos los acompañantes al formato que espera el backend.
        'guests': guests
            .map((g) => {
                  'name': g['name'] ?? '',
                  'lastname': g['lastName'] ?? g['lastname'] ?? '',
                  'document_type': g['document_type'] ?? 'DNI',
                  'document_number': g['dni'] ?? g['document_number'] ?? '',
                  'nationality': g['nationality'] ?? '',
                })
            .toList(),
      });

      final body = response.data as Map<String, dynamic>;

      if (body['success'] != true) {
        return GenericResponse(
          success: false,
          message: body['message'] ?? 'Error al crear la reserva',
          error: body['error']?.toString(),
        );
      }

      final data = body['data'] as Map<String, dynamic>;

      return GenericResponse(
        success: true,
        data: data['id'] as String?,
        message: body['message'] ?? 'Reserva creada',
      );
    } catch (e) {
      return GenericResponse(
        success: false,
        error: e.toString(),
        message: 'Error al crear la reserva',
      );
    }
  }
}
