// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserProfileImpl _$$UserProfileImplFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      r'_$UserProfileImpl',
      json,
      ($checkedConvert) {
        final val = _$UserProfileImpl(
          userId: $checkedConvert('userId', (v) => v as String? ?? ''),
          playerName: $checkedConvert('playerName', (v) => v as String? ?? ''),
          profileImageUrl:
              $checkedConvert('profileImageUrl', (v) => v as String? ?? ''),
          nicknameSet:
              $checkedConvert('nicknameSet', (v) => v as bool? ?? false),
          totalScore:
              $checkedConvert('totalScore', (v) => (v as num?)?.toInt() ?? 0),
          weeklyQuestScore: $checkedConvert(
              'weeklyQuestScore', (v) => (v as num?)?.toInt() ?? 0),
          statsScore:
              $checkedConvert('statsScore', (v) => (v as num?)?.toInt() ?? 0),
          height:
              $checkedConvert('height', (v) => (v as num?)?.toDouble() ?? 0.0),
          weight:
              $checkedConvert('weight', (v) => (v as num?)?.toDouble() ?? 0.0),
          age: $checkedConvert('age', (v) => (v as num?)?.toInt() ?? 0),
          basalMetabolism: $checkedConvert(
              'basalMetabolism', (v) => (v as num?)?.toDouble() ?? 0.0),
          trainingDaysPerWeek: $checkedConvert(
              'trainingDaysPerWeek', (v) => (v as num?)?.toInt() ?? 0),
          bodyFatPercentage: $checkedConvert(
              'bodyFatPercentage', (v) => (v as num?)?.toDouble() ?? 0.0),
          lastMiniGameTime:
              $checkedConvert('lastMiniGameTime', (v) => v as String? ?? ''),
          lastQuizTime:
              $checkedConvert('lastQuizTime', (v) => v as String? ?? ''),
          lastWeekReset:
              $checkedConvert('lastWeekReset', (v) => v as String? ?? ''),
          exerciseVideoUrls: $checkedConvert(
              'exerciseVideoUrls',
              (v) =>
                  (v as Map<String, dynamic>?)?.map(
                    (k, e) => MapEntry(k, e as String),
                  ) ??
                  const {}),
          checkmarks: $checkedConvert(
              'checkmarks',
              (v) =>
                  (v as Map<String, dynamic>?)?.map(
                    (k, e) => MapEntry(k, e as bool),
                  ) ??
                  const {}),
        );
        return val;
      },
    );

Map<String, dynamic> _$$UserProfileImplToJson(_$UserProfileImpl instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'playerName': instance.playerName,
      'profileImageUrl': instance.profileImageUrl,
      'nicknameSet': instance.nicknameSet,
      'totalScore': instance.totalScore,
      'weeklyQuestScore': instance.weeklyQuestScore,
      'statsScore': instance.statsScore,
      'height': instance.height,
      'weight': instance.weight,
      'age': instance.age,
      'basalMetabolism': instance.basalMetabolism,
      'trainingDaysPerWeek': instance.trainingDaysPerWeek,
      'bodyFatPercentage': instance.bodyFatPercentage,
      'lastMiniGameTime': instance.lastMiniGameTime,
      'lastQuizTime': instance.lastQuizTime,
      'lastWeekReset': instance.lastWeekReset,
      'exerciseVideoUrls': instance.exerciseVideoUrls,
      'checkmarks': instance.checkmarks,
    };

_$QuestExerciseImpl _$$QuestExerciseImplFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      r'_$QuestExerciseImpl',
      json,
      ($checkedConvert) {
        final val = _$QuestExerciseImpl(
          exerciseName:
              $checkedConvert('exerciseName', (v) => v as String? ?? ''),
          imageAssetPath:
              $checkedConvert('imageAssetPath', (v) => v as String? ?? ''),
          videoUrl: $checkedConvert('videoUrl', (v) => v as String? ?? ''),
          isUploaded: $checkedConvert('isUploaded', (v) => v as bool? ?? false),
          isApproved: $checkedConvert('isApproved', (v) => v as bool? ?? false),
        );
        return val;
      },
    );

Map<String, dynamic> _$$QuestExerciseImplToJson(_$QuestExerciseImpl instance) =>
    <String, dynamic>{
      'exerciseName': instance.exerciseName,
      'imageAssetPath': instance.imageAssetPath,
      'videoUrl': instance.videoUrl,
      'isUploaded': instance.isUploaded,
      'isApproved': instance.isApproved,
    };

