class RoleplayScenario {
  const RoleplayScenario({
    required this.title,
    required this.aiRole,
    required this.learnerRole,
    required this.context,
    required this.goal,
    required this.openingMessage,
    required this.usefulPhrases,
  });

  final String title;
  final String aiRole;
  final String learnerRole;
  final String context;
  final String goal;
  final String openingMessage;
  final List<String> usefulPhrases;

  factory RoleplayScenario.fromJson(Map<String, dynamic> json) {
    return RoleplayScenario(
      title: _string(json['title']),
      aiRole: _string(json['aiRole']),
      learnerRole: _string(json['learnerRole']),
      context: _string(json['context']),
      goal: _string(json['goal']),
      openingMessage: _string(json['openingMessage']),
      usefulPhrases: _stringList(json['usefulPhrases']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'aiRole': aiRole,
      'learnerRole': learnerRole,
      'context': context,
      'goal': goal,
      'openingMessage': openingMessage,
      'usefulPhrases': usefulPhrases,
    };
  }

  void validate() {
    if (title.trim().isEmpty ||
        aiRole.trim().isEmpty ||
        learnerRole.trim().isEmpty ||
        context.trim().isEmpty ||
        goal.trim().isEmpty ||
        openingMessage.trim().isEmpty) {
      throw const FormatException(
        'Role-play scenario is missing required fields.',
      );
    }
    if (usefulPhrases.isEmpty) {
      throw const FormatException('Role-play scenario needs useful phrases.');
    }
  }

  static String _string(Object? value) => value?.toString().trim() ?? '';

  static List<String> _stringList(Object? value) {
    if (value is List) {
      return value
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    return const [];
  }
}
