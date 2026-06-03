import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../shared/widgets/animated_status_view.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_chip.dart';
import '../../shared/widgets/app_error_view.dart';
import '../../shared/widgets/app_success_view.dart';
import '../../viewmodels/brief_converter_view_model.dart';
import '../../viewmodels/brief_converter_state.dart';
import '../generated_output/generated_output_screen.dart';
import 'widgets/uploaded_file_card.dart';

class UploadDocumentScreen extends StatefulWidget {
  const UploadDocumentScreen({super.key});

  @override
  State<UploadDocumentScreen> createState() => _UploadDocumentScreenState();
}

class _UploadDocumentScreenState extends State<UploadDocumentScreen> {
  bool _hasNavigatedToOutput = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final BriefConverterStatus status = context
        .watch<BriefConverterViewModel>()
        .status;
    if (status == BriefConverterStatus.generationSuccess &&
        !_hasNavigatedToOutput) {
      _hasNavigatedToOutput = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const GeneratedOutputScreen(),
          ),
        );
      });
    } else if (status != BriefConverterStatus.generationSuccess) {
      _hasNavigatedToOutput = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final BriefConverterViewModel viewModel = context
        .watch<BriefConverterViewModel>();
    final double width = MediaQuery.sizeOf(context).width;
    final double horizontalPadding = width > 720 ? 28 : 16;
    final double maxWidth = width > 760 ? 720 : width;
    final String loadingMessage = switch (viewModel.status) {
      BriefConverterStatus.pickingDocument => 'Selecting document...',
      BriefConverterStatus.extractingText => 'Reading document...',
      BriefConverterStatus.generatingRequirements =>
        'Analyzing requirements...',
      _ => '',
    };

    return Scaffold(
      appBar: AppBar(title: const Text(AppConstants.appName)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                16,
                horizontalPadding,
                24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    AppConstants.appName,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Upload a client brief and convert it into developer-ready requirements and Jira-style tickets.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppCard(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        Theme.of(
                          context,
                        ).colorScheme.primaryContainer.withValues(alpha: 0.8),
                        Theme.of(
                          context,
                        ).colorScheme.secondaryContainer.withValues(alpha: 0.5),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Icon(Icons.cloud_upload_rounded, size: 34),
                        const SizedBox(height: 10),
                        Text(
                          'Upload Requirement Document',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: const <Widget>[
                            AppChip(label: 'PDF'),
                            AppChip(label: 'DOCX'),
                            AppChip(label: 'TXT'),
                            AppChip(label: 'MD'),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Max file size: 10 MB',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        AppButton(
                          label: 'Upload Requirement Document',
                          icon: Icons.upload_file_rounded,
                          isLoading: viewModel.isLoading,
                          onPressed: viewModel.pickExtractAndAnalyzeDocument,
                        ),
                      ],
                    ),
                  ),
                  if (loadingMessage.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 14),
                    AnimatedStatusView(message: loadingMessage),
                  ],
                  if (viewModel.selectedDocument != null) ...<Widget>[
                    const SizedBox(height: 14),
                    UploadedFileCard(document: viewModel.selectedDocument!),
                  ],
                  if (viewModel.extractedRequirement != null) ...<Widget>[
                    const SizedBox(height: 12),
                    AppSuccessView(
                      title: 'Text extracted successfully',
                      message:
                          'Detected ${viewModel.extractedRequirement!.characterCount} readable characters.',
                    ),
                  ],
                  if (viewModel.errorMessage != null &&
                      viewModel.errorMessage!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 14),
                    AppErrorView(
                      title: 'Unable to continue',
                      message: viewModel.errorMessage!,
                      actionLabel: 'Try Again',
                      onAction: viewModel.pickExtractAndAnalyzeDocument,
                    ),
                  ],
                  const SizedBox(height: 16),
                  AppCard(
                    child: Text(
                      'Your document text is processed only for AI analysis. Do not upload secrets or highly sensitive data.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