_$CompetitorImpl _$$CompetitorImplFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      r'_$CompetitorImpl',
      json,
      ($checkedConvert) {
        final val = _$CompetitorImpl(
          competitorId:
              $checkedConvert('competitorId', (v) => v as String? ?? ''),
          name: $checkedConvert('name', (v) => v as String? ?? ''),
          profileImageUrl:
              $checkedConvert('profileImageUrl', (v) => v as String? ?? ''),
          totalScore:
              $checkedConvert('totalScore', (v) => (v as num?)?.toInt() ?? 0),
        );
        return val;
      },
    );

Map<String, dynamic> _$$CompetitorImplToJson(_$CompetitorImpl instance) =>
    <String, dynamic>{
      'competitorId': instance.competitorId,
      'name': instance.name,
      'profileImageUrl': instance.profileImageUrl,
      'totalScore': instance.totalScore,
    };

_$FallingFoodImpl _$$FallingFoodImplFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      r'_$FallingFoodImpl',
      json,
      ($checkedConvert) {
        final val = _$FallingFoodImpl(
          id: $checkedConvert('id', (v) => v as String? ?? ''),
          good: $checkedConvert('isGood', (v) => v as bool? ?? false),
          x: $checkedConvert('x', (v) => (v as num?)?.toDouble() ?? 0.0),
          y: $checkedConvert('y', (v) => (v as num?)?.toDouble() ?? 0.0),
          speed:
              $checkedConvert('speed', (v) => (v as num?)?.toDouble() ?? 0.0),
          assetPath: $checkedConvert('assetPath', (v) => v as String? ?? ''),
        );
        return val;
      },
      fieldKeyMap: const {'good': 'isGood'},
    );

Map<String, dynamic> _$$FallingFoodImplToJson(_$FallingFoodImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'isGood': instance.good,
      'x': instance.x,
      'y': instance.y,
      'speed': instance.speed,
      'assetPath': instance.assetPath,
    };

_$QuizQuestionImpl _$$QuizQuestionImplFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      r'_$QuizQuestionImpl',
      json,
      ($checkedConvert) {
        final val = _$QuizQuestionImpl(
          id: $checkedConvert('id', (v) => v as String? ?? ''),
          questionText:
              $checkedConvert('questionText', (v) => v as String? ?? ''),
          answers: $checkedConvert(
              'answers',
              (v) =>
                  (v as List<dynamic>?)?.map((e) => e as String).toList() ??
                  const []),
          correctAnswerIndex: $checkedConvert(
              'correctAnswerIndex', (v) => (v as num?)?.toInt() ?? 0),
          difficulty: $checkedConvert('difficulty', (v) => v as String? ?? ''),
        );
        return val;
      },
    );

Map<String, dynamic> _$$QuizQuestionImplToJson(_$QuizQuestionImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'questionText': instance.questionText,
      'answers': instance.answers,
      'correctAnswerIndex': instance.correctAnswerIndex,
      'difficulty': instance.difficulty,
    };

_$GameResultImpl _$$GameResultImplFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      r'_$GameResultImpl',
      json,
      ($checkedConvert) {
        final val = _$GameResultImpl(
          gameType: $checkedConvert('gameType', (v) => v as String? ?? ''),
          score: $checkedConvert('score', (v) => (v as num?)?.toInt() ?? 0),
          scoreIncrement: $checkedConvert(
              'scoreIncrement', (v) => (v as num?)?.toInt() ?? 0),
          tierUpgraded:
              $checkedConvert('tierUpgraded', (v) => v as bool? ?? false),
          oldTier: $checkedConvert(
              'oldTier',
              (v) =>
                  $enumDecodeNullable(_$BodyTierEnumMap, v) ?? BodyTier.lean),
          newTier: $checkedConvert(
              'newTier',
              (v) =>
                  $enumDecodeNullable(_$BodyTierEnumMap, v) ?? BodyTier.lean),
        );
        return val;
      },
    );

Map<String, dynamic> _$$GameResultImplToJson(_$GameResultImpl instance) =>
    <String, dynamic>{
      'gameType': instance.gameType,
      'score': instance.score,
      'scoreIncrement': instance.scoreIncrement,
      'tierUpgraded': instance.tierUpgraded,
      'oldTier': _$BodyTierEnumMap[instance.oldTier]!,
      'newTier': _$BodyTierEnumMap[instance.newTier]!,
    };

const _$BodyTierEnumMap = {
  BodyTier.lean: 'lean',
  BodyTier.normal: 'normal',
  BodyTier.heavy: 'heavy',
};
