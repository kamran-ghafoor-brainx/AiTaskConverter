import 'package:flutter/services.dart';

import '../../core/errors/app_failure.dart';
import '../../core/utils/result.dart';

class ClipboardService {
  Future<Result<void>> copyText(String text) async {
    if (text.trim().isEmpty) {
      return const FailureResult<void>(
        EmptyFileFailure(message: 'Nothing to copy.'),
      );
    }
    await Clipboard.setData(ClipboardData(text: text));
    return const Success<void>(null);
  }
}
