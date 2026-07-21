// lib/services/rewards_shop_service.dart

import 'package:dio/dio.dart';

/// CONFIGS
import '../configs/api_client.dart';

/// MODELS
import '../models/user_model.dart';
import '../models/reward_model.dart';

/// CONFIGS
import '../configs/generic_response.dart';

class RewardsShopService {
  final Dio _dio = ApiClient.dio;

  /// GET /apis/v1/users/me — usuario autenticado (para las estrellas).
  Future<GenericResponse<UserModel>> fetchUser() async {
    try {
      final response = await _dio.get('/apis/v1/users/me');
      final body = response.data as Map<String, dynamic>;

      if (body['success'] != true) {
        return GenericResponse(
          success: false,
          message: body['message'] ?? 'Error al cargar usuario',
          error: body['error']?.toString(),
        );
      }

      final data = body['data'] as Map<String, dynamic>;

      final UserModel user = UserModel.fromJson({
        ...data,
        'password_hash': '',
        'document_type': data['document_type'] ?? '',
        'document_number': data['document_number'] ?? '',
      });

      return GenericResponse(
        success: true,
        data: user,
        message: body['message'] ?? 'Usuario cargado correctamente',
      );
    } catch (e) {
      return GenericResponse(
        success: false,
        error: e.toString(),
        message: 'Error al cargar usuario',
      );
    }
  }

  /// GET /apis/v1/loyalty/rewards — catálogo de premios activos.
  Future<GenericResponse<List<RewardModel>>> fetchRewards() async {
    try {
      final response = await _dio.get('/apis/v1/loyalty/rewards');
      final body = response.data as Map<String, dynamic>;

      if (body['success'] != true) {
        return GenericResponse(
          success: false,
          message: body['message'] ?? 'Error al cargar recompensas',
          error: body['error']?.toString(),
        );
      }

      final List<dynamic> jsonList = (body['data'] as List?) ?? [];

      final rewards = jsonList.map((json) {
        return RewardModel.fromJson(json as Map<String, dynamic>);
      }).toList();

      return GenericResponse(
        success: true,
        data: rewards,
        message: body['message'] ?? 'Recompensas cargadas correctamente',
      );
    } catch (e) {
      return GenericResponse(
        success: false,
        error: e.toString(),
        message: 'Error al cargar recompensas',
      );
    }
  }

  /// POST /apis/v1/loyalty/redeem (requiere token JWT).
  ///
  /// Canjea un premio: el backend descuenta las estrellas y crea el cupón.
  /// Devuelve stars_remaining y qr_validation_string reales.
  Future<GenericResponse<Map<String, dynamic>>> redeemReward(
    String rewardId,
  ) async {
    try {
      final response = await _dio.post(
        '/apis/v1/loyalty/redeem',
        data: {'reward_id': rewardId},
      );
      final body = response.data as Map<String, dynamic>;

      if (body['success'] != true) {
        return GenericResponse(
          success: false,
          message: body['message'] ?? 'Error al canjear el premio',
          error: body['error']?.toString(),
        );
      }

      return GenericResponse(
        success: true,
        data: Map<String, dynamic>.from(body['data']),
        message: body['message'] ?? 'Canje procesado con éxito',
      );
    } catch (e) {
      return GenericResponse(
        success: false,
        error: e.toString(),
        message: 'Error al canjear el premio',
      );
    }
  }
}
