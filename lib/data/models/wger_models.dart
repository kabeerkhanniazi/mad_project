/// Freezed models for the parts of the wger API the app reads
/// (GET /exerciseinfo/). The same JSON is what the offline cache stores.
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'wger_models.freezed.dart';
part 'wger_models.g.dart';

/// One page of GET /exerciseinfo/.
@freezed
abstract class WgerPage with _$WgerPage {
  const factory WgerPage({@Default([]) List<WgerExerciseInfo> results}) =
      _WgerPage;

  factory WgerPage.fromJson(Map<String, dynamic> json) =>
      _$WgerPageFromJson(json);
}

/// One exercise with its translations, muscles, equipment and pictures.
@freezed
abstract class WgerExerciseInfo with _$WgerExerciseInfo {
  const factory WgerExerciseInfo({
    required int id,
    required WgerNamed category,
    @Default([]) List<WgerNamed> equipment,
    @Default([]) List<WgerMuscle> muscles,
    @JsonKey(name: 'muscles_secondary')
    @Default([])
    List<WgerMuscle> musclesSecondary,
    @Default([]) List<WgerTranslation> translations,
    @Default([]) List<WgerImage> images,
    WgerLicense? license,
    @JsonKey(name: 'license_author') String? licenseAuthor,
  }) = _WgerExerciseInfo;

  factory WgerExerciseInfo.fromJson(Map<String, dynamic> json) =>
      _$WgerExerciseInfoFromJson(json);
}

/// A category or a piece of equipment: only the name is used.
@freezed
abstract class WgerNamed with _$WgerNamed {
  const factory WgerNamed({required String name}) = _WgerNamed;

  factory WgerNamed.fromJson(Map<String, dynamic> json) =>
      _$WgerNamedFromJson(json);
}

/// A muscle has a Latin name and, usually, an English one.
@freezed
abstract class WgerMuscle with _$WgerMuscle {
  const factory WgerMuscle({
    required String name,
    @JsonKey(name: 'name_en') String? nameEn,
  }) = _WgerMuscle;

  factory WgerMuscle.fromJson(Map<String, dynamic> json) =>
      _$WgerMuscleFromJson(json);
}

/// The name and HTML description in one language.
@freezed
abstract class WgerTranslation with _$WgerTranslation {
  const factory WgerTranslation({
    required int language,
    required String name,
    String? description,
  }) = _WgerTranslation;

  factory WgerTranslation.fromJson(Map<String, dynamic> json) =>
      _$WgerTranslationFromJson(json);
}

@freezed
abstract class WgerImage with _$WgerImage {
  const factory WgerImage({
    required String image,
    @JsonKey(name: 'is_main') @Default(false) bool isMain,
  }) = _WgerImage;

  factory WgerImage.fromJson(Map<String, dynamic> json) =>
      _$WgerImageFromJson(json);
}

@freezed
abstract class WgerLicense with _$WgerLicense {
  const factory WgerLicense({@JsonKey(name: 'short_name') String? shortName}) =
      _WgerLicense;

  factory WgerLicense.fromJson(Map<String, dynamic> json) =>
      _$WgerLicenseFromJson(json);
}
