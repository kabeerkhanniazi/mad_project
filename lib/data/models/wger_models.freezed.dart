// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wger_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WgerPage {

 List<WgerExerciseInfo> get results;
/// Create a copy of WgerPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WgerPageCopyWith<WgerPage> get copyWith => _$WgerPageCopyWithImpl<WgerPage>(this as WgerPage, _$identity);

  /// Serializes this WgerPage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WgerPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WgerPage&&const DeepCollectionEquality().equals(other.results, _this.results));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WgerPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.results));
}

@override
String toString() {
  final _this = this as WgerPage;
  return 'WgerPage(results: ${_this.results})';
}


}

/// @nodoc
abstract mixin class $WgerPageCopyWith<$Res>  {
  factory $WgerPageCopyWith(WgerPage value, $Res Function(WgerPage) _then) = _$WgerPageCopyWithImpl;
@useResult
$Res call({
 List<WgerExerciseInfo> results
});




}
/// @nodoc
class _$WgerPageCopyWithImpl<$Res>
    implements $WgerPageCopyWith<$Res> {
  _$WgerPageCopyWithImpl(this._self, this._then);

  final WgerPage _self;
  final $Res Function(WgerPage) _then;

/// Create a copy of WgerPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? results = null,}) {
  return _then(WgerPage(
results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as List<WgerExerciseInfo>,
  ));
}

}


/// Adds pattern-matching-related methods to [WgerPage].
extension WgerPagePatterns on WgerPage {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WgerPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WgerPage() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WgerPage value)  $default,){
final _that = this;
switch (_that) {
case _WgerPage():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WgerPage value)?  $default,){
final _that = this;
switch (_that) {
case _WgerPage() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<WgerExerciseInfo> results)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WgerPage() when $default != null:
return $default(_that.results);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<WgerExerciseInfo> results)  $default,) {final _that = this;
switch (_that) {
case _WgerPage():
return $default(_that.results);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<WgerExerciseInfo> results)?  $default,) {final _that = this;
switch (_that) {
case _WgerPage() when $default != null:
return $default(_that.results);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WgerPage implements WgerPage {
  const _WgerPage({ List<WgerExerciseInfo> results = const []}): _results = results;
  factory _WgerPage.fromJson(Map<String, dynamic> json) => _$WgerPageFromJson(json);

 final  List<WgerExerciseInfo> _results;
@override@JsonKey() List<WgerExerciseInfo> get results {
  if (_results is EqualUnmodifiableListView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_results);
}


/// Create a copy of WgerPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WgerPageCopyWith<_WgerPage> get copyWith => __$WgerPageCopyWithImpl<_WgerPage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WgerPageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WgerPage&&const DeepCollectionEquality().equals(other.results, _results));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_results));
}

@override
String toString() {
    return 'WgerPage(results: $results)';
}


}

/// @nodoc
abstract mixin class _$WgerPageCopyWith<$Res> implements $WgerPageCopyWith<$Res> {
  factory _$WgerPageCopyWith(_WgerPage value, $Res Function(_WgerPage) _then) = __$WgerPageCopyWithImpl;
@override @useResult
$Res call({
 List<WgerExerciseInfo> results
});




}
/// @nodoc
class __$WgerPageCopyWithImpl<$Res>
    implements _$WgerPageCopyWith<$Res> {
  __$WgerPageCopyWithImpl(this._self, this._then);

  final _WgerPage _self;
  final $Res Function(_WgerPage) _then;

/// Create a copy of WgerPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? results = null,}) {
  return _then(_WgerPage(
results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as List<WgerExerciseInfo>,
  ));
}


}


