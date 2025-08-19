package com.example.simple_note

import android.os.Handler
import android.os.Looper
import android.widget.Toast
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.Runnable
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class MainActivity: FlutterActivity() {
    // Method Channel Name 정의
    private val METHOD_CHANNEL = "com.example.method_channel"

    private val EVENT_CHANNEL = "com.example.event_channel"

    private var timeEventSink: EventChannel.EventSink? = null

    private var handler = Handler(Looper.getMainLooper())
    private var calcTimeRunnable: Runnable? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Method Channel 설정
        setupMethodChannel(flutterEngine)

        // Event Channel
        setupEventChannel(flutterEngine)
    }

    private fun setupMethodChannel(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "showToast" -> {
                        val message = call.argument<String>("message")
                        Toast.makeText(applicationContext, message, Toast.LENGTH_SHORT).show()
                        result.success(null)
                    }
                }
            }
    }

    private fun setupEventChannel(flutterEngine: FlutterEngine) {
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL).setStreamHandler(
            object: EventChannel.StreamHandler {
                override fun onListen(
                    arguments: Any?,
                    events: EventChannel.EventSink?
                ) {
                    // Flutter에서 스트림 구독 시작 시 호출
                    timeEventSink = events
                    startCalcTimeRunnable()
                }

                override fun onCancel(arguments: Any?) {
                    // Flutter에서 스트림 구독 취소 시 호출
                    stopCalcTimeRunnable()
                }

            }
        )
    }

    private fun startCalcTimeRunnable() {
        calcTimeRunnable = object : Runnable {
            override fun run() {
                if (timeEventSink != null) {
                    val currentTimeMills = System.currentTimeMillis()
                    val currentTimeStr = SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.KOREA).format(Date(currentTimeMills))
                    timeEventSink?.success(currentTimeStr)

                    // delay 1000ms
                    handler.postDelayed(this, 1000)
                }
            }
        }
        calcTimeRunnable?.let { handler.post(it) }
    }

    private fun stopCalcTimeRunnable() {
        calcTimeRunnable?.let { runnable ->
            handler.removeCallbacks(runnable)
            calcTimeRunnable = null
        }
    }

    override fun onDestroy() {
        stopCalcTimeRunnable()
        timeEventSink = null
        super.onDestroy()
    }
}
