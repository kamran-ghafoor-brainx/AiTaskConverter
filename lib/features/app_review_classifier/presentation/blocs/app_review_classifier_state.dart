import 'package:equatable/equatable.dart';

import '../../../../core/enums/review_processing_step.dart';

class AppReviewClassifierState extends Equatable {
  const AppReviewClassifierState({
    this.step = ReviewProcessingStep.idle,
    this.errorMessage,
  });

  final ReviewProcessingStep step;
  final String? errorMessage;

  AppReviewClassifierState copyWith({
    ReviewProcessingStep? step,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AppReviewClassifierState(
      step: step ?? this.step,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[step, errorMessage];
}
