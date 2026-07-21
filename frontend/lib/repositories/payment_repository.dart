// lib/repositories/payment_repository.dart

import '../configs/generic_response.dart';
import '../services/payment_service.dart';

/// Repositorio de pagos: media entre los cubits/páginas y [PaymentService].
class PaymentRepository {
  PaymentRepository({PaymentService? paymentService})
      : _paymentService = paymentService ?? PaymentService();

  final PaymentService _paymentService;

  Future<GenericResponse<Map<String, dynamic>>> getPaymentQr(
    String reservationId,
  ) =>
      _paymentService.getPaymentQr(reservationId);

  Future<GenericResponse<Map<String, dynamic>>> verifyPayment(
    String reservationId,
  ) =>
      _paymentService.verifyPayment(reservationId);
}
