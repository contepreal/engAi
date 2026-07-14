class AiSchemas {
  AiSchemas._();

  static Map<String, dynamic> get dailyLesson => _object(
    properties: {
      'id': _string,
      'date': _string,
      'level': _string,
      'theme': _string,
      'vocabulary': _array(
        _object(
          properties: {
            'word': _string,
            'ipa': _string,
            'partOfSpeech': _string,
            'meaningVi': _string,
            'simpleMeaningEn': _string,
            'exampleSentence': _string,
            'workplaceSentence': _string,
            'collocations': _stringArray(minItems: 3, maxItems: 3),
            'commonMistakeVi': _string,
            'memoryTipVi': _string,
            'speakLoop': _stringArray(minItems: 10, maxItems: 10),
            'quizQuestion': _string,
            'quizOptions': _stringArray(minItems: 4, maxItems: 4),
            'correctAnswer': _string,
          },
        ),
        minItems: 5,
        maxItems: 5,
      ),
      'phrasalVerb': _object(
        properties: {
          'phrasalVerb': _string,
          'meaningVi': _string,
          'simpleMeaningEn': _string,
          'useCases': _stringArray(minItems: 3, maxItems: 3),
          'examples': _stringArray(minItems: 3, maxItems: 3),
          'miniDialogue': _stringArray(minItems: 3, maxItems: 3),
          'commonMistakeVi': _string,
          'memoryTipVi': _string,
          'practiceQuestion': _string,
          'suggestedAnswer': _string,
          'speakingDrillSentence': _string,
        },
      ),
      'phraseVideo': _object(
        properties: {
          'phrase': _string,
          'meaningVi': _string,
          'exampleSentence': _string,
          'hook': _string,
          'scenes': _array(
            _object(
              properties: {
                'title': _string,
                'visualDescription': _string,
                'narration': _string,
              },
            ),
            minItems: 3,
            maxItems: 3,
          ),
          'voiceOver': _string,
          'captions': _stringArray(minItems: 3, maxItems: 3),
          'speakingChallenge': _string,
        },
      ),
      'roleplayScenario': _object(
        properties: {
          'title': _string,
          'aiRole': _string,
          'learnerRole': _string,
          'context': _string,
          'goal': _string,
          'openingMessage': _string,
          'usefulPhrases': _stringArray(minItems: 3, maxItems: 3),
        },
      ),
    },
  );

  static const Map<String, dynamic> _string = {'type': 'string'};

  static Map<String, dynamic> _object({
    required Map<String, dynamic> properties,
  }) {
    return {
      'type': 'object',
      'additionalProperties': false,
      'properties': properties,
      'required': properties.keys.toList(),
    };
  }

  static Map<String, dynamic> _array(
    Map<String, dynamic> items, {
    int? minItems,
    int? maxItems,
  }) {
    return {
      'type': 'array',
      'items': items,
      if (minItems != null) 'minItems': minItems,
      if (maxItems != null) 'maxItems': maxItems,
    };
  }

  static Map<String, dynamic> _stringArray({int? minItems, int? maxItems}) {
    return _array(_string, minItems: minItems, maxItems: maxItems);
  }
}