/// @nodoc
mixin _$WgerExerciseInfo {

 int get id; WgerNamed get category; List<WgerNamed> get equipment; List<WgerMuscle> get muscles;@JsonKey(name: 'muscles_secondary') List<WgerMuscle> get musclesSecondary; List<WgerTranslation> get translations; List<WgerImage> get images; WgerLicense? get license;@JsonKey(name: 'license_author') String? get licenseAuthor;
/// Create a copy of WgerExerciseInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WgerExerciseInfoCopyWith<WgerExerciseInfo> get copyWith => _$WgerExerciseInfoCopyWithImpl<WgerExerciseInfo>(this as WgerExerciseInfo, _$identity);

  /// Serializes this WgerExerciseInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WgerExerciseInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WgerExerciseInfo&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.category, _this.category) || other.category == _this.category)&&const DeepCollectionEquality().equals(other.equipment, _this.equipment)&&const DeepCollectionEquality().equals(other.muscles, _this.muscles)&&const DeepCollectionEquality().equals(other.musclesSecondary, _this.musclesSecondary)&&const DeepCollectionEquality().equals(other.translations, _this.translations)&&const DeepCollectionEquality().equals(other.images, _this.images)&&(identical(other.license, _this.license) || other.license == _this.license)&&(identical(other.licenseAuthor, _this.licenseAuthor) || other.licenseAuthor == _this.licenseAuthor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WgerExerciseInfo;
  return Object.hash(runtimeType,_this.id,_this.category,const DeepCollectionEquality().hash(_this.equipment),const DeepCollectionEquality().hash(_this.muscles),const DeepCollectionEquality().hash(_this.musclesSecondary),const DeepCollectionEquality().hash(_this.translations),const DeepCollectionEquality().hash(_this.images),_this.license,_this.licenseAuthor);
}

@override
String toString() {
  final _this = this as WgerExerciseInfo;
  return 'WgerExerciseInfo(id: ${_this.id}, category: ${_this.category}, equipment: ${_this.equipment}, muscles: ${_this.muscles}, musclesSecondary: ${_this.musclesSecondary}, translations: ${_this.translations}, images: ${_this.images}, license: ${_this.license}, licenseAuthor: ${_this.licenseAuthor})';
}


}

/// @nodoc
abstract mixin class $WgerExerciseInfoCopyWith<$Res>  {
  factory $WgerExerciseInfoCopyWith(WgerExerciseInfo value, $Res Function(WgerExerciseInfo) _then) = _$WgerExerciseInfoCopyWithImpl;
@useResult
$Res call({
 int id, WgerNamed category, List<WgerNamed> equipment, List<WgerMuscle> muscles,@JsonKey(name: 'muscles_secondary') List<WgerMuscle> musclesSecondary, List<WgerTranslation> translations, List<WgerImage> images, WgerLicense? license,@JsonKey(name: 'license_author') String? licenseAuthor
});


$WgerNamedCopyWith<$Res> get category;$WgerLicenseCopyWith<$Res>? get license;

}
/// @nodoc
class _$WgerExerciseInfoCopyWithImpl<$Res>
    implements $WgerExerciseInfoCopyWith<$Res> {
  _$WgerExerciseInfoCopyWithImpl(this._self, this._then);

  final WgerExerciseInfo _self;
  final $Res Function(WgerExerciseInfo) _then;

/// Create a copy of WgerExerciseInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? category = null,Object? equipment = null,Object? muscles = null,Object? musclesSecondary = null,Object? translations = null,Object? images = null,Object? license = freezed,Object? licenseAuthor = freezed,}) {
  return _then(WgerExerciseInfo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as WgerNamed,equipment: null == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as List<WgerNamed>,muscles: null == muscles ? _self.muscles : muscles // ignore: cast_nullable_to_non_nullable
as List<WgerMuscle>,musclesSecondary: null == musclesSecondary ? _self.musclesSecondary : musclesSecondary // ignore: cast_nullable_to_non_nullable
as List<WgerMuscle>,translations: null == translations ? _self.translations : translations // ignore: cast_nullable_to_non_nullable
as List<WgerTranslation>,images: null == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as List<WgerImage>,license: freezed == license ? _self.license : license // ignore: cast_nullable_to_non_nullable
as WgerLicense?,licenseAuthor: freezed == licenseAuthor ? _self.licenseAuthor : licenseAuthor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of WgerExerciseInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WgerNamedCopyWith<$Res> get category {
  
  return $WgerNamedCopyWith<$Res>(_self.category, (value) {
    return _then(_self.copyWith(category: value));
  });
}/// Create a copy of WgerExerciseInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WgerLicenseCopyWith<$Res>? get license {
    if (_self.license == null) {
    return null;
  }

  return $WgerLicenseCopyWith<$Res>(_self.license!, (value) {
    return _then(_self.copyWith(license: value));
  });
}
}


