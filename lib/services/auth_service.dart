import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'appwrite_config.dart';

class AuthService {
  final Account _account = Account(AppwriteConfig.client);

  // Register
  Future<Session> createAccount(String email, String password, String name) async {
    try {
      await _account.create(
        userId: ID.unique(),
        email: email,
        password: password,
        name: name,
      );
      // login after register
      return await login(email, password);
    } catch (e) {
      rethrow;
    }
  }

  // Login
  Future<Session> login(String email, String password) async {
    try {
      return await _account.createEmailSession(email: email, password: password);
    } catch (e) {
      rethrow;
    }
  }

  // Get current user (returns User)
  Future<User?> getCurrentUser() async {
    try {
      return await _account.get();
    } catch (e) {
      // no session or error
      return null;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _account.deleteSession(sessionId: 'current');
    } catch (e) {
      rethrow;
    }
  }
}