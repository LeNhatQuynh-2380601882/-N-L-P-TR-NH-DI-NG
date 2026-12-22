import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_settings_provider.dart';

/// Bộ chuỗi đa ngôn ngữ Việt / Anh offline (không cần cấu hình phức tạp).
class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  bool get isEn => language == AppLanguage.en;

  static AppStrings of(BuildContext context) {
    try {
      final settings = context.watch<AppSettingsProvider>();
      return AppStrings(settings.language);
    } catch (_) {
      return const AppStrings(AppLanguage.vi);
    }
  }

  static AppStrings read(BuildContext context) {
    try {
      final settings = context.read<AppSettingsProvider>();
      return AppStrings(settings.language);
    } catch (_) {
      return const AppStrings(AppLanguage.vi);
    }
  }

  String t(String vi, String en) => isEn ? en : vi;

  // --- Điều hướng ---
  String get navCommunication => t('Giao tiếp', 'Communicate');
  String get navDictionary => t('Từ điển', 'Dictionary');
  String get navPractice => t('Luyện tập', 'Practice');
  String get navHistory => t('Lịch sử', 'History');
  String get navAccount => t('Tài khoản', 'Account');

  // --- Chung ---
  String get retry => t('Thử lại', 'Retry');
  String get loading => t('Đang tải dữ liệu...', 'Loading...');
  String get toggleThemeTooltip =>
      t('Chuyển chế độ sáng / tối', 'Toggle light / dark mode');
  String get toggleLanguageTooltip =>
      t('Đổi ngôn ngữ Việt / Anh', 'Switch Vietnamese / English');
  String get sosLabel => 'SOS';

  // --- Giao tiếp ---
  String get commTitle => t('Giao tiếp', 'Communication');
  String get commPrompt => t(
        'Hãy làm một cử chỉ trước camera',
        'Make a hand gesture in front of the camera',
      );
  String get commProcessing =>
      t('Đang xử lý cử chỉ...', 'Processing gesture...');
  String get commError => t(
        'Không thể xử lý cử chỉ. Vui lòng thử lại.',
        'Could not process gesture. Please try again.',
      );
  String get commSosActive => t(
        'ĐANG KÍCH HOẠT CẢNH BÁO KHẨN CẤP (SOS)',
        'EMERGENCY ALERT (SOS) ACTIVE',
      );
  String get commRepeatBtn => t('Đọc lại', 'Repeat');
  String get commQuickSosBtn => t('SOS khẩn cấp', 'Quick SOS');
  String get commStopSosBtn => t('Tắt báo động SOS', 'Stop SOS Alarm');
  String get commSosStopped => t('Đã tắt báo động SOS', 'SOS alarm stopped');

  // --- Luyện tập ---
  String get practiceTitle => t('Luyện tập', 'Practice');
  String get practiceChooseMode =>
      t('Chọn hình thức luyện tập', 'Choose a practice mode');
  String get practiceSubtitle => t(
        'Làm trắc nghiệm ghi nhớ ý nghĩa ký hiệu hoặc thực hành trực tiếp '
        'trước camera với khuôn khung xương 21 điểm cố định sẵn.',
        'Take a sign-meaning quiz or practice live in front of the camera '
        'using fixed 21-point hand skeleton templates.',
      );
  String get quizCardTitle =>
      t('Trắc nghiệm nhận diện ký hiệu', 'Sign Recognition Quiz');
  String get quizCardDesc => t(
        '10 câu hỏi trắc nghiệm 4 đáp án (A, B, C, D) kèm mô phỏng '
        'khuôn tay và giải thích ý nghĩa tâm lý.',
        '10 multiple-choice questions (A, B, C, D) with hand-template '
        'previews and psychological explanations.',
      );
  String get quizStartBtn => t('Bắt đầu trắc nghiệm', 'Start Quiz');
  String get cameraCoreTitle =>
      t('Camera: Bộ cử chỉ giao tiếp cơ bản', 'Camera: Core Communication Signs');
  String get cameraCoreDesc => t(
        '5 cử chỉ thiết yếu (1, 2, 3 ngón, Xòe tay, Nắm tay SOS) — '
        'chấm điểm trực tiếp 0–100% và gợi ý chỉnh từng ngón.',
        '5 essential gestures (1, 2, 3 fingers, Open palm, SOS Fist) — '
        'live 0–100% scoring with per-finger hints.',
      );
  String get cameraExtTitle => t(
        'Camera: Chữ cái & Cử chỉ mở rộng (KVSL)',
        'Camera: Extended Signs & Alphabet (KVSL)',
      );
  String get cameraExtDesc => t(
        '4 khuôn mở rộng lấy cảm hứng từ bộ KVSL: Số 4, Ngón cái đồng ý, '
        'Ký hiệu OK, Chữ L.',
        '4 extended KVSL-inspired templates: Four fingers, Thumbs up, '
        'OK sign, Letter L.',
      );
  String get cameraStartBtn =>
      t('Bắt đầu luyện tập với Camera', 'Start Camera Practice');
  String get skip => t('Bỏ qua', 'Skip');
  String get correct => t('Chính xác!', 'Correct!');
  String get nextQuestion => t('Câu tiếp theo', 'Next Question');
  String get viewResult => t('Xem kết quả', 'View Result');
  String get practiceAgain => t('Luyện tập lại', 'Practice Again');
  String get chooseAnotherMode => t('Chọn chế độ khác', 'Choose Another Mode');

  // --- Lịch sử ---
  String get historyTitle => t('Lịch sử', 'History');
  String get historyAll => t('Tất cả', 'All');
  String get historySosOnly => t('Chỉ xem SOS', 'SOS Only');
  String get historyEmptyComm => t(
        'Chưa có lịch sử giao tiếp.\nHãy thực hiện cử chỉ ở tab Giao tiếp.',
        'No communication history yet.\nMake a gesture in the Communicate tab.',
      );
  String get historyEmptySos => t(
        'Chưa có cảnh báo SOS nào được ghi nhận.',
        'No SOS alerts recorded yet.',
      );
  String get historyEmptyPractice => t(
        'Chưa có kết quả luyện tập nào.\nHãy hoàn thành một phiên ở tab Luyện tập.',
        'No practice results yet.\nComplete a session in the Practice tab.',
      );

  // --- Từ điển ---
  String get dictTitle => t('Từ điển ký hiệu', 'Sign Dictionary');
  String get dictSearchHint =>
      t('Tìm kiếm ký hiệu hoặc ý nghĩa...', 'Search sign or meaning...');
  String get dictAllTopics => t('Tất cả chủ đề', 'All topics');
  String get dictEmpty =>
      t('Không tìm thấy ký hiệu phù hợp.', 'No matching signs found.');
  String get dictStepsTitle => t('Các bước thực hiện', 'How to perform');
  String get dictPsychologyTitle =>
      t('Giải thích & Ngôn ngữ cơ thể', 'Context & Body Language');
  String get dictSpeakSample => t('Nghe phát âm mẫu', 'Play sample audio');
  String get dictEmergencyBadge => t('Khẩn cấp SOS', 'Emergency SOS');

  // --- Tài khoản & Cài đặt ---
  String get accountTitle => t('Tài khoản & Cài đặt', 'Account & Settings');
  String get appearanceSection => t('Giao diện & Ngôn ngữ', 'Appearance & Language');
  String get darkModeLabel => t('Chế độ tối (Dark Mode)', 'Dark Mode');
  String get languageLabel => t('Ngôn ngữ hiển thị', 'Display Language');
  String get ttsRateLabel => t('Tốc độ giọng đọc (TTS)', 'Speech Rate (TTS)');
  String get testVoiceBtn => t('Nghe thử giọng đọc', 'Test Voice');
  String get profileSection => t('Thông tin người dùng', 'User Profile');
  String get customGestureNote => t(
        'Hỗ trợ 9 khuôn nhận diện 21 điểm khung xương (5 cơ bản + 4 mở rộng KVSL).',
        'Supports 9 21-point hand skeleton templates (5 core + 4 KVSL extended).',
      );
}
