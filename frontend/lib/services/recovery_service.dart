// lib/services/recovery_service.dart

import 'package:dio/dio.dart';

/// CONFIGS
import '../configs/api_client.dart';
import '../configs/generic_response.dart';

class RecoveryService {
  final Dio _dio = ApiClient.dio;

  /// POST /apis/v1/users/forgot-password
  ///
  /// El backend genera un código de 6 dígitos. Como no hay servidor de correo,
  /// lo devuelve en la respuesta (reset_token) y nosotros lo mostramos en la
  /// app para que el usuario pueda ingresarlo. En producción llegaría por mail.
  Future<GenericResponse<String>> sendCode(String email) async {
    try {
      final response = await _dio.post(
        '/apis/v1/users/forgot-password',
        data: {'email': email},
      );
      final body = response.data as Map<String, dynamic>;

      if (body['success'] != true) {
        return GenericResponse(
          success: false,
          message: body['message'] ?? 'No se pudo enviar el código',
          error: body['error']?.toString(),
        );
      }

      // Si el correo no existe el backend responde sin reset_token (respuesta
      // neutra). Sin código no se puede continuar, así que lo avisamos.
      final data = body['data'] as Map<String, dynamic>?;
      final code = data?['reset_token']?.toString() ?? '';

      if (code.isEmpty) {
        return GenericResponse(
          success: false,
          message: 'No existe una cuenta con ese correo',
        );
      }

      return GenericResponse(
        success: true,
        data: code,
        message: body['message'] ?? 'Código enviado',
      );
    } catch (e) {
      return GenericResponse(
        success: false,
        message: 'Error al enviar el código',
        error: e.toString(),
      );
    }
  }

  /// Valida el formato del código. El backend no expone un endpoint de
  /// validación aparte: la verificación real ocurre en reset-password.
  Future<GenericResponse<String>> validateCode(String code) async {
    if (code.trim().length != 6) {
      return GenericResponse(
        success: false,
        message: 'El código debe tener 6 dígitos',
      );
    }
    return GenericResponse(
      success: true,
      data: code,
      message: 'Código válido',
    );
  }

  /// POST /apis/v1/users/reset-password
  Future<GenericResponse<String>> changePassword(
    String email,
    String code,
    String newPassword,
    String confirmPassword,
  ) async {
    if (newPassword != confirmPassword) {
      return GenericResponse(
        success: false,
        message: 'Las contraseñas no coinciden',
      );
    }

    try {
      final response = await _dio.post(
        '/apis/v1/users/reset-password',
        data: {
          'email': email,
          'token': code,
          'new_password': newPassword,
        },
      );
      final body = response.data as Map<String, dynamic>;

      if (body['success'] != true) {
        return GenericResponse(
          success: false,
          message: body['message'] ?? 'No se pudo cambiar la contraseña',
          error: body['error']?.toString(),
        );
      }

      return GenericResponse(
        success: true,
        data: email,
        message: body['message'] ?? 'Contraseña cambiada correctamente',
      );
    } catch (e) {
      return GenericResponse(
        success: false,
        message: 'Error al cambiar contraseña',
        error: e.toString(),
      );
    }
  }
}
