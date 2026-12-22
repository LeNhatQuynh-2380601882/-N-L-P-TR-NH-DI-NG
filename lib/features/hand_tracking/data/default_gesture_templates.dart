import '../../../core/models/enums.dart';
import '../models/gesture_template.dart';
import '../models/hand_landmark.dart';

/// Mã cử chỉ mở rộng ngoài 5 mã mặc định trong [MaNhanDienAI]
/// (tham khảo thêm từ bộ chủ đề Chữ cái & Số đếm trong dự án KVSL).
abstract final class ExtendedGestureCodes {
  static const String fourFingers = 'FOUR_FINGERS';
  static const String thumbUp = 'THUMB_UP';
  static const String okSign = 'OK_SIGN';
  static const String letterL = 'LETTER_L';
  static const String letterC = 'LETTER_C';
}

/// Bộ khuôn cố định sẵn (Fixed Reference Templates) cho các cử chỉ bàn tay.
/// Mỗi khuôn gồm 21 điểm chuẩn hóa (cổ tay ở (0, 0), độ dài 0->9 = 1.0, trục Y hướng xuống)
/// và bộ quy tắc độ gập từng ngón để chấm điểm trực tiếp & vẽ bóng khuôn mẫu trên camera.
abstract final class DefaultGestureTemplates {
  static final List<GestureTemplate> all = [
    oneFinger,
    twoFingers,
    threeFingers,
    openPalm,
    fist,
    fourFingers,
    thumbUp,
    okSign,
    letterL,
  ];

  static final Map<String, GestureTemplate> byId = {
    for (final t in all) t.maNhanDienAI: t,
  };

  static GestureTemplate? findById(String maNhanDienAI) => byId[maNhanDienAI];

  /// 1 ngón tay (Ngón trỏ duỗi) — Tôi cần uống nước.
  static final GestureTemplate oneFinger = GestureTemplate(
    maNhanDienAI: MaNhanDienAI.oneFinger,
    tenHienThi: 'Một ngón tay',
    moTaNgan: 'Giơ thẳng ngón trỏ, 4 ngón còn lại co vào lòng bàn tay.',
    referenceLandmarks: _buildCanonicalHand(
      thumbExtended: false,
      indexExtended: true,
      middleExtended: false,
      ringExtended: false,
      pinkyExtended: false,
    ),
    fingerRules: const {
      FingerType.thumb: FingerCurlRule.curled(
        minCurl: 0.45,
        weight: 0.7,
        hint: 'Thu ngón cái vào lòng bàn tay',
      ),
      FingerType.indexFinger: FingerCurlRule.extended(
        maxCurl: 0.30,
        weight: 1.4,
        hint: 'Duỗi thẳng ngón trỏ lên trên',
      ),
      FingerType.middle: FingerCurlRule.curled(
        minCurl: 0.58,
        weight: 1.1,
        hint: 'Co ngón giữa xuống',
      ),
      FingerType.ring: FingerCurlRule.curled(
        minCurl: 0.58,
        weight: 1.0,
        hint: 'Co ngón áp út xuống',
      ),
      FingerType.pinky: FingerCurlRule.curled(
        minCurl: 0.58,
        weight: 1.0,
        hint: 'Co ngón út xuống',
      ),
    },
  );

  /// 2 ngón tay (Ngón trỏ & ngón giữa) — Hãy gọi người thân giúp tôi.
  static final GestureTemplate twoFingers = GestureTemplate(
    maNhanDienAI: MaNhanDienAI.twoFingers,
    tenHienThi: 'Hai ngón tay',
    moTaNgan: 'Giơ thẳng ngón trỏ và ngón giữa, 3 ngón còn lại co lại.',
    referenceLandmarks: _buildCanonicalHand(
      thumbExtended: false,
      indexExtended: true,
      middleExtended: true,
      ringExtended: false,
      pinkyExtended: false,
      spreadIndexMiddle: true,
    ),
    fingerRules: const {
      FingerType.thumb: FingerCurlRule.curled(
        minCurl: 0.45,
        weight: 0.7,
        hint: 'Thu ngón cái vào lòng bàn tay',
      ),
      FingerType.indexFinger: FingerCurlRule.extended(
        maxCurl: 0.30,
        weight: 1.3,
        hint: 'Duỗi thẳng ngón trỏ',
      ),
      FingerType.middle: FingerCurlRule.extended(
        maxCurl: 0.30,
        weight: 1.3,
        hint: 'Duỗi thẳng ngón giữa',
      ),
      FingerType.ring: FingerCurlRule.curled(
        minCurl: 0.58,
        weight: 1.1,
        hint: 'Co ngón áp út xuống',
      ),
      FingerType.pinky: FingerCurlRule.curled(
        minCurl: 0.58,
        weight: 1.0,
        hint: 'Co ngón út xuống',
      ),
    },
  );

