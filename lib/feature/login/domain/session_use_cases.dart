import 'session_repository.dart';

class SessionUseCases {
  const SessionUseCases(this._repository);
  final SessionRepository _repository;

  Future<void> signIn({required String username, required String password}) =>
      _repository.signIn(username: username, password: password);

  Future<void> signOut() => _repository.signOut();
}
