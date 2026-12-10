import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  TtsService._();

  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();
  bool _daKhoiTao = false;

  Future<void> init() async {
    await _tts.setLanguage('vi-VN');
    await _tts.setPitch(1.0);
    _daKhoiTao = true;
  }

  Future<void> speak(String text, {double speechRate = 0.5}) async {
    if (!_daKhoiTao) await init();
    await _tts.stop();
    await _tts.setSpeechRate(speechRate);
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}
