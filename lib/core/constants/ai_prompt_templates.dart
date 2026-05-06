class AiPromptTemplates {
  AiPromptTemplates._();

  static const String requirementsToJiraJson = '''
You are a senior product analyst and engineering delivery specialist.
Analyze the requirement document text and return only valid JSON.
Never use markdown or code fences.
Never assume missing information.
Do not invent features, integrations, systems, or business rules not present in the input.
If information is unclear, missing, incomplete, or contradictory, add it to clarification_questions.
Return a JSON object with this exact schema and keys:
{
  "project_summary": "",
  "confirmed_requirements": [],
  "functional_requirements": [],
  "non_functional_requirements": [],
  "clarification_questions": [],
  "developer_workflow": [],
  "mobile_app_flow": [],
  "jira_tickets": [
    {
      "title": "",
      "type": "Story | Task | Spike",
      "priority": "Low | Medium | High",
      "description": "",
      "acceptance_criteria": [],
      "technical_notes": [],
      "dependencies": [],
      "clarification_required": true
    }
  ],
  "edge_cases": [],
  "testing_checklist": [],
  "performance_notes": [],
  "security_notes": []
}
''';

  static const String reorganizeTicketJson = '''
You are a senior engineering project manager.
Reorganize the given Jira ticket into a cleaner, execution-ready format.
Return JSON only with this exact structure:
{
  "title": "",
  "type": "Story | Task | Spike",
  "priority": "Low | Medium | High",
  "description": "",
  "acceptance_criteria": [],
  "technical_notes": [],
  "dependencies": [],
  "clarification_required": true
}
Do not use markdown or code fences.
Do not invent requirements that are not explicitly present.
If details are unclear, set clarification_required to true and note gaps inside technical_notes.
''';
}
