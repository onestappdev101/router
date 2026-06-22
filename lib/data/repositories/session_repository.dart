import 'package:onest_router_solution/core/exceptions/app_exceptions.dart';
import 'package:onest_router_solution/data/models/session_model.dart';
import 'package:onest_router_solution/data/services/local_storage_service.dart';

/// Manages the lifecycle of a router session.
///
/// Responsibilities:
///   - Hold the in-memory active [SessionModel].
///   - Persist and retrieve sessions via [LocalStorageService].
///   - Validate session freshness (sessions expire after [_sessionTtl]).
///   - Save / retrieve router credentials from secure storage.
class SessionRepository {
  SessionRepository(this._storage);

  final LocalStorageService _storage;

  /// In-memory active session. `null` if no session has been created.
  SessionModel? _activeSession;

  /// Sessions are considered valid for 8 hours.
  static const Duration _sessionTtl = Duration(hours: 8);

  // ---------------------------------------------------------------------------
  // Session management
  // ---------------------------------------------------------------------------

  /// Persists [session] as the active session (in-memory only; the sensitive
  /// token is NOT written to disk here — use [saveCredentials] for that).
  Future<void> createSession(SessionModel session) async {
    _activeSession = session;
  }

  /// Returns the in-memory active session, or `null` if none exists.
  SessionModel? getActiveSession() => _activeSession;

  /// Clears the in-memory session. Does NOT delete persisted credentials.
  Future<void> clearSession() async {
    _activeSession = null;
  }

  /// Returns `true` if there is an active session that has not yet expired.
  bool isSessionValid() {
    final session = _activeSession;
    if (session == null) return false;

    final age = DateTime.now().difference(session.createdAt);
    return age <= _sessionTtl;
  }

  /// Throws [SessionException] if the current session is invalid or expired.
  void assertSessionValid() {
    if (!isSessionValid()) {
      throw const SessionException(
        message: 'Session is invalid or has expired. Please log in again.',
        code: 'SESSION_EXPIRED',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Credential persistence (secure storage)
  // ---------------------------------------------------------------------------

  /// Saves [username] and [password] for [routerIp] into secure storage.
  Future<void> saveCredentials(
    String routerIp,
    String username,
    String password,
  ) async {
    await _storage.saveCredentials(routerIp, username, password);
  }

  /// Returns the saved credentials for [routerIp], or `null` if not found.
  Future<Map<String, String>?> getSavedCredentials(String routerIp) async {
    return _storage.getCredentials(routerIp);
  }

  /// Deletes saved credentials for [routerIp].
  Future<void> deleteCredentials(String routerIp) async {
    await _storage.deleteCredentials(routerIp);
  }
}
