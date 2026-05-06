import '../constants/app_constants.dart';
import '../errors/app_failure.dart';
import 'result.dart';

class FileValidator {
  FileValidator._();

  static Result<void> validate({
    required String extension,
    required int sizeInBytes,
  }) {
    if (!AppConstants.supportedFileExtensions.contains(extension)) {
      return const FailureResult<void>(UnsupportedFileFailure());
    }
    if (sizeInBytes <= 0) {
      return const FailureResult<void>(EmptyFileFailure());
    }
    if (sizeInBytes > AppConstants.maxFileSizeInBytes) {
      return const FailureResult<void>(FileTooLargeFailure());
    }
    return const Success<void>(null);
  }
}
