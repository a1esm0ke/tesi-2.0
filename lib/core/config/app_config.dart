import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_config.freezed.dart';
part 'app_config.g.dart';

@freezed
class AppConfig with _$AppConfig {
  const factory AppConfig({
    @Default('dsok7zwnw') String cloudinaryCloudName,
    @Default('my_unsigned_preset') String cloudinaryImagePreset,
    @Default('my_unsigned_preset') String cloudinaryVideoPreset,
    @Default('last_week_reset') String weeklyResetKey,
    @Default('last_minigame_time') String miniGameCooldownKey,
    @Default('last_quiz_time') String quizCooldownKey,
    @Default('scanned_competitors') String scannedCompetitorsKey,
    @Default('tesi_state_v1') String localStateKey,
  }) = _AppConfig;

  factory AppConfig.fromJson(Map<String, dynamic> json) =>
      _$AppConfigFromJson(json);
}

@freezed
class FirebaseCollections with _$FirebaseCollections {
  const factory FirebaseCollections({
    @Default('users') String users,
    @Default('quests') String quests,
  }) = _FirebaseCollections;

  factory FirebaseCollections.fromJson(Map<String, dynamic> json) =>
      _$FirebaseCollectionsFromJson(json);
}
