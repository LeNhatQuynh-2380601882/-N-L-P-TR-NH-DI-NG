import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Giao diện tối giản bao bọc engine đọc văn bản để dễ kiểm thử.
abstract interface class TtsEngine {
  Future<void> setLanguage(String language);
  Future<void> setPitch(double pitch);
  Future<void> setVolume(double volume);
  Future<void> setSpeechRate(double rate);
  Future<void> speak(String text);
  Future<void> stop();
}

class _FlutterTtsEngine implements TtsEngine {
  FlutterTts? _tts;

  FlutterTts get _instance => _tts ??= FlutterTts();

  @override
  Future<void> setLanguage(String language) => _instance.setLanguage(language);

  @override
  Future<void> setPitch(double pitch) => _instance.setPitch(pitch);

  @override
  Future<void> setVolume(double volume) => _instance.setVolume(volume);

  @override
  Future<void> setSpeechRate(double rate) => _instance.setSpeechRate(rate);

  @override
  Future<void> speak(String text) => _instance.speak(text);

  @override
  Future<void> stop() => _instance.stop();
}

/// Dịch vụ chuyển văn bản thành giọng nói tiếng Việt (`vi-VN`).
class TtsService {
  TtsService._({TtsEngine? engine}) : _engine = engine ?? _FlutterTtsEngine();

  @visibleForTesting
  factory TtsService.forTesting(TtsEngine engine) => TtsService._(engine: engine);

  static final TtsService instance = TtsService._();

  static const String defaultLanguage = 'vi-VN';
  static const double defaultSpeechRate = 0.5;
  static const double minSpeechRate = 0.1;
  static const double maxSpeechRate = 1.0;

  final TtsEngine _engine;
  bool _daKhoiTao = false;
  double _tocDoHienTai = defaultSpeechRate;

  bool get isInitialized => _daKhoiTao;
  double get currentSpeechRate => _tocDoHienTai;

  /// Chuẩn hóa tốc độ đọc về khoảng hợp lệ của `flutter_tts` [0.1, 1.0].
  static double clampSpeechRate(double speechRate) {
    if (speechRate.isNaN) return defaultSpeechRate;
    return speechRate.clamp(minSpeechRate, maxSpeechRate).toDouble();
  }

  /// Khởi tạo bộ đọc tiếng Việt với âm lượng và cao độ chuẩn.
  Future<void> init() async {
    try {
      await _engine.setLanguage(defaultLanguage);
      await _engine.setPitch(1.0);
      await _engine.setVolume(1.0);
      await _engine.setSpeechRate(_tocDoHienTai);
      _daKhoiTao = true;
    } on MissingPluginException catch (e) {
      debugPrint('TTS không khả dụng trên môi trường hiện tại: $e');
    } on PlatformException catch (e) {
      debugPrint('Không thể khởi tạo TTS: $e');
    }
  }

  /// Cập nhật tốc độ đọc hiện tại.
  Future<void> setSpeechRate(double speechRate) async {
    final tocDoHopLe = clampSpeechRate(speechRate);
    _tocDoHienTai = tocDoHopLe;
    if (!_daKhoiTao) await init();
    try {
      await _engine.setSpeechRate(tocDoHopLe);
    } on MissingPluginException catch (e) {
      debugPrint('TTS không khả dụng khi đặt tốc độ đọc: $e');
    } on PlatformException catch (e) {
      debugPrint('Không thể đặt tốc độ đọc TTS: $e');
    }
  }

  /// Đọc [text] bằng tiếng Việt với tốc độ [speechRate].
  Future<void> speak(
    String text, {
    double speechRate = defaultSpeechRate,
  }) async {
    final noiDung = text.trim();
    if (noiDung.isEmpty) return;

    final tocDoHopLe = clampSpeechRate(speechRate);
    _tocDoHienTai = tocDoHopLe;

    if (!_daKhoiTao) await init();
    try {
      await _engine.stop();
      await _engine.setSpeechRate(tocDoHopLe);
      await _engine.speak(noiDung);
    } on MissingPluginException catch (e) {
      debugPrint('TTS không khả dụng khi đọc: $e');
    } on PlatformException catch (e) {
      debugPrint('Lỗi phát giọng nói TTS: $e');
    }
  }

  /// Dừng phát giọng nói ngay lập tức.
  Future<void> stop() async {
    try {
      await _engine.stop();
    } on MissingPluginException catch (e) {
      debugPrint('TTS không khả dụng khi dừng: $e');
    } on PlatformException catch (e) {
      debugPrint('Lỗi dừng TTS: $e');
    }
  }
}