/// Adds pattern-matching-related methods to [WgerExerciseInfo].
extension WgerExerciseInfoPatterns on WgerExerciseInfo {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WgerExerciseInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WgerExerciseInfo() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WgerExerciseInfo value)  $default,){
final _that = this;
switch (_that) {
case _WgerExerciseInfo():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WgerExerciseInfo value)?  $default,){
final _that = this;
switch (_that) {
case _WgerExerciseInfo() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  WgerNamed category,  List<WgerNamed> equipment,  List<WgerMuscle> muscles, @JsonKey(name: 'muscles_secondary')  List<WgerMuscle> musclesSecondary,  List<WgerTranslation> translations,  List<WgerImage> images,  WgerLicense? license, @JsonKey(name: 'license_author')  String? licenseAuthor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WgerExerciseInfo() when $default != null:
return $default(_that.id,_that.category,_that.equipment,_that.muscles,_that.musclesSecondary,_that.translations,_that.images,_that.license,_that.licenseAuthor);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  WgerNamed category,  List<WgerNamed> equipment,  List<WgerMuscle> muscles, @JsonKey(name: 'muscles_secondary')  List<WgerMuscle> musclesSecondary,  List<WgerTranslation> translations,  List<WgerImage> images,  WgerLicense? license, @JsonKey(name: 'license_author')  String? licenseAuthor)  $default,) {final _that = this;
switch (_that) {
case _WgerExerciseInfo():
return $default(_that.id,_that.category,_that.equipment,_that.muscles,_that.musclesSecondary,_that.translations,_that.images,_that.license,_that.licenseAuthor);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  WgerNamed category,  List<WgerNamed> equipment,  List<WgerMuscle> muscles, @JsonKey(name: 'muscles_secondary')  List<WgerMuscle> musclesSecondary,  List<WgerTranslation> translations,  List<WgerImage> images,  WgerLicense? license, @JsonKey(name: 'license_author')  String? licenseAuthor)?  $default,) {final _that = this;
switch (_that) {
case _WgerExerciseInfo() when $default != null:
return $default(_that.id,_that.category,_that.equipment,_that.muscles,_that.musclesSecondary,_that.translations,_that.images,_that.license,_that.licenseAuthor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WgerExerciseInfo implements WgerExerciseInfo {
  const _WgerExerciseInfo({required this.id, required this.category,  List<WgerNamed> equipment = const [],  List<WgerMuscle> muscles = const [], @JsonKey(name: 'muscles_secondary')  List<WgerMuscle> musclesSecondary = const [],  List<WgerTranslation> translations = const [],  List<WgerImage> images = const [], this.license, @JsonKey(name: 'license_author') this.licenseAuthor}): _equipment = equipment,_muscles = muscles,_musclesSecondary = musclesSecondary,_translations = translations,_images = images;
  factory _WgerExerciseInfo.fromJson(Map<String, dynamic> json) => _$WgerExerciseInfoFromJson(json);

@override final  int id;
@override final  WgerNamed category;
 final  List<WgerNamed> _equipment;
@override@JsonKey() List<WgerNamed> get equipment {
  if (_equipment is EqualUnmodifiableListView) return _equipment;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_equipment);
}

 final  List<WgerMuscle> _muscles;
@override@JsonKey() List<WgerMuscle> get muscles {
  if (_muscles is EqualUnmodifiableListView) return _muscles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_muscles);
}

 final  List<WgerMuscle> _musclesSecondary;
@override@JsonKey(name: 'muscles_secondary') List<WgerMuscle> get musclesSecondary {
  if (_musclesSecondary is EqualUnmodifiableListView) return _musclesSecondary;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_musclesSecondary);
}

 final  List<WgerTranslation> _translations;
@override@JsonKey() List<WgerTranslation> get translations {
  if (_translations is EqualUnmodifiableListView) return _translations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_translations);
}

 final  List<WgerImage> _images;
@override@JsonKey() List<WgerImage> get images {
  if (_images is EqualUnmodifiableListView) return _images;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_images);
}

@override final  WgerLicense? license;
@override@JsonKey(name: 'license_author') final  String? licenseAuthor;

