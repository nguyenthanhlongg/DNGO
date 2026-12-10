import '../../../core/services/auth/auth_service.dart';
import '../domain/session_repository.dart';

class RemoteSessionRepository implements SessionRepository {
  const RemoteSessionRepository(this._auth);
  final AuthService _auth;

  @override
  Future<void> signIn({
    required String username,
    required String password,
  }) async {
    await _auth.login(username: username, password: password);
  }

  @override
  Future<void> signOut() => _auth.logout();
}
