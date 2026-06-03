import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'config/theme/app_theme.dart';
import 'shared/services/ai_generation_service.dart';
import 'shared/services/clipboard_service.dart';
import 'shared/services/document_picker_service.dart';
import 'shared/services/document_text_extractor_service.dart';
import 'viewmodels/brief_converter_view_model.dart';
import 'views/upload_document/upload_document_screen.dart';

class AiBriefToJiraConverterApp extends StatelessWidget {
  const AiBriefToJiraConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<BriefConverterViewModel>(
      create: (_) => BriefConverterViewModel(
        documentPickerService: DocumentPickerService(),
        documentTextExtractorService: DocumentTextExtractorService(),
        aiGenerationService: AiGenerationService(),
        clipboardService: ClipboardService(),
      ),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: AppConstants.appName,
        theme: AppTheme.light(),
        home: const UploadDocumentScreen(),
      ),
    );
  }
}
