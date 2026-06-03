import '../../domain/entities/app_review.dart';

/// Data model placeholder. Maps to [AppReview] when implemented.
class AppReviewModel {
  const AppReviewModel({required this.id, required this.rawText});

  final String id;
  final String rawText;

  AppReview toEntity() => AppReview(id: id, rawText: rawText);
}
