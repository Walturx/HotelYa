// lib/repositories/user_repository.dart

import 'package:sembast/sembast.dart';

import '../configs/database_config.dart';
import '../configs/generic_response.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../services/session_service.dart';

/// Repositorio de usuario.
///
/// Media entre los cubits y las fuentes de datos:
/// - remoto: [AuthService] / [ProfileService] (backend vía Dio)
/// - local: sembast (persiste el usuario en el dispositivo entre sesiones)
class UserRepository {
  UserRepository({AuthService? authService, ProfileService? profileService})
      : _authService = authService ?? AuthService(),
        _profileService = profileService ?? ProfileService();

  final AuthService _authService;
  final ProfileService _profileService;

  // ── Persistencia local (sembast) ────────────────────────────────────────────
  // Guardamos un único usuario en la clave 1 del store 'user', y los tokens de
  // la sesión en el store 'session'.
  static const int _key = 1;
  final _userStore = intMapStoreFactory.store('user');
  final _sessionStore = intMapStoreFactory.store('session');

  Future<void> _saveLocal(UserModel user) async {
    final db = await DatabaseConfig().database;
    await _userStore.record(_key).put(db, user.toJson());
    // Guardamos también los tokens actuales para poder reabrir sesión.
    await _sessionStore.record(_key).put(db, {
      'token': SessionService.token,
      'refresh_token': SessionService.refreshToken,
      'user_id': SessionService.currentUserId,
    });
  }

  /// Usuario persistido localmente (null si no hay sesión guardada).
  Future<UserModel?> getLocalUser() async {
    final db = await DatabaseConfig().database;
    final data = await _userStore.record(_key).get(db);
    if (data == null) return null;
    return UserModel.fromJson(Map<String, dynamic>.from(data));
  }

  /// ¿Hay un usuario guardado localmente? (sesión persistida)
  Future<bool> hasSession() async {
    final db = await DatabaseConfig().database;
    return await _userStore.record(_key).get(db) != null;
  }

  /// Restaura los tokens guardados en [SessionService] y devuelve el usuario
  /// local. Devuelve null si no hay sesión persistida.
  Future<UserModel?> restoreSession() async {
    final db = await DatabaseConfig().database;
    final session = await _sessionStore.record(_key).get(db);

    final token = session?['token'] as String? ?? '';
    if (token.isEmpty) return null;

    SessionService.token = token;
    SessionService.refreshToken = session?['refresh_token'] as String? ?? '';
    SessionService.currentUserId = session?['user_id'] as String? ?? '';

    return getLocalUser();
  }

  /// Confirma contra el backend si el token restaurado sigue vigente.
  Future<bool> validateSession() => _authService.validateToken();

  /// Limpia la sesión SOLO en local (sin llamar al backend).
  Future<void> clearLocalSession() async {
    final db = await DatabaseConfig().database;
    await _userStore.delete(db);
    await _sessionStore.delete(db);
    SessionService.clear();
  }

  // ── Auth (remoto + guardado local) ───────────────────────────────────────────
  Future<GenericResponse<UserModel>> loginWithEmail(
    String email,
    String password,
  ) async {
    final response = await _authService.loginWithEmail(email, password);
    if (response.success && response.hasData) {
      await _saveLocal(response.data!);
    }
    return response;
  }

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
    final response = await _authService.registerWithEmail(
      email,
      password,
      name: name,
      lastname: lastname,
      phone: phone,
      birthdate: birthdate,
      documentNumber: documentNumber,
      nationality: nationality,
    );
    if (response.success && response.hasData) {
      await _saveLocal(response.data!);
    }
    return response;
  }

  Future<void> logout() async {
    await _authService.logout();
    await clearLocalSession();
  }

  // ── Perfil (remoto + guardado local) ─────────────────────────────────────────
  Future<GenericResponse<UserModel>> fetchUser() async {
    final response = await _profileService.fetchUser();
    if (response.success && response.hasData) {
      await _saveLocal(response.data!);
    }
    return response;
  }

  Future<GenericResponse<UserModel>> updateUser(UserModel updated) async {
    final response = await _profileService.updateUser(updated);
    if (response.success && response.hasData) {
      await _saveLocal(response.data!);
    }
    return response;
  }
}
