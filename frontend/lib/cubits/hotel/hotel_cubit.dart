// lib/cubits/hotel/hotel_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hotel_ya/cubits/hotel/hotel_state.dart';
import 'package:hotel_ya/repositories/hotel_repository.dart';

class HotelCubit extends Cubit<HotelState> {
  final HotelRepository _hotelRepository;

  HotelCubit(this._hotelRepository) : super(HotelInitial());

  /// Guardamos el id del hotel para poder recargar tras publicar una reseña.
  String _hotelId = '';

  /// Carga habitaciones, servicios y reseñas de un hotel.
  Future<void> loadHotelData(String hotelId) async {
    _hotelId = hotelId;
    emit(HotelLoading());
    try {
      final rooms = await _hotelRepository.getRoomsByHotel(hotelId);
      final services = await _hotelRepository.getServicesByHotel(hotelId);
      final reviews = await _hotelRepository.getReviewsByHotel(hotelId);

      emit(HotelLoaded(rooms: rooms, services: services, reviews: reviews));
    } catch (e) {
      emit(HotelError(message: 'Error al cargar el hotel: $e'));
    }
  }

  /// Publica una reseña y recarga el hotel para que el conteo y la lista se
  /// actualicen al instante.
  Future<void> submitReview({
    required int rating,
    required String comment,
  }) async {
    await _hotelRepository.sendReview(
      hotelId: _hotelId,
      rating: rating,
      comment: comment,
    );
    await loadHotelData(_hotelId);
  }
}
