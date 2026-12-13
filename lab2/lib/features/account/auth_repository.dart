/// Sign-in: credentials in, a token out. The token goes straight to
/// SecureStore — no screen and no other repository ever holds it.
abstract interface class AuthRepository {
  /// Throws BadRequestException(400, "Invalid credentials") on a wrong pair.
  Future<String> signIn({required String username, required String password});
}
