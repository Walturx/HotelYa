// lib/cubits/rooms/rooms_state.dart

import 'package:hotel_ya/models/hotel_model.dart';
import 'package:hotel_ya/models/room_model.dart';
import 'package:hotel_ya/models/room_type_model.dart';
import 'package:hotel_ya/models/service_model.dart';
import 'package:hotel_ya/models/review_model.dart';

/// Patrón de 4 estados: Initial -> Loading -> Loaded / Error
abstract class RoomsState {}

class RoomsInitial extends RoomsState {}

class RoomsLoading extends RoomsState {}

class RoomsLoaded extends RoomsState {
  final RoomModel room;
  final HotelModel hotel;
  final RoomTypeModel? roomType;
  final List<ServiceModel> services;
  final List<ReviewModel> reviews;

  RoomsLoaded({
    required this.room,
    required this.hotel,
    required this.roomType,
    required this.services,
    required this.reviews,
  });

  double get averageRating {
    if (reviews.isEmpty) return 0;
    final total = reviews.fold<num>(0, (sum, review) => sum + review.rating);
    return total / reviews.length;
  }
}

class RoomsError extends RoomsState {
  final String message;
  RoomsError({required this.message});
}
