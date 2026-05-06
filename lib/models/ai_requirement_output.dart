import 'package:equatable/equatable.dart';

import 'jira_ticket.dart';

class AiRequirementOutput extends Equatable {
  const AiRequirementOutput({
    required this.projectSummary,
    required this.confirmedRequirements,
    required this.functionalRequirements,
    required this.nonFunctionalRequirements,
    required this.clarificationQuestions,
    required this.developerWorkflow,
    required this.mobileAppFlow,
    required this.jiraTickets,
    required this.edgeCases,
    required this.testingChecklist,
    required this.performanceNotes,
    required this.securityNotes,
  });

  final String projectSummary;
  final List<String> confirmedRequirements;
  final List<String> functionalRequirements;
  final List<String> nonFunctionalRequirements;
  final List<String> clarificationQuestions;
  final List<String> developerWorkflow;
  final List<String> mobileAppFlow;
  final List<JiraTicket> jiraTickets;
  final List<String> edgeCases;
  final List<String> testingChecklist;
  final List<String> performanceNotes;
  final List<String> securityNotes;

  AiRequirementOutput copyWith({
    String? projectSummary,
    List<String>? confirmedRequirements,
    List<String>? functionalRequirements,
    List<String>? nonFunctionalRequirements,
    List<String>? clarificationQuestions,
    List<String>? developerWorkflow,
    List<String>? mobileAppFlow,
    List<JiraTicket>? jiraTickets,
    List<String>? edgeCases,
    List<String>? testingChecklist,
    List<String>? performanceNotes,
    List<String>? securityNotes,
  }) {
    return AiRequirementOutput(
      projectSummary: projectSummary ?? this.projectSummary,
      confirmedRequirements: confirmedRequirements ?? this.confirmedRequirements,
      functionalRequirements:
          functionalRequirements ?? this.functionalRequirements,
      nonFunctionalRequirements:
          nonFunctionalRequirements ?? this.nonFunctionalRequirements,
      clarificationQuestions: clarificationQuestions ?? this.clarificationQuestions,
      developerWorkflow: developerWorkflow ?? this.developerWorkflow,
      mobileAppFlow: mobileAppFlow ?? this.mobileAppFlow,
      jiraTickets: jiraTickets ?? this.jiraTickets,
      edgeCases: edgeCases ?? this.edgeCases,
      testingChecklist: testingChecklist ?? this.testingChecklist,
      performanceNotes: performanceNotes ?? this.performanceNotes,
      securityNotes: securityNotes ?? this.securityNotes,
    );
  }

  factory AiRequirementOutput.fromMap(Map<String, dynamic> map) {
    List<String> toStringList(dynamic value) {
      if (value is! List) {
        return <String>[];
      }
      return value.map((dynamic item) => item.toString()).toList();
    }

    final dynamic rawTickets = map['jira_tickets'];
    final List<JiraTicket> tickets = rawTickets is List
        ? rawTickets
            .whereType<Map<String, dynamic>>()
            .map(JiraTicket.fromMap)
            .toList()
        : <JiraTicket>[];

    return AiRequirementOutput(
      projectSummary: map['project_summary']?.toString() ?? '',
      confirmedRequirements: toStringList(map['confirmed_requirements']),
      functionalRequirements: toStringList(map['functional_requirements']),
      nonFunctionalRequirements: toStringList(map['non_functional_requirements']),
      clarificationQuestions: toStringList(map['clarification_questions']),
      developerWorkflow: toStringList(map['developer_workflow']),
      mobileAppFlow: toStringList(map['mobile_app_flow']),
      jiraTickets: tickets,
      edgeCases: toStringList(map['edge_cases']),
      testingChecklist: toStringList(map['testing_checklist']),
      performanceNotes: toStringList(map['performance_notes']),
      securityNotes: toStringList(map['security_notes']),
    );
  }

  factory AiRequirementOutput.empty() {
    return const AiRequirementOutput(
      projectSummary: '',
      confirmedRequirements: <String>[],
      functionalRequirements: <String>[],
      nonFunctionalRequirements: <String>[],
      clarificationQuestions: <String>[],
      developerWorkflow: <String>[],
      mobileAppFlow: <String>[],
      jiraTickets: <JiraTicket>[],
      edgeCases: <String>[],
      testingChecklist: <String>[],
      performanceNotes: <String>[],
      securityNotes: <String>[],
    );
  }

  @override
  List<Object?> get props => <Object?>[
        projectSummary,
        confirmedRequirements,
        functionalRequirements,
        nonFunctionalRequirements,
        clarificationQuestions,
        developerWorkflow,
        mobileAppFlow,
        jiraTickets,
        edgeCases,
        testingChecklist,
        performanceNotes,
        securityNotes,
      ];
}
