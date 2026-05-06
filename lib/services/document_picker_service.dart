import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import '../core/errors/app_failure.dart';
import '../core/utils/file_validator.dart';
import '../core/utils/result.dart';
import '../models/uploaded_document.dart';

class DocumentPickerService {
  Future<Result<UploadedDocument>> pickDocument() async {
    _debug('Opening document picker.');
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      withData: true,
      type: FileType.custom,
      allowedExtensions: <String>['pdf', 'docx', 'txt', 'md'],
    );

    if (result == null || result.files.isEmpty) {
      _debug('Picker canceled by user.');
      return const FailureResult<UploadedDocument>(
        UnknownFailure(message: 'Document selection canceled.'),
      );
    }

    final PlatformFile file = result.files.first;
    if ((file.path == null || file.path!.isEmpty) &&
        (file.bytes == null || file.bytes!.isEmpty)) {
      _debug('Selected file has no readable path/bytes.');
      return const FailureResult<UploadedDocument>(
        EmptyFileFailure(message: 'Unable to read the selected file.'),
      );
    }

    final String extension = (file.extension ?? '').toLowerCase();
    final Result<void> validation = FileValidator.validate(
      extension: extension,
      sizeInBytes: file.size,
    );
    if (validation.isFailure) {
      _debug('File validation failed for extension=$extension size=${file.size}.');
      return validation.fold(
        onSuccess: (_) => const FailureResult<UploadedDocument>(
          UnknownFailure(),
        ),
        onFailure: (AppFailure failure) => FailureResult<UploadedDocument>(
          failure,
        ),
      );
    }

    return Success<UploadedDocument>(
      UploadedDocument(
        name: file.name,
        path: file.path,
        extension: extension,
        sizeInBytes: file.size,
        bytes: file.bytes,
      ),
    );
  }

  void _debug(String message) {
    if (kDebugMode) {
      debugPrint('[DocumentPickerService] $message');
    }
  }
}