  /// 3 ngón tay (Ngón trỏ, giữa, áp út) — Tôi cần hỗ trợ vệ sinh.
  static final GestureTemplate threeFingers = GestureTemplate(
    maNhanDienAI: MaNhanDienAI.threeFingers,
    tenHienThi: 'Ba ngón tay',
    moTaNgan: 'Giơ thẳng ngón trỏ, ngón giữa và ngón áp út; co ngón cái và ngón út.',
    referenceLandmarks: _buildCanonicalHand(
      thumbExtended: false,
      indexExtended: true,
      middleExtended: true,
      ringExtended: true,
      pinkyExtended: false,
    ),
    fingerRules: const {
      FingerType.thumb: FingerCurlRule.curled(
        minCurl: 0.45,
        weight: 0.8,
        hint: 'Co ngón cái vào lòng bàn tay',
      ),
      FingerType.indexFinger: FingerCurlRule.extended(
        maxCurl: 0.30,
        weight: 1.2,
        hint: 'Duỗi thẳng ngón trỏ',
      ),
      FingerType.middle: FingerCurlRule.extended(
        maxCurl: 0.30,
        weight: 1.2,
        hint: 'Duỗi thẳng ngón giữa',
      ),
      FingerType.ring: FingerCurlRule.extended(
        maxCurl: 0.32,
        weight: 1.2,
        hint: 'Duỗi thẳng ngón áp út',
      ),
      FingerType.pinky: FingerCurlRule.curled(
        minCurl: 0.55,
        weight: 1.1,
        hint: 'Co ngón út xuống',
      ),
    },
  );

  /// Bàn tay xòe (5 ngón mở) — Xin chào, cảm ơn.
  static final GestureTemplate openPalm = GestureTemplate(
    maNhanDienAI: MaNhanDienAI.openPalm,
    tenHienThi: 'Bàn tay xòe',
    moTaNgan: 'Xòe rộng và duỗi thẳng cả 5 ngón tay hướng về camera.',
    referenceLandmarks: _buildCanonicalHand(
      thumbExtended: true,
      indexExtended: true,
      middleExtended: true,
      ringExtended: true,
      pinkyExtended: true,
    ),
    fingerRules: const {
      FingerType.thumb: FingerCurlRule.extended(
        maxCurl: 0.38,
        weight: 1.0,
        hint: 'Mở rộng ngón cái ra ngoài',
      ),
      FingerType.indexFinger: FingerCurlRule.extended(
        maxCurl: 0.30,
        weight: 1.0,
        hint: 'Duỗi thẳng ngón trỏ',
      ),
      FingerType.middle: FingerCurlRule.extended(
        maxCurl: 0.30,
        weight: 1.0,
        hint: 'Duỗi thẳng ngón giữa',
      ),
      FingerType.ring: FingerCurlRule.extended(
        maxCurl: 0.32,
        weight: 1.0,
        hint: 'Duỗi thẳng ngón áp út',
      ),
      FingerType.pinky: FingerCurlRule.extended(
        maxCurl: 0.34,
        weight: 1.0,
        hint: 'Duỗi thẳng ngón út',
      ),
    },
  );

