# FluentLoop AI

FluentLoop AI is a Flutter Material 3 MVP for Vietnamese working professionals who want practical upper-intermediate English for work and communication.

## Features

- Daily lesson with 5 vocabulary cards
- AI-ready image prompt and example sentence for each word
- 10-step speak loop with TTS, speech-to-text transcript, score, and feedback
- Phrasal verb lesson with examples and speaking drill
- Short phrase video storyboard/card
- AI role-play workplace conversation with voice input and spoken replies
- Vocabulary lookup with concrete examples, workplace examples, collocations, and Vietnamese notes
- "From Vietnamese to Professional English" rewriting with natural, professional, direct, and diplomatic versions
- Learned vocabulary history saved locally day by day, with grouping by date, theme, and part of speech
- Mock-first mode that runs without any API key
- Optional local testing key storage in Settings

## Run Without An API Key

```bash
flutter pub get
flutter run
```

The app loads a rich mock lesson by default and works without OpenAI.

## Run With An API Key

For local MVP testing:

```bash
flutter run --dart-define=OPENAI_API_KEY=your_key_here
```

You can also paste a key in the Settings tab. Stored keys use `flutter_secure_storage`.

Important: putting an API key directly in a mobile app is only acceptable for MVP/local testing. Production should call OpenAI through a backend proxy so keys, rate limits, and costs are protected.

## Change Models

```bash
flutter run \
  --dart-define=OPENAI_TEXT_MODEL=your_text_model \
  --dart-define=OPENAI_IMAGE_MODEL=your_image_model
```

OpenAI model names and endpoints are centralized in `lib/core/config/app_config.dart`. OpenAI request parsing is isolated in `lib/core/services/openai_content_service.dart`.

Vocabulary lookup and Vietnamese-to-professional-English rewriting prompts are centralized in `lib/core/config/ai_prompts.dart`.

## Known Limitations

- Short phrase video is a storyboard/card only, not real video generation.
- Pronunciation score is transcript-based, not true phoneme-level scoring.
- Roleplay voice uses device speech-to-text plus TTS for the MVP.
- Mobile API-key usage is for local testing only; production needs a backend proxy.
