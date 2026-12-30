import 'package:flutter_test/flutter_test.dart';
import 'package:libraryhub/core/routing/routes.dart';

void main() {
  test('authentication routes are customer-only and distinct', () {
    expect(Routes.onBoardingScreen, '/onBoardingScreen');
    expect(Routes.loginScreen, '/loginScreen');
    expect(Routes.signUpScreen, '/signUpScreen');
    expect(Routes.otpScreen, '/otpScreen');
    expect(Routes.customerHomeScreen, '/customerHomeScreen');
  });
}
