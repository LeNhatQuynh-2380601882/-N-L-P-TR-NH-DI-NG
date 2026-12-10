abstract final class VaiTro {
  static const String user = 'USER';
  static const String caregiver = 'CAREGIVER';
  static const String admin = 'ADMIN';
}

abstract final class LoaiCauHoi {
  static const String imageQuiz = 'IMAGE_QUIZ';
  static const String cameraPractice = 'CAMERA_PRACTICE';
}

abstract final class MaNhanDienAI {
  static const String oneFinger = 'ONE_FINGER';
  static const String twoFingers = 'TWO_FINGERS';
  static const String threeFingers = 'THREE_FINGERS';
  static const String openPalm = 'OPEN_PALM';
  static const String fist = 'FIST';

  static const List<String> all = [
    oneFinger,
    twoFingers,
    threeFingers,
    openPalm,
    fist,
  ];
}
