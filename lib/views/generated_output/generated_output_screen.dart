import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_chip.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_success_view.dart';
import '../../viewmodels/brief_converter_view_model.dart';
import 'widgets/jira_ticket_card.dart';
import 'widgets/output_section_card.dart';

class GeneratedOutputScreen extends StatefulWidget {
  const GeneratedOutputScreen({super.key});

  @override
  State<GeneratedOutputScreen> createState() => _GeneratedOutputScreenState();
}

class _GeneratedOutputScreenState extends State<GeneratedOutputScreen> {
  String? _lastSnackMessage;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BriefConverterViewModel>();
    final output = viewModel.aiOutput;
    final String? snackMessage = viewModel.copiedMessage;

    if (snackMessage != null &&
        snackMessage.isNotEmpty &&
        snackMessage != _lastSnackMessage) {
      _lastSnackMessage = snackMessage;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: <Widget>[
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                SizedBox(width: 8),
                Text('Copied to clipboard'),
              ],
            ),
          ),
        );
      });
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Generated Analysis')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: output == null
              ? const AppEmptyState(
                  title: 'No generated analysis',
                  message:
                      'Upload and analyze a document to view Jira-ready tasks.',
                )
              : ListView(
                  children: <Widget>[
                    _SummaryCard(summary: output.projectSummary),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: AppButton(
                            label: 'Copy Full Output',
                            icon: Icons.copy_rounded,
                            onPressed: viewModel.copyFullOutput,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (output.clarificationQuestions.isNotEmpty)
                      Card(
                        color: Theme.of(context).colorScheme.secondaryContainer
                            .withValues(alpha: 0.35),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: const <Widget>[
                                  Icon(Icons.help_outline_rounded),
                                  SizedBox(width: 8),
                                  Text('Needs Clarification'),
                                ],
                              ),
                              const SizedBox(height: 10),
                              ...output.clarificationQuestions.map(
                                (String q) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Text('• $q'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (output.functionalRequirements.isNotEmpty)
                      OutputSectionCard(
                        title: 'Functional Requirements',
                        items: output.functionalRequirements,
                      ),
                    if (output.nonFunctionalRequirements.isNotEmpty)
                      OutputSectionCard(
                        title: 'Non-Functional Requirements',
                        items: output.nonFunctionalRequirements,
                      ),
                    if (output.clarificationQuestions.isNotEmpty)
                      OutputSectionCard(
                        title: 'Clarification Questions',
                        items: output.clarificationQuestions,
                      ),
                    const SizedBox(height: 6),
                    Text(
                      'Jira Tasks & Subtasks',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    if (output.jiraTickets.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('No Jira tickets generated yet.'),
                        ),
                      )
                    else
                      ...List<Widget>.generate(
                        output.jiraTickets.length,
                        (int index) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: JiraTicketCard(
                            ticket: output.jiraTickets[index],
                            isReorganizing:
                                viewModel.reorganizingTicketIndex == index,
                            onCopy: () =>
                                viewModel.copyTicket(output.jiraTickets[index]),
                            onReorganize: () =>
                                viewModel.reorganizeTicketAt(index),
                          ),
                        ),
                      ),
                    if (viewModel.copiedMessage != null &&
                        viewModel.copiedMessage!.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 10),
                      AppSuccessView(
                        title: 'Action completed',
                        message: viewModel.copiedMessage!,
                      ),
                    ],
                    if (viewModel.errorMessage != null &&
                        viewModel.errorMessage!.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 10),
                      Text(
                        viewModel.errorMessage!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        viewModel.reset();
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.upload_file_rounded),
                      label: const Text('Upload Another Document'),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});

  final String summary;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: <Color>[
            colors.primaryContainer.withValues(alpha: 0.8),
            colors.tertiaryContainer.withValues(alpha: 0.8),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Project Summary',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              summary.isEmpty ? 'Analysis generated successfully.' : summary,
            ),
            const SizedBox(height: 10),
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                AppChip(label: 'AI Refined'),
                AppChip(label: 'Jira Ready'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
