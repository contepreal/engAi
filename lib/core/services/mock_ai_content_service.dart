import '../../features/daily_lesson/models/daily_lesson.dart';
import '../../features/daily_lesson/models/phrasal_verb_lesson.dart';
import '../../features/daily_lesson/models/phrase_video_card.dart';
import '../../features/daily_lesson/models/roleplay_scenario.dart';
import '../../features/daily_lesson/models/vocabulary_item.dart';
import '../../features/roleplay/models/chat_message.dart';
import '../../features/search/models/professional_english_result.dart';
import '../../features/search/models/vocabulary_lookup_result.dart';
import '../utils/text_similarity.dart';
import 'ai_content_service.dart';

class MockAiContentService implements AiContentService {
  @override
  Future<DailyLesson> generateDailyLesson({
    required String date,
    required String level,
    required String theme,
    required String learnerProfile,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return mockLesson(date: date);
  }

  @override
  Future<String?> generateImageBase64({required String prompt}) async => null;

  @override
  Future<PronunciationFeedback> evaluatePronunciation({
    required String targetText,
    required String userTranscript,
  }) async {
    final score = TextSimilarity.score(targetText, userTranscript);
    return PronunciationFeedback(
      score: score,
      positiveFeedback: score >= 80
          ? 'Rất tốt. Bạn nói khá sát câu mẫu.'
          : score >= 55
          ? 'Bạn đã bắt được một số từ khóa quan trọng.'
          : 'Không sao, bước này cần nghe lại và nói chậm hơn.',
      correction: score >= 80
          ? 'Giữ nhịp nói tự nhiên và rõ âm cuối.'
          : 'So sánh lại transcript với câu mẫu, đặc biệt là các từ còn thiếu.',
      practiceTip:
          'Nghe mẫu một lần, chia câu thành cụm ngắn, rồi nói lại trọn câu.',
      shouldRepeat: score < 80,
    );
  }

  @override
  Future<RoleplayReply> generateRoleplayReply({
    required RoleplayScenario scenario,
    required List<ChatMessage> messages,
    required int userTurnCount,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (userTurnCount >= 5) {
      return const RoleplayReply(
        reply: 'Thanks. Let me summarize your answer and give feedback.',
        isFinished: true,
        feedbackVi:
            'Bạn giao tiếp rõ ý và giữ được giọng chuyên nghiệp. Hãy dùng thêm cấu trúc mềm như "based on our current progress" và nói rõ rủi ro kèm giải pháp.',
        suggestedBetterAnswer:
            'Based on our current progress, Friday is possible if we reduce the scope and get quick feedback by Wednesday.',
        usefulPhrases: [
          'based on our current progress',
          'reduce the scope',
          'get quick feedback',
        ],
      );
    }

    final replies = [
      'Thanks for the update. What part of the project is most at risk right now?',
      'That makes sense. What support do you need from me to stay on track?',
      'If we cannot finish everything, what can we deliver by Friday?',
      'How would you explain this timeline to the client in one sentence?',
      'Good. Can you propose the next action and owner?',
    ];

    return RoleplayReply(
      reply: replies[(userTurnCount - 1).clamp(0, replies.length - 1)],
      isFinished: false,
      usefulPhrases: const ['stay on track', 'at risk'],
    );
  }

  @override
  Future<VocabularyLookupResult> lookupVocabulary({
    required String query,
    required String learnerProfile,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final normalized = query.trim().isEmpty ? 'deadline' : query.trim();
    return VocabularyLookupResult(
      query: normalized,
      word: normalized.toLowerCase().contains('follow')
          ? 'follow up on'
          : 'deadline',
      ipa: normalized.toLowerCase().contains('follow')
          ? '/ˈfɑːloʊ ʌp ɑːn/'
          : '/ˈdedlaɪn/',
      partOfSpeech: normalized.toLowerCase().contains('follow')
          ? 'phrasal verb'
          : 'noun',
      meaningVi: normalized.toLowerCase().contains('follow')
          ? 'theo dõi tiếp, nhắc lại để xử lý tiếp'
          : 'hạn chót, thời hạn phải hoàn thành',
      simpleMeaningEn: normalized.toLowerCase().contains('follow')
          ? 'to check again or take action after a previous message or meeting'
          : 'the latest time or date when something must be finished',
      examples: normalized.toLowerCase().contains('follow')
          ? const [
              'I will follow up on the client feedback today.',
              'Could you follow up on the missing information?',
              'Let us follow up on this after the meeting.',
            ]
          : const [
              'The deadline is Friday afternoon.',
              'We need to agree on a realistic deadline.',
              'I am concerned that this deadline is too tight.',
            ],
      workplaceExamples: normalized.toLowerCase().contains('follow')
          ? const [
              'I will follow up on the action items and update the team.',
              'Please follow up on the contract changes with Legal.',
              'Can you follow up on the payment status with Finance?',
            ]
          : const [
              'Given the current workload, the deadline may be difficult to meet.',
              'We can meet the deadline if we reduce the scope.',
              'This is a tight deadline, so we may need extra support.',
            ],
      collocations: normalized.toLowerCase().contains('follow')
          ? const [
              'follow up on an email',
              'follow up on feedback',
              'follow up with a client',
              'follow-up meeting',
            ]
          : const [
              'tight deadline',
              'realistic deadline',
              'meet a deadline',
              'extend a deadline',
            ],
      commonMistakeVi: normalized.toLowerCase().contains('follow')
          ? 'Khi có object là việc cần xử lý, dùng "follow up on", ví dụ "follow up on the email".'
          : 'Không nói "deadline is hurry". Hãy nói "the deadline is tight" hoặc "urgent".',
      memoryTipVi: normalized.toLowerCase().contains('follow')
          ? 'Sau meeting, việc chưa xong cần được "follow up on" để tiếp tục chạy.'
          : 'Deadline là "đường giới hạn cuối"; nếu sát quá thì dùng "tight deadline".',
    );
  }

  @override
  Future<ProfessionalEnglishResult> transformVietnameseToProfessionalEnglish({
    required String vietnameseIdea,
    required String learnerProfile,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final original = vietnameseIdea.trim().isEmpty
        ? 'Em muốn nói với sếp là deadline này hơi gấp và cần thêm người hỗ trợ.'
        : vietnameseIdea.trim();
    return ProfessionalEnglishResult(
      originalVi: original,
      natural:
          'I think this deadline is a bit tight, and we may need additional support.',
      moreProfessional:
          'Given the current workload, I am concerned that the deadline may be difficult to meet without additional support.',
      moreDirect: 'We will need more support if we want to meet this deadline.',
      moreDiplomatic:
          'To make sure we can deliver this properly, we may need to either extend the deadline or add more support.',
      explanationVi:
          'Bản professional nêu bối cảnh trước, dùng "I am concerned" để lịch sự nhưng rõ ràng, rồi đưa điều kiện cần để đạt deadline.',
      usefulPhrases: const [
        'given the current workload',
        'difficult to meet',
        'additional support',
      ],
    );
  }

  static DailyLesson mockLesson({required String date}) {
    return DailyLesson(
      id: 'mock-$date',
      date: date,
      level: 'B2',
      theme: 'Project Communication',
      vocabulary: const [
        VocabularyItem(
          word: 'feasible',
          ipa: '/ˈfiːzəbl/',
          partOfSpeech: 'adjective',
          meaningVi: 'khả thi, có thể làm được',
          simpleMeaningEn: 'possible and practical to do',
          exampleSentence:
              'The plan is feasible if everyone agrees on the scope.',
          workplaceSentence:
              'Is it feasible to finish the client report before Friday?',
          collocations: [
            'feasible plan',
            'financially feasible',
            'technically feasible',
          ],
          commonMistakeVi:
              'Không dùng "feasible for do". Hãy dùng "feasible to do something".',
          memoryTipVi:
              'Hãy nhớ "feasible" gần nghĩa với "possible + practical", không chỉ là có thể về lý thuyết.',
          imagePrompt:
              'A project team checking a realistic Friday deadline on a planning board.',
          speakLoop: [
            'feasible',
            'a feasible plan',
            'It is feasible.',
            'Is it feasible?',
            'Is it feasible today?',
            'Is it feasible for our team?',
            'Is it feasible to finish this?',
            'Is it feasible to finish this by Friday?',
            'Is it feasible to finish the report by Friday?',
            'Is it feasible to finish the client report before Friday?',
          ],
          quizQuestion: 'Which sentence uses "feasible" correctly?',
          quizOptions: [
            'It is feasible to complete the task.',
            'It feasible the task.',
            'We feasible the report.',
            'The feasible is late.',
          ],
          correctAnswer: 'It is feasible to complete the task.',
        ),
        VocabularyItem(
          word: 'substantial',
          ipa: '/səbˈstænʃl/',
          partOfSpeech: 'adjective',
          meaningVi: 'đáng kể, lớn, quan trọng',
          simpleMeaningEn: 'large or important enough to notice',
          exampleSentence:
              'The new process saved a substantial amount of time.',
          workplaceSentence:
              'We need substantial feedback before we finalize the proposal.',
          collocations: [
            'substantial improvement',
            'substantial amount',
            'substantial impact',
          ],
          commonMistakeVi:
              'Đừng dùng "very substantial much". "Substantial" đã mang nghĩa mạnh.',
          memoryTipVi:
              'Nghĩ đến "substance" là phần cốt lõi, nên "substantial" là có trọng lượng thật.',
          imagePrompt:
              'A professional showing a chart with a clear improvement after a process change.',
          speakLoop: [
            'substantial',
            'substantial feedback',
            'a substantial improvement',
            'We made substantial progress.',
            'We need substantial feedback.',
            'We need substantial feedback today.',
            'We need substantial feedback from the client.',
            'We need substantial feedback before we finalize it.',
            'We need substantial feedback before we finalize the proposal.',
            'We need substantial feedback before we finalize the client proposal.',
          ],
          quizQuestion: 'What does "substantial" usually mean?',
          quizOptions: ['đáng kể', 'nhỏ xíu', 'không rõ ràng', 'tạm thời'],
          correctAnswer: 'đáng kể',
        ),
        VocabularyItem(
          word: 'overlook',
          ipa: '/ˌoʊvərˈlʊk/',
          partOfSpeech: 'verb',
          meaningVi: 'bỏ sót, không nhận ra',
          simpleMeaningEn: 'to fail to notice something',
          exampleSentence: 'I overlooked a small mistake in the spreadsheet.',
          workplaceSentence:
              'Let us review the timeline again so we do not overlook any dependency.',
          collocations: [
            'overlook a detail',
            'overlook a risk',
            'overlook an issue',
          ],
          commonMistakeVi:
              '"Overlook" không phải lúc nào cũng là "nhìn qua". Trong công việc thường là "bỏ sót".',
          memoryTipVi:
              'Tưởng tượng bạn nhìn "over" một thứ và không thấy nó, tức là bỏ sót.',
          imagePrompt:
              'A project manager spotting a missed dependency on a clean task board.',
          speakLoop: [
            'overlook',
            'overlook a detail',
            'Do not overlook it.',
            'Do not overlook the risk.',
            'We might overlook a dependency.',
            'We might overlook an important dependency.',
            'Let us review it again.',
            'Let us review the timeline again.',
            'Let us review the timeline again so we do not overlook anything.',
            'Let us review the timeline again so we do not overlook any dependency.',
          ],
          quizQuestion:
              'Choose the closest meaning of "overlook" in this lesson.',
          quizOptions: ['bỏ sót', 'đẩy nhanh', 'đồng ý', 'giải thích'],
          correctAnswer: 'bỏ sót',
        ),
        VocabularyItem(
          word: 'clarify',
          ipa: '/ˈklærəfaɪ/',
          partOfSpeech: 'verb',
          meaningVi: 'làm rõ, giải thích rõ hơn',
          simpleMeaningEn: 'to make something easier to understand',
          exampleSentence: 'Could you clarify what you mean by final version?',
          workplaceSentence:
              'I would like to clarify the acceptance criteria before development starts.',
          collocations: [
            'clarify a point',
            'clarify expectations',
            'clarify requirements',
          ],
          commonMistakeVi:
              'Không nói "clarify me". Hãy nói "clarify the point" hoặc "explain it to me".',
          memoryTipVi: '"Clear" là rõ ràng. "Clarify" là làm cho nó rõ hơn.',
          imagePrompt:
              'Two colleagues turning a confusing requirement into a clear checklist.',
          speakLoop: [
            'clarify',
            'clarify a point',
            'Could you clarify?',
            'Could you clarify this point?',
            'Could you clarify the requirement?',
            'Could you clarify the acceptance criteria?',
            'I would like to clarify this first.',
            'I would like to clarify the acceptance criteria.',
            'I would like to clarify the acceptance criteria before we start.',
            'I would like to clarify the acceptance criteria before development starts.',
          ],
          quizQuestion: 'Which phrase is natural?',
          quizOptions: [
            'clarify the requirements',
            'clarify me the requirements',
            'clarify to doing',
            'clarify very understand',
          ],
          correctAnswer: 'clarify the requirements',
        ),
        VocabularyItem(
          word: 'constraint',
          ipa: '/kənˈstreɪnt/',
          partOfSpeech: 'noun',
          meaningVi: 'ràng buộc, hạn chế',
          simpleMeaningEn: 'a limit that affects what you can do',
          exampleSentence: 'Budget is the main constraint for this campaign.',
          workplaceSentence:
              'The biggest constraint is that the design must be approved by Wednesday.',
          collocations: [
            'budget constraint',
            'time constraint',
            'technical constraint',
          ],
          commonMistakeVi:
              'Không dùng "constrainted". Tính từ đúng là "constrained" hoặc nói "there is a constraint".',
          memoryTipVi:
              'Nghĩ "constraint" là sợi dây buộc kế hoạch lại, khiến ta phải chọn cách thực tế.',
          imagePrompt:
              'A team balancing time, budget, and quality blocks on a project desk.',
          speakLoop: [
            'constraint',
            'time constraint',
            'a budget constraint',
            'We have a constraint.',
            'We have a time constraint.',
            'The main constraint is time.',
            'The biggest constraint is approval.',
            'The biggest constraint is design approval.',
            'The biggest constraint is that design must be approved.',
            'The biggest constraint is that the design must be approved by Wednesday.',
          ],
          quizQuestion: 'A "constraint" is usually...',
          quizOptions: ['a limit', 'a celebration', 'a bonus', 'a prediction'],
          correctAnswer: 'a limit',
        ),
      ],
      phrasalVerb: const PhrasalVerbLesson(
        phrasalVerb: 'follow up on',
        meaningVi: 'theo dõi tiếp, hỏi/nhắc lại để xử lý tiếp',
        simpleMeaningEn:
            'to check again or take action after a previous conversation or task',
        useCases: [
          'follow up on an email',
          'follow up on a client request',
          'follow up on action items after a meeting',
        ],
        examples: [
          'I will follow up on the client feedback this afternoon.',
          'Could you follow up on the missing numbers?',
          'Let us follow up on the action items tomorrow.',
        ],
        miniDialogue: [
          'Manager: Did we get the client approval?',
          'You: Not yet, but I will follow up on it today.',
          'Manager: Great. Please update the team after you hear back.',
        ],
        commonMistakeVi:
            'Đừng nói "follow up the email" khi muốn nói kiểm tra tiếp. Hãy dùng "follow up on the email".',
        memoryTipVi:
            'Sau cuộc họp, việc chưa xong vẫn cần bạn "follow up on" để nó tiếp tục chạy.',
        practiceQuestion:
            'How would you say: "Tôi sẽ nhắc lại với khách hàng về phản hồi đó"?',
        suggestedAnswer: 'I will follow up with the client on that feedback.',
        speakingDrillSentence:
            'I will follow up on the client feedback this afternoon.',
      ),
      phraseVideo: const PhraseVideoCard(
        phrase: 'a tight deadline',
        meaningVi: 'hạn chót gấp, thời hạn rất sát',
        exampleSentence: 'We are working with a tight deadline this week.',
        hook: 'Khi deadline quá sát, đừng chỉ nói "very urgent".',
        scenes: [
          PhraseVideoScene(
            title: 'Scene 1',
            visualDescription:
                'A calendar shows Friday while a project team reviews tasks.',
            narration: 'We have a tight deadline this week.',
          ),
          PhraseVideoScene(
            title: 'Scene 2',
            visualDescription:
                'A teammate suggests reducing scope and confirming priorities.',
            narration: 'Let us focus on the must-have items first.',
          ),
          PhraseVideoScene(
            title: 'Scene 3',
            visualDescription:
                'The team sends a concise update to the manager.',
            narration: 'We can still deliver if we manage the scope carefully.',
          ),
        ],
        voiceOver:
            'When the deadline is very close, say: We are working with a tight deadline.',
        captions: [
          'A tight deadline = hạn chót rất sát',
          'Use it in meetings and project updates',
          'We are working with a tight deadline this week',
        ],
        speakingChallenge:
            'Say one sentence about your current project using "a tight deadline".',
      ),
      roleplayScenario: const RoleplayScenario(
        title: 'Can we finish by Friday?',
        aiRole: 'Manager',
        learnerRole: 'Project owner',
        context:
            'Your manager asks whether the team can finish an important project by Friday.',
        goal:
            'Explain progress, constraints, and a realistic plan in professional English.',
        openingMessage:
            'Hi, can your team finish the project by Friday? I need a realistic update.',
        usefulPhrases: [
          'Based on our current progress...',
          'The main constraint is...',
          'A feasible option would be...',
        ],
      ),
    );
  }
}
