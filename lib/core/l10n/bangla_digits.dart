/// Converts ASCII digits to Bangla digits (০-৯).
///
/// easy_localization interpolates numbers as plain ASCII, so counts and times
/// would read "3 ঘণ্টা আগে" in Bangla. Every number shown to the user goes
/// through [localizeDigits].
String toBanglaDigits(String input) {
  const ascii0 = 0x30;
  const bangla0 = 0x09E6;
  final buffer = StringBuffer();
  for (final unit in input.runes) {
    if (unit >= ascii0 && unit <= ascii0 + 9) {
      buffer.writeCharCode(bangla0 + unit - ascii0);
    } else {
      buffer.writeCharCode(unit);
    }
  }
  return buffer.toString();
}

/// Returns [input] with Bangla digits when [languageCode] is `bn`, otherwise
/// unchanged.
String localizeDigits(String input, String languageCode) =>
    languageCode == 'bn' ? toBanglaDigits(input) : input;
