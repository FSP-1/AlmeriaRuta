import 'package:flutter_test/flutter_test.dart';
import 'package:almeriarutav02/core/constants/app_constants.dart';

void main() {
  group('AppConstants', () {
    test('defines the displayed app name', () {
      expect(AppConstants.appName, 'AlmeríaRuta');
    });
  });
}
