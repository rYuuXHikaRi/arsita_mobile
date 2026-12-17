package net.rsupdrsitanala.arsita

import android.content.Context
import android.media.AudioManager
import android.media.ToneGenerator
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "net.rsupdrsitanala.arsita/device_signals"
        private const val METHOD_GET_DEVICE_SIGNALS = "getDeviceSignals"
        private const val METHOD_GET_ANDROID_ID = "getAndroidId"
        private const val METHOD_PLAY_SCAN_TONE = "playScanTone"
        private const val TONE_SUCCESS_DURATION_MS = 300
        private const val TONE_ERROR_DURATION_MS = 400
    }

    private var toneGenerator: ToneGenerator? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    METHOD_GET_DEVICE_SIGNALS -> result.success(readDeviceSignals())
                    METHOD_GET_ANDROID_ID -> result.success(readAndroidId())
                    METHOD_PLAY_SCAN_TONE -> {
                        val kind = call.argument<String>("kind")
                        result.success(playScanTone(kind))
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /**
     * Plays an audible scan feedback tone via [ToneGenerator] (Android API 1+) when the device
     * ringer mode is [AudioManager.RINGER_MODE_NORMAL] (respecting SILENT and VIBRATE modes).
     *
     * Constants from Android API 21 documentation:
     * - [ToneGenerator.TONE_PROP_ACK] (API 1, value 25): 1200 Hz, 100 ms ON / 100 ms OFF, 2 bursts
     * - [ToneGenerator.TONE_PROP_NACK] (API 1, value 26): 300+400+500 Hz, 400 ms ON
     * - [ToneGenerator.MAX_VOLUME] (API 1, value 100)
     * - [AudioManager.STREAM_NOTIFICATION] (API 1, value 5)
     * - [AudioManager.RINGER_MODE_NORMAL] (API 1, value 2)
     */
    private fun playScanTone(kind: String?): Boolean {
        val audioManager = getSystemService(Context.AUDIO_SERVICE) as? AudioManager
        if (audioManager != null && audioManager.ringerMode != AudioManager.RINGER_MODE_NORMAL) {
            return false
        }

        val (toneType, durationMs) = when (kind) {
            "success" -> ToneGenerator.TONE_PROP_ACK to TONE_SUCCESS_DURATION_MS
            "error" -> ToneGenerator.TONE_PROP_NACK to TONE_ERROR_DURATION_MS
            else -> return false
        }

        return try {
            val generator = toneGenerator ?: ToneGenerator(
                AudioManager.STREAM_NOTIFICATION,
                ToneGenerator.MAX_VOLUME,
            ).also { toneGenerator = it }
            generator.stopTone()
            generator.startTone(toneType, durationMs)
        } catch (_: RuntimeException) {
            false
        }
    }

    override fun onDestroy() {
        try {
            toneGenerator?.release()
        } catch (_: RuntimeException) {
            // Ignore audio release failure during teardown.
        }
        toneGenerator = null
        super.onDestroy()
    }

    private fun readAndroidId(): String? {
        return try {
            Settings.Secure.getString(contentResolver, Settings.Secure.ANDROID_ID)
        } catch (_: Exception) {
            null
        }
    }

    private fun readDeviceSignals(): Map<String, Any?> {
        return mapOf(
            "developerOptions" to readGlobalBool(Settings.Global.DEVELOPMENT_SETTINGS_ENABLED),
            "adbEnabled" to readGlobalBool(Settings.Global.ADB_ENABLED),
            "mockLocationSwitch" to readMockLocationSwitch(),
            "sdkInt" to Build.VERSION.SDK_INT,
        )
    }

    private fun readGlobalBool(key: String): Boolean? {
        val value = try {
            Settings.Global.getInt(contentResolver, key, -1)
        } catch (_: Exception) {
            -1
        }
        return when (value) {
            1 -> true
            // On Android 17 (API 37+), ordinary apps may always receive 0; report as unknown.
            0 -> if (Build.VERSION.SDK_INT >= 37) null else false
            else -> null
        }
    }

    private fun readMockLocationSwitch(): Boolean? {
        // ALLOW_MOCK_LOCATION is only meaningful on Android 5.x (API 21-22).
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            return null
        }
        val value = try {
            @Suppress("DEPRECATION")
            Settings.Secure.getInt(contentResolver, Settings.Secure.ALLOW_MOCK_LOCATION, -1)
        } catch (_: Exception) {
            -1
        }
        return when (value) {
            1 -> true
            0 -> false
            else -> null
        }
    }
}
