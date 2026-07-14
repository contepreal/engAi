import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  TtsService({FlutterTts? flutterTts}) : _tts = flutterTts ?? FlutterTts();

  final FlutterTts _tts;
  bool _configured = false;

  Future<void> speak(String text) async {
    if (text.trim().isEmpty) {
      return;
    }
    await _configure();
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> speakAndWait(String text) async {
    await speak(text);
  }

  Future<void> stop() => _tts.stop();

  Future<void> _configure() async {
    if (_configured) {
      return;
    }
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.46);
    await _tts.setPitch(1);
    await _tts.awaitSpeakCompletion(true);
    _configured = true;
  }
}
