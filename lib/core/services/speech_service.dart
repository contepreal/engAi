import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class SpeechService {
  SpeechService({SpeechToText? speechToText})
    : _speech = speechToText ?? SpeechToText();

  final SpeechToText _speech;
  bool _initialized = false;

  bool get isListening => _speech.isListening;

  Future<bool> initialize() async {
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      return false;
    }
    if (_initialized) {
      return true;
    }
    _initialized = await _speech.initialize();
    return _initialized;
  }

  Future<bool> startListening({
    required void Function(String transcript) onResult,
  }) async {
    final ready = await initialize();
    if (!ready) {
      return false;
    }
    await _speech.listen(
      listenOptions: SpeechListenOptions(
        localeId: 'en_US',
        partialResults: true,
      ),
      onResult: (SpeechRecognitionResult result) {
        onResult(result.recognizedWords);
      },
    );
    return true;
  }

  Future<void> stop() async {
    if (_speech.isListening) {
      await _speech.stop();
    }
  }
}
