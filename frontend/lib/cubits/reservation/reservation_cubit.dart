// lib/cubits/reservation/reservation_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hotel_ya/cubits/reservation/reservation_state.dart';
import 'package:hotel_ya/models/guest_model.dart';

class ReservationCubit extends Cubit<ReservationState> {
  ReservationCubit() : super(ReservationState());

  void setCheckIn(DateTime date) {
    final current = state.checkOut;
    // Si el check-out ya no es válido respecto al nuevo check-in, se limpia.
    final invalidCheckOut = current != null && !current.isAfter(date);
    emit(state.copyWith(checkIn: date, clearCheckOut: invalidCheckOut));
  }

  void setCheckOut(DateTime date) {
    emit(state.copyWith(checkOut: date));
  }

  void addGuest(int maxCompanions) {
    if (state.guests.length >= maxCompanions) return;
    final updated = List<GuestModel>.from(state.guests)
      ..add(GuestModel(name: '', lastname: '', documentNumber: ''));
    emit(state.copyWith(guests: updated));
  }

  void removeGuest(int index) {
    if (index < 0 || index >= state.guests.length) return;
    final updated = List<GuestModel>.from(state.guests)..removeAt(index);
    emit(state.copyWith(guests: updated));
  }

  void updateGuest(
    int index, {
    String? name,
    String? lastName,
    String? dni,
    String? relation,
    int? age,
  }) {
    if (index < 0 || index >= state.guests.length) return;
    final updated = List<GuestModel>.from(state.guests);
    updated[index] = updated[index].copyWith(
      name: name,
      lastname: lastName,
      documentNumber: dni,
      relation: relation,
      age: age,
    );
    emit(state.copyWith(guests: updated));
  }

  void reset() => emit(ReservationState());
}
