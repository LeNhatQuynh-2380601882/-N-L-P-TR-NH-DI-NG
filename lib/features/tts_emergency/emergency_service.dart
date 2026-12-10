import 'package:vibration/vibration.dart';

class EmergencyService {
  EmergencyService._();

  static final EmergencyService instance = EmergencyService._();

  Future<void> trigger() async {
    final coRung = await Vibration.hasVibrator();
    if (coRung == true) {
      await Vibration.vibrate(pattern: const [0, 600, 200, 600, 200, 600]);
    }
  }
}
