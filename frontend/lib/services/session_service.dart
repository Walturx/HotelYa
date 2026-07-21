// lib/services/session_service.dart

class SessionService {
  /// ID del usuario autenticado. Se asigna al iniciar sesión.
  static String currentUserId = "u1";

  /// Token JWT de acceso devuelto por el backend en el login/registro.
  static String token = "";

  /// Token de refresco (vida larga) para renovar el access token.
  static String refreshToken = "";

  /// Limpia la sesión al cerrar sesión.
  static void clear() {
    currentUserId = "";
    token = "";
    refreshToken = "";
  }
}
