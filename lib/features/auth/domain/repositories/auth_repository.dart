abstract class AuthRepository {
  Future<bool> isAuthenticated();
  Future<void> login(String email, String password);
  Future<void> register(String fullName, String email, String password);
  Future<void> logout();
  Stream<void> get onSessionExpired;
}
