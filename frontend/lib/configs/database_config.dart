// lib/configs/database_config.dart

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';

/// Configuración de la base de datos local (sembast).
///
/// Sembast es una base NoSQL local que vive en el dispositivo (no en la nube).
/// La usamos desde los repositorios para persistir datos entre sesiones, por
/// ejemplo el usuario autenticado.
class DatabaseConfig {
  // Patrón singleton: una única instancia en toda la app.
  static final DatabaseConfig _instance = DatabaseConfig._internal();
  factory DatabaseConfig() => _instance;
  DatabaseConfig._internal();

  Database? _database;

  /// Abre (una sola vez) y devuelve la base de datos local.
  Future<Database> get database async {
    if (_database != null) return _database!;

    final dir = await getApplicationDocumentsDirectory();
    final dbPath = join(dir.path, 'hotel_ya.db');
    _database = await databaseFactoryIo.openDatabase(dbPath);

    return _database!;
  }
}
