import 'package:shared_preferences/shared_preferences.dart';

/// Servicio de almacenamiento local persistente.
/// Usa [shared_preferences] para guardar configuraciones y progreso.
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;

  /// Inicializa el acceso a SharedPreferences (llamar una vez al inicio).
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Guarda un valor con la clave dada.
  Future<void> saveSetting(String key, Object? value) async {
    await init();
    if (value == null) {
      await _prefs?.remove(key);
      return;
    }
    if (value is String) {
      await _prefs?.setString(key, value);
    } else if (value is int) {
      await _prefs?.setInt(key, value);
    } else if (value is double) {
      await _prefs?.setDouble(key, value);
    } else if (value is bool) {
      await _prefs?.setBool(key, value);
    } else if (value is List<String>) {
      await _prefs?.setStringList(key, value);
    } else {
      // Para otros tipos, convertir a String
      await _prefs?.setString(key, value.toString());
    }
  }

  /// Lee un valor con la clave dada.
  Future<T?> readSetting<T>(String key) async {
    await init();
    return _prefs?.get(key) as T?;
  }

  /// Borra una clave concreta.
  Future<void> removeSetting(String key) async {
    await init();
    await _prefs?.remove(key);
  }

  /// Borra todos los datos guardados.
  Future<void> clearAll() async {
    await init();
    await _prefs?.clear();
  }
}
