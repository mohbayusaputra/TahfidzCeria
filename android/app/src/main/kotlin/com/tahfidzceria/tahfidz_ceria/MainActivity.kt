package com.tahfidzceria.tahfidz_ceria

import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity() {
    private val channelName = "tahfidz_ceria/arabic_tts"
    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var methodChannel: MethodChannel? = null
    private val mainHandler = Handler(Looper.getMainLooper())
    private var activeSessionId: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        methodChannel = channel

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "speak" -> {
                    val text = call.argument<String>("text") ?: ""
                    val rate = (call.argument<Double>("rate") ?: 0.85).toFloat()
                    val sessionId = call.argument<String>("sessionId") ?: ""
                    speakArabic(text, rate, sessionId, result)
                }
                "stop" -> {
                    activeSessionId = null
                    tts?.stop()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun ensureTts(onReady: (Boolean) -> Unit) {
        if (tts != null && ttsReady) {
            onReady(true)
            return
        }
        tts = TextToSpeech(applicationContext) { status ->
            if (status == TextToSpeech.SUCCESS) {
                val engine = tts
                var langRes = engine?.setLanguage(Locale.forLanguageTag("ar-SA"))
                    ?: TextToSpeech.LANG_NOT_SUPPORTED
                if (langRes == TextToSpeech.LANG_MISSING_DATA ||
                    langRes == TextToSpeech.LANG_NOT_SUPPORTED
                ) {
                    langRes = engine?.setLanguage(Locale.forLanguageTag("ar"))
                        ?: TextToSpeech.LANG_NOT_SUPPORTED
                }
                ttsReady = langRes != TextToSpeech.LANG_MISSING_DATA &&
                    langRes != TextToSpeech.LANG_NOT_SUPPORTED
                engine?.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                    override fun onStart(utteranceId: String?) {}

                    override fun onDone(utteranceId: String?) {
                        if (utteranceId != null && utteranceId == activeSessionId) {
                            mainHandler.post {
                                methodChannel?.invokeMethod(
                                    "onComplete",
                                    mapOf("sessionId" to utteranceId)
                                )
                            }
                        }
                    }

                    @Deprecated("Deprecated in Java")
                    override fun onError(utteranceId: String?) {
                        if (utteranceId != null && utteranceId == activeSessionId) {
                            mainHandler.post {
                                methodChannel?.invokeMethod(
                                    "onError",
                                    mapOf("sessionId" to utteranceId)
                                )
                            }
                        }
                    }
                })
                onReady(ttsReady)
            } else {
                ttsReady = false
                onReady(false)
            }
        }
    }

    private fun speakArabic(
        text: String,
        rate: Float,
        sessionId: String,
        result: MethodChannel.Result
    ) {
        activeSessionId = sessionId
        ensureTts { ready ->
            val engine = tts
            if (!ready || engine == null || text.isBlank()) {
                result.success(false)
                return@ensureTts
            }
            engine.stop()
            engine.setSpeechRate(rate.coerceIn(0.45f, 1.3f))
            val params = Bundle()
            val code = engine.speak(text, TextToSpeech.QUEUE_FLUSH, params, sessionId)
            result.success(code == TextToSpeech.SUCCESS)
        }
    }

    override fun onDestroy() {
        activeSessionId = null
        tts?.stop()
        tts?.shutdown()
        tts = null
        methodChannel?.setMethodCallHandler(null)
        super.onDestroy()
    }
}