/// Create a copy of WgerExerciseInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WgerExerciseInfoCopyWith<_WgerExerciseInfo> get copyWith => __$WgerExerciseInfoCopyWithImpl<_WgerExerciseInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WgerExerciseInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WgerExerciseInfo&&(identical(other.id, id) || other.id == id)&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other.equipment, _equipment)&&const DeepCollectionEquality().equals(other.muscles, _muscles)&&const DeepCollectionEquality().equals(other.musclesSecondary, _musclesSecondary)&&const DeepCollectionEquality().equals(other.translations, _translations)&&const DeepCollectionEquality().equals(other.images, _images)&&(identical(other.license, license) || other.license == license)&&(identical(other.licenseAuthor, licenseAuthor) || other.licenseAuthor == licenseAuthor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,category,const DeepCollectionEquality().hash(_equipment),const DeepCollectionEquality().hash(_muscles),const DeepCollectionEquality().hash(_musclesSecondary),const DeepCollectionEquality().hash(_translations),const DeepCollectionEquality().hash(_images),license,licenseAuthor);
}

@override
String toString() {
    return 'WgerExerciseInfo(id: $id, category: $category, equipment: $equipment, muscles: $muscles, musclesSecondary: $musclesSecondary, translations: $translations, images: $images, license: $license, licenseAuthor: $licenseAuthor)';
}


}

/// @nodoc
abstract mixin class _$WgerExerciseInfoCopyWith<$Res> implements $WgerExerciseInfoCopyWith<$Res> {
  factory _$WgerExerciseInfoCopyWith(_WgerExerciseInfo value, $Res Function(_WgerExerciseInfo) _then) = __$WgerExerciseInfoCopyWithImpl;
@override @useResult
$Res call({
 int id, WgerNamed category, List<WgerNamed> equipment, List<WgerMuscle> muscles,@JsonKey(name: 'muscles_secondary') List<WgerMuscle> musclesSecondary, List<WgerTranslation> translations, List<WgerImage> images, WgerLicense? license,@JsonKey(name: 'license_author') String? licenseAuthor
});


@override $WgerNamedCopyWith<$Res> get category;@override $WgerLicenseCopyWith<$Res>? get license;

}
/// @nodoc
class __$WgerExerciseInfoCopyWithImpl<$Res>
    implements _$WgerExerciseInfoCopyWith<$Res> {
  __$WgerExerciseInfoCopyWithImpl(this._self, this._then);

  final _WgerExerciseInfo _self;
  final $Res Function(_WgerExerciseInfo) _then;

/// Create a copy of WgerExerciseInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? category = null,Object? equipment = null,Object? muscles = null,Object? musclesSecondary = null,Object? translations = null,Object? images = null,Object? license = freezed,Object? licenseAuthor = freezed,}) {
  return _then(_WgerExerciseInfo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as WgerNamed,equipment: null == equipment ? _self._equipment : equipment // ignore: cast_nullable_to_non_nullable
as List<WgerNamed>,muscles: null == muscles ? _self._muscles : muscles // ignore: cast_nullable_to_non_nullable
as List<WgerMuscle>,musclesSecondary: null == musclesSecondary ? _self._musclesSecondary : musclesSecondary // ignore: cast_nullable_to_non_nullable
as List<WgerMuscle>,translations: null == translations ? _self._translations : translations // ignore: cast_nullable_to_non_nullable
as List<WgerTranslation>,images: null == images ? _self._images : images // ignore: cast_nullable_to_non_nullable
as List<WgerImage>,license: freezed == license ? _self.license : license // ignore: cast_nullable_to_non_nullable
as WgerLicense?,licenseAuthor: freezed == licenseAuthor ? _self.licenseAuthor : licenseAuthor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of WgerExerciseInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WgerNamedCopyWith<$Res> get category {
  
  return $WgerNamedCopyWith<$Res>(_self.category, (value) {
    return _then(_self.copyWith(category: value));
  });
}/// Create a copy of WgerExerciseInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WgerLicenseCopyWith<$Res>? get license {
    if (_self.license == null) {
    return null;
  }

  return $WgerLicenseCopyWith<$Res>(_self.license!, (value) {
    return _then(_self.copyWith(license: value));
  });
}
}


/// @nodoc
mixin _$WgerNamed {

 String get name;
/// Create a copy of WgerNamed
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WgerNamedCopyWith<WgerNamed> get copyWith => _$WgerNamedCopyWithImpl<WgerNamed>(this as WgerNamed, _$identity);

  /// Serializes this WgerNamed to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WgerNamed;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WgerNamed&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WgerNamed;
  return Object.hash(runtimeType,_this.name);
}

