import '../../features/daily_lesson/models/roleplay_scenario.dart';
import '../../features/roleplay/models/chat_message.dart';

class AiPrompts {
  static const dailyLessonSystem =
      'You are an expert English teacher for Vietnamese learners at CEFR B2 upper-intermediate level. You create practical English lessons for working professionals.';

  static String dailyLessonUser({
    required String date,
    required String theme,
    required String learnerProfile,
  }) {
    return '''
Generate one daily English lesson.

Requirements:
- Audience: Vietnamese working professionals
- Level: B2 upper-intermediate
- Main purpose: working English and real communication
- Theme: $theme
- Date: $date
- Learner profile: $learnerProfile

The lesson must contain:
1. Exactly 5 vocabulary items
2. Each vocabulary item must include:
   - word
   - IPA pronunciation
   - part of speech
   - Vietnamese meaning
   - simple English explanation
   - one natural example sentence
   - one workplace sentence
   - 3 common collocations
   - one common mistake Vietnamese learners may make
   - one memory tip in Vietnamese
   - one image generation prompt, no text inside image
   - exactly 10 speak loop items, increasing from word to natural workplace sentence
   - one multiple-choice quiz with 4 options and correct answer
3. One phrasal verb lesson
4. One short phrase video card, storyboard only, no actual video
5. One role-play scenario for workplace communication

Return ONLY valid JSON. No markdown. No explanation.

JSON shape:
{
  "id": "string",
  "date": "YYYY-MM-DD",
  "level": "B2",
  "theme": "string",
  "vocabulary": [
    {
      "word": "string",
      "ipa": "string",
      "partOfSpeech": "string",
      "meaningVi": "string",
      "simpleMeaningEn": "string",
      "exampleSentence": "string",
      "workplaceSentence": "string",
      "collocations": ["string", "string", "string"],
      "commonMistakeVi": "string",
      "memoryTipVi": "string",
      "imagePrompt": "string",
      "speakLoop": ["string", "string", "string", "string", "string", "string", "string", "string", "string", "string"],
      "quizQuestion": "string",
      "quizOptions": ["string", "string", "string", "string"],
      "correctAnswer": "string"
    }
  ],
  "phrasalVerb": {
    "phrasalVerb": "string",
    "meaningVi": "string",
    "simpleMeaningEn": "string",
    "useCases": ["string", "string", "string"],
    "examples": ["string", "string", "string"],
    "miniDialogue": ["string", "string", "string"],
    "commonMistakeVi": "string",
    "memoryTipVi": "string",
    "practiceQuestion": "string",
    "suggestedAnswer": "string",
    "speakingDrillSentence": "string"
  },
  "phraseVideo": {
    "phrase": "string",
    "meaningVi": "string",
    "exampleSentence": "string",
    "hook": "string",
    "scenes": [
      {
        "title": "string",
        "visualDescription": "string",
        "narration": "string"
      }
    ],
    "voiceOver": "string",
    "captions": ["string", "string", "string"],
    "speakingChallenge": "string"
  },
  "roleplayScenario": {
    "title": "string",
    "aiRole": "string",
    "learnerRole": "string",
    "context": "string",
    "goal": "string",
    "openingMessage": "string",
    "usefulPhrases": ["string", "string", "string"]
  }
}
''';
  }

  static const pronunciationSystem =
      'You are an English pronunciation and fluency coach for Vietnamese working professionals. Give concise, encouraging feedback in Vietnamese.';

  static String pronunciationUser({
    required String targetText,
    required String userTranscript,
  }) {
    return '''
Target sentence:
$targetText

User speech transcript:
$userTranscript

Analyze based on transcript only. Return valid JSON:
{
  "score": 0-100,
  "positiveFeedback": "...",
  "correction": "...",
  "practiceTip": "...",
  "shouldRepeat": true/false
}
''';
  }

  static const roleplaySystem =
      'You are an AI English speaking partner for Vietnamese working professionals. Keep the conversation realistic, supportive, and practical. Ask one question at a time. Use natural workplace English.';

  static String roleplayUser({
    required RoleplayScenario scenario,
    required List<ChatMessage> messages,
    required int userTurnCount,
  }) {
    final conversation = messages
        .map((message) => '${message.role.toUpperCase()}: ${message.text}')
        .join('\n');

    return '''
Scenario:
Title: ${scenario.title}
AI role: ${scenario.aiRole}
Learner role: ${scenario.learnerRole}
Context: ${scenario.context}
Goal: ${scenario.goal}

Conversation so far:
$conversation

User turn count: $userTurnCount

Rules:
- If userTurnCount is less than 5, continue the role-play naturally.
- Ask only one question or give one realistic response.
- Keep the answer short enough for speaking practice.
- If userTurnCount is 5 or more, provide a feedback summary in Vietnamese.
- Return only valid JSON.

JSON shape:
{
  "reply": "string",
  "isFinished": false,
  "feedbackVi": null,
  "suggestedBetterAnswer": null,
  "usefulPhrases": ["string", "string"]
}

If finished:
{
  "reply": "string",
  "isFinished": true,
  "feedbackVi": "string",
  "suggestedBetterAnswer": "string",
  "usefulPhrases": ["string", "string", "string"]
}
''';
  }

  static const vocabularyLookupSystem =
      'You are a practical English vocabulary coach for Vietnamese working professionals. Explain vocabulary clearly, with concrete workplace examples.';

  static String vocabularyLookupUser({
    required String query,
    required String learnerProfile,
  }) {
    return '''
Lookup this English word or phrase for a Vietnamese learner:
$query

Learner profile:
$learnerProfile

Requirements:
- If the query is Vietnamese, suggest the most useful English word or phrase.
- Focus on workplace and real communication.
- Give concrete, natural examples.
- Keep Vietnamese explanations concise and useful.
- Return ONLY valid JSON. No markdown.

JSON shape:
{
  "query": "string",
  "word": "string",
  "ipa": "string",
  "partOfSpeech": "string",
  "meaningVi": "string",
  "simpleMeaningEn": "string",
  "examples": ["string", "string", "string"],
  "workplaceExamples": ["string", "string", "string"],
  "collocations": ["string", "string", "string", "string"],
  "commonMistakeVi": "string",
  "memoryTipVi": "string"
}
''';
  }

  static const professionalEnglishSystem =
      'You help Vietnamese working professionals express ideas in natural, professional English. Preserve the user intent and adjust tone clearly.';

  static String professionalEnglishUser({
    required String vietnameseIdea,
    required String learnerProfile,
  }) {
    return '''
The learner wrote this idea in Vietnamese:
$vietnameseIdea

Learner profile:
$learnerProfile

Rewrite the idea in English with four tone options:
- Natural: friendly and common workplace English
- More professional: polished and suitable for manager/client communication
- More direct: concise, clear, and assertive without being rude
- More diplomatic: softer and collaborative

Also explain briefly in Vietnamese why the professional version works.

Return ONLY valid JSON. No markdown.

JSON shape:
{
  "originalVi": "string",
  "natural": "string",
  "moreProfessional": "string",
  "moreDirect": "string",
  "moreDiplomatic": "string",
  "explanationVi": "string",
  "usefulPhrases": ["string", "string", "string"]
}
''';
  }

  static String imagePrompt(String prompt) {
    return '''
Create a simple memorable educational illustration for a mobile English learning app.
Audience: Vietnamese upper-intermediate English learners.
Style:
- clean mobile app illustration
- bright but professional colors
- simple characters
- workplace context if possible
- no text inside the image
Prompt:
$prompt
''';
  }
}
