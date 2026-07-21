// lib/services/payment_service.dart

import 'package:dio/dio.dart';

import '../configs/api_client.dart';
import '../configs/generic_response.dart';

class PaymentService {
  final Dio _dio = ApiClient.dio;

  /// GET /apis/v1/payments/qr/{reservationId} (requiere token JWT).
  ///
  /// Devuelve el string del QR de pago y el monto de la reserva.
  Future<GenericResponse<Map<String, dynamic>>> getPaymentQr(
    String reservationId,
  ) async {
    try {
      final response = await _dio.get('/apis/v1/payments/qr/$reservationId');
      final body = response.data as Map<String, dynamic>;

      if (body['success'] != true) {
        return GenericResponse(
          success: false,
          message: body['message'] ?? 'Error al generar el QR de pago',
          error: body['error']?.toString(),
        );
      }

      return GenericResponse(
        success: true,
        data: Map<String, dynamic>.from(body['data']),
        message: body['message'] ?? 'OK',
      );
    } catch (e) {
      return GenericResponse(
        success: false,
        error: e.toString(),
        message: 'Error al generar el QR de pago',
      );
    }
  }

  /// POST /apis/v1/payments/verify/{reservationId} (requiere token JWT).
  ///
  /// Confirma el pago: el backend marca la reserva, ocupa la habitación y
  /// otorga las estrellas. Devuelve stars_awarded y stars_total reales.
  Future<GenericResponse<Map<String, dynamic>>> verifyPayment(
    String reservationId,
  ) async {
    try {
      final response =
          await _dio.post('/apis/v1/payments/verify/$reservationId');
      final body = response.data as Map<String, dynamic>;

      if (body['success'] != true) {
        return GenericResponse(
          success: false,
          message: body['message'] ?? 'Error al verificar el pago',
          error: body['error']?.toString(),
        );
      }

      return GenericResponse(
        success: true,
        data: Map<String, dynamic>.from(body['data']),
        message: body['message'] ?? 'Pago verificado',
      );
    } catch (e) {
      return GenericResponse(
        success: false,
        error: e.toString(),
        message: 'Error al verificar el pago',
      );
    }
  }
}
