// lib/repositories/hotel_repository.dart

import '../models/hotel_model.dart';
import '../models/room_model.dart';
import '../models/room_type_model.dart';
import '../models/service_model.dart';
import '../models/review_model.dart';
import '../services/hotel_service.dart';

/// Repositorio de hoteles: media entre los cubits y [HotelService] (backend).
class HotelRepository {
  HotelRepository({HotelService? hotelService})
      : _hotelService = hotelService ?? HotelService();

  final HotelService _hotelService;

  Future<List<HotelModel>> getHotels() => _hotelService.getHotels();

  Future<List<RoomModel>> getRoomsByHotel(String hotelId) =>
      _hotelService.getRoomsByHotel(hotelId);

  Future<List<ServiceModel>> getServicesByHotel(String hotelId) =>
      _hotelService.getServicesByHotel(hotelId);

  Future<List<ReviewModel>> getReviewsByHotel(String hotelId) =>
      _hotelService.getReviewsByHotel(hotelId);

  Future<bool> sendReview({
    required String hotelId,
    required int rating,
    required String comment,
  }) =>
      _hotelService.sendReview(
        hotelId: hotelId,
        rating: rating,
        comment: comment,
      );

  Future<RoomTypeModel?> getRoomType(String roomTypeId) =>
      _hotelService.getRoomType(roomTypeId);
}
