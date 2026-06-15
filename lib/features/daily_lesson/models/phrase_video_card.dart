class PhraseVideoCard {
  const PhraseVideoCard({
    required this.phrase,
    required this.meaningVi,
    required this.exampleSentence,
    required this.hook,
    required this.scenes,
    required this.voiceOver,
    required this.captions,
    required this.speakingChallenge,
  });

  final String phrase;
  final String meaningVi;
  final String exampleSentence;
  final String hook;
  final List<PhraseVideoScene> scenes;
  final String voiceOver;
  final List<String> captions;
  final String speakingChallenge;

  factory PhraseVideoCard.fromJson(Map<String, dynamic> json) {
    final rawScenes = json['scenes'];
    return PhraseVideoCard(
      phrase: _string(json['phrase']),
      meaningVi: _string(json['meaningVi']),
      exampleSentence: _string(json['exampleSentence']),
      hook: _string(json['hook']),
      scenes: rawScenes is List
          ? rawScenes
                .whereType<Map>()
                .map(
                  (item) => PhraseVideoScene.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : const [],
      voiceOver: _string(json['voiceOver']),
      captions: _stringList(json['captions']),
      speakingChallenge: _string(json['speakingChallenge']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phrase': phrase,
      'meaningVi': meaningVi,
      'exampleSentence': exampleSentence,
      'hook': hook,
      'scenes': scenes.map((scene) => scene.toJson()).toList(),
      'voiceOver': voiceOver,
      'captions': captions,
      'speakingChallenge': speakingChallenge,
    };
  }

  void validate() {
    if (phrase.trim().isEmpty ||
        meaningVi.trim().isEmpty ||
        exampleSentence.trim().isEmpty ||
        speakingChallenge.trim().isEmpty) {
      throw const FormatException(
        'Phrase video card is missing required fields.',
      );
    }
    if (scenes.isEmpty || captions.isEmpty) {
      throw const FormatException(
        'Phrase video card needs scenes and captions.',
      );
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

class PhraseVideoScene {
  const PhraseVideoScene({
    required this.title,
    required this.visualDescription,
    required this.narration,
  });

  final String title;
  final String visualDescription;
  final String narration;

  factory PhraseVideoScene.fromJson(Map<String, dynamic> json) {
    return PhraseVideoScene(
      title: json['title']?.toString().trim() ?? '',
      visualDescription: json['visualDescription']?.toString().trim() ?? '',
      narration: json['narration']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'visualDescription': visualDescription,
      'narration': narration,
    };
  }
}
