package com.nhom5.handspeak_mobile_app

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageFormat
import android.graphics.Matrix
import android.graphics.Rect
import android.graphics.YuvImage
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import com.google.mediapipe.framework.image.BitmapImageBuilder
import com.google.mediapipe.tasks.core.BaseOptions
import com.google.mediapipe.tasks.vision.core.RunningMode
import com.google.mediapipe.tasks.vision.handlandmarker.HandLandmarker
import com.google.mediapipe.tasks.vision.handlandmarker.HandLandmarkerResult
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Cầu nối Android Native cho MediaPipe Hand Landmarker (21 khớp bàn tay, chế độ LIVE_STREAM).
 * Yêu cầu đặt file model `hand_landmarker.task` trong `android/app/src/main/assets/`.
 * Nếu chưa có model, `initialize` trả về `false` để Flutter tự chuyển sang chế độ mô phỏng an toàn.
 */
class HandLandmarkerChannel(
    private val context: Context,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private val methodChannel =
        MethodChannel(messenger, "com.nhom5.handspeak/hand_landmarker")
    private val eventChannel =
        EventChannel(messenger, "com.nhom5.handspeak/hand_landmarker_stream")

    private val mainHandler = Handler(Looper.getMainLooper())
    private val worker = Executors.newSingleThreadExecutor()

    /** Đang xử lý một khung hình: khung đến trong lúc này bị bỏ để không dồn hàng đợi gây trễ. */
    private val isConverting = AtomicBoolean(false)

    private var eventSink: EventChannel.EventSink? = null
    private var landmarker: HandLandmarker? = null

    init {
        methodChannel.setMethodCallHandler(this)
        eventChannel.setStreamHandler(this)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "initialize" -> result.success(initializeLandmarker())
            "processFrame" -> {
                handleProcessFrame(call)
                result.success(null)
            }
            "dispose" -> {
                disposeLandmarker()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun initializeLandmarker(): Boolean {
        if (landmarker != null) return true
        val modelAsset = "hand_landmarker.task"
        val hasAsset = try {
            context.assets.open(modelAsset).use { true }
        } catch (_: Exception) {
            false
        }
        if (!hasAsset) return false

        return try {
            val baseOptions = BaseOptions.builder()
                .setModelAssetPath(modelAsset)
                .build()
            val options = HandLandmarker.HandLandmarkerOptions.builder()
                .setBaseOptions(baseOptions)
                .setRunningMode(RunningMode.LIVE_STREAM)
                .setNumHands(1)
                .setMinHandDetectionConfidence(0.6f)
                .setMinHandPresenceConfidence(0.6f)
                .setMinTrackingConfidence(0.6f)
                .setResultListener { res, _ -> emitResult(res) }
                .setErrorListener { err ->
                    mainHandler.post {
                        eventSink?.error("MEDIAPIPE_ERROR", err.message, null)
                    }
                }
                .build()
            landmarker = HandLandmarker.createFromOptions(context, options)
            true
        } catch (_: Exception) {
            landmarker = null
            false
        }
    }

    private fun handleProcessFrame(call: MethodCall) {
        val activeLandmarker = landmarker ?: return
        val width = call.argument<Int>("width") ?: return
        val height = call.argument<Int>("height") ?: return
        val rotation = call.argument<Int>("rotation") ?: 0
        val yBytes = call.argument<ByteArray>("yBytes") ?: return
        val uBytes = call.argument<ByteArray>("uBytes") ?: return
        val vBytes = call.argument<ByteArray>("vBytes") ?: return
        val yRowStride = call.argument<Int>("yRowStride") ?: width
        val uvRowStride = call.argument<Int>("uvRowStride") ?: (width / 2)
        val uvPixelStride = call.argument<Int>("uvPixelStride") ?: 1

        if (!isConverting.compareAndSet(false, true)) return
        worker.execute {
            try {
                val bitmap = yuv420ToBitmap(
                    width = width,
                    height = height,
                    yBytes = yBytes,
                    uBytes = uBytes,
                    vBytes = vBytes,
                    yRowStride = yRowStride,
                    uvRowStride = uvRowStride,
                    uvPixelStride = uvPixelStride,
                    rotationDegrees = rotation,
                ) ?: return@execute
                val mpImage = BitmapImageBuilder(bitmap).build()
                activeLandmarker.detectAsync(mpImage, SystemClock.uptimeMillis())
            } catch (_: Exception) {
                // Bỏ qua khung hình lỗi đơn lẻ để không làm gián đoạn luồng camera
            } finally {
                isConverting.set(false)
            }
        }
    }

    private fun emitResult(result: HandLandmarkerResult) {
        val sink = eventSink ?: return
        val hands = result.landmarks()
        if (hands.isEmpty()) {
            mainHandler.post { sink.success(emptyList<Double>()) }
            return
        }
        val firstHand = hands[0]
        val flat = ArrayList<Double>(firstHand.size * 3)
        for (lm in firstHand) {
            flat.add(lm.x().toDouble())
            flat.add(lm.y().toDouble())
            flat.add(lm.z().toDouble())
        }
        mainHandler.post { sink.success(flat) }
    }

    private fun yuv420ToBitmap(
        width: Int,
        height: Int,
        yBytes: ByteArray,
        uBytes: ByteArray,
        vBytes: ByteArray,
        yRowStride: Int,
        uvRowStride: Int,
        uvPixelStride: Int,
        rotationDegrees: Int,
    ): Bitmap? {
        val nv21 = ByteArray(width * height * 3 / 2)
        var pos = 0
        for (row in 0 until height) {
            val rowStart = row * yRowStride
            if (rowStart + width <= yBytes.size) {
                System.arraycopy(yBytes, rowStart, nv21, pos, width)
            }
            pos += width
        }
        val chromaHeight = height / 2
        val chromaWidth = width / 2
        for (row in 0 until chromaHeight) {
            for (col in 0 until chromaWidth) {
                val uvIndex = row * uvRowStride + col * uvPixelStride
                if (uvIndex < vBytes.size && uvIndex < uBytes.size && pos + 1 < nv21.size) {
                    nv21[pos++] = vBytes[uvIndex]
                    nv21[pos++] = uBytes[uvIndex]
                }
            }
        }
        val yuvImage = YuvImage(nv21, ImageFormat.NV21, width, height, null)
        val out = ByteArrayOutputStream()
        yuvImage.compressToJpeg(Rect(0, 0, width, height), 80, out)
        val rawBitmap = BitmapFactory.decodeByteArray(out.toByteArray(), 0, out.size())
            ?: return null
        if (rotationDegrees == 0) return rawBitmap
        val matrix = Matrix().apply { postRotate(rotationDegrees.toFloat()) }
        val rotated = Bitmap.createBitmap(
            rawBitmap,
            0,
            0,
            rawBitmap.width,
            rawBitmap.height,
            matrix,
            true,
        )
        rawBitmap.recycle()
        return rotated
    }

    fun disposeLandmarker() {
        val closing = landmarker ?: return
        landmarker = null
        // Đóng trên luồng worker để không đóng giữa lúc đang nhận diện
        worker.execute { closing.close() }
    }
}
