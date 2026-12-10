import 'package:flutter_test/flutter_test.dart';
import 'package:kmpndi_staff/features/auth/domain/phone/egyptian_mobile_phone.dart';

void main() {
  group('EgyptianMobilePhone.normalizeToInternationalOrNull', () {
    test('accepts every form of a valid number', () {
      for (final typed in [
        '1012345678',
        '01012345678',
        '201012345678',
        '+201012345678',
        '010 1234 5678',
        '010-1234-5678',
        '٠١٠١٢٣٤٥٦٧٨',
      ]) {
        expect(
          EgyptianMobilePhone.normalizeToInternationalOrNull(typed),
          '201012345678',
          reason: typed,
        );
      }
    });

    test('accepts the four mobile prefixes', () {
      for (final prefix in ['010', '011', '012', '015']) {
        expect(
          EgyptianMobilePhone.normalizeToInternationalOrNull(
              '${prefix}12345678'),
          '2$prefix${'12345678'}',
        );
      }
    });

    test('refuses numbers that are not Egyptian mobiles', () {
      for (final typed in [
        '',
        '0101234567',
        '010123456789',
        '01312345678',
        '0212345678',
        '441012345678',
        'abc',
      ]) {
        expect(
          EgyptianMobilePhone.normalizeToInternationalOrNull(typed),
          isNull,
          reason: typed,
        );
      }
    });
  });
}
