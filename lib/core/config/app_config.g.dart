// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AppConfigImpl _$$AppConfigImplFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      r'_$AppConfigImpl',
      json,
      ($checkedConvert) {
        final val = _$AppConfigImpl(
          cloudinaryCloudName: $checkedConvert(
              'cloudinaryCloudName', (v) => v as String? ?? 'dsok7zwnw'),
          cloudinaryImagePreset: $checkedConvert('cloudinaryImagePreset',
              (v) => v as String? ?? 'my_unsigned_preset'),
          cloudinaryVideoPreset: $checkedConvert('cloudinaryVideoPreset',
              (v) => v as String? ?? 'my_unsigned_preset'),
          weeklyResetKey: $checkedConvert(
              'weeklyResetKey', (v) => v as String? ?? 'last_week_reset'),
          miniGameCooldownKey: $checkedConvert('miniGameCooldownKey',
              (v) => v as String? ?? 'last_minigame_time'),
          quizCooldownKey: $checkedConvert(
              'quizCooldownKey', (v) => v as String? ?? 'last_quiz_time'),
          scannedCompetitorsKey: $checkedConvert('scannedCompetitorsKey',
              (v) => v as String? ?? 'scanned_competitors'),
          localStateKey: $checkedConvert(
              'localStateKey', (v) => v as String? ?? 'tesi_state_v1'),
        );
        return val;
      },
    );

Map<String, dynamic> _$$AppConfigImplToJson(_$AppConfigImpl instance) =>
    <String, dynamic>{
      'cloudinaryCloudName': instance.cloudinaryCloudName,
      'cloudinaryImagePreset': instance.cloudinaryImagePreset,
      'cloudinaryVideoPreset': instance.cloudinaryVideoPreset,
      'weeklyResetKey': instance.weeklyResetKey,
      'miniGameCooldownKey': instance.miniGameCooldownKey,
      'quizCooldownKey': instance.quizCooldownKey,
      'scannedCompetitorsKey': instance.scannedCompetitorsKey,
      'localStateKey': instance.localStateKey,
    };

_$FirebaseCollectionsImpl _$$FirebaseCollectionsImplFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      r'_$FirebaseCollectionsImpl',
      json,
      ($checkedConvert) {
        final val = _$FirebaseCollectionsImpl(
          users: $checkedConvert('users', (v) => v as String? ?? 'users'),
          quests: $checkedConvert('quests', (v) => v as String? ?? 'quests'),
        );
        return val;
      },
    );

Map<String, dynamic> _$$FirebaseCollectionsImplToJson(
        _$FirebaseCollectionsImpl instance) =>
    <String, dynamic>{
      'users': instance.users,
      'quests': instance.quests,
    };