  /// Nắm tay (5 ngón co chặt) — Khẩn cấp SOS.
  static final GestureTemplate fist = GestureTemplate(
    maNhanDienAI: MaNhanDienAI.fist,
    tenHienThi: 'Nắm tay (SOS)',
    moTaNgan: 'Nắm chặt cả 5 ngón tay lại hướng về phía camera.',
    referenceLandmarks: _buildCanonicalHand(
      thumbExtended: false,
      indexExtended: false,
      middleExtended: false,
      ringExtended: false,
      pinkyExtended: false,
    ),
    fingerRules: const {
      FingerType.thumb: FingerCurlRule.curled(
        minCurl: 0.45,
        weight: 0.8,
        hint: 'Áp sát ngón cái vào nắm tay',
      ),
      FingerType.indexFinger: FingerCurlRule.curled(
        minCurl: 0.60,
        weight: 1.1,
        hint: 'Nắm chặt ngón trỏ lại',
      ),
      FingerType.middle: FingerCurlRule.curled(
        minCurl: 0.60,
        weight: 1.1,
        hint: 'Nắm chặt ngón giữa lại',
      ),
      FingerType.ring: FingerCurlRule.curled(
        minCurl: 0.60,
        weight: 1.1,
        hint: 'Nắm chặt ngón áp út lại',
      ),
      FingerType.pinky: FingerCurlRule.curled(
        minCurl: 0.60,
        weight: 1.1,
        hint: 'Nắm chặt ngón út lại',
      ),
    },
  );

  /// 4 ngón tay (Số 4 trong KVSL `so_dem.json`).
  static final GestureTemplate fourFingers = GestureTemplate(
    maNhanDienAI: ExtendedGestureCodes.fourFingers,
    tenHienThi: 'Bốn ngón tay (Số 4)',
    moTaNgan: 'Giơ thẳng 4 ngón tay, thu ngón cái vào lòng bàn tay.',
    referenceLandmarks: _buildCanonicalHand(
      thumbExtended: false,
      indexExtended: true,
      middleExtended: true,
      ringExtended: true,
      pinkyExtended: true,
    ),
    fingerRules: const {
      FingerType.thumb: FingerCurlRule.curled(
        minCurl: 0.48,
        weight: 1.3,
        hint: 'Thu ngón cái vào lòng bàn tay',
      ),
      FingerType.indexFinger: FingerCurlRule.extended(
        maxCurl: 0.30,
        weight: 1.0,
        hint: 'Duỗi thẳng ngón trỏ',
      ),
      FingerType.middle: FingerCurlRule.extended(
        maxCurl: 0.30,
        weight: 1.0,
        hint: 'Duỗi thẳng ngón giữa',
      ),
      FingerType.ring: FingerCurlRule.extended(
        maxCurl: 0.32,
        weight: 1.0,
        hint: 'Duỗi thẳng ngón áp út',
      ),
      FingerType.pinky: FingerCurlRule.extended(
        maxCurl: 0.34,
        weight: 1.0,
        hint: 'Duỗi thẳng ngón út',
      ),
    },
  );

  /// Ngón cái giơ lên — Tốt / Đồng ý.
  static final GestureTemplate thumbUp = GestureTemplate(
    maNhanDienAI: ExtendedGestureCodes.thumbUp,
    tenHienThi: 'Ngón cái (Đồng ý)',
    moTaNgan: 'Mở thẳng ngón cái, 4 ngón còn lại nắm gọn.',
    referenceLandmarks: _buildCanonicalHand(
      thumbExtended: true,
      indexExtended: false,
      middleExtended: false,
      ringExtended: false,
      pinkyExtended: false,
    ),
    fingerRules: const {
      FingerType.thumb: FingerCurlRule.extended(
        maxCurl: 0.36,
        weight: 1.5,
        hint: 'Duỗi thẳng ngón cái ra',
      ),
      FingerType.indexFinger: FingerCurlRule.curled(
        minCurl: 0.60,
        weight: 1.0,
        hint: 'Co ngón trỏ lại',
      ),
      FingerType.middle: FingerCurlRule.curled(
        minCurl: 0.60,
        weight: 1.0,
        hint: 'Co ngón giữa lại',
      ),
      FingerType.ring: FingerCurlRule.curled(
        minCurl: 0.60,
        weight: 1.0,
        hint: 'Co ngón áp út lại',
      ),
      FingerType.pinky: FingerCurlRule.curled(
        minCurl: 0.60,
        weight: 1.0,
        hint: 'Co ngón út lại',
      ),
    },
  );

