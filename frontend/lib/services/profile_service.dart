// lib/services/profile_service.dart

import 'package:dio/dio.dart';

import '../configs/api_client.dart';
import '../models/user_model.dart';

import '../configs/generic_response.dart';

class ProfileService {
  final Dio _dio = ApiClient.dio;

  // Cache en memoria — persiste durante la sesión
  UserModel? _cachedUser;

  /// GET /apis/v1/users/me (requiere token JWT)
  Future<GenericResponse<UserModel>> fetchUser() async {
    if (_cachedUser != null) {
      return GenericResponse(
        success: true,
        data: _cachedUser!,
        message: 'Usuario cargado desde cache',
      );
    }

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

      // /me no devuelve password_hash ni el documento: completamos defaults.
      _cachedUser = UserModel.fromJson({
        ...data,
        'password_hash': '',
        'document_type': data['document_type'] ?? '',
        'document_number': data['document_number'] ?? '',
      });

      return GenericResponse(
        success: true,
        data: _cachedUser!,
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
  /// PUT /apis/v1/users/profile (requiere token JWT).
  ///
  /// Persiste los cambios del perfil en el backend y refresca el cache con la
  /// respuesta del servidor.
  Future<GenericResponse<UserModel>> updateUser(UserModel updated) async {
    try {
      final response = await _dio.put('/apis/v1/users/profile', data: {
        'name': updated.name,
        'lastname': updated.lastname,
        'phone': updated.phone,
        'document_type': updated.documentType,
        'document_number': updated.documentNumber,
        'nationality': updated.nationality,
        'avatar_url': updated.avatarUrl,
      });

      final body = response.data as Map<String, dynamic>;

      if (body['success'] != true) {
        return GenericResponse(
          success: false,
          message: body['message'] ?? 'Error al actualizar el perfil',
          error: body['error']?.toString(),
        );
      }

      final data = body['data'] as Map<String, dynamic>;

      _cachedUser = UserModel.fromJson({
        ...data,
        'password_hash': '',
        'document_type': data['document_type'] ?? '',
        'document_number': data['document_number'] ?? '',
      });

      return GenericResponse(
        success: true,
        data: _cachedUser!,
        message: body['message'] ?? 'Perfil actualizado con éxito',
      );
    } catch (e) {
      return GenericResponse(
        success: false,
        error: e.toString(),
        message: 'Error al actualizar el perfil',
      );
    }
  }

  // Limpiar cache - logout
  void clearCache() {
    _cachedUser = null;
  }
}
