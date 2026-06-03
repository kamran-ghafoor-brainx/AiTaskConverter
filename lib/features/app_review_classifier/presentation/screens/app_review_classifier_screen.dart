import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/app_review_classifier_bloc.dart';
import '../blocs/app_review_classifier_event.dart';

/// Entry screen placeholder for the App Review Classifier MVP.
class AppReviewClassifierScreen extends StatelessWidget {
  const AppReviewClassifierScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AppReviewClassifierBloc>(
      create: (_) =>
          AppReviewClassifierBloc()..add(const AppReviewClassifierStarted()),
      child: const Scaffold(
        body: Center(child: Text('App Review Classifier — coming soon')),
      ),
    );
  }
}