  /// Ký hiệu OK — Đầu ngón cái chạm đầu ngón trỏ, 3 ngón còn lại duỗi.
  static final GestureTemplate okSign = GestureTemplate(
    maNhanDienAI: ExtendedGestureCodes.okSign,
    tenHienThi: 'Ký hiệu OK',
    moTaNgan: 'Chạm đầu ngón cái và ngón trỏ tạo vòng tròn, 3 ngón còn lại duỗi thẳng.',
    referenceLandmarks: _buildOkHand(),
    fingerRules: const {
      FingerType.thumb: FingerCurlRule.curved(
        minCurl: 0.22,
        maxCurl: 0.72,
        weight: 1.0,
        hintIfTooCurled: 'Nới nhẹ ngón cái tạo vòng tròn',
        hintIfTooExtended: 'Cong ngón cái chạm đầu ngón trỏ',
      ),
      FingerType.indexFinger: FingerCurlRule.curved(
        minCurl: 0.28,
        maxCurl: 0.78,
        weight: 1.1,
        hintIfTooCurled: 'Nới nhẹ ngón trỏ tạo vòng tròn',
        hintIfTooExtended: 'Cong ngón trỏ chạm đầu ngón cái',
      ),
      FingerType.middle: FingerCurlRule.extended(
        maxCurl: 0.34,
        weight: 1.0,
        hint: 'Duỗi thẳng ngón giữa',
      ),
      FingerType.ring: FingerCurlRule.extended(
        maxCurl: 0.36,
        weight: 1.0,
        hint: 'Duỗi thẳng ngón áp út',
      ),
      FingerType.pinky: FingerCurlRule.extended(
        maxCurl: 0.38,
        weight: 1.0,
        hint: 'Duỗi thẳng ngón út',
      ),
    },
    distanceRules: const [
      LandmarkDistanceRule(
        landmarkA: HandLandmarkIndex.thumbTip,
        landmarkB: HandLandmarkIndex.indexTip,
        maxDistance: 0.42,
        hint: 'Chạm đầu ngón cái và đầu ngón trỏ vào nhau',
      ),
    ],
  );

  /// Chữ L (từ bộ chữ cái KVSL `chu_cai.json`).
  static final GestureTemplate letterL = GestureTemplate(
    maNhanDienAI: ExtendedGestureCodes.letterL,
    tenHienThi: 'Chữ cái L',
    moTaNgan: 'Duỗi thẳng ngón cái và ngón trỏ tạo hình chữ L, 3 ngón còn lại co lại.',
    referenceLandmarks: _buildCanonicalHand(
      thumbExtended: true,
      indexExtended: true,
      middleExtended: false,
      ringExtended: false,
      pinkyExtended: false,
    ),
    fingerRules: const {
      FingerType.thumb: FingerCurlRule.extended(
        maxCurl: 0.36,
        weight: 1.3,
        hint: 'Duỗi ngang ngón cái tạo góc vuông',
      ),
      FingerType.indexFinger: FingerCurlRule.extended(
        maxCurl: 0.30,
        weight: 1.3,
        hint: 'Duỗi thẳng ngón trỏ lên trên',
      ),
      FingerType.middle: FingerCurlRule.curled(
        minCurl: 0.58,
        weight: 1.0,
        hint: 'Co ngón giữa xuống',
      ),
      FingerType.ring: FingerCurlRule.curled(
        minCurl: 0.58,
        weight: 1.0,
        hint: 'Co ngón áp út xuống',
      ),
      FingerType.pinky: FingerCurlRule.curled(
        minCurl: 0.58,
        weight: 1.0,
        hint: 'Co ngón út xuống',
      ),
    },
  );

