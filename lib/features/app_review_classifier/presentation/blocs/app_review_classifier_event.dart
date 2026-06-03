import 'package:equatable/equatable.dart';

sealed class AppReviewClassifierEvent extends Equatable {
  const AppReviewClassifierEvent();

  @override
  List<Object?> get props => <Object?>[];
}

final class AppReviewClassifierStarted extends AppReviewClassifierEvent {
  const AppReviewClassifierStarted();
}

final class AppReviewClassifierReset extends AppReviewClassifierEvent {
  const AppReviewClassifierReset();
}
