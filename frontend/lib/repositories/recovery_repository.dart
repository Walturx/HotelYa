// lib/repositories/recovery_repository.dart

import '../configs/generic_response.dart';
import '../services/recovery_service.dart';

/// Repositorio de recuperación de contraseña: media entre el cubit y
/// [RecoveryService] (backend).
class RecoveryRepository {
  RecoveryRepository({RecoveryService? recoveryService})
      : _recoveryService = recoveryService ?? RecoveryService();

  final RecoveryService _recoveryService;

  Future<GenericResponse<String>> sendCode(String email) =>
      _recoveryService.sendCode(email);

  Future<GenericResponse<String>> validateCode(String code) =>
      _recoveryService.validateCode(code);

  Future<GenericResponse<String>> changePassword(
    String email,
    String code,
    String newPassword,
    String confirmPassword,
  ) =>
      _recoveryService.changePassword(
        email,
        code,
        newPassword,
        confirmPassword,
      );
}
