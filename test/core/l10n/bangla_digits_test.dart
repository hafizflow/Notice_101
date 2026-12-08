import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/l10n/bangla_digits.dart';

void main() {
  test('converts every ASCII digit and leaves other text alone', () {
    expect(toBanglaDigits('0123456789'), '০১২৩৪৫৬৭৮৯');
    expect(toBanglaDigits('3 ঘণ্টা আগে'), '৩ ঘণ্টা আগে');
    expect(toBanglaDigits('no digits'), 'no digits');
  });

  test('localizeDigits only converts for bn', () {
    expect(localizeDigits('12 min', 'en'), '12 min');
    expect(localizeDigits('12', 'bn'), '১২');
  });
}
