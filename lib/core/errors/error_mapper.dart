import 'app_failure.dart';

class ErrorMapper {
  ErrorMapper._();

  static String toMessage(AppFailure failure) {
    if (failure is UnsupportedFileFailure) {
      return 'Unsupported file format. Please upload PDF, DOCX, TXT, or MD.';
    }
    if (failure is FileTooLargeFailure) {
      return 'The selected file is too large. Please upload a file under 10 MB.';
    }
    if (failure is EmptyFileFailure) {
      return 'The selected file is empty.';
    }
    if (failure is ScannedPdfUnsupportedFailure) {
      return 'Scanned PDFs are not supported yet.';
    }
    if (failure is TextExtractionFailure) {
      return 'Could not extract readable text from this document.';
    }
    if (failure is TimeoutFailure) {
      return 'Request timed out. Please try again.';
    }
    if (failure is MissingApiKeyFailure) {
      return 'OpenAI API key is missing. Please configure the environment file.';
    }
    if (failure is InvalidApiConfigurationFailure) {
      return 'AI service configuration is invalid. Please check the API key.';
    }
    if (failure is RateLimitFailure) {
      return 'Too many requests. Please try again later.';
    }
    if (failure is InvalidAiResponseFailure) {
      return 'The AI response could not be processed. Please try again.';
    }
    if (failure is NetworkFailure) {
      return 'Please check your internet connection and retry.';
    }
    if (failure is ServerFailure) {
      return 'Unable to analyze document right now. Please try again.';
    }
    return 'Unexpected error occurred. Please try again.';
  }
}
