// lib/cubits/hotel/hotel_state.dart

import 'package:hotel_ya/models/room_model.dart';
import 'package:hotel_ya/models/service_model.dart';
import 'package:hotel_ya/models/review_model.dart';

/// Patrón de 4 estados: Initial -> Loading -> Loaded / Error
abstract class HotelState {}

class HotelInitial extends HotelState {}

class HotelLoading extends HotelState {}

class HotelLoaded extends HotelState {
  final List<RoomModel> rooms;
  final List<ServiceModel> services;
  final List<ReviewModel> reviews;

  HotelLoaded({
    required this.rooms,
    required this.services,
    required this.reviews,
  });

  /// Cantidad de habitaciones disponibles (getter derivado del estado).
  int get availableRoomsCount =>
      rooms.where((room) => room.isAvailable == true).length;

  /// Promedio de calificación de las reseñas.
  double get averageRating {
    if (reviews.isEmpty) return 0;
    final total = reviews.fold<num>(0, (sum, review) => sum + review.rating);
    return total / reviews.length;
  }
}

class HotelError extends HotelState {
  final String message;
  HotelError({required this.message});
}
