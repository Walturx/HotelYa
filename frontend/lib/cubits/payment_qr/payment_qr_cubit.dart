// lib/cubits/payment_qr/payment_qr_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hotel_ya/cubits/payment_qr/payment_qr_state.dart';
import 'package:hotel_ya/repositories/payment_repository.dart';
import 'package:hotel_ya/services/reservation_pdf_service.dart';

class PaymentQRCubit extends Cubit<PaymentQRState> {
  final PaymentRepository _paymentRepository;
  final ReservationPdfService _pdfService;

  PaymentQRCubit(this._paymentRepository, this._pdfService)
      : super(PaymentQRInitial());

  /// Confirma el pago en el backend y toma las estrellas que este otorga.
  Future<void> verifyPayment(String reservationId) async {
    emit(PaymentQRLoading());
    try {
      final response = await _paymentRepository.verifyPayment(reservationId);
      if (response.success && response.hasData) {
        emit(PaymentQRLoaded(
          starsAwarded: response.data!['stars_awarded'] ?? 0,
          totalStars: response.data!['stars_total'] ?? 0,
        ));
      } else {
        emit(PaymentQRError(message: response.message));
      }
    } catch (e) {
      emit(PaymentQRError(message: 'Error inesperado: $e'));
    }
  }

  /// Genera y comparte el PDF de la reserva.
  Future<void> savePdf({
    required String hotelName,
    required int roomNumber,
    required int adults,
    required int children,
    required DateTime checkIn,
    required DateTime checkOut,
    required double pricePerNight,
    required List<Map<String, dynamic>> guests,
  }) async {
    if (state is! PaymentQRLoaded) return;
    final loaded = state as PaymentQRLoaded;

    emit(loaded.copyWith(isSavingPdf: true));
    try {
      await _pdfService.saveAndShare(
        hotelName: hotelName,
        roomNumber: roomNumber,
        adults: adults,
        children: children,
        checkIn: checkIn,
        checkOut: checkOut,
        pricePerNight: pricePerNight,
        guests: guests,
        starsAwarded: loaded.starsAwarded,
        totalStars: loaded.totalStars,
      );
    } finally {
      emit(loaded.copyWith(isSavingPdf: false));
    }
  }
}
