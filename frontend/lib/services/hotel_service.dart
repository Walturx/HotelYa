// lib/services/hotel_service.dart

import 'package:dio/dio.dart';

import '../configs/api_client.dart';
import '../models/hotel_model.dart';
import '../models/room_model.dart';
import '../models/room_type_model.dart';
import '../models/service_model.dart';
import '../models/review_model.dart';
import 'session_service.dart';

class HotelService {
  final Dio _dio = ApiClient.dio;

  /// GET /apis/v1/home — lista de hoteles activos.
  Future<List<HotelModel>> getHotels() async {
    final response = await _dio.get('/apis/v1/home');
    final body = response.data as Map<String, dynamic>;

    if (body['success'] != true) {
      throw Exception(body['message'] ?? 'Error al cargar hoteles');
    }

    final hotelsJson = (body['data'] as List?) ?? [];

    // /home devuelve una versión reducida del hotel; completamos los campos
    // que el modelo exige y que este endpoint no envía.
    return hotelsJson.map((json) {
      return HotelModel.fromJson({
        ...json as Map<String, dynamic>,
        'location_id': json['location_id'] ?? '',
        'description': json['description'] ?? '',
        'phone': json['phone'] ?? '',
        'email': json['email'] ?? '',
        'is_active': json['is_active'] ?? true,
      });
    }).toList();
  }

  /// GET /apis/v1/hotels/{id} — habitaciones del hotel (con su tipo anidado).
  Future<List<RoomModel>> getRoomsByHotel(String hotelId) async {
    final response = await _dio.get('/apis/v1/hotels/$hotelId');
    final body = response.data as Map<String, dynamic>;

    if (body['success'] != true) {
      throw Exception(body['message'] ?? 'Error al cargar habitaciones');
    }

    final data = body['data'] as Map<String, dynamic>;
    final roomsJson = (data['rooms'] as List?) ?? [];

    // El detalle anida room_type dentro de cada habitación; lo aplanamos a los
    // campos que espera RoomModel (room_type_id, type_name, base_price, ...).
    return roomsJson.map((json) {
      final room = json as Map<String, dynamic>;
      final roomType = (room['room_type'] as Map<String, dynamic>?) ?? {};

      return RoomModel.fromJson({
        ...room,
        'hotel_id': hotelId,
        'room_type_id': roomType['id'] ?? '',
        'type_name': roomType['name'] ?? '',
        'base_price': roomType['base_price'] ?? 0,
        'capacity': roomType['capacity'] ?? 0,
      });
    }).toList();
  }

  /// GET /apis/v1/services — catálogo global filtrado por hotel.
  Future<List<ServiceModel>> getServicesByHotel(String hotelId) async {
    final response = await _dio.get('/apis/v1/services');
    final body = response.data as Map<String, dynamic>;

    if (body['success'] != true) {
      throw Exception(body['message'] ?? 'Error al cargar servicios');
    }

    final servicesJson = (body['data'] as List?) ?? [];

    return servicesJson
        .map((json) => ServiceModel.fromJson(json as Map<String, dynamic>))
        .where((service) => service.hotelId == hotelId)
        .toList();
  }

  /// GET /apis/v1/reviews?hotel_id={id}
  Future<List<ReviewModel>> getReviewsByHotel(String hotelId) async {
    final response = await _dio.get(
      '/apis/v1/reviews',
      queryParameters: {'hotel_id': hotelId},
    );
    final body = response.data as Map<String, dynamic>;

    if (body['success'] != true) {
      throw Exception(body['message'] ?? 'Error al cargar reseñas');
    }

    final reviewsJson = (body['data'] as List?) ?? [];

    // El backend anida el usuario y no envía reservation_id/created_at;
    // mapeamos user.name a user_name y completamos los defaults.
    return reviewsJson.map((json) {
      final review = json as Map<String, dynamic>;
      final user = (review['user'] as Map<String, dynamic>?) ?? {};

      return ReviewModel.fromJson({
        ...review,
        'reservation_id': review['reservation_id'] ?? '',
        'created_at': review['created_at'] ?? '',
        'user_name': user['name'] ?? '',
      });
    }).toList();
  }

  /// POST /apis/v1/reviews — publica una reseña del usuario actual.
  Future<bool> sendReview({
    required String hotelId,
    required int rating,
    required String comment,
  }) async {
    final response = await _dio.post('/apis/v1/reviews', data: {
      'hotel_id': hotelId,
      'user_id': SessionService.currentUserId,
      'rating': rating,
      'comment': comment,
    });
    final body = response.data as Map<String, dynamic>;
    return body['success'] == true;
  }

  /// GET /apis/v1/room-types/{id}
  Future<RoomTypeModel?> getRoomType(String roomTypeId) async {
    final response = await _dio.get('/apis/v1/room-types/$roomTypeId');
    final body = response.data as Map<String, dynamic>;

    if (body['success'] != true || body['data'] == null) {
      return null;
    }

    return RoomTypeModel.fromJson(body['data'] as Map<String, dynamic>);
  }
}
