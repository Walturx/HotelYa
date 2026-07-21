// lib/cubits/reservation/reservation_state.dart
//
// Estado de FORMULARIO: un solo estado con copyWith.
// NO usa el patrón Loading/Loaded/Error porque no hay carga asíncrona;
// forzarlo aquí sería mala práctica.

import 'package:hotel_ya/models/guest_model.dart';

class ReservationState {
  final DateTime? checkIn;
  final DateTime? checkOut;
  final int checkInHour;
  final int checkOutHour;
  final List<GuestModel> guests;

  ReservationState({
    this.checkIn,
    this.checkOut,
    this.checkInHour = 12,
    this.checkOutHour = 12,
    this.guests = const [],
  });

  int get numberOfGuests => guests.length;

  /// Lista de mapas que esperan ReservationDetailsPage, PDF y QR.
  List<Map<String, dynamic>> getGuestData() =>
      guests.map((g) => g.toMap()).toList();

  ReservationState copyWith({
    DateTime? checkIn,
    DateTime? checkOut,
    bool clearCheckOut = false,
    int? checkInHour,
    int? checkOutHour,
    List<GuestModel>? guests,
  }) {
    return ReservationState(
      checkIn: checkIn ?? this.checkIn,
      checkOut: clearCheckOut ? null : (checkOut ?? this.checkOut),
      checkInHour: checkInHour ?? this.checkInHour,
      checkOutHour: checkOutHour ?? this.checkOutHour,
      guests: guests ?? this.guests,
    );
  }
}
