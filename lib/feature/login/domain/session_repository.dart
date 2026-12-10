abstract interface class SessionRepository {
  Future<void> signIn({required String username, required String password});
  Future<void> signOut();
}
