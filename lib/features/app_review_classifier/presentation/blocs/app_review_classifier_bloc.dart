import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_review_classifier_event.dart';
import 'app_review_classifier_state.dart';

/// Base BLoC for the App Review Classifier feature. Business logic TBD.
class AppReviewClassifierBloc
    extends Bloc<AppReviewClassifierEvent, AppReviewClassifierState> {
  AppReviewClassifierBloc() : super(const AppReviewClassifierState()) {
    on<AppReviewClassifierStarted>(_onStarted);
    on<AppReviewClassifierReset>(_onReset);
  }

  void _onStarted(
    AppReviewClassifierStarted event,
    Emitter<AppReviewClassifierState> emit,
  ) {
    emit(state.copyWith(clearError: true));
  }

  void _onReset(
    AppReviewClassifierReset event,
    Emitter<AppReviewClassifierState> emit,
  ) {
    emit(const AppReviewClassifierState());
  }
}