  /// Sinh 21 tọa độ bàn tay chuẩn hóa (cổ tay ở (0,0), khớp gốc ngón giữa ở (0,-1.0))
  /// có tỷ lệ giải phẫu tự nhiên cho cả chấm điểm hình học lẫn vẽ bóng khuôn mờ.
  static List<HandPoint> _buildCanonicalHand({
    required bool thumbExtended,
    required bool indexExtended,
    required bool middleExtended,
    required bool ringExtended,
    required bool pinkyExtended,
    bool spreadIndexMiddle = false,
  }) {
    final lm = List<HandPoint>.filled(HandLandmarkIndex.count, const HandPoint(0, 0));

    // 0: Cổ tay
    lm[0] = const HandPoint(0.0, 0.0);

    // 1-4: Ngón cái
    lm[1] = const HandPoint(-0.34, -0.22);
    if (thumbExtended) {
      lm[2] = const HandPoint(-0.62, -0.46);
      lm[3] = const HandPoint(-0.86, -0.70);
      lm[4] = const HandPoint(-1.08, -0.94);
    } else {
      lm[2] = const HandPoint(-0.46, -0.48);
      lm[3] = const HandPoint(-0.22, -0.66);
      lm[4] = const HandPoint(0.06, -0.68);
    }

    // 5-8: Ngón trỏ
    lm[5] = const HandPoint(-0.34, -0.96);
    if (indexExtended) {
      final dx = spreadIndexMiddle ? -0.18 : -0.06;
      lm[6] = HandPoint(-0.34 + dx * 0.4, -1.36);
      lm[7] = HandPoint(-0.34 + dx * 0.75, -1.68);
      lm[8] = HandPoint(-0.34 + dx, -1.96);
    } else {
      lm[6] = const HandPoint(-0.36, -1.24);
      lm[7] = const HandPoint(-0.32, -0.94);
      lm[8] = const HandPoint(-0.28, -0.72);
    }

    // 9-12: Ngón giữa (9 ở đúng (0, -1.0) -> scale chuẩn = 1.0)
    lm[9] = const HandPoint(0.0, -1.0);
    if (middleExtended) {
      final dx = spreadIndexMiddle ? 0.14 : 0.0;
      lm[10] = HandPoint(dx * 0.4, -1.44);
      lm[11] = HandPoint(dx * 0.75, -1.78);
      lm[12] = HandPoint(dx, -2.08);
    } else {
      lm[10] = const HandPoint(0.0, -1.28);
      lm[11] = const HandPoint(0.0, -0.96);
      lm[12] = const HandPoint(0.0, -0.72);
    }

    // 13-16: Ngón áp út
    lm[13] = const HandPoint(0.30, -0.94);
    if (ringExtended) {
      lm[14] = const HandPoint(0.34, -1.34);
      lm[15] = const HandPoint(0.38, -1.66);
      lm[16] = const HandPoint(0.42, -1.94);
    } else {
      lm[14] = const HandPoint(0.30, -1.20);
      lm[15] = const HandPoint(0.28, -0.92);
      lm[16] = const HandPoint(0.24, -0.70);
    }

    // 17-20: Ngón út
    lm[17] = const HandPoint(0.58, -0.82);
    if (pinkyExtended) {
      lm[18] = const HandPoint(0.66, -1.14);
      lm[19] = const HandPoint(0.74, -1.40);
      lm[20] = const HandPoint(0.82, -1.64);
    } else {
      lm[18] = const HandPoint(0.56, -1.04);
      lm[19] = const HandPoint(0.50, -0.82);
      lm[20] = const HandPoint(0.44, -0.64);
    }

    return lm;
  }

  static List<HandPoint> _buildOkHand() {
    final lm = _buildCanonicalHand(
      thumbExtended: true,
      indexExtended: true,
      middleExtended: true,
      ringExtended: true,
      pinkyExtended: true,
    );
    // Cong ngón cái và ngón trỏ chạm nhau tạo vòng tròn OK
    lm[2] = const HandPoint(-0.56, -0.50);
    lm[3] = const HandPoint(-0.62, -0.84);
    lm[4] = const HandPoint(-0.42, -1.12);

    lm[6] = const HandPoint(-0.42, -1.36);
    lm[7] = const HandPoint(-0.46, -1.32);
    lm[8] = const HandPoint(-0.40, -1.14);
    return lm;
  }
}
