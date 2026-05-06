import '../../models/ai_requirement_output.dart';

class OutputFormatter {
  OutputFormatter._();

  static String formatFullOutput(AiRequirementOutput output) {
    final StringBuffer buffer = StringBuffer()
      ..writeln('Project Summary')
      ..writeln(output.projectSummary)
      ..writeln()
      ..writeln('Clarification Questions');

    for (final String question in output.clarificationQuestions) {
      buffer.writeln('- $question');
    }
    return buffer.toString().trim();
  }
}
