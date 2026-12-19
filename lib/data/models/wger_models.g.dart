// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wger_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WgerPage _$WgerPageFromJson(Map<String, dynamic> json) => _WgerPage(
  results:
      (json['results'] as List<dynamic>?)
          ?.map((e) => WgerExerciseInfo.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$WgerPageToJson(_WgerPage instance) => <String, dynamic>{
  'results': instance.results.map((e) => e.toJson()).toList(),
};

_WgerExerciseInfo _$WgerExerciseInfoFromJson(Map<String, dynamic> json) =>
    _WgerExerciseInfo(
      id: (json['id'] as num).toInt(),
      category: WgerNamed.fromJson(json['category'] as Map<String, dynamic>),
      equipment:
          (json['equipment'] as List<dynamic>?)
              ?.map((e) => WgerNamed.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      muscles:
          (json['muscles'] as List<dynamic>?)
              ?.map((e) => WgerMuscle.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      musclesSecondary:
          (json['muscles_secondary'] as List<dynamic>?)
              ?.map((e) => WgerMuscle.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      translations:
          (json['translations'] as List<dynamic>?)
              ?.map((e) => WgerTranslation.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      images:
          (json['images'] as List<dynamic>?)
              ?.map((e) => WgerImage.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      license: json['license'] == null
          ? null
          : WgerLicense.fromJson(json['license'] as Map<String, dynamic>),
      licenseAuthor: json['license_author'] as String?,
    );

Map<String, dynamic> _$WgerExerciseInfoToJson(_WgerExerciseInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category': instance.category.toJson(),
      'equipment': instance.equipment.map((e) => e.toJson()).toList(),
      'muscles': instance.muscles.map((e) => e.toJson()).toList(),
      'muscles_secondary': instance.musclesSecondary
          .map((e) => e.toJson())
          .toList(),
      'translations': instance.translations.map((e) => e.toJson()).toList(),
      'images': instance.images.map((e) => e.toJson()).toList(),
      'license': instance.license?.toJson(),
      'license_author': instance.licenseAuthor,
    };

_WgerNamed _$WgerNamedFromJson(Map<String, dynamic> json) =>
    _WgerNamed(name: json['name'] as String);

Map<String, dynamic> _$WgerNamedToJson(_WgerNamed instance) =>
    <String, dynamic>{'name': instance.name};

_WgerMuscle _$WgerMuscleFromJson(Map<String, dynamic> json) => _WgerMuscle(
  name: json['name'] as String,
  nameEn: json['name_en'] as String?,
);

Map<String, dynamic> _$WgerMuscleToJson(_WgerMuscle instance) =>
    <String, dynamic>{'name': instance.name, 'name_en': instance.nameEn};

_WgerTranslation _$WgerTranslationFromJson(Map<String, dynamic> json) =>
    _WgerTranslation(
      language: (json['language'] as num).toInt(),
      name: json['name'] as String,
      description: json['description'] as String?,
    );

Map<String, dynamic> _$WgerTranslationToJson(_WgerTranslation instance) =>
    <String, dynamic>{
      'language': instance.language,
      'name': instance.name,
      'description': instance.description,
    };

_WgerImage _$WgerImageFromJson(Map<String, dynamic> json) => _WgerImage(
  image: json['image'] as String,
  isMain: json['is_main'] as bool? ?? false,
);

Map<String, dynamic> _$WgerImageToJson(_WgerImage instance) =>
    <String, dynamic>{'image': instance.image, 'is_main': instance.isMain};

_WgerLicense _$WgerLicenseFromJson(Map<String, dynamic> json) =>
    _WgerLicense(shortName: json['short_name'] as String?);

Map<String, dynamic> _$WgerLicenseToJson(_WgerLicense instance) =>
    <String, dynamic>{'short_name': instance.shortName};
