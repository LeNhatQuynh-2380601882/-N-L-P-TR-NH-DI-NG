import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Dịch vụ chuyển văn bản thành giọng nói (TTS) hỗ trợ đa ngôn ngữ (`vi-VN` / `en-US`)
/// và xử lý lỗi an toàn khi thiết bị chưa cài gói giọng đọc.
class TtsService {
  TtsService._();

  /// Constructor dành cho subclass/mock trong unit test.
  @visibleForTesting
  TtsService.protected();

  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();
  bool _daKhoiTao = false;
  String _currentLanguage = 'vi-VN';

  String get currentLanguage => _currentLanguage;

  Future<void> init({String languageCode = 'vi-VN'}) async {
    try {
      await _tts.setLanguage(languageCode);
      await _tts.setPitch(1.0);
      _currentLanguage = languageCode;
      _daKhoiTao = true;
    } catch (e) {
      debugPrint('Khởi tạo TTS ($languageCode) thất bại: $e');
    }
  }

  Future<void> speak(
    String text, {
    double speechRate = 0.5,
    String languageCode = 'vi-VN',
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    try {
      if (!_daKhoiTao || _currentLanguage != languageCode) {
        await init(languageCode: languageCode);
      }
      await _tts.stop();
      await _tts.setSpeechRate(speechRate.clamp(0.1, 1.0));
      await _tts.speak(trimmed);
    } catch (e) {
      debugPrint('Đọc TTS thất bại: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('Dừng TTS thất bại: $e');
    }
  }
}
