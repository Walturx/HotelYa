// lib/cubits/rooms/rooms_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hotel_ya/cubits/rooms/rooms_state.dart';
import 'package:hotel_ya/models/hotel_model.dart';
import 'package:hotel_ya/models/room_model.dart';
import 'package:hotel_ya/repositories/hotel_repository.dart';

class RoomsCubit extends Cubit<RoomsState> {
  final HotelRepository _hotelRepository;

  RoomsCubit(this._hotelRepository) : super(RoomsInitial());

  /// Carga el tipo de habitación, servicios y reseñas asociados.
  Future<void> loadRoomData({
    required RoomModel room,
    required HotelModel hotel,
  }) async {
    emit(RoomsLoading());
    try {
      final roomType = await _hotelRepository.getRoomType(room.roomTypeId);
      final services = await _hotelRepository.getServicesByHotel(hotel.id);
      final reviews = await _hotelRepository.getReviewsByHotel(hotel.id);

      emit(RoomsLoaded(
        room: room,
        hotel: hotel,
        roomType: roomType,
        services: services,
        reviews: reviews,
      ));
    } catch (e) {
      emit(RoomsError(message: 'Error al cargar la habitación: $e'));
    }
  }
}
