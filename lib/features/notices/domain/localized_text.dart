import 'package:freezed_annotation/freezed_annotation.dart';

part 'localized_text.freezed.dart';

/// A piece of text the server sends in both languages.
@freezed
abstract class LocalizedText with _$LocalizedText {
  const factory LocalizedText({required String en, required String bn}) =
      _LocalizedText;

  const LocalizedText._();

  /// Bangla when [languageCode] is `bn` (falls back to English if the Bangla
  /// text is blank), English otherwise.
  String resolve(String languageCode) =>
      languageCode == 'bn' && bn.trim().isNotEmpty ? bn : en;
}