@override
String toString() {
  final _this = this as WgerNamed;
  return 'WgerNamed(name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $WgerNamedCopyWith<$Res>  {
  factory $WgerNamedCopyWith(WgerNamed value, $Res Function(WgerNamed) _then) = _$WgerNamedCopyWithImpl;
@useResult
$Res call({
 String name
});




}
/// @nodoc
class _$WgerNamedCopyWithImpl<$Res>
    implements $WgerNamedCopyWith<$Res> {
  _$WgerNamedCopyWithImpl(this._self, this._then);

  final WgerNamed _self;
  final $Res Function(WgerNamed) _then;

/// Create a copy of WgerNamed
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,}) {
  return _then(WgerNamed(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [WgerNamed].
extension WgerNamedPatterns on WgerNamed {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WgerNamed value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WgerNamed() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WgerNamed value)  $default,){
final _that = this;
switch (_that) {
case _WgerNamed():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WgerNamed value)?  $default,){
final _that = this;
switch (_that) {
case _WgerNamed() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WgerNamed() when $default != null:
return $default(_that.name);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name)  $default,) {final _that = this;
switch (_that) {
case _WgerNamed():
return $default(_that.name);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name)?  $default,) {final _that = this;
switch (_that) {
case _WgerNamed() when $default != null:
return $default(_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WgerNamed implements WgerNamed {
  const _WgerNamed({required this.name});
  factory _WgerNamed.fromJson(Map<String, dynamic> json) => _$WgerNamedFromJson(json);

@override final  String name;

/// Create a copy of WgerNamed
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WgerNamedCopyWith<_WgerNamed> get copyWith => __$WgerNamedCopyWithImpl<_WgerNamed>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WgerNamedToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WgerNamed&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name);
}

@override
String toString() {
    return 'WgerNamed(name: $name)';
}


}

/// @nodoc
abstract mixin class _$WgerNamedCopyWith<$Res> implements $WgerNamedCopyWith<$Res> {
  factory _$WgerNamedCopyWith(_WgerNamed value, $Res Function(_WgerNamed) _then) = __$WgerNamedCopyWithImpl;
@override @useResult
$Res call({
 String name
});




}
/// @nodoc
class __$WgerNamedCopyWithImpl<$Res>
    implements _$WgerNamedCopyWith<$Res> {
  __$WgerNamedCopyWithImpl(this._self, this._then);

  final _WgerNamed _self;
  final $Res Function(_WgerNamed) _then;

/// Create a copy of WgerNamed
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,}) {
  return _then(_WgerNamed(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$WgerMuscle {

 String get name;@JsonKey(name: 'name_en') String? get nameEn;
/// Create a copy of WgerMuscle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WgerMuscleCopyWith<WgerMuscle> get copyWith => _$WgerMuscleCopyWithImpl<WgerMuscle>(this as WgerMuscle, _$identity);

  /// Serializes this WgerMuscle to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WgerMuscle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WgerMuscle&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.nameEn, _this.nameEn) || other.nameEn == _this.nameEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WgerMuscle;
  return Object.hash(runtimeType,_this.name,_this.nameEn);
}

@override
String toString() {
  final _this = this as WgerMuscle;
  return 'WgerMuscle(name: ${_this.name}, nameEn: ${_this.nameEn})';
}


}

/// @nodoc
abstract mixin class $WgerMuscleCopyWith<$Res>  {
  factory $WgerMuscleCopyWith(WgerMuscle value, $Res Function(WgerMuscle) _then) = _$WgerMuscleCopyWithImpl;
@useResult
$Res call({
 String name,@JsonKey(name: 'name_en') String? nameEn
});




}
/// @nodoc
class _$WgerMuscleCopyWithImpl<$Res>
    implements $WgerMuscleCopyWith<$Res> {
  _$WgerMuscleCopyWithImpl(this._self, this._then);

  final WgerMuscle _self;
  final $Res Function(WgerMuscle) _then;

/// Create a copy of WgerMuscle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? nameEn = freezed,}) {
  return _then(WgerMuscle(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameEn: freezed == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WgerMuscle].
extension WgerMusclePatterns on WgerMuscle {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WgerMuscle value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WgerMuscle() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WgerMuscle value)  $default,){
final _that = this;
switch (_that) {
case _WgerMuscle():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WgerMuscle value)?  $default,){
final _that = this;
switch (_that) {
case _WgerMuscle() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name, @JsonKey(name: 'name_en')  String? nameEn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WgerMuscle() when $default != null:
return $default(_that.name,_that.nameEn);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name, @JsonKey(name: 'name_en')  String? nameEn)  $default,) {final _that = this;
switch (_that) {
case _WgerMuscle():
return $default(_that.name,_that.nameEn);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name, @JsonKey(name: 'name_en')  String? nameEn)?  $default,) {final _that = this;
switch (_that) {
case _WgerMuscle() when $default != null:
return $default(_that.name,_that.nameEn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WgerMuscle implements WgerMuscle {
  const _WgerMuscle({required this.name, @JsonKey(name: 'name_en') this.nameEn});
  factory _WgerMuscle.fromJson(Map<String, dynamic> json) => _$WgerMuscleFromJson(json);

@override final  String name;
@override@JsonKey(name: 'name_en') final  String? nameEn;

/// Create a copy of WgerMuscle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WgerMuscleCopyWith<_WgerMuscle> get copyWith => __$WgerMuscleCopyWithImpl<_WgerMuscle>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WgerMuscleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WgerMuscle&&(identical(other.name, name) || other.name == name)&&(identical(other.nameEn, nameEn) || other.nameEn == nameEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,nameEn);
}

@override
String toString() {
    return 'WgerMuscle(name: $name, nameEn: $nameEn)';
}


}

/// @nodoc
abstract mixin class _$WgerMuscleCopyWith<$Res> implements $WgerMuscleCopyWith<$Res> {
  factory _$WgerMuscleCopyWith(_WgerMuscle value, $Res Function(_WgerMuscle) _then) = __$WgerMuscleCopyWithImpl;
@override @useResult
$Res call({
 String name,@JsonKey(name: 'name_en') String? nameEn
});




}
/// @nodoc
class __$WgerMuscleCopyWithImpl<$Res>
    implements _$WgerMuscleCopyWith<$Res> {
  __$WgerMuscleCopyWithImpl(this._self, this._then);

  final _WgerMuscle _self;
  final $Res Function(_WgerMuscle) _then;

/// Create a copy of WgerMuscle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? nameEn = freezed,}) {
  return _then(_WgerMuscle(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameEn: freezed == nameEn ? _self.nameEn : nameEn // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$WgerTranslation {

 int get language; String get name; String? get description;
/// Create a copy of WgerTranslation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WgerTranslationCopyWith<WgerTranslation> get copyWith => _$WgerTranslationCopyWithImpl<WgerTranslation>(this as WgerTranslation, _$identity);

  /// Serializes this WgerTranslation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WgerTranslation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WgerTranslation&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WgerTranslation;
  return Object.hash(runtimeType,_this.language,_this.name,_this.description);
}

@override
String toString() {
  final _this = this as WgerTranslation;
  return 'WgerTranslation(language: ${_this.language}, name: ${_this.name}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $WgerTranslationCopyWith<$Res>  {
  factory $WgerTranslationCopyWith(WgerTranslation value, $Res Function(WgerTranslation) _then) = _$WgerTranslationCopyWithImpl;
@useResult
$Res call({
 int language, String name, String? description
});




}
/// @nodoc
class _$WgerTranslationCopyWithImpl<$Res>
    implements $WgerTranslationCopyWith<$Res> {
  _$WgerTranslationCopyWithImpl(this._self, this._then);

  final WgerTranslation _self;
  final $Res Function(WgerTranslation) _then;

/// Create a copy of WgerTranslation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? language = null,Object? name = null,Object? description = freezed,}) {
  return _then(WgerTranslation(
language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WgerTranslation].
extension WgerTranslationPatterns on WgerTranslation {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WgerTranslation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WgerTranslation() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WgerTranslation value)  $default,){
final _that = this;
switch (_that) {
case _WgerTranslation():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WgerTranslation value)?  $default,){
final _that = this;
switch (_that) {
case _WgerTranslation() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int language,  String name,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WgerTranslation() when $default != null:
return $default(_that.language,_that.name,_that.description);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int language,  String name,  String? description)  $default,) {final _that = this;
switch (_that) {
case _WgerTranslation():
return $default(_that.language,_that.name,_that.description);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int language,  String name,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _WgerTranslation() when $default != null:
return $default(_that.language,_that.name,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WgerTranslation implements WgerTranslation {
  const _WgerTranslation({required this.language, required this.name, this.description});
  factory _WgerTranslation.fromJson(Map<String, dynamic> json) => _$WgerTranslationFromJson(json);

@override final  int language;
@override final  String name;
@override final  String? description;

/// Create a copy of WgerTranslation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WgerTranslationCopyWith<_WgerTranslation> get copyWith => __$WgerTranslationCopyWithImpl<_WgerTranslation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WgerTranslationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WgerTranslation&&(identical(other.language, language) || other.language == language)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,language,name,description);
}

@override
String toString() {
    return 'WgerTranslation(language: $language, name: $name, description: $description)';
}


}

/// @nodoc
abstract mixin class _$WgerTranslationCopyWith<$Res> implements $WgerTranslationCopyWith<$Res> {
  factory _$WgerTranslationCopyWith(_WgerTranslation value, $Res Function(_WgerTranslation) _then) = __$WgerTranslationCopyWithImpl;
@override @useResult
$Res call({
 int language, String name, String? description
});




}
/// @nodoc
class __$WgerTranslationCopyWithImpl<$Res>
    implements _$WgerTranslationCopyWith<$Res> {
  __$WgerTranslationCopyWithImpl(this._self, this._then);

  final _WgerTranslation _self;
  final $Res Function(_WgerTranslation) _then;

/// Create a copy of WgerTranslation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? language = null,Object? name = null,Object? description = freezed,}) {
  return _then(_WgerTranslation(
language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$WgerImage {

 String get image;@JsonKey(name: 'is_main') bool get isMain;
/// Create a copy of WgerImage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WgerImageCopyWith<WgerImage> get copyWith => _$WgerImageCopyWithImpl<WgerImage>(this as WgerImage, _$identity);

  /// Serializes this WgerImage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WgerImage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WgerImage&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.isMain, _this.isMain) || other.isMain == _this.isMain));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WgerImage;
  return Object.hash(runtimeType,_this.image,_this.isMain);
}

@override
String toString() {
  final _this = this as WgerImage;
  return 'WgerImage(image: ${_this.image}, isMain: ${_this.isMain})';
}


}

/// @nodoc
abstract mixin class $WgerImageCopyWith<$Res>  {
  factory $WgerImageCopyWith(WgerImage value, $Res Function(WgerImage) _then) = _$WgerImageCopyWithImpl;
@useResult
$Res call({
 String image,@JsonKey(name: 'is_main') bool isMain
});




}
/// @nodoc
class _$WgerImageCopyWithImpl<$Res>
    implements $WgerImageCopyWith<$Res> {
  _$WgerImageCopyWithImpl(this._self, this._then);

  final WgerImage _self;
  final $Res Function(WgerImage) _then;

/// Create a copy of WgerImage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? image = null,Object? isMain = null,}) {
  return _then(WgerImage(
image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String,isMain: null == isMain ? _self.isMain : isMain // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [WgerImage].
extension WgerImagePatterns on WgerImage {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WgerImage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WgerImage() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WgerImage value)  $default,){
final _that = this;
switch (_that) {
case _WgerImage():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WgerImage value)?  $default,){
final _that = this;
switch (_that) {
case _WgerImage() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String image, @JsonKey(name: 'is_main')  bool isMain)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WgerImage() when $default != null:
return $default(_that.image,_that.isMain);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String image, @JsonKey(name: 'is_main')  bool isMain)  $default,) {final _that = this;
switch (_that) {
case _WgerImage():
return $default(_that.image,_that.isMain);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String image, @JsonKey(name: 'is_main')  bool isMain)?  $default,) {final _that = this;
switch (_that) {
case _WgerImage() when $default != null:
return $default(_that.image,_that.isMain);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WgerImage implements WgerImage {
  const _WgerImage({required this.image, @JsonKey(name: 'is_main') this.isMain = false});
  factory _WgerImage.fromJson(Map<String, dynamic> json) => _$WgerImageFromJson(json);

@override final  String image;
@override@JsonKey(name: 'is_main') final  bool isMain;

/// Create a copy of WgerImage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WgerImageCopyWith<_WgerImage> get copyWith => __$WgerImageCopyWithImpl<_WgerImage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WgerImageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WgerImage&&(identical(other.image, image) || other.image == image)&&(identical(other.isMain, isMain) || other.isMain == isMain));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,image,isMain);
}

@override
String toString() {
    return 'WgerImage(image: $image, isMain: $isMain)';
}


}

/// @nodoc
abstract mixin class _$WgerImageCopyWith<$Res> implements $WgerImageCopyWith<$Res> {
  factory _$WgerImageCopyWith(_WgerImage value, $Res Function(_WgerImage) _then) = __$WgerImageCopyWithImpl;
@override @useResult
$Res call({
 String image,@JsonKey(name: 'is_main') bool isMain
});




}
/// @nodoc
class __$WgerImageCopyWithImpl<$Res>
    implements _$WgerImageCopyWith<$Res> {
  __$WgerImageCopyWithImpl(this._self, this._then);

  final _WgerImage _self;
  final $Res Function(_WgerImage) _then;

/// Create a copy of WgerImage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? image = null,Object? isMain = null,}) {
  return _then(_WgerImage(
image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String,isMain: null == isMain ? _self.isMain : isMain // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$WgerLicense {

@JsonKey(name: 'short_name') String? get shortName;
/// Create a copy of WgerLicense
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WgerLicenseCopyWith<WgerLicense> get copyWith => _$WgerLicenseCopyWithImpl<WgerLicense>(this as WgerLicense, _$identity);

  /// Serializes this WgerLicense to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WgerLicense;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WgerLicense&&(identical(other.shortName, _this.shortName) || other.shortName == _this.shortName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WgerLicense;
  return Object.hash(runtimeType,_this.shortName);
}

@override
String toString() {
  final _this = this as WgerLicense;
  return 'WgerLicense(shortName: ${_this.shortName})';
}


}

/// @nodoc
abstract mixin class $WgerLicenseCopyWith<$Res>  {
  factory $WgerLicenseCopyWith(WgerLicense value, $Res Function(WgerLicense) _then) = _$WgerLicenseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'short_name') String? shortName
});




}
/// @nodoc
class _$WgerLicenseCopyWithImpl<$Res>
    implements $WgerLicenseCopyWith<$Res> {
  _$WgerLicenseCopyWithImpl(this._self, this._then);

  final WgerLicense _self;
  final $Res Function(WgerLicense) _then;

/// Create a copy of WgerLicense
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? shortName = freezed,}) {
  return _then(WgerLicense(
shortName: freezed == shortName ? _self.shortName : shortName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WgerLicense].
extension WgerLicensePatterns on WgerLicense {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WgerLicense value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WgerLicense() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WgerLicense value)  $default,){
final _that = this;
switch (_that) {
case _WgerLicense():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WgerLicense value)?  $default,){
final _that = this;
switch (_that) {
case _WgerLicense() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'short_name')  String? shortName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WgerLicense() when $default != null:
return $default(_that.shortName);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'short_name')  String? shortName)  $default,) {final _that = this;
switch (_that) {
case _WgerLicense():
return $default(_that.shortName);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'short_name')  String? shortName)?  $default,) {final _that = this;
switch (_that) {
case _WgerLicense() when $default != null:
return $default(_that.shortName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WgerLicense implements WgerLicense {
  const _WgerLicense({@JsonKey(name: 'short_name') this.shortName});
  factory _WgerLicense.fromJson(Map<String, dynamic> json) => _$WgerLicenseFromJson(json);

@override@JsonKey(name: 'short_name') final  String? shortName;

/// Create a copy of WgerLicense
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WgerLicenseCopyWith<_WgerLicense> get copyWith => __$WgerLicenseCopyWithImpl<_WgerLicense>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WgerLicenseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WgerLicense&&(identical(other.shortName, shortName) || other.shortName == shortName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,shortName);
}

@override
String toString() {
    return 'WgerLicense(shortName: $shortName)';
}


}

/// @nodoc
abstract mixin class _$WgerLicenseCopyWith<$Res> implements $WgerLicenseCopyWith<$Res> {
  factory _$WgerLicenseCopyWith(_WgerLicense value, $Res Function(_WgerLicense) _then) = __$WgerLicenseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'short_name') String? shortName
});




}
/// @nodoc
class __$WgerLicenseCopyWithImpl<$Res>
    implements _$WgerLicenseCopyWith<$Res> {
  __$WgerLicenseCopyWithImpl(this._self, this._then);

  final _WgerLicense _self;
  final $Res Function(_WgerLicense) _then;

/// Create a copy of WgerLicense
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? shortName = freezed,}) {
  return _then(_WgerLicense(
shortName: freezed == shortName ? _self.shortName : shortName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
