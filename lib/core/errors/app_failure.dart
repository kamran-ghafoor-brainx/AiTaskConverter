abstract class AppFailure {
  const AppFailure({required this.message});

  final String message;
}

class UnsupportedFileFailure extends AppFailure {
  const UnsupportedFileFailure({super.message = 'Unsupported file type.'});
}

class FileTooLargeFailure extends AppFailure {
  const FileTooLargeFailure({super.message = 'File is too large.'});
}

class EmptyFileFailure extends AppFailure {
  const EmptyFileFailure({super.message = 'File is empty.'});
}

class TextExtractionFailure extends AppFailure {
  const TextExtractionFailure({super.message = 'Unable to extract text.'});
}

class ScannedPdfUnsupportedFailure extends AppFailure {
  const ScannedPdfUnsupportedFailure({
    super.message = 'Scanned PDF is not supported in this version.',
  });
}

class NetworkFailure extends AppFailure {
  const NetworkFailure({super.message = 'Network request failed.'});
}

class TimeoutFailure extends AppFailure {
  const TimeoutFailure({super.message = 'Request timed out.'});
}

class InvalidAiResponseFailure extends AppFailure {
  const InvalidAiResponseFailure({super.message = 'Invalid AI response.'});
}

class MissingApiKeyFailure extends AppFailure {
  const MissingApiKeyFailure({super.message = 'OpenAI API key is missing.'});
}

class InvalidApiConfigurationFailure extends AppFailure {
  const InvalidApiConfigurationFailure({
    super.message = 'AI service configuration is invalid.',
  });
}

class RateLimitFailure extends AppFailure {
  const RateLimitFailure({super.message = 'Too many requests.'});
}

class ServerFailure extends AppFailure {
  const ServerFailure({super.message = 'Server error occurred.'});
}

class UnknownFailure extends AppFailure {
  const UnknownFailure({super.message = 'Something went wrong.'});
}
