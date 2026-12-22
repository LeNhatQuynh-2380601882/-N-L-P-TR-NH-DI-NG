package com.nhom5.handspeak_mobile_app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var handLandmarkerChannel: HandLandmarkerChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        handLandmarkerChannel = HandLandmarkerChannel(
            context = applicationContext,
            messenger = flutterEngine.dartExecutor.binaryMessenger,
        )
    }

    override fun onDestroy() {
        handLandmarkerChannel?.disposeLandmarker()
        handLandmarkerChannel = null
        super.onDestroy()
    }
}
