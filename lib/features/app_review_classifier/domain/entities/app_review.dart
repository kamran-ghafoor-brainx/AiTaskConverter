import 'package:equatable/equatable.dart';

import '../../../../core/enums/review_category.dart';
import '../../../../core/enums/review_sentiment.dart';
import '../../../../core/enums/review_severity.dart';

/// Domain entity placeholder for a classified app review.
class AppReview extends Equatable {
  const AppReview({
    required this.id,
    required this.rawText,
    this.sentiment = ReviewSentiment.unknown,
    this.category = ReviewCategory.unknown,
    this.severity = ReviewSeverity.unknown,
  });

  final String id;
  final String rawText;
  final ReviewSentiment sentiment;
  final ReviewCategory category;
  final ReviewSeverity severity;

  @override
  List<Object?> get props => <Object?>[
    id,
    rawText,
    sentiment,
    category,
    severity,
  ];
}
