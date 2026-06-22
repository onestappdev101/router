import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:onest_router_solution/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Wraps [FlutterSecureStorage] and [SharedPreferences] to provide a unified
/// local persistence API used across the app.
///
/// Sensitive data (credentials) are stored in the platform secure enclave via
/// [FlutterSecureStorage]. Non-sensitive data (fingerprint cache) is stored
/// in [SharedPreferences].
class LocalStorageService {
  LocalStorageService({
    FlutterSecureStorage? secureStorage,
  }) : _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _secureStorage;

  // ---------------------------------------------------------------------------
  // Credential helpers (secure storage)
  // ---------------------------------------------------------------------------

  /// Saves router login credentials to the platform secure enclave.
  ///
  /// Key format: `routerhub_cred_{routerIp}`
  /// Value format: `{"username": "...", "password": "..."}`
  Future<void> saveCredentials(
    String routerIp,
    String username,
    String password,
  ) async {
    final key = '${AppConstants.credKeyPrefix}$routerIp';
    final value = jsonEncode({'username': username, 'password': password});
    await _secureStorage.write(key: key, value: value);
  }

  /// Returns stored credentials for [routerIp], or `null` if not found.
  Future<Map<String, String>?> getCredentials(String routerIp) async {
    final key = '${AppConstants.credKeyPrefix}$routerIp';
    final raw = await _secureStorage.read(key: key);
    if (raw == null) return null;

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return {
        'username': decoded['username'] as String,
        'password': decoded['password'] as String,
      };
    } catch (_) {
      return null;
    }
  }

  /// Deletes stored credentials for [routerIp].
  Future<void> deleteCredentials(String routerIp) async {
    final key = '${AppConstants.credKeyPrefix}$routerIp';
    await _secureStorage.delete(key: key);
  }

  // ---------------------------------------------------------------------------
  // Fingerprint helpers (SharedPreferences)
  // ---------------------------------------------------------------------------

  /// Persists a router fingerprint result for [routerIp].
  ///
  /// Key format: `routerhub_fp_{routerIp}`
  Future<void> saveFingerprint(
    String routerIp,
    Map<String, dynamic> data,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${AppConstants.fingerprintKeyPrefix}$routerIp';
    await prefs.setString(key, jsonEncode(data));
  }

  /// Returns the cached fingerprint for [routerIp], or `null`.
  Future<Map<String, dynamic>?> getFingerprint(String routerIp) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${AppConstants.fingerprintKeyPrefix}$routerIp';
    final raw = prefs.getString(key);
    if (raw == null) return null;

    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Global clear
  // ---------------------------------------------------------------------------

  /// Wipes all stored data from both secure storage and shared preferences.
  Future<void> clearAll() async {
    await _secureStorage.deleteAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
