// lib/configs/api_client.dart

import 'package:dio/dio.dart';

import '../services/session_service.dart';

/// Cliente HTTP central de la aplicación.
///
/// Expone una única instancia de [Dio] ya configurada con la URL base del
/// backend Flask y con un interceptor que agrega automáticamente el token JWT
/// (cuando existe) a las peticiones autenticadas.
class ApiClient {
  ApiClient._();

  /// URL base del backend Flask.
  ///
  /// - Emulador Android: http://10.0.2.2:5000  (10.0.2.2 = localhost de la PC)
  /// - Emulador iOS / escritorio / web: http://localhost:5000
  /// - Dispositivo físico: http://[IP-de-tu-PC]:5000
  static const String baseUrl = 'http://10.0.2.2:5000';

  /// Instancia compartida por todos los services.
  static final Dio dio = _build();

  static Dio _build() {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
        // No lanzamos excepción con los códigos 4xx: el backend devuelve el
        // detalle del error en el body ({success, message, error}), así que lo
        // leemos nosotros en cada service.
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = SessionService.token;
          if (token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );

    return dio;
  }
}
