import 'package:flutter_test/flutter_test.dart';
import 'package:your_app/controllers/auth_controller.dart';

void main() {
  group('AuthController', () {
    late AuthController authController;

    setUp(() {
      authController = AuthController();
    });

    test('initial state is correct', () {
      expect(authController.isAuthenticated, false);
    });

    test('login method updates state correctly', () {
      authController.login('test@example.com', 'password');
      expect(authController.isAuthenticated, true);
    });

    test('logout method updates state correctly', () {
      authController.login('test@example.com', 'password');
      authController.logout();
      expect(authController.isAuthenticated, false);
    });
  });
}