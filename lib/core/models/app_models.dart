import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_models.freezed.dart';
part 'app_models.g.dart';

enum BodyTier { lean, normal, heavy }

extension BodyTierX on BodyTier {
  String get assetPath => switch (this) {
        BodyTier.lean => 'assets/images/avatars/avatar_lean.png',
        BodyTier.normal => 'assets/images/avatars/avatar_normal.png',
        BodyTier.heavy => 'assets/images/avatars/avatar_heavy.png',
      };
  String get label => switch (this) {
        BodyTier.lean => 'Magro',
        BodyTier.normal => 'Normale',
        BodyTier.heavy => 'Grosso',
      };
  Color get color => switch (this) {
        BodyTier.lean => const Color(0xFF4CAF50),
        BodyTier.normal => const Color(0xFF2196F3),
        BodyTier.heavy => const Color(0xFFFF9800),
      };
}

@freezed
class UserProfile with _$UserProfile {
  const factory UserProfile({
    @Default('') String userId,
    @Default('') String playerName,
    @Default('') String profileImageUrl,
    @Default(false) bool nicknameSet,
    @Default(0) int totalScore,
    @Default(0) int weeklyQuestScore,
    @Default(0) int statsScore,
    @Default(0.0) double height,
    @Default(0.0) double weight,
    @Default(0) int age,
    @Default(0.0) double basalMetabolism,
    @Default(0) int trainingDaysPerWeek,
    @Default(0.0) double bodyFatPercentage,
    @Default('') String lastMiniGameTime,
    @Default('') String lastQuizTime,
    @Default('') String lastWeekReset,
    @Default(<dynamic, dynamic>{}) Map<String, String> exerciseVideoUrls,
    @Default(<dynamic, dynamic>{}) Map<String, bool> checkmarks,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}

@freezed
class QuestExercise with _$QuestExercise {
  const factory QuestExercise({
    @Default('') String exerciseName,
    @Default('') String imageAssetPath,
    @Default('') String videoUrl,
    @Default(false) bool isUploaded,
    @Default(false) bool isApproved,
  }) = _QuestExercise;

  factory QuestExercise.fromJson(Map<String, dynamic> json) =>
      _$QuestExerciseFromJson(json);
}

@freezed
class Competitor with _$Competitor {
  const factory Competitor({
    @Default('') String competitorId,
    @Default('') String name,
    @Default('') String profileImageUrl,
    @Default(0) int totalScore,
  }) = _Competitor;

  factory Competitor.fromJson(Map<String, dynamic> json) =>
      _$CompetitorFromJson(json);
}

sealed class AuthState {
  const AuthState();
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.userId);
  final String userId;
}

final class AuthError extends AuthState {
  const AuthError(this.message);
  final String message;
}

sealed class QuestState {
  const QuestState();
}

final class QuestLoading extends QuestState {
  const QuestLoading();
}

final class QuestReady extends QuestState {
  const QuestReady(
      this.exercises, this.enemyId, this.enemyVideos, this.checkmarks);
  final List<QuestExercise> exercises;
  final String enemyId;
  final Map<String, String> enemyVideos;
  final Map<String, bool> checkmarks;
}

final class QuestUploading extends QuestState {
  const QuestUploading(this.index);
  final int index;
}

final class QuestError extends QuestState {
  const QuestError(this.message);
  final String message;
}

sealed class PushUpState {
  const PushUpState();
}

final class PushUpReady extends PushUpState {
  const PushUpReady(this.timeLeft, this.score, this.buttonPosition);
  final int timeLeft;
  final int score;
  final Offset buttonPosition;
}

final class PushUpPlaying extends PushUpState {
  const PushUpPlaying(
      this.timeLeft, this.score, this.buttonPosition, this.canTap);
  final int timeLeft;
  final int score;
  final Offset buttonPosition;
  final bool canTap;
}

final class PushUpFinished extends PushUpState {
  const PushUpFinished(this.score, this.perfect);
  final int score;
  final bool perfect;
}

sealed class FoodCatchState {
  const FoodCatchState();
}

final class FoodCatchReady extends FoodCatchState {
  const FoodCatchReady();
}

final class FoodCatchPlaying extends FoodCatchState {
  const FoodCatchPlaying(this.timeLeft, this.score, this.goodCaught,
      this.goodMissed, this.foodItems);
  final int timeLeft;
  final int score;
  final int goodCaught;
  final int goodMissed;
  final List<FallingFood> foodItems;
}

final class FoodCatchFinished extends FoodCatchState {
  const FoodCatchFinished(this.score, this.goodCaught, this.goodMissed);
  final int score;
  final int goodCaught;
  final int goodMissed;
}

@freezed
class FallingFood with _$FallingFood {
  const factory FallingFood({
    @Default('') String id,
    @JsonKey(name: 'isGood') @Default(false) bool good,
    @Default(0.0) double x,
    @Default(0.0) double y,
    @Default(0.0) double speed,
    @Default('') String assetPath,
  }) = _FallingFood;

