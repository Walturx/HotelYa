// lib/services/auth_service.dart

import 'package:dio/dio.dart';

import 'package:hotel_ya/configs/api_client.dart';
import 'package:hotel_ya/configs/generic_response.dart';
import 'package:hotel_ya/models/user_model.dart';
import 'package:hotel_ya/services/session_service.dart';

class AuthService {
  final Dio _dio = ApiClient.dio;

  /// POST /apis/v1/users/login
  Future<GenericResponse<UserModel>> loginWithEmail(
    String email,
    String password,
  ) async {
    try {
      final response = await _dio.post(
        '/apis/v1/users/login',
        data: {'email': email, 'password': password},
      );

      final body = response.data as Map<String, dynamic>;

      if (body['success'] != true) {
        return GenericResponse(
          success: false,
          message: body['message'] ?? 'Error al iniciar sesión',
          error: body['error']?.toString(),
        );
      }

      final data = body['data'] as Map<String, dynamic>;
      final userJson = data['user'] as Map<String, dynamic>;

      // Guardamos los tokens y el id para autenticar las siguientes peticiones.
      SessionService.token = data['token'] ?? '';
      SessionService.refreshToken = data['refresh_token'] ?? '';
      SessionService.currentUserId = userJson['id'] ?? '';

      // El login solo devuelve id/email/name/stars_available;
      final user = UserModel.fromJson({
        ...userJson,
        'password_hash': '',
        'lastname': userJson['lastname'] ?? '',
        'phone': userJson['phone'] ?? '',
        'document_type': userJson['document_type'] ?? '',
        'document_number': userJson['document_number'] ?? '',
        'avatar_url': userJson['avatar_url'] ?? '',
        'nationality': userJson['nationality'] ?? '',
        'stars_available': userJson['stars_available'] ?? 0,
      });

      return GenericResponse(
        success: true,
        data: user,
        message: body['message'] ?? 'Inicio de sesión exitoso',
      );
    } catch (e) {
      return GenericResponse(
        success: false,
        error: e.toString(),
        message: 'Error al iniciar sesión',
      );
    }
  }

  /// POST /apis/v1/users/register
  Future<GenericResponse<UserModel>> registerWithEmail(
    String email,
    String password, {
    String name = '',
    String lastname = '',
    String phone = '',
    String birthdate = '',
    String documentNumber = '',
    String nationality = '',
  }) async {
    try {
      final response = await _dio.post(
        '/apis/v1/users/register',
        data: {
          'email': email,
          'password': password,
          'name': name,
          'lastname': lastname,
          'phone': phone,
          'birthdate': birthdate,
          'document_type': 'DNI',
          'document_number': documentNumber,
          'nationality': nationality,
        },
      );

      final body = response.data as Map<String, dynamic>;

      if (body['success'] != true) {
        return GenericResponse(
          success: false,
          message: body['message'] ?? 'Error al registrar',
          error: body['error']?.toString(),
        );
      }

      final data = body['data'] as Map<String, dynamic>;
      final userJson = data['user'] as Map<String, dynamic>;

      // El backend inicia sesión al registrar: guardamos el token de una vez.
      SessionService.token = data['token'] ?? '';
      SessionService.currentUserId = userJson['id'] ?? '';

      final user = UserModel.fromJson({
        ...userJson,
        'password_hash': '',
        'lastname': userJson['lastname'] ?? lastname,
        'phone': userJson['phone'] ?? phone,
        'document_type': userJson['document_type'] ?? 'DNI',
        'document_number': userJson['document_number'] ?? documentNumber,
        'avatar_url': userJson['avatar_url'] ?? '',
        'nationality': userJson['nationality'] ?? nationality,
        'stars_available': userJson['stars_available'] ?? 0,
      });

      return GenericResponse(
        success: true,
        data: user,
        message: body['message'] ?? 'Usuario registrado exitosamente',
      );
    } catch (e) {
      return GenericResponse(
        success: false,
        error: e.toString(),
        message: 'Error al registrar',
      );
    }
  }

  /// GET /apis/v1/users/validate-token — confirma si el token guardado sigue
  /// siendo válido (no expiró ni fue revocado).
  Future<bool> validateToken() async {
    try {
      final response = await _dio.get('/apis/v1/users/validate-token');
      final body = response.data as Map<String, dynamic>;
      return body['success'] == true;
    } catch (_) {
      return false;
    }
  }

  /// POST /apis/v1/users/logout — revoca el token y limpia la sesión local.
  Future<void> logout() async {
    try {
      await _dio.post('/apis/v1/users/logout');
    } catch (_) {
      // Aunque falle la revocación en el servidor, limpiamos la sesión local.
    } finally {
      SessionService.clear();
    }
  }
}
