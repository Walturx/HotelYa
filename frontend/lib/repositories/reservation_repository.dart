// lib/repositories/reservation_repository.dart

import '../configs/generic_response.dart';
import '../services/reservation_service.dart';

/// Repositorio de reservas: media entre los cubits/páginas y
/// [ReservationService] (backend).
class ReservationRepository {
  ReservationRepository({ReservationService? reservationService})
      : _reservationService = reservationService ?? ReservationService();

  final ReservationService _reservationService;

  Future<GenericResponse<String>> createReservation({
    required String roomId,
    required DateTime checkIn,
    required DateTime checkOut,
    required double totalPrice,
    required int adults,
    required int children,
    required List<Map<String, dynamic>> guests,
    String specialRequests = '',
  }) =>
      _reservationService.createReservation(
        roomId: roomId,
        checkIn: checkIn,
        checkOut: checkOut,
        totalPrice: totalPrice,
        adults: adults,
        children: children,
        guests: guests,
        specialRequests: specialRequests,
      );
}