  factory FallingFood.fromJson(Map<String, dynamic> json) =>
      _$FallingFoodFromJson(json);
}

sealed class QuizState {
  const QuizState();
}

final class QuizDifficultySelect extends QuizState {
  const QuizDifficultySelect();
}

final class QuizPlaying extends QuizState {
  const QuizPlaying(this.questions, this.currentIndex, this.score,
      this.timeLeft, this.difficulty);
  final List<QuizQuestion> questions;
  final int currentIndex;
  final int score;
  final int timeLeft;
  final String difficulty;
}

final class QuizFinished extends QuizState {
  const QuizFinished(this.correctAnswers, this.difficulty, this.scoreIncrement);
  final int correctAnswers;
  final String difficulty;
  final int scoreIncrement;
}

@freezed
class QuizQuestion with _$QuizQuestion {
  const factory QuizQuestion({
    @Default('') String id,
    @Default('') String questionText,
    @Default(<dynamic>[]) List<String> answers,
    @Default(0) int correctAnswerIndex,
    @Default('') String difficulty,
  }) = _QuizQuestion;

  factory QuizQuestion.fromJson(Map<String, dynamic> json) =>
      _$QuizQuestionFromJson(json);
}

sealed class QRScannerState {
  const QRScannerState();
}

final class QRScannerScanning extends QRScannerState {
  const QRScannerScanning();
}

final class QRScannerDetected extends QRScannerState {
  const QRScannerDetected(this.competitorId);
  final String competitorId;
}

final class QRScannerError extends QRScannerState {
  const QRScannerError(this.message);
  final String message;
}

sealed class CompetitorListState {
  const CompetitorListState();
}

final class CompetitorListLoading extends CompetitorListState {
  const CompetitorListLoading();
}

final class CompetitorListLoaded extends CompetitorListState {
  const CompetitorListLoaded(this.competitors);
  final List<Competitor> competitors;
}

final class CompetitorListError extends CompetitorListState {
  const CompetitorListError(this.message);
  final String message;
}

@freezed
class GameResult with _$GameResult {
  const factory GameResult({
    @Default('') String gameType,
    @Default(0) int score,
    @Default(0) int scoreIncrement,
    @Default(false) bool tierUpgraded,
    @Default(BodyTier.lean) BodyTier oldTier,
    @Default(BodyTier.lean) BodyTier newTier,
  }) = _GameResult;

  factory GameResult.fromJson(Map<String, dynamic> json) =>
      _$GameResultFromJson(json);
}

extension UserProfileX on UserProfile {
  BodyTier get bodyTier {
    if (totalScore <= 100) return BodyTier.lean;
    if (totalScore <= 500) return BodyTier.normal;
    return BodyTier.heavy;
  }

  int get nextTierThreshold => switch (bodyTier) {
        BodyTier.lean => 100,
        BodyTier.normal => 500,
        BodyTier.heavy => 999999,
      };

  double get tierProgress => switch (bodyTier) {
        BodyTier.lean => totalScore / 100,
        BodyTier.normal => (totalScore - 100) / 400,
        BodyTier.heavy => 1.0,
      };
}
